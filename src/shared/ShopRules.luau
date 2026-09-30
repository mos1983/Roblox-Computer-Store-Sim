--!strict
--[[
	ShopRules.luau — กติกาของร้านที่ server กับ client ต้องคิดตรงกัน (อ่านข้อมูลจาก UpgradeConfig)
	- server ใช้ตัดสินจริง: ซื้อได้ไหม อัปเลเวลได้ไหม task เสร็จหรือยัง
	- client ใช้แค่แสดงผล: ตัวนับบนปุ่มหมวด requirement ปุ่ม UpgradeStore เขียว/เทา
	ถ้า client คิดผิดหรือโดนแก้ในเครื่อง server ก็ตรวจซ้ำด้วยฟังก์ชันเดียวกันทุกครั้งอยู่ดี
]]

local ShopTypes = require(script.Parent.ShopTypes)
local UpgradeConfig = require(script.Parent.Config.UpgradeConfig)

type CategoryId = ShopTypes.CategoryId
type UpgradeDef = ShopTypes.UpgradeDef
type LevelRequirement = ShopTypes.LevelRequirement
type TaskDef = ShopTypes.TaskDef
type OwnedSet = { [string]: boolean }

local upgradesById: { [string]: UpgradeDef } = {}
for _, upgrade in UpgradeConfig.UPGRADES do
	if upgradesById[upgrade.id] ~= nil then
		warn(`[ShopRules] UpgradeConfig มี id "{upgrade.id}" ซ้ำ ใช้ได้แค่ตัวแรก`)
	else
		upgradesById[upgrade.id] = upgrade
	end
end

local categoryNames: { [CategoryId]: string } = {}
for _, category in UpgradeConfig.CATEGORIES do
	categoryNames[category.id] = category.displayName
end

local ShopRules = {}

-- Store Level สูงสุด (LEVEL_UP มีเงื่อนไขของทุกขั้นก่อนหน้าเลเวลสูงสุด)
ShopRules.MAX_STORE_LEVEL = #UpgradeConfig.LEVEL_UP + 1

function ShopRules.getUpgrade(upgradeId: string): UpgradeDef?
	return upgradesById[upgradeId]
end

function ShopRules.getCategoryName(category: CategoryId): string
	return categoryNames[category] or category
end

-- จำนวนอัปเกรดที่ซื้อแล้ว (category = nil นับทุกหมวด)
function ShopRules.countOwned(owned: OwnedSet, category: CategoryId?): number
	local count = 0
	for upgradeId in owned do
		local upgrade = upgradesById[upgradeId]
		if upgrade ~= nil and (category == nil or upgrade.category == category) then
			count += 1
		end
	end
	return count
end

-- จำนวนอัปเกรดทั้งหมดในหมวด (ตัวหลังของ "ซื้อแล้ว/ทั้งหมด" บนปุ่มหมวด)
function ShopRules.countInCategory(category: CategoryId): number
	local count = 0
	for _, upgrade in UpgradeConfig.UPGRADES do
		if upgrade.category == category then
			count += 1
		end
	end
	return count
end

-- เงื่อนไขอัปจาก level ไป level + 1 (nil = เต็มเลเวลแล้ว)
function ShopRules.getLevelUpRequirement(level: number): LevelRequirement?
	return UpgradeConfig.LEVEL_UP[level]
end

-- มีอัปเกรดครบตามเงื่อนไขทุกหมวดไหม (เต็มเลเวลแล้ว = false)
function ShopRules.canLevelUp(owned: OwnedSet, level: number): boolean
	local requirement = ShopRules.getLevelUpRequirement(level)
	if requirement == nil then
		return false
	end
	for category, count in requirement do
		if ShopRules.countOwned(owned, category) < count then
			return false
		end
	end
	return true
end

--[[
	ความคืบหน้าของ task (เสร็จเมื่อ >= questTask.goal)
	talks = คุยกับลูกค้าจบกี่คนตั้งแต่เควสนี้เริ่ม ส่วนอัปเกรดกับเลเวลดูจากสถานะปัจจุบัน (สะสมทั้งเกม)
	ซื้อล่วงหน้าไว้แล้ว task ซื้อของจึงติ๊กทันทีตอนเควสขึ้น ไม่มีทางติดเพราะของในร้านหมด
]]
function ShopRules.taskProgress(questTask: TaskDef, talks: number, owned: OwnedSet, storeLevel: number): number
	if questTask.kind == "TalkToCustomer" then
		return talks
	elseif questTask.kind == "PurchaseUpgrade" then
		return ShopRules.countOwned(owned, questTask.category)
	end
	return storeLevel
end

return table.freeze(ShopRules)
