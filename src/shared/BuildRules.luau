--!strict
--[[
	BuildRules.luau — กติกาของเครื่องที่ผู้เล่นประกอบ ใช้ร่วมกันทั้ง client และ server
	(client ใช้เปิด/ปิดปุ่ม Submit, server ใช้ตรวจซ้ำก่อนรับเครื่องเสมอ ห้ามเชื่อ client)

	เครื่องผ่านเมื่อ
		1. ใส่ครบทุกหมวด หมวดละ 1 ชิ้น และ id มีอยู่จริงในแคตตาล็อกตรงหมวด
		   ยกเว้น GPU: ไม่ใส่ก็ได้ถ้าซีพียูมีการ์ดจอในตัว (hasIGPU)
		2. ทุกชิ้นเข้ากันได้ตาม CompatibilityRules
	การคิดคะแนนอยู่ที่ ScoringService ฝั่ง server
]]

local Types = require(script.Parent.Types)
local Enums = require(script.Parent.Data.Enums)
local Components = require(script.Parent.Data.Components)
local CompatibilityRules = require(script.Parent.CompatibilityRules)

-- หมวด → id ชิ้นส่วนที่เลือก (หมวดที่ยังไม่เลือกไม่มี key) ส่งจาก client ทาง Remotes.SubmitBuild
export type BuildSelection = { [Types.Category]: string }

local BuildRules = {}

-- ไม่ใส่การ์ดจอแยกได้ไหม (ซีพียูที่เลือกมีการ์ดจอในตัว)
local function gpuOptional(selection: BuildSelection): boolean
	local cpuId = selection.CPU
	local cpu = if cpuId ~= nil then Components.getById(cpuId) else nil
	return cpu ~= nil and cpu.category == "CPU" and (cpu :: Types.CPU).hasIGPU
end

-- จำนวนหมวดที่เครื่องนี้ต้องใส่ให้ครบ: 7 หรือ 6 เมื่อใช้การ์ดจอในตัวซีพียูและไม่ได้ใส่การ์ดแยก
function BuildRules.requiredCount(selection: BuildSelection): number
	if selection.GPU == nil and gpuOptional(selection) then
		return #Enums.CategoryList - 1
	end
	return #Enums.CategoryList
end

-- นับว่าเลือกไปแล้วกี่หมวด (นับเฉพาะหมวดที่รู้จัก)
function BuildRules.countFilled(selection: BuildSelection): number
	local count = 0
	for _, category in Enums.CategoryList do
		if selection[category] ~= nil then
			count += 1
		end
	end
	return count
end

-- เปลี่ยน id ที่เลือกเป็นข้อมูลชิ้นส่วนจริง (id ที่ไม่รู้จักถูกข้าม)
function BuildRules.toBuild(selection: BuildSelection): Types.Build
	local build: { [string]: Types.AnyPart } = {}
	for _, category in Enums.CategoryList do
		local id = selection[category]
		local part = if id ~= nil then Components.getById(id) else nil
		if part ~= nil and part.category == category then
			build[category] = part
		end
	end
	return (build :: any) :: Types.Build
end

-- ปัญหาความเข้ากันได้ของชิ้นที่เลือกไว้ (ตารางว่าง = ไม่มีปัญหา)
function BuildRules.issues(selection: BuildSelection): { CompatibilityRules.Issue }
	return CompatibilityRules.check(BuildRules.toBuild(selection))
end

-- ใส่ครบทุกหมวดหรือยัง (ไม่ดูความเข้ากันได้ ใช้คู่กับ issues)
function BuildRules.isComplete(selection: BuildSelection): boolean
	return BuildRules.countFilled(selection) >= BuildRules.requiredCount(selection)
end

--[[
	ตรวจข้อมูลที่ client ส่งมา (ชนิด unknown เพราะมาจาก remote เชื่อไม่ได้)
	ผ่าน = คืน BuildSelection ที่สร้างใหม่จากหมวดที่รู้จักเท่านั้น
	ไม่ผ่าน = คืน nil พร้อมเหตุผล (ใช้ warn ฝั่ง server)
]]
function BuildRules.validate(raw: unknown): (BuildSelection?, string?)
	if typeof(raw) ~= "table" then
		return nil, "ข้อมูลไม่ใช่ table"
	end
	local input = raw :: { [unknown]: unknown }

	local selection: BuildSelection = {}
	for _, category in Enums.CategoryList do
		local id = input[category]
		-- CPU มาก่อน GPU ใน CategoryList เสมอ ตรงนี้จึงรู้แล้วว่าซีพียูมีการ์ดจอในตัวไหม
		if id == nil and category == "GPU" and gpuOptional(selection) then
			continue
		end
		if typeof(id) ~= "string" then
			return nil, `ยังไม่ได้เลือก {category}`
		end
		local part = Components.getById(id)
		if part == nil or part.category ~= category then
			return nil, `id "{id}" ไม่ใช่ชิ้นส่วนหมวด {category} ในแคตตาล็อก`
		end
		selection[category] = id
	end
	local issue = BuildRules.issues(selection)[1]
	if issue ~= nil then
		return nil, `ชิ้นส่วนเข้ากันไม่ได้: {issue.message}`
	end
	return selection, nil
end

return table.freeze(BuildRules)
