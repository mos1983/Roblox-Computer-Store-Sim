--!strict
--[[
	⚠️ DevTest.luau — โมดูลทดสอบชั่วคราวสำหรับ dev ลบออกก่อนส่งงานจริง
	⚠️ พิมพ์ targetSpec (เฉลย) ลง Output ห้ามให้เหลืออยู่ในเกมตอนส่ง

	ไม่รันเอง ต้องสั่งจาก command bar ของ Studio:
		require(game.ServerScriptService.Server.Systems.DevTest).run()
	ระบุ seed เองก็ได้:
		require(game.ServerScriptService.Server.Systems.DevTest).run(12345)
	(Studio cache โมดูลไว้ ถ้าแก้โค้ดแล้วอยากรันใหม่ ให้กด Stop/Play หรือ reconnect Rojo ก่อน)

	สิ่งที่เทส:
	1. สุ่มโจทย์ระดับละ 10 ราย รวม 30 ราย แล้ว debugPrint + ข้อความ dialogue
	2. ตรวจความถูกต้องของโจทย์ แล้ว warn เมื่อเจอปัญหา
	3. รันซ้ำด้วย seed เดิม เทียบว่าผลลัพธ์เหมือนกันเป๊ะ (deterministic)
	4. ทุกเกมทุกระดับ: มีชุดที่ตอบได้ ชุดนั้นได้คะแนนเต็ม และงบซื้อไหวทุกระดับความยาก
	5. ตรวจว่า id ไม่ซ้ำกันทั้ง 7 หมวด
	6. ตรวจว่า perfScore ของทุกชิ้นอยู่ในช่วงของ tier ตัวเอง
	7. ตรวจว่าทุก socket ประกอบ CPU + Mainboard + RAM + Case ได้จริงอย่างน้อย 1 ชุด
	8. สูตรคะแนนและกติกาการ์ดจอออนบอร์ด เทียบกับตัวอย่างที่คำนวณไว้ใน docs/CRITERIA.md
	9. กติกาความเข้ากันได้ (CompatibilityRules) ครบทุกข้อ ทั้งกรณีผ่านและไม่ผ่าน
	10. เงินของร้าน (EconomyRules): ทุกโจทย์มีกำไร, เครื่องต่ำกว่าสเปกกำไรไม่เกินเครื่องที่ตรงโจทย์,
	    เงินและของเริ่มต้นทำเครื่องแรกได้, ระบบสุ่มให้เฉพาะโจทย์ที่เงินพอ
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)
local Enums = require(Shared.Data.Enums)
local SoftwareRequirements = require(Shared.Data.SoftwareRequirements)

local RequestGenerator = require(script.Parent.RequestGenerator)
local RequestDialogue = require(script.Parent.RequestDialogue)
local Components = require(Shared.Data.Components)
local CatalogInspector = require(Shared.Data.CatalogInspector)
local RequestConfig = require(Shared.Config.RequestConfig)
local BuildRules = require(Shared.BuildRules)
local CompatibilityRules = require(Shared.CompatibilityRules)
local ScoringService = require(script.Parent.ScoringService)
local SpecRules = require(Shared.SpecRules)
local EconomyRules = require(Shared.EconomyRules)
local EconomyConfig = require(Shared.Config.EconomyConfig)

local DEFAULT_SEED = 20260901
local REQUESTS_PER_DIFFICULTY = 10
local WEIGHT_TOLERANCE = 0.001 -- น้ำหนักรวมกันคลาดเคลื่อนได้เท่านี้ (float ปัดเศษ)
local SCORE_KEYS: { string } = table.freeze({ "CPU", "GPU" }) -- ช่องของ targetSpec ที่เป็นคะแนน 0-100

-- ทำ index ของซอฟต์แวร์ไว้ล่วงหน้า จะได้เทียบ targetSpec กับ min/recommended ได้เร็ว
local softwareById: { [string]: Types.SoftwareRequirement } = {}
for _, software in SoftwareRequirements do
	softwareById[software.id] = software
end

local DevTest = {}

-- นับปัญหาของการรันรอบปัจจุบัน รีเซ็ตทุกครั้งที่เรียก run()
local issueCount = 0

-- warn ปัญหาที่ไม่ได้ผูกกับโจทย์ใบไหน (ใช้กับเทสข้อ 4-9)
local function fail(message: string)
	issueCount += 1
	warn(string.format("[DevTest] %s", message))
end

local function report(request: Types.CustomerRequest, message: string)
	issueCount += 1
	warn(string.format("[DevTest] %s (%s/%s) — %s", request.id, request.difficulty, request.useCase, message))
end

-- SpecProfile มี key คงที่ แต่ strict mode ไม่ยอมให้ index ด้วยตัวแปร เลยต้อง cast
local function specValue(spec: Types.SpecProfile, key: string): number
	return (spec :: any)[key]
end

-- ปัดเป็นจำนวนเต็ม + คั่นหลักพัน ให้ตรงกับที่ RequestDialogue ใช้ (ไว้ตัดตัวเลขงบออกตอนหาการรั่ว)
local function formatMoney(amount: number): string
	local text = tostring(math.floor(amount + 0.5))
	while true do
		local replaced, count = string.gsub(text, "^(%d+)(%d%d%d)", "%1,%2")
		text = replaced
		if count == 0 then
			break
		end
	end
	return text
end

-- escape อักขระพิเศษของ Lua pattern เพื่อเอาข้อความไปใช้แบบตรงตัว
local function escapePattern(text: string): string
	local escaped = string.gsub(text, "([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
	return escaped
end

-- 2.1 คะแนนใน targetSpec ต้องอยู่ในช่วง 0-100 ตามที่ Enums กำหนด
local function checkSpecRange(request: Types.CustomerRequest)
	for _, key in SCORE_KEYS do
		local value = specValue(request.targetSpec, key)
		if value < Enums.MIN_PERF_SCORE or value > Enums.MAX_PERF_SCORE then
			report(request, string.format("targetSpec.%s = %.2f หลุดช่วง %d-%d",
				key, value, Enums.MIN_PERF_SCORE, Enums.MAX_PERF_SCORE))
		end
	end
end

-- 2.2 targetSpec ต้องเป็นสเปกทางการของเกมและระดับที่อ้างถึงทั้งชุด
local function checkSpecSource(request: Types.CustomerRequest)
	local software = softwareById[request.softwareId]
	if software == nil then
		report(request, string.format('ไม่พบ softwareId "%s" ใน SoftwareRequirements', request.softwareId))
		return
	end

	if software.name ~= request.softwareName then
		report(request, string.format('softwareName "%s" ไม่ตรงกับแคตตาล็อก ("%s")', request.softwareName, software.name))
	end

	local expected = if request.tier == "Minimum" then software.minSpec else software.recommendedSpec
	if request.targetSpec ~= expected then
		report(request, string.format("targetSpec ไม่ใช่สเปกระดับ %s ของเกม", request.tier))
	end
end

-- 2.3 ช่วงงบต้องกว้างจริง ไม่งั้นผู้เล่นไม่มีทางเลือก
local function checkBudget(request: Types.CustomerRequest)
	local build = CatalogInspector.findReferenceBuild(request.targetSpec)
	if build ~= nil and request.budgetMin < build.totalPrice then
		report(request, string.format("budgetMin (%d) ต่ำกว่าชุดที่ถูกที่สุด (%d)", request.budgetMin, build.totalPrice))
	end
	if request.budgetMin >= request.budgetMax then
		report(request, string.format("budgetMin (%.2f) ต้องน้อยกว่า budgetMax (%.2f)", request.budgetMin, request.budgetMax))
	end
end

-- 2.4 น้ำหนักที่ใช้คิด FitScore ต้องรวมกันได้ 1.0
local function checkWeights(request: Types.CustomerRequest)
	local total = request.weights.CPU + request.weights.GPU

	if math.abs(total - 1) > WEIGHT_TOLERANCE then
		report(request, string.format("น้ำหนักรวม = %.4f ควรเป็น 1.0 (คลาดเคลื่อนได้ %.3f)", total, WEIGHT_TOLERANCE))
	end
end

--[[
	2.5 ตัวเลข targetSpec ห้ามโผล่ในข้อความของทุกระดับ (เฉลยต้องไม่รั่ว)

	เดิมเทสนี้ข้ามระดับ Easy ทั้งระดับ เพราะตอนนั้น Easy บอก perfScore ตรง ๆ
	ตอนนี้ Easy เปลี่ยนไปพูดถึงชิ้นส่วนจริงแล้ว จึงต้องตรวจด้วยว่าไม่มีเลขดิบหลุดมา

	ตัดข้อความที่เปิดเผยได้ออกก่อนแล้วค่อยไล่หาเลขที่เหลือ:
	- ช่วงงบ                      : ทุกระดับ
	- ชื่อชิ้นส่วน + ความจุ        : ระดับ Easy (ชื่อรุ่นมีเลขปน เช่น "G7400" ไม่ใช่การรั่ว)
	- ชื่อเกม                     : ระดับ Normal (เช่น "Steampunk 1877")
	ระดับ Hard ตรวจเพิ่มว่าไม่มีชื่อเกมหลุดมา
]]
local function checkDialogueLeak(request: Types.CustomerRequest, dialogue: string)
	local haystack = string.gsub(dialogue, escapePattern(formatMoney(request.budgetMin)), " ")
	haystack = string.gsub(haystack, escapePattern(formatMoney(request.budgetMax)), " ")

	if request.difficulty == "Easy" then
		local build = CatalogInspector.findReferenceBuild(request.targetSpec)
		if build == nil then
			report(request, "หาชุดอ้างอิงไม่ได้ ประโยคระดับ Easy จะตกไปใช้ข้อความสำรอง")
			return
		end

		haystack = string.gsub(haystack, escapePattern(build.CPU.name), " ")
		if build.GPU ~= nil then
			haystack = string.gsub(haystack, escapePattern(build.GPU.name), " ")
		end
		-- ความจุที่ลูกค้าพูด เช่น "16GB" "2TB" ตัดออกด้วย ไม่งั้นจะถูกนับเป็นเลขที่รั่ว
		haystack = string.gsub(haystack, "%d+%s*[GT]B", " ")
	elseif request.difficulty == "Hard" then
		if string.find(dialogue, request.softwareName, 1, true) ~= nil then
			report(request, "ระดับ Hard บอกชื่อเกม (ยังไม่มีคำใบ้ใน RequestDialogue.SoftwareClues?)")
		end
	elseif request.difficulty == "Normal" then
		haystack = string.gsub(haystack, escapePattern(request.softwareName), " ")
	end

	local targetTokens: { [string]: string } = {}
	for _, key in SCORE_KEYS do
		targetTokens[tostring(math.floor(specValue(request.targetSpec, key) + 0.5))] = key
	end

	for token in string.gmatch(haystack, "%d+") do
		local leakedKey = targetTokens[token]
		if leakedKey ~= nil then
			report(request, string.format('dialogue หลุดเลข targetSpec.%s (%s) — "%s"', leakedKey, token, dialogue))
		end
	end
end

local function validate(request: Types.CustomerRequest, dialogue: string)
	checkSpecRange(request)
	checkSpecSource(request)
	checkBudget(request)
	checkWeights(request)
	checkDialogueLeak(request, dialogue)
end

-- ย่อโจทย์ + ข้อความ ให้เป็นบรรทัดเดียว ไว้เทียบผลสองรอบแบบตรงตัว
local function fingerprint(request: Types.CustomerRequest, dialogue: string): string
	return string.format("%s|%s|%s|%s|%s|%.4f/%.4f/%d/%d/%s|%.4f/%.4f|%.4f-%.4f|%s",
		request.id,
		request.difficulty,
		request.useCase,
		request.softwareId,
		request.tier,
		request.targetSpec.CPU, request.targetSpec.GPU, request.targetSpec.ramGB, request.targetSpec.storageGB,
		tostring(request.targetSpec.needsSSD),
		request.weights.CPU, request.weights.GPU,
		request.budgetMin, request.budgetMax,
		dialogue)
end

--[[
	สุ่มโจทย์ครบทุกระดับ ระดับละ REQUESTS_PER_DIFFICULTY ราย
	verbose = true คือรอบแรก (พิมพ์ผล + ตรวจปัญหา) รอบสองเงียบ ใช้แค่เทียบ fingerprint
]]
local function runSuite(seed: number, verbose: boolean): { string }
	local rng = Random.new(seed)
	local dialogueRng = Random.new(seed + 1) -- แยก rng ของข้อความ ไม่ให้ไปกวนลำดับสุ่มของโจทย์
	local fingerprints: { string } = {}

	for _, difficulty in Enums.DifficultyList do
		for _ = 1, REQUESTS_PER_DIFFICULTY do
			local request = RequestGenerator.generate(difficulty, rng)
			local dialogue = RequestDialogue.build(request, dialogueRng)

			if verbose then
				RequestGenerator.debugPrint(request)
				-- พิมพ์ข้อความต่อท้ายเฉลย จะได้เทียบด้วยตาว่าเปิดเผยข้อมูลตรงตามระดับไหม
				print(string.format('  dialogue: "%s"', dialogue))
				print(string.rep("-", 72))
				validate(request, dialogue)
			end

			table.insert(fingerprints, fingerprint(request, dialogue))
		end
	end

	return fingerprints
end

-- id ของทุกชิ้นในชุดอ้างอิง รูปแบบเดียวกับที่ client ส่งมาตอน Submit
local function selectionOf(build: CatalogInspector.ReferenceBuild): BuildRules.BuildSelection
	local selection: BuildRules.BuildSelection = {
		CPU = build.CPU.id,
		Mainboard = build.Mainboard.id,
		RAM = build.RAM.id,
		Storage = build.Storage.id,
		PSU = build.PSU.id,
		Case = build.Case.id,
	}
	if build.GPU ~= nil then
		selection.GPU = build.GPU.id
	end
	return selection
end

-- โจทย์จำลองของเกมกับระดับที่กำหนด (ไม่สุ่ม) ใช้ป้อน ScoringService
local function fixedRequest(
	software: Types.SoftwareRequirement,
	tier: Types.SpecTier,
	budgetMax: number
): Types.CustomerRequest
	return {
		id = "req_test",
		difficulty = "Easy",
		useCase = software.useCase,
		softwareId = software.id,
		softwareName = software.name,
		tier = tier,
		targetSpec = if tier == "Minimum" then software.minSpec else software.recommendedSpec,
		weights = RequestConfig.UseCaseWeights[software.useCase],
		budgetMin = budgetMax,
		budgetMax = budgetMax,
	}
end

--[[
	เทส 4 — ไล่ครบทุกเกม × ทุกระดับ (ไม่สุ่ม จึงครอบคลุมโจทย์ทุกแบบที่เกิดได้)
	ต้องมีชุดในร้านที่ตอบได้ ส่งผ่าน BuildRules และได้คะแนนเต็ม 100
]]
local function testEverySpec()
	print("[DevTest] --- 4. ทุกเกมทุกระดับมีชุดที่ตอบได้และได้คะแนนเต็ม ---")

	for _, software in SoftwareRequirements do
		if RequestConfig.UseCaseWeights[software.useCase] == nil then
			fail(string.format("%s: useCase %s ไม่มีน้ำหนักใน RequestConfig", software.id, software.useCase))
			continue
		end
		for _, tier in RequestConfig.SpecTiers do
			local spec = if tier == "Minimum" then software.minSpec else software.recommendedSpec
			local build = CatalogInspector.findReferenceBuild(spec)
			if build == nil then
				fail(string.format("%s (%s) ไม่มีชุดในร้านที่ตอบได้", software.id, tier))
				continue
			end

			local selection, reason = BuildRules.validate(selectionOf(build))
			if selection == nil then
				fail(string.format("%s (%s) ชุดอ้างอิงส่งไม่ได้: %s", software.id, tier, tostring(reason)))
				continue
			end
			local score = ScoringService.evaluate(fixedRequest(software, tier, build.totalPrice), selection)
			if score == nil or math.abs(score.total - 100) > 0.001 or score.totalPrice ~= build.totalPrice then
				fail(string.format("%s (%s) ชุดอ้างอิงได้คะแนน %s ควรเป็น 100",
					software.id, tier, if score ~= nil then string.format("%.2f", score.total) else "nil"))
				continue
			end
			print(string.format("[DevTest]   ✔ %s (%s) %d บาท: %s + %s + %s + %s", software.name, tier, build.totalPrice,
				build.CPU.name, if build.GPU ~= nil then build.GPU.name else "ออนบอร์ด", build.RAM.name, build.Storage.name))
		end
	end
end

--[[
	เทส 5 — id ห้ามซ้ำกันข้ามทั้ง 7 หมวด
	หมายเหตุ: Components/init.luau assert เรื่องนี้ไว้ตั้งแต่ตอนโหลด module แล้ว
	(ถ้า id ซ้ำจริง เกมจะ error ก่อนมาถึงบรรทัดนี้) เทสนี้เป็นตาข่ายชั้นที่สอง
	เผื่อวันหลังมีคนถอด assert ออกไป
]]
local function testUniqueIds()
	print("[DevTest] --- 5. id ไม่ซ้ำทั้ง 7 หมวด ---")

	local seen: { [string]: Types.Category } = {}
	local duplicates = 0
	local total = 0

	for _, part in Components.getAll() do
		total += 1
		local previous = seen[part.id]
		if previous ~= nil then
			duplicates += 1
			fail(string.format('id ซ้ำ "%s" (อยู่ทั้งในหมวด %s และ %s)', part.id, previous, part.category))
		else
			seen[part.id] = part.category
		end
	end

	if duplicates == 0 then
		print(string.format("[DevTest]   ✔ id ไม่ซ้ำเลย ตรวจแล้ว %d ชิ้น", total))
	end
end

-- ช่วง perfScore ที่ tier หนึ่ง ๆ ต้องอยู่: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100
local function tierRange(tier: number): (number, number)
	if tier == 1 then
		return 0, 20
	end
	return (tier - 1) * 20 + 1, tier * 20
end

-- เทส 6 — perfScore ของทุกชิ้นต้องอยู่ในช่วงของ tier ตัวเอง
local function testTierRanges()
	print("[DevTest] --- 6. perfScore สอดคล้องกับ tier ---")

	local bad = 0
	local total = 0

	for _, part in Components.getAll() do
		total += 1

		if part.tier < Enums.MIN_TIER or part.tier > Enums.MAX_TIER then
			bad += 1
			fail(string.format('%s ("%s") tier = %d หลุดช่วง %d-%d',
				part.id, part.name, part.tier, Enums.MIN_TIER, Enums.MAX_TIER))
		else
			local low, high = tierRange(part.tier)
			if part.perfScore < low or part.perfScore > high then
				bad += 1
				fail(string.format('%s ("%s") tier %d ต้องมี perfScore %d-%d แต่เป็น %d',
					part.id, part.name, part.tier, low, high, part.perfScore))
			end
		end
	end

	if bad == 0 then
		print(string.format("[DevTest]   ✔ perfScore ตรงช่วง tier ครบ %d ชิ้น", total))
	end
end

-- เคสใส่เมนบอร์ดขนาดนี้ได้ไหม
local function caseSupports(case: Types.Case, formFactor: Types.FormFactor): boolean
	for _, supported in case.supportedFormFactors do
		if supported == formFactor then
			return true
		end
	end
	return false
end

--[[
	เทส 7 — ทุก socket ที่มีซีพียูขาย ต้องประกอบชุด CPU + Mainboard + RAM + Case
	ที่เข้ากันได้ครบได้อย่างน้อย 1 ชุด ไม่งั้นซีพียู socket นั้นคือของตายในร้าน
	(ยังไม่รวม GPU/PSU/Storage เพราะสามหมวดนั้นไม่ผูกกับ socket)
]]
local function testBuildablePerSocket()
	print("[DevTest] --- 7. มีชุดที่ประกอบได้จริงทุก socket ---")

	-- เก็บ socket ตามลำดับที่เจอในแคตตาล็อก ผลจะได้เรียงเหมือนเดิมทุกรอบ
	local sockets: { Types.Socket } = {}
	local seenSocket: { [string]: boolean } = {}
	for _, cpu in Components.CPU do
		if not seenSocket[cpu.socket] then
			seenSocket[cpu.socket] = true
			table.insert(sockets, cpu.socket)
		end
	end

	for _, socket in sockets do
		local example: string? = nil

		for _, cpu in Components.CPU do
			if cpu.socket ~= socket then
				continue
			end
			for _, board in Components.Mainboard do
				-- socket ต้องตรง ไม่งั้นเสียบซีพียูไม่ลง
				if board.socket ~= socket then
					continue
				end
				for _, ram in Components.RAM do
					-- ชนิดแรมต้องตรง จำนวนแถวต้องไม่เกินสล็อต และความจุต้องไม่เกินที่บอร์ดรับได้
					if ram.ramType ~= board.ramType or ram.sticks > board.ramSlots or ram.sizeGB > board.maxRamGB then
						continue
					end
					for _, case in Components.Case do
						if caseSupports(case, board.formFactor) then
							example = string.format("%s + %s + %s + %s", cpu.name, board.name, ram.name, case.name)
							break
						end
					end
					if example ~= nil then
						break
					end
				end
				if example ~= nil then
					break
				end
			end
			if example ~= nil then
				break
			end
		end

		if example ~= nil then
			print(string.format("[DevTest]   ✔ %s: %s", socket, example))
		else
			fail(string.format("socket %s ไม่มีชุด CPU + Mainboard + RAM + Case ที่เข้ากันได้เลย", socket))
		end
	end
end

local function expectNear(label: string, actual: number, expected: number, margin: number)
	if math.abs(actual - expected) <= margin then
		print(string.format("[DevTest]   ✔ %s = %.2f", label, actual))
	else
		fail(string.format("%s = %.4f ควรเป็น %.2f (±%.2f)", label, actual, expected, margin))
	end
end

local function expectTrue(label: string, condition: boolean)
	if condition then
		print(string.format("[DevTest]   ✔ %s", label))
	else
		fail(string.format("%s: ไม่เป็นจริง", label))
	end
end

-- เทส 8 — สูตรคะแนนและกติกาการ์ดจอออนบอร์ด เทียบกับค่าที่คำนวณด้วยมือ
local function testScoring()
	print("[DevTest] --- 8. สูตรคะแนน + การ์ดจอออนบอร์ด ---")

	for _, cpu in Components.CPU do
		if cpu.hasIGPU ~= (cpu.igpuScore > 0) then
			fail(string.format("%s hasIGPU กับ igpuScore ไม่ตรงกัน", cpu.id))
		end
	end

	local bark = softwareById["sw_bark_extinction"]
	local function fitOf(cpuId: string, gpuId: string?, ramId: string, storageId: string): number
		return ScoringService.fitScore(
			bark.recommendedSpec,
			RequestConfig.UseCaseWeights.gaming,
			Components.getById(cpuId) :: Types.CPU,
			if gpuId ~= nil then Components.getById(gpuId) :: Types.GPU else nil,
			Components.getById(ramId) :: Types.RAM,
			Components.getById(storageId) :: Types.Storage
		)
	end
	local ram32, sata = "ram_ddr4_32gb_3600", "sto_sata_480gb"

	-- BARK Recommended ต้องการ CPU 22 / GPU 68 / RAM 32GB / SSD 180GB
	expectNear("Fit: 14400 + RX 9070", fitOf("cpu_i5_14400", "gpu_rx_9070", ram32, sata), 100, 0.01)
	expectNear("Fit: 12100F + RX 7600", fitOf("cpu_i3_12100f", "gpu_rx_7600", ram32, sata), 77.49, 0.01)
	expectNear("Fit: 9950X ออนบอร์ด", fitOf("cpu_r9_9950x", nil, "ram_ddr5_32gb_6000", sata), 8.54, 0.01)
	expectNear("Fit: 12100F ไม่มีการ์ดจอเลย", fitOf("cpu_i3_12100f", nil, ram32, sata), 0, 0)
	expectNear("Fit: แรม 16GB ไม่ถึง", fitOf("cpu_i5_14400", "gpu_rx_9070", "ram_ddr4_16gb_3200", sata), 0, 0)
	expectNear("Fit: HDD แต่ต้องเป็น SSD", fitOf("cpu_i5_14400", "gpu_rx_9070", ram32, "sto_hdd_2tb"), 0, 0)

	expectNear("Budget: พอดีงบ", ScoringService.budgetScore(10000, 10000), 100, 0)
	expectNear("Budget: เกิน 5%", ScoringService.budgetScore(10500, 10000), 50, 0.01)
	expectNear("Budget: เกินเพดาน", ScoringService.budgetScore(11500, 10000), 0, 0)

	for _, case in { { 100, "A" }, { 90, "A" }, { 89.5, "A" }, { 89.4, "B" }, { 80, "B" }, { 79, "C" }, { 69, "D" }, { 60, "D" }, { 59, "F" }, { 0, "F" } } do
		local total, grade = case[1] :: number, case[2] :: string
		expectTrue(string.format("เกรด: %.1f = %s", total, grade), ScoringService.gradeOf(total) == grade)
	end

	local base: BuildRules.BuildSelection = {
		CPU = "cpu_intel_300",
		Mainboard = "mb_h610m_ddr4",
		RAM = "ram_ddr4_8gb_3200",
		Storage = sata,
		PSU = "psu_500w_std",
		Case = Components.Case[1].id,
	}
	expectTrue("ออนบอร์ดส่งได้โดยไม่ใส่การ์ดจอ (6/6)",
		BuildRules.isComplete(base) and BuildRules.requiredCount(base) == 6 and BuildRules.validate(base) ~= nil)
	local noDisplay = table.clone(base)
	noDisplay.CPU = "cpu_i3_12100f"
	expectTrue("ซีพียูรหัส F ไม่ใส่การ์ดจอ = ส่งไม่ได้ (6/7)",
		not BuildRules.isComplete(noDisplay) and BuildRules.requiredCount(noDisplay) == 7 and BuildRules.validate(noDisplay) == nil)
	local withGpu = table.clone(base)
	withGpu.GPU = "gpu_arc_a380"
	expectTrue("ออนบอร์ดแต่ใส่การ์ดจอเพิ่มก็ส่งได้ (7/7)",
		BuildRules.requiredCount(withGpu) == 7 and BuildRules.validate(withGpu) ~= nil)
	withGpu.GPU = "ไม่มีจริง"
	expectTrue("id การ์ดจอผิด = ส่งไม่ได้แม้ซีพียูมีออนบอร์ด", BuildRules.validate(withGpu) == nil)
end

-- เทส 9 — กติกาความเข้ากันได้ทีละข้อ: เปลี่ยนชิ้นเดียวจากเครื่องที่ผ่าน แล้วดูว่าเจอปัญหาที่ควรเจอ (หรือไม่เจอ)
local function testCompatibility()
	print("[DevTest] --- 9. ความเข้ากันได้ ---")

	local am5: BuildRules.BuildSelection = {
		CPU = "cpu_r5_7600",
		Mainboard = "mb_b650_atx",
		RAM = "ram_ddr5_32gb_6000",
		GPU = "gpu_rx_9070xt",
		Storage = "sto_nvme_1tb_gen4",
		PSU = "psu_750w_gold",
		Case = "case_h5_flow",
	}
	-- expected = ข้อความปัญหาแรก (nil = ต้องไม่มีปัญหา)
	local function expectIssue(label: string, changes: BuildRules.BuildSelection, expected: string?): ()
		local selection = table.clone(am5)
		for category, id in changes do
			selection[category] = id
		end
		local issue = BuildRules.issues(selection)[1]
		local actual = if issue ~= nil then issue.message else nil
		local accepted = BuildRules.validate(selection) ~= nil
		if actual == expected and accepted == (expected == nil) then
			print(string.format("[DevTest]   ✔ %s → %s", label, actual or "เข้ากันได้"))
		else
			fail(string.format("%s ได้ %s (server รับ = %s) ควรเป็น %s", label, tostring(actual), tostring(accepted), tostring(expected)))
		end
	end

	expectIssue("เครื่องตั้งต้น", {}, nil)
	expectIssue("ซีพียู LGA1700 บนบอร์ด AM5", { CPU = "cpu_i5_14400" }, "LGA1700 CPU won't fit AM5 board")
	expectIssue("ซีพียู AM4 บนบอร์ด AM5", { CPU = "cpu_r5_5600" }, "AM4 CPU won't fit AM5 board")
	expectIssue("9950X (170W) บนบอร์ดที่รับ 120W", { CPU = "cpu_r9_9950x", Mainboard = "mb_a620m_ddr5" }, "CPU is 170W, board max is 120W")
	expectIssue("7800X3D (120W) บนบอร์ดที่รับ 120W (พอดี)", { CPU = "cpu_r7_7800x3d", Mainboard = "mb_a620m_ddr5" }, nil)
	expectIssue("9950X บนบอร์ดที่ไม่ระบุเพดาน", { CPU = "cpu_r9_9950x" }, nil)
	expectIssue("แรม DDR4 บนบอร์ด DDR5", { RAM = "ram_ddr4_16gb_3200" }, "DDR4 RAM won't fit DDR5 board")
	expectIssue("แรม 4 แถวบนบอร์ด 2 สล็อต", { RAM = "ram_ddr5_64gb_5600", Mainboard = "mb_a620m_ddr5" }, "4 sticks, board has 2 slots")
	expectIssue("แรม 4 แถวบนบอร์ด 4 สล็อต", { RAM = "ram_ddr5_64gb_5600" }, nil)
	-- การ์ดจอที่ยาวที่สุดต้องใส่ได้ทุกเคสในร้าน
	for _, case in Components.Case do
		expectIssue(`การ์ดจอ 320mm ใน {case.name} ({case.maxGpuLengthMM}mm)`, { Case = case.id }, nil)
	end
	expectIssue("PSU ต่ำกว่าที่การ์ดจอแนะนำ", { PSU = "psu_550w_bronze" }, "Needs 750W PSU, has 550W")
	expectIssue("AM4 + DDR4", { CPU = "cpu_r7_5800x3d", Mainboard = "mb_b550_atx", RAM = "ram_ddr4_32gb_3600" }, nil)
	-- กำลังไฟรวม × 1.2 มากกว่าค่าที่การ์ดแนะนำ: 219+65+10+160+6 = 460W × 1.2 = 552W (การ์ดแนะนำแค่ 450W)
	expectIssue("PSU ไม่พอตามกำลังไฟรวม",
		{ CPU = "cpu_i9_14900f", Mainboard = "mb_z790_atx", GPU = "gpu_rx_9060xt", PSU = "psu_550w_bronze" }, "Needs 552W PSU, has 550W")

	-- ไม่มีบอร์ดในร้านที่ไม่มี M.2 หรือรับแรมได้น้อยกว่า 64GB จึงเทสสองข้อนี้ด้วยบอร์ดจำลอง
	local smallBoard = table.clone(Components.getById("mb_a620m_ddr5") :: any) :: Types.Mainboard
	smallBoard.m2Slots = 0
	smallBoard.maxRamGB = 16
	expectTrue("บอร์ดไม่มี M.2 ใส่ NVMe ไม่ได้ แต่ใส่ SATA ได้",
		not CompatibilityRules.storageFitsBoard(Components.getById("sto_nvme_1tb_gen4") :: Types.Storage, smallBoard)
			and CompatibilityRules.storageFitsBoard(Components.getById("sto_sata_1tb") :: Types.Storage, smallBoard))
	expectTrue("แรมเกินความจุที่บอร์ดรับได้",
		not CompatibilityRules.ramFitsBoard(Components.getById("ram_ddr5_32gb_6000") :: Types.RAM, smallBoard))

	-- เคสในร้านใส่ได้ทุกบอร์ดและทุกการ์ดจอ จึงเทสกติกาของเคสด้วยเคสจำลอง
	local smallCase = table.clone(Components.getById("case_h5_flow") :: any) :: Types.Case
	smallCase.supportedFormFactors = { "mATX", "Mini-ITX" }
	smallCase.maxGpuLengthMM = 320
	local longGpu = Components.getById("gpu_rx_9070xt") :: Types.GPU
	expectTrue("บอร์ด ATX ใส่เคส mATX ไม่ได้ แต่ mATX ใส่ได้",
		not CompatibilityRules.boardFitsCase(Components.getById("mb_b650_atx") :: Types.Mainboard, smallCase)
			and CompatibilityRules.boardFitsCase(Components.getById("mb_a620m_ddr5") :: Types.Mainboard, smallCase))
	expectTrue("การ์ดจอ 320mm ในเคส 320mm (พอดี)", CompatibilityRules.gpuFitsCase(longGpu, smallCase))
	smallCase.maxGpuLengthMM = 319
	expectTrue("การ์ดจอยาวเกินเคส 1mm ใส่ไม่ได้", not CompatibilityRules.gpuFitsCase(longGpu, smallCase))

	-- ทุกชิ้นในร้านต้องมีเครื่องที่ใส่ได้ ไม่งั้นเป็นของตายในร้าน
	for _, cpu in Components.CPU do
		for _, gpu in Components.GPU do
			local strongest = 0
			for _, psu in Components.PSU do
				strongest = math.max(strongest, psu.wattOutput)
			end
			local needed = CompatibilityRules.requiredPsuWatt(cpu.watt + gpu.watt + 65 + 14 + 9, gpu)
			if needed > strongest then
				fail(string.format("%s + %s ต้องใช้ PSU %dW แต่ร้านมีแค่ %dW", cpu.name, gpu.name, needed, strongest))
			end
		end
	end
end

--[[
	ต้นทุนต่ำสุดของเครื่องที่ใช้ซีพียูและการ์ดจอคู่นี้ โดยแรมกับไดรฟ์ผ่านโจทย์ (nil = ประกอบไม่ได้)
	PSU คิดโดยไม่รวมกำลังไฟของแรมกับไดรฟ์ ค่าที่ได้จึงต่ำกว่าหรือเท่ากับของจริง (เทสเข้มกว่าจริงเล็กน้อย)
]]
local function cheapestCostWith(cpu: Types.CPU, gpu: Types.GPU?, spec: Types.SpecProfile): number?
	local best: number? = nil
	for _, board in Components.Mainboard do
		if not CompatibilityRules.cpuFitsBoard(cpu, board) or not CompatibilityRules.cpuPowerFits(cpu, board) then
			continue
		end
		local ramCost, storageCost, caseCost, psuCost = math.huge, math.huge, math.huge, math.huge
		for _, ram in Components.RAM do
			if SpecRules.ramMeets(ram, spec) and CompatibilityRules.ramFitsBoard(ram, board) then
				ramCost = math.min(ramCost, EconomyRules.partCost(ram))
			end
		end
		for _, storage in Components.Storage do
			if SpecRules.storageMeets(storage, spec) and CompatibilityRules.storageFitsBoard(storage, board) then
				storageCost = math.min(storageCost, EconomyRules.partCost(storage))
			end
		end
		for _, case in Components.Case do
			if CompatibilityRules.boardFitsCase(board, case) and (gpu == nil or CompatibilityRules.gpuFitsCase(gpu, case)) then
				caseCost = math.min(caseCost, EconomyRules.partCost(case))
			end
		end
		local needed = CompatibilityRules.requiredPsuWatt(cpu.watt + board.watt + (if gpu ~= nil then gpu.watt else 0), gpu)
		for _, psu in Components.PSU do
			if psu.wattOutput >= needed then
				psuCost = math.min(psuCost, EconomyRules.partCost(psu))
			end
		end
		local cost = EconomyRules.partCost(cpu) + EconomyRules.partCost(board) + ramCost + storageCost + caseCost + psuCost
			+ (if gpu ~= nil then EconomyRules.partCost(gpu) else 0)
		if cost < math.huge and (best == nil or cost < best) then
			best = cost
		end
	end
	return best
end

-- 10. เงินของร้าน
local function testEconomy(seed: number): ()
	print("[DevTest] --- 10. เงินของร้าน ---")
	if EconomyRules.payment(10000, 100) ~= 10000 or EconomyRules.payment(10000, 0) ~= 0 or EconomyRules.payment(10000, 80) ~= 6000 then
		fail("EconomyRules.payment ไม่ตรงกับตัวอย่างใน docs/CRITERIA.md ข้อ 2.10")
	end

	local gpus: { Types.GPU | false } = { false }
	for _, gpu in Components.GPU do
		table.insert(gpus, gpu)
	end
	local tightest = math.huge
	local tightestName = ""
	for _, software in SoftwareRequirements do
		local weights = RequestConfig.UseCaseWeights[software.useCase]
		for _, tier in RequestConfig.SpecTiers do
			local spec = if tier == "Minimum" then software.minSpec else software.recommendedSpec
			local reference = CatalogInspector.findReferenceBuild(spec)
			if reference == nil then
				continue -- ข้อ 4 จับไปแล้ว
			end
			local referenceCost = EconomyRules.buildCost((reference :: any) :: Types.Build)

			-- (fit, ต้นทุนต่ำสุด) ของทุกคู่ซีพียู + การ์ดจอที่ไม่ถึงสเปก
			local weaker: { { fit: number, cost: number } } = {}
			for _, cpu in Components.CPU do
				for _, candidate in gpus do
					local gpu: Types.GPU? = if candidate == false then nil else candidate :: Types.GPU
					local fit = ScoringService.fitScore(spec, weights, cpu, gpu, reference.RAM, reference.Storage)
					if fit > 0 and fit < 100 - 1e-6 then
						local cost = cheapestCostWith(cpu, gpu, spec)
						if cost ~= nil then
							table.insert(weaker, { fit = fit, cost = cost })
						end
					end
				end
			end
			for difficulty, range in RequestConfig.BudgetRange do
				-- ไม่ปัดงบ ใช้ค่าก่อนปัดขึ้นเป็นหลักร้อย (งบจริงสูงกว่านี้เล็กน้อย)
				local budgetMax = reference.totalPrice * range.max
				local profit = budgetMax - referenceCost
				local name = `{software.name} {tier} {difficulty}`
				if profit <= 0 then
					fail(`{name}: ชุดที่ถูกที่สุดไม่มีกำไร ({math.round(profit)})`)
				end
				for _, build in weaker do
					local gap = profit - (EconomyRules.payment(budgetMax, build.fit) - build.cost)
					if gap < tightest then
						tightest, tightestName = gap, name
					end
					if gap <= 0 then
						fail(`{name}: เครื่อง Fit {string.format("%.1f", build.fit)} กำไรมากกว่าเครื่องที่ตรงโจทย์ {math.round(-gap)}`)
						break
					end
				end
			end
		end
	end
	print(`[DevTest] เครื่องตรงโจทย์กำไรมากกว่าเครื่องต่ำกว่าสเปกอย่างน้อย {math.round(tightest)} ({tightestName})`)

	local wallet: RequestGenerator.Wallet = { cash = EconomyConfig.START_BALANCE, stock = EconomyConfig.START_STOCK }
	for partId in EconomyConfig.START_STOCK do
		if Components.getById(partId) == nil then
			fail(`START_STOCK มี "{partId}" ที่ไม่อยู่ในแคตตาล็อก`)
		end
	end
	local affordable = RequestGenerator.countAffordable(wallet)
	print(`[DevTest] เริ่มเกมทำไหว {affordable} จาก {#SoftwareRequirements * #RequestConfig.SpecTiers} โจทย์`)
	if affordable == 0 then
		fail("เงินและของเริ่มต้นทำโจทย์ไหนไม่ได้เลย")
	end
	local rng = Random.new(seed)
	for _ = 1, 100 do
		local request = RequestGenerator.generate("Normal", rng, wallet)
		local build = CatalogInspector.findReferenceBuild(request.targetSpec)
		if build == nil or EconomyRules.missingCost((build :: any) :: Types.Build, wallet.stock) > wallet.cash then
			fail(`สุ่มได้โจทย์ที่เงินเริ่มต้นไม่พอ: {request.softwareName} {request.tier}`)
			break
		end
	end
	-- ไม่มีเงินไม่มีของ ต้องยังได้โจทย์ (ตัวที่ถูกที่สุด) ไม่ error
	RequestGenerator.generate("Normal", rng, { cash = 0, stock = {} })
end

--[[
	รันเทสทั้งชุด ผลออกที่หน้าต่าง Output
	คืนค่า true เมื่อไม่พบปัญหาเลย (เอาไปเช็คต่อใน command bar ได้)
]]
function DevTest.run(seed: number?): boolean
	local activeSeed = seed or DEFAULT_SEED
	issueCount = 0

	print(string.format("[DevTest] เริ่มเทสระบบสุ่มโจทย์ (seed = %d, %d ราย/ระดับ)", activeSeed, REQUESTS_PER_DIFFICULTY))

	-- ข้อ 4-9 ไม่ขึ้นกับ seed (ข้อ 10 ใช้ seed ตอนสุ่มโจทย์)
	testEverySpec()
	testUniqueIds()
	testTierRanges()
	testBuildablePerSocket()
	testScoring()
	testCompatibility()
	testEconomy(activeSeed)

	print("[DevTest] --- 1-3. ระบบสุ่มโจทย์ + determinism ---")
	local firstRun = runSuite(activeSeed, true)
	local secondRun = runSuite(activeSeed, false)

	-- 3. seed เดิมต้องได้ผลเหมือนเดิมทุกตัวอักษร ถ้าไม่เหมือนแปลว่ามีจุดไหนสุ่มนอก rng
	local isDeterministic = true
	if #firstRun ~= #secondRun then
		isDeterministic = false
		warn(string.format("[DevTest] จำนวนโจทย์สองรอบไม่เท่ากัน (%d vs %d)", #firstRun, #secondRun))
	else
		for index, line in firstRun do
			if line ~= secondRun[index] then
				isDeterministic = false
				warn(string.format("[DevTest] ผลรอบที่ 1 กับ 2 ต่างกันที่รายการ %d", index))
				warn(string.format("[DevTest]   รอบ 1: %s", line))
				warn(string.format("[DevTest]   รอบ 2: %s", secondRun[index]))
				break
			end
		end
	end

	if isDeterministic then
		print(string.format("[DevTest] ✔ seed เดิมให้ผลเหมือนกันครบทั้ง %d ราย", #firstRun))
	else
		issueCount += 1
		warn("[DevTest] ✘ ผลไม่ deterministic — เช็คว่ามีจุดไหนใช้ math.random หรือ tick() ในระบบสุ่มหรือเปล่า")
	end

	if issueCount == 0 then
		print(string.format("[DevTest] ✔ ผ่านครบ %d ราย ไม่พบปัญหา", #firstRun))
		return true
	end

	warn(string.format("[DevTest] ✘ พบปัญหาทั้งหมด %d จุด (ดู warning ด้านบน)", issueCount))
	return false
end

return DevTest
