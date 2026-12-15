--!strict
-- RequestDialogue.luau — สร้างประโยคที่ลูกค้าพูดจากโจทย์ 1 ราย
-- ไม่ fix ประโยคตายตัว แต่สุ่มประกอบจากคลังคำย่อย เพื่อให้ผู้เล่นเจอข้อความไม่ซ้ำ
-- โครงสร้าง: {ทักทาย} {เกริ่นความต้องการ} {รายละเอียดตามระดับ} {การ์ดจอออนบอร์ด (บางโจทย์)} {ประโยคเรื่องงบ}
-- buildSections คืนแยกเป็นท่อนให้ dialogue GUI แสดงทีละท่อน ส่วน build คืนเป็นข้อความเดียว
-- ตัวบทเป็นภาษาอังกฤษ ส่วนคอมเมนต์อธิบายเป็นภาษาไทย

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local CatalogInspector = require(ReplicatedStorage.Shared.Data.CatalogInspector)

type Difficulty = Types.Difficulty

-- คลังคำ: คำทักทายเปิดบทสนทนา (ใช้ได้กับทุกระดับความยาก)
local Greetings: { string } = table.freeze({
	"Hi there!",
	"Hello!",
	"Excuse me, do you have a minute?",
	"Hey, good to see you!",
	"Sorry to bother you!",
	"Pardon me, are you available to help?",
	"Hey, good to see you!",
	"Yo! Are you the one building the PCs?",
	"What's up!",
	"Hey man, got a quick question for you.",
})

-- คลังคำ: ประโยคเกริ่นว่ามาหาคอมพิวเตอร์
local Intents: { string } = table.freeze({
	"I'm looking to buy a PC.",
	"I think it's time for an upgrade.",
	"I want to build a new rig.",
	"I've been meaning to get a desktop for a while now.",
	"I'm ready to build an absolute beast of a PC.",
	"Hey, I'm looking for a new setup.",
	"Hey, I'm looking for a new setup.",
	"I need a computer, but I honestly have no idea where to start.",
	"My friend told me to come here for a new computer.",
})

-- คลังคำ: ประโยคบอกงบ ตัวแปร {min} {max} คือช่วงงบที่จัดรูปแล้ว
local BudgetPhrases: { string } = table.freeze({
	"My budget is about {min} to {max} baht.",
	"I can spend somewhere between {min} and {max} baht.",
	"Let's keep it in the {min} to {max} baht range.",
	"I've got roughly {min} to {max} baht set aside.",
	"Anything from {min} up to {max} baht works for me.",
	"I'd like to stay within the {min} to {max} baht mark.",
	"I've got around {min} to {max} baht to drop on this.",
	"Looking at {min} to {max} baht for the whole setup.",
	"I'd say {min} to {max} baht is what I'm willing to spend.",
	"I can start at {min} baht, but absolutely no more than {max} baht.",
	"Please keep the total between {min} and {max} baht.",
})

--[[
	คลังคำ: รายละเอียดความต้องการ แยกตามระดับความยาก
	- Easy   : บอกเป็นชิ้นส่วนจริง ({cpu} {gpu} = ชื่อรุ่น, {ram} {storage} = ความจุ)
	           ไม่ใช่ตัวเลข perfScore เพราะ perfScore เป็นหน่วยภายในของเกม ลูกค้าไม่พูดแบบนั้น
	- Normal : บอกชื่อเกม ({software}) กับระดับ ({tier}) ผู้เล่นต้องไปเปิดตารางสเปกเอง
	- Hard   : บอกแค่คำใบ้ของเกม ({clue}) กับระดับ ({tier}) ต้องเดาเองว่าเป็นเกมไหน
	ทุกระดับให้ข้อมูลพอที่จะหาคำตอบได้ ยิ่งยากยิ่งต้องหาเองมากขึ้น
]]
local DetailTemplates: { [Difficulty]: { string } } = table.freeze({
	Easy = table.freeze({
		"Here's my checklist: {cpu} for the processor, {gpu} for graphics, {ram} of memory, and a {storage} for storage.",
		"My notes say {cpu}, {gpu}, {ram} of RAM, and a {storage} — can you match that?",
		"A friend wrote it all down for me: {cpu}, {gpu}, {ram} of RAM, and a {storage}.",
		"I'm after {cpu} paired with {gpu}, {ram} of memory, and a {storage}.",
		"Make sure it has {cpu}, {gpu}, {ram} of RAM, and a {storage}.",
		"Just give me a build with {cpu}, {gpu}, {ram} of RAM, and a {storage}.",
	}),

	Normal = table.freeze({
		"I mainly want to run {software}. It should meet the {tier} requirements.",
		"It has to handle {software} — go by the {tier} specs.",
		"I'll be using it for {software}, so please size it for the {tier} requirements.",
		"As long as it meets the {tier} specs for {software}, I'll be happy.",
		"The main goal is getting {software} running at its {tier} requirements.",
		"Make sure it meets the {tier} specs for {software}.",
	}),

	Hard = table.freeze({
		"I want to play {clue}. Can't remember the name, but the {tier} specs are what I need.",
		"It's for {clue}. The {tier} requirements will do.",
		"My friends keep inviting me to {clue}. Build me something that meets the {tier} specs.",
		"Honestly, I only care about {clue}. Just hit the {tier} requirements.",
		"I don't know much about parts, but I need the {tier} specs for {clue}.",
	}),
})

--[[
	คลังคำ: คำใบ้ของเกมแต่ละตัว ใช้เติมช่อง {clue} ของระดับ Hard (key = id ใน SoftwareRequirements)
	ต้องเจาะจงพอให้รู้ว่าเป็นเกมไหนในร้าน แต่ห้ามมีชื่อเกม เขียนเป็นวลีคำนามให้ต่อท้าย "play" ได้
]]
local SoftwareClues: { [string]: { string } } = table.freeze({
	sw_valorant = table.freeze({
		"that five-on-five tactical shooter where every agent has special abilities",
		"that team shooter where you plant the spike and use agent powers",
	}),
	sw_peacegrounds = table.freeze({
		"that battle royale where a hundred players parachute onto an island",
		"that last-one-standing shooter with the shrinking blue zone",
	}),
	sw_ptm5 = table.freeze({
		"that open-world crime game where you steal cars all over a sunny city",
		"that game with three criminals pulling off big heists",
	}),
	sw_elderly_ring = table.freeze({
		"that brutally hard open-world fantasy game where giant bosses keep killing me",
		"that fantasy game where everyone dies a hundred times and rides a ghostly horse",
	}),
	sw_steampunk = table.freeze({
		"that open-world RPG in a neon city where people replace their body parts with machines",
		"that futuristic RPG where you're a mercenary full of implants",
	}),
	sw_bark_extinction = table.freeze({
		"that survival game where you tame and ride dinosaurs",
		"that game where you wake up on a beach and build a base full of dinosaurs",
	}),
})

-- คำเรียกระดับสเปกในประโยค
local TierWords: { [Types.SpecTier]: string } = table.freeze({
	Minimum = "minimum",
	Recommended = "recommended",
})

--[[
	คลังคำ: เทมเพลตระดับ Easy แบบไม่มีการ์ดจอแยก (ใช้ตอนชุดอ้างอิงใช้การ์ดจอออนบอร์ด)
	แยกลิสต์ออกมาเลยแทนที่จะยัดคำว่า "onboard graphics" ลงช่อง {gpu}
	เพราะประโยคอย่าง "onboard graphics for graphics" อ่านแล้วแปลก
]]
local EasyIntegratedTemplates: { string } = table.freeze({
	"Here's my checklist: {cpu} for the processor, {ram} of memory, and a {storage} for storage.",
	"My notes say {cpu}, {ram} of RAM, and a {storage} — can you match that?",
	"A friend wrote it all down for me: {cpu}, {ram} of RAM, and a {storage}.",
	"I'm after {cpu} with {ram} of memory and a {storage}.",
	"Make sure it has {cpu}, {ram} of RAM, and a {storage}.",
	"Just give me a build with {cpu}, {ram} of RAM, and a {storage}.",
})

-- คลังคำ: ประโยคเสริมของระดับ Easy ตอนใช้การ์ดจอออนบอร์ด
local IntegratedGpuNotes: { string } = table.freeze({
	"Integrated graphics is fine, no separate card needed.",
	"I don't need a dedicated graphics card at all.",
	"Onboard graphics will do, so skip the graphics card.",
})

local RequestDialogue = {}

-- สุ่มหยิบ 1 ตัวจากคลังคำ ใช้ rng ที่รับเข้ามาเท่านั้น (ห้าม math.random เพื่อให้ทำซ้ำได้)
local function pick<T>(list: { T }, rng: Random): T
	return list[rng:NextInteger(1, #list)]
end

-- แทนที่ช่อง {key} ในเทมเพลตด้วยค่าที่ให้มา ถ้าไม่มีค่าให้คงข้อความเดิมไว้ (จะได้เห็นตอนดีบัก)
local function fill(template: string, values: { [string]: string }): string
	local text = string.gsub(template, "{(%w+)}", function(key: string): string
		return values[key] or "{" .. key .. "}"
	end)
	return text
end

-- จัดรูปจำนวนเงิน: ปัดเป็นจำนวนเต็มแล้วคั่นหลักพันด้วยคอมมา เช่น 24500 → "24,500"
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

-- จัดรูปความจุแบบที่คนพูด: 480 → "480GB", 1000 → "1TB", 4000 → "4TB"
local function formatCapacity(sizeGB: number): string
	if sizeGB >= 1000 and sizeGB % 1000 == 0 then
		return string.format("%dTB", sizeGB // 1000)
	end
	return string.format("%dGB", sizeGB)
end

-- คำเรียกที่เก็บข้อมูลตามชนิด ลูกค้าพูดว่า "1TB SSD" ไม่ใช่ชื่อรุ่นยาว ๆ
local function describeStorage(storage: Types.Storage): string
	if storage.storageKind == "HDD" then
		return formatCapacity(storage.sizeGB) .. " hard drive"
	elseif storage.storageKind == "SATA_SSD" then
		return formatCapacity(storage.sizeGB) .. " SSD"
	end
	return formatCapacity(storage.sizeGB) .. " NVMe SSD"
end

--[[
	ประโยครายละเอียดของระดับ Easy — พูดถึง "ของ" ไม่ใช่ตัวเลข perfScore

	ดึงชิ้นส่วนมาจากชุดอ้างอิงตัวเดียวกับที่ RequestGenerator ใช้คิดงบ
	ลูกค้าจึงขอของที่งบของตัวเองซื้อไหวเสมอ ไม่มีทางขอเกินงบที่ตัวเองให้มา
	ซีพียู/การ์ดจอเรียกด้วยชื่อรุ่น ส่วนแรม/ที่เก็บข้อมูลเรียกด้วยความจุ ตามที่คนพูดกันจริง
	คืน (ประโยครายละเอียด, ประโยคการ์ดจอออนบอร์ด) — ตัวที่สองเป็น nil ถ้ามีการ์ดจอแยก
]]
local function buildEasyDetail(request: Types.CustomerRequest, rng: Random): (string, string?)
	local build = CatalogInspector.findReferenceBuild(request.targetSpec)

	if build == nil then
		-- กันเหนียว: ถ้าประกอบชุดอ้างอิงไม่ได้จริง ๆ อย่างน้อยอย่าให้ประโยคพัง
		return "I am not really sure what parts I need — just put together something that works.", nil
	end

	-- ชุดอ้างอิงไม่มีการ์ดจอแยก = ใช้ออนบอร์ดพอ ใช้เทมเพลตคนละชุดที่ไม่พูดถึงการ์ดจอ
	if build.GPU == nil then
		local detail = fill(pick(EasyIntegratedTemplates, rng), {
			cpu = build.CPU.name,
			ram = formatCapacity(build.RAM.sizeGB),
			storage = describeStorage(build.Storage),
		})
		return detail, pick(IntegratedGpuNotes, rng)
	end

	local detail = fill(pick(DetailTemplates.Easy, rng), {
		cpu = build.CPU.name,
		gpu = build.GPU.name,
		ram = formatCapacity(build.RAM.sizeGB),
		storage = describeStorage(build.Storage),
	})
	return detail, nil
end

-- เลือกและเติมประโยครายละเอียดตามระดับความยากของโจทย์ (ตัวที่สอง = ประโยคการ์ดจอออนบอร์ด ถ้ามี)
local function buildDetail(request: Types.CustomerRequest, rng: Random): (string, string?)
	if request.difficulty == "Easy" then
		return buildEasyDetail(request, rng)
	end

	local template = pick(DetailTemplates[request.difficulty], rng)

	local tier = TierWords[request.tier]
	if request.difficulty == "Normal" then
		return fill(template, { software = request.softwareName, tier = tier }), nil
	end

	-- Hard: ไม่บอกชื่อเกม บอกแค่คำใบ้ (เกมที่ยังไม่มีคำใบ้บอกชื่อไปก่อน โจทย์จะได้แก้ได้ DevTest จะเตือน)
	local clues: { string }? = SoftwareClues[request.softwareId]
	local clue = if clues ~= nil then pick(clues, rng) else request.softwareName
	return fill(template, { clue = clue, tier = tier }), nil
end

--[[
	ประกอบข้อความที่ลูกค้าพูดจากโจทย์ 1 ราย แยกเป็นท่อนตามลำดับที่ dialogue GUI แสดง
		Greetings → Intents → Details → (IntegratedGpuNote ถ้าใช้การ์ดจอออนบอร์ด) → BudgetPhrases
	rng ตัวเดียวกัน + โจทย์เดียวกัน จะได้ข้อความเดิมเสมอ (deterministic)
	หมายเหตุ: ไม่มีระดับไหนบอกคะแนนใน targetSpec ตรงๆ (Easy บอกเป็นชื่อชิ้นส่วนและความจุ)
]]
function RequestDialogue.buildSections(request: Types.CustomerRequest, rng: Random): { string }
	-- ลำดับการเรียก rng ต้องคงเดิม (ทักทาย → เกริ่น → รายละเอียด → งบ) seed เดิมจะได้ข้อความเดิม
	local sections = { pick(Greetings, rng), pick(Intents, rng) }

	local detail, integratedGpuNote = buildDetail(request, rng)
	table.insert(sections, detail)
	if integratedGpuNote ~= nil then
		table.insert(sections, integratedGpuNote)
	end

	table.insert(sections, fill(pick(BudgetPhrases, rng), {
		min = formatMoney(request.budgetMin),
		max = formatMoney(request.budgetMax),
	}))
	return sections
end

-- ข้อความทั้งหมดต่อกันเป็นประโยคเดียว (ใช้กับ CustomerRequestPublic.dialogue และ DevTest)
function RequestDialogue.build(request: Types.CustomerRequest, rng: Random): string
	return table.concat(RequestDialogue.buildSections(request, rng), " ")
end

return table.freeze(RequestDialogue)
