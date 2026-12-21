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

	ใส่ wallet มาด้วย (ในเกมจริง) = ข้อ 1-2 สุ่มเฉพาะโจทย์ที่ร้านทำไหว คือเงินสดพอซื้อของที่ยังขาดของชุดที่ถูกที่สุด
	ไม่มีโจทย์ไหนทำไหวเลย = ให้โจทย์ที่ขาดเงินน้อยที่สุด (ผู้เล่นขายของในคลังคืนเพิ่มเงินได้)

	ทุกจุดที่สุ่มใช้ rng ที่รับเข้ามาเท่านั้น (ห้าม math.random) — seed เดิมต้องได้โจทย์เดิมเสมอ
	⚠️ targetSpec ในผลลัพธ์คือเฉลย ห้ามส่งออกไปฝั่ง client
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)
local RequestConfig = require(Shared.Config.RequestConfig)
local SoftwareRequirements = require(Shared.Data.SoftwareRequirements)
local CatalogInspector = require(Shared.Data.CatalogInspector)
local EconomyRules = require(Shared.EconomyRules)

type Difficulty = Types.Difficulty
type SpecTier = Types.SpecTier

-- เงินและของที่ร้านมีตอนนี้ ใช้กรองโจทย์ที่ทำไม่ไหวออก
export type Wallet = {
	cash: number,
	stock: { [string]: number }, -- partId → จำนวน
}

type Order = { software: Types.SoftwareRequirement, tier: SpecTier }

local BUDGET_ROUND_TO = 10 -- ปัดงบขึ้นเป็นหลักสิบ (ดอลลาร์) ลูกค้าไม่พูดเลขเศษ

local RequestGenerator = {}

local function specOf(order: Order): Types.SpecProfile
	return if order.tier == "Minimum" then order.software.minSpec else order.software.recommendedSpec
end

-- ชุดที่ถูกที่สุดของแต่ละสเปก จำไว้เพราะแคตตาล็อกไม่เปลี่ยนตอนเล่น และกรองโจทย์ต้องใช้ทุกใบ
local referenceBuilds: { [Types.SpecProfile]: CatalogInspector.ReferenceBuild } = {}

local function referenceBuildOf(order: Order): CatalogInspector.ReferenceBuild
	local spec = specOf(order)
	local cached = referenceBuilds[spec]
	if cached ~= nil then
		return cached
	end
	local build = CatalogInspector.findReferenceBuild(spec)
	if build == nil then
		error(`RequestGenerator: ไม่มีชุดในร้านที่ตอบ {order.software.id} ระดับ {order.tier} ได้`)
	end
	referenceBuilds[spec] = build
	return build
end

-- เงินที่ต้องจ่ายเพิ่มเพื่อทำโจทย์นี้ด้วยชุดที่ถูกที่สุด (ของที่มีในคลังแล้วไม่คิด)
local function missingCostOf(order: Order, wallet: Wallet): number
	return EconomyRules.missingCost((referenceBuildOf(order) :: any) :: Types.Build, wallet.stock)
end

-- โจทย์ทั้งหมดที่ร้านทำไหว เรียงตามลำดับในแคตตาล็อกเสมอ (ตารางว่าง = ทำไม่ไหวสักใบ)
local function affordableOrders(wallet: Wallet): { Order }
	local orders: { Order } = {}
	for _, software in SoftwareRequirements do
		for _, tier in RequestConfig.SpecTiers do
			local order: Order = { software = software, tier = tier }
			if missingCostOf(order, wallet) <= wallet.cash then
				table.insert(orders, order)
			end
		end
	end
	return orders
end

local function cheapestOrder(wallet: Wallet): Order
	local best: Order? = nil
	local bestCost = math.huge
	for _, software in SoftwareRequirements do
		for _, tier in RequestConfig.SpecTiers do
			local order: Order = { software = software, tier = tier }
			local cost = missingCostOf(order, wallet)
			if cost < bestCost then
				best, bestCost = order, cost
			end
		end
	end
	return best :: Order
end

local function rollOrder(rng: Random, wallet: Wallet?): Order
	if wallet == nil then
		return {
			software = SoftwareRequirements[rng:NextInteger(1, #SoftwareRequirements)],
			tier = RequestConfig.SpecTiers[rng:NextInteger(1, #RequestConfig.SpecTiers)],
		}
	end
	local orders = affordableOrders(wallet)
	if #orders == 0 then
		return cheapestOrder(wallet)
	end
	return orders[rng:NextInteger(1, #orders)]
end

-- จำนวนโจทย์ (เกม × ระดับ) ที่ร้านทำไหวตอนนี้ ใช้ใน DevTest
function RequestGenerator.countAffordable(wallet: Wallet): number
	return #affordableOrders(wallet)
end

-- ปัดขึ้นเสมอ งบจึงไม่ต่ำกว่าราคาชุดที่ถูกที่สุด
-- (ปัดเป็นดอลลาร์เต็มก่อน กันเศษทศนิยมจากการคูณ เช่น 600.0000000000001 ถูกปัดขึ้นเป็น 610)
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
	สุ่มโจทย์ลูกค้า 1 ราย ตามระดับความยากที่กำหนด (wallet = nil คือไม่กรองตามเงิน ใช้ใน DevTest)
	rng ตัวเดิม + ลำดับเรียกเดิม จะได้โจทย์เดิมเสมอ
	error เมื่อข้อมูลในร้านไม่ครบ (ไม่มีชุดตอบโจทย์ / useCase ไม่มีน้ำหนัก) DevTest ตรวจไว้ครบทุกเกมทุกระดับแล้ว
]]
function RequestGenerator.generate(difficulty: Difficulty, rng: Random, wallet: Wallet?): Types.CustomerRequest
	local order = rollOrder(rng, wallet)
	local software, tier = order.software, order.tier
	local targetSpec = specOf(order)
	local build = referenceBuildOf(order)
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
	print(string.format("  budget: $%d - $%d", request.budgetMin, request.budgetMax))
end

return table.freeze(RequestGenerator)
