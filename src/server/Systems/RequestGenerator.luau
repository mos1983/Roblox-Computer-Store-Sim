--!strict
--[[
	RequestGenerator.luau — สุ่มโจทย์ลูกค้า 1 ราย จากแคตตาล็อกซอฟต์แวร์ + ค่าตั้งใน RequestConfig

	ขั้นตอนการสุ่ม:
	1. สุ่มเกม 1 ตัวจาก SoftwareRequirements → ได้ useCase มาด้วย
	2. สุ่มระดับที่ลูกค้าต้องการ (Minimum / Recommended) → targetSpec = สเปกทางการของระดับนั้นทั้งชุด
	   (สูตรเดิม target = min + (rec − min) × t โดย t เป็น 0 หรือ 1 เท่านั้น เพราะผู้พัฒนาประกาศแค่สองจุด)
	3. หาราคาชุดที่ถูกที่สุดที่ตอบสเปกนั้น แล้วคูณช่วงงบตามระดับความยาก → budgetMin / budgetMax
	4. หยิบน้ำหนักของ useCase มาแนบไว้ ใช้ตอนคิด FitScore

	ความยากมาจากช่วงงบที่แคบลง และข้อมูลที่ลูกค้าบอกน้อยลง (RequestDialogue) ไม่ใช่จากสเปกที่สูงขึ้น

	ทุกจุดที่สุ่มใช้ rng ที่รับเข้ามาเท่านั้น (ห้าม math.random) — seed เดิมต้องได้โจทย์เดิมเสมอ
	⚠️ targetSpec ในผลลัพธ์คือเฉลย ห้ามส่งออกไปฝั่ง client
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)
local RequestConfig = require(Shared.Config.RequestConfig)
local SoftwareRequirements = require(Shared.Data.SoftwareRequirements)
local CatalogInspector = require(Shared.Data.CatalogInspector)

type Difficulty = Types.Difficulty

local BUDGET_ROUND_TO = 100 -- ปัดงบขึ้นเป็นหลักร้อย ลูกค้าไม่พูดเลขเศษ

local RequestGenerator = {}

-- ปัดขึ้นเสมอ งบจึงไม่ต่ำกว่าราคาชุดที่ถูกที่สุด
-- (ปัดเป็นบาทก่อน กันเศษทศนิยมจากการคูณ เช่น 11000.000000000002 ถูกปัดขึ้นเป็น 11,100)
local function roundBudget(amount: number): number
	return math.ceil(math.round(amount) / BUDGET_ROUND_TO) * BUDGET_ROUND_TO
end

--[[
	ออก id ของโจทย์จาก rng ไม่ใช้ตัวนับรวมของโมดูล
	เพราะตัวนับจะทำให้รันด้วย seed เดิมสองครั้งได้ id คนละชุด (เทส determinism จะพัง)
]]
local function rollRequestId(rng: Random): string
	return string.format("req_%06d", rng:NextInteger(0, 999999))
end

--[[
	สุ่มโจทย์ลูกค้า 1 ราย ตามระดับความยากที่กำหนด
	rng ตัวเดิม + ลำดับเรียกเดิม จะได้โจทย์เดิมเสมอ
	error เมื่อข้อมูลในร้านไม่ครบ (ไม่มีชุดตอบโจทย์ / useCase ไม่มีน้ำหนัก) DevTest ตรวจไว้ครบทุกเกมทุกระดับแล้ว
]]
function RequestGenerator.generate(difficulty: Difficulty, rng: Random): Types.CustomerRequest
	local software = SoftwareRequirements[rng:NextInteger(1, #SoftwareRequirements)]
	local tier = RequestConfig.SpecTiers[rng:NextInteger(1, #RequestConfig.SpecTiers)]
	local targetSpec = if tier == "Minimum" then software.minSpec else software.recommendedSpec

	local build = CatalogInspector.findReferenceBuild(targetSpec)
	if build == nil then
		error(`RequestGenerator: ไม่มีชุดในร้านที่ตอบ {software.id} ระดับ {tier} ได้`)
	end
	local weights: Types.FitWeights? = RequestConfig.UseCaseWeights[software.useCase]
	if weights == nil then
		error(`RequestGenerator: useCase "{software.useCase}" ยังไม่มีน้ำหนักใน RequestConfig.UseCaseWeights`)
	end
	local budgetRange = RequestConfig.BudgetRange[difficulty]

	return {
		id = rollRequestId(rng),
		difficulty = difficulty,
		useCase = software.useCase,
		softwareId = software.id,
		softwareName = software.name,
		tier = tier,
		targetSpec = targetSpec,
		weights = weights,
		budgetMin = roundBudget(build.totalPrice * budgetRange.min),
		budgetMax = roundBudget(build.totalPrice * budgetRange.max),
	}
end

--[[
	พิมพ์เฉลยทั้งใบลง Output — สำหรับ dev เท่านั้น
	⚠️ ห้ามเรียกในโค้ดที่ผู้เล่นมองเห็นผลลัพธ์ได้
]]
function RequestGenerator.debugPrint(request: Types.CustomerRequest)
	print(string.format("[Request] %s | %s | useCase = %s", request.id, request.difficulty, request.useCase))
	print(string.format("  software: %s (%s) ระดับ %s", request.softwareName, request.softwareId, request.tier))
	local spec = request.targetSpec
	print(string.format("  targetSpec: CPU %d / GPU %d / RAM %dGB / Storage %dGB%s",
		spec.CPU, spec.GPU, spec.ramGB, spec.storageGB, if spec.needsSSD then " SSD" else ""))
	print(string.format("  weights: CPU %.2f / GPU %.2f", request.weights.CPU, request.weights.GPU))
	print(string.format("  budget: %d - %d บาท", request.budgetMin, request.budgetMax))
end

return table.freeze(RequestGenerator)
