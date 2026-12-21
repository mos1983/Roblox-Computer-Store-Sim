--!strict
--[[
	Format.luau — แปลงค่าเป็นข้อความบน GUI ให้ทุกหน้าจอเขียนแบบเดียวกัน
	เงินเป็นดอลลาร์สหรัฐ: ยอดเงินข้างไอคอนใช้ number ("1,500") ที่อื่นใช้ money ("$1,500")
	ข้อความ task ของเควส กับ requirement ของ Store Level ใช้ประโยค "Purchase ..." ชุดเดียวกัน
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ShopTypes = require(Shared:WaitForChild("ShopTypes"))
local ShopRules = require(Shared:WaitForChild("ShopRules"))

type CategoryId = ShopTypes.CategoryId
type TaskDef = ShopTypes.TaskDef

local Format = {}

-- จำนวนเต็มคั่นหลักพันด้วยจุลภาค เช่น 999999 → "999,999"
function Format.number(value: number): string
	local text = tostring(math.floor(value))
	local count: number
	repeat
		text, count = string.gsub(text, "^(-?%d+)(%d%d%d)", "%1,%2")
	until count == 0
	return text
end

-- เงินพร้อมสัญลักษณ์ เช่น 1500 → "$1,500" / -20 → "−$20"
function Format.money(value: number): string
	return if value < 0 then `−${Format.number(-value)}` else `${Format.number(value)}`
end

-- ความคืบหน้าในวงเล็บ ไม่เกินเป้า เช่น (1/2), (2/2)
function Format.progress(current: number, goal: number): string
	return `({math.min(current, goal)}/{goal})`
end

-- "Purchase 2 Upgrade(s)" หรือ "Purchase 2 Upgrade(s) in Category 1"
function Format.purchase(count: number, category: CategoryId?): string
	if category == nil then
		return `Purchase {count} Upgrade(s)`
	end
	return `Purchase {count} Upgrade(s) in {ShopRules.getCategoryName(category)}`
end

-- ข้อความ task พร้อมความคืบหน้า เช่น "Talk to 2 Customer(s) (1/2)"
function Format.task(questTask: TaskDef, progress: number): string
	local text: string
	if questTask.kind == "TalkToCustomer" then
		text = `Talk to {questTask.goal} Customer(s)`
	elseif questTask.kind == "PurchaseUpgrade" then
		text = Format.purchase(questTask.goal, questTask.category)
	else
		text = `Reach Store Level {questTask.goal}`
	end
	return `{text} {Format.progress(progress, questTask.goal)}`
end

return table.freeze(Format)
