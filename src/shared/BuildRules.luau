--!strict
--[[
	BuildRules.luau — กติกาของเครื่องที่ผู้เล่นประกอบ ใช้ร่วมกันทั้ง client และ server
	(client ใช้เปิด/ปิดปุ่ม Submit, server ใช้ตรวจซ้ำก่อนรับเครื่องเสมอ ห้ามเชื่อ client)

	เวอร์ชันเทส: เครื่องผ่านเมื่อใส่ครบ 7 หมวด หมวดละ 1 ชิ้น และ id มีอยู่จริงในแคตตาล็อกตรงหมวด
	ยังไม่ตรวจ Compatibility (socket / ramType / watt / formFactor) และยังไม่คิดคะแนน
	ระบบ Compatibility กับ Scoring จะมาเพิ่มในไฟล์ของตัวเองแล้วเรียกต่อจาก validate
]]

local Types = require(script.Parent.Types)
local Enums = require(script.Parent.Data.Enums)
local Components = require(script.Parent.Data.Components)

-- หมวด → id ชิ้นส่วนที่เลือก (หมวดที่ยังไม่เลือกไม่มี key) ส่งจาก client ทาง Remotes.SubmitBuild
export type BuildSelection = { [Types.Category]: string }

local BuildRules = {}

-- จำนวนหมวดที่ต้องใส่ให้ครบ
BuildRules.REQUIRED_COUNT = #Enums.CategoryList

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
		if typeof(id) ~= "string" then
			return nil, `ยังไม่ได้เลือก {category}`
		end
		local part = Components.getById(id)
		if part == nil or part.category ~= category then
			return nil, `id "{id}" ไม่ใช่ชิ้นส่วนหมวด {category} ในแคตตาล็อก`
		end
		selection[category] = id
	end
	return selection, nil
end

return table.freeze(BuildRules)
