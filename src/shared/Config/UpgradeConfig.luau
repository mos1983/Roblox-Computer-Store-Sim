--!strict
-- UpgradeConfig.luau — อัปเกรดของร้าน 3 หมวด และเงื่อนไขอัปเลเวลร้าน (Store Level)
-- ข้อมูลตอนนี้เป็น placeholder ชื่อ/คำอธิบาย/ราคาจริงแก้ที่ไฟล์นี้ที่เดียว ทั้ง server และ client อ่านจากนี่
-- freeze ไว้กันเผลอแก้ค่าตอน runtime

local ShopTypes = require(script.Parent.Parent.ShopTypes)

type CategoryDef = ShopTypes.CategoryDef
type UpgradeDef = ShopTypes.UpgradeDef
type LevelRequirement = ShopTypes.LevelRequirement

export type UpgradeConfig = {
	CATEGORIES: { CategoryDef },
	UPGRADES: { UpgradeDef },
	LEVEL_UP: { LevelRequirement },
}

local PLACEHOLDER_DESCRIPTION: string = "Placeholder description"

--[[
	หมวดเรียงตามปุ่มใน GUI.Upgrade.Body.Category (Cat1 → Cat3)
	ป้ายชื่อบนปุ่มคือ TextLabel "Category<ลำดับ>" (Cat1.Category1, Cat2.Category2, ...)
]]
local CATEGORIES: { CategoryDef } = table.freeze({
	table.freeze({ id = "Cat1", displayName = "Category 1" }),
	table.freeze({ id = "Cat2", displayName = "Category 2" }),
	table.freeze({ id = "Cat3", displayName = "Category 3" }),
} :: { CategoryDef })

--[[
	หมวดละ 4 ตัว: Level 1 สองตัว (200), Level 2 หนึ่งตัว (400), Level 3 หนึ่งตัว (600)
	id ห้ามซ้ำกัน (client ส่ง id นี้มาตอนกดซื้อ)
]]
local UPGRADES: { UpgradeDef } = table.freeze({
	table.freeze({ id = "Cat1_1", category = "Cat1", title = "Cat1 Upgrade 1", description = PLACEHOLDER_DESCRIPTION, price = 200, requiredLevel = 1 }),
	table.freeze({ id = "Cat1_2", category = "Cat1", title = "Cat1 Upgrade 2", description = PLACEHOLDER_DESCRIPTION, price = 200, requiredLevel = 1 }),
	table.freeze({ id = "Cat1_3", category = "Cat1", title = "Cat1 Upgrade 3", description = PLACEHOLDER_DESCRIPTION, price = 400, requiredLevel = 2 }),
	table.freeze({ id = "Cat1_4", category = "Cat1", title = "Cat1 Upgrade 4", description = PLACEHOLDER_DESCRIPTION, price = 600, requiredLevel = 3 }),

	table.freeze({ id = "Cat2_1", category = "Cat2", title = "Cat2 Upgrade 1", description = PLACEHOLDER_DESCRIPTION, price = 200, requiredLevel = 1 }),
	table.freeze({ id = "Cat2_2", category = "Cat2", title = "Cat2 Upgrade 2", description = PLACEHOLDER_DESCRIPTION, price = 200, requiredLevel = 1 }),
	table.freeze({ id = "Cat2_3", category = "Cat2", title = "Cat2 Upgrade 3", description = PLACEHOLDER_DESCRIPTION, price = 400, requiredLevel = 2 }),
	table.freeze({ id = "Cat2_4", category = "Cat2", title = "Cat2 Upgrade 4", description = PLACEHOLDER_DESCRIPTION, price = 600, requiredLevel = 3 }),

	table.freeze({ id = "Cat3_1", category = "Cat3", title = "Cat3 Upgrade 1", description = PLACEHOLDER_DESCRIPTION, price = 200, requiredLevel = 1 }),
	table.freeze({ id = "Cat3_2", category = "Cat3", title = "Cat3 Upgrade 2", description = PLACEHOLDER_DESCRIPTION, price = 200, requiredLevel = 1 }),
	table.freeze({ id = "Cat3_3", category = "Cat3", title = "Cat3 Upgrade 3", description = PLACEHOLDER_DESCRIPTION, price = 400, requiredLevel = 2 }),
	table.freeze({ id = "Cat3_4", category = "Cat3", title = "Cat3 Upgrade 4", description = PLACEHOLDER_DESCRIPTION, price = 600, requiredLevel = 3 }),
} :: { UpgradeDef })

--[[
	LEVEL_UP[n] = อัปเกรดที่ต้องมีในแต่ละหมวด (นับสะสมทั้งเกม) เพื่ออัปจาก Level n ไป n + 1
	อัปเลเวลไม่เสียเงิน แค่ครบเงื่อนไขก็กดได้
	Store Level สูงสุด = จำนวนแถว + 1 (ตอนนี้ 3) เพิ่มแถว = เพิ่มเลเวล
	ต้องมีอัปเกรดของเลเวลนั้นๆ ให้ซื้อพอกับเงื่อนไข ไม่งั้นผู้เล่นจะอัปต่อไม่ได้
]]
local LEVEL_UP: { LevelRequirement } = table.freeze({
	table.freeze({ Cat1 = 2, Cat2 = 1, Cat3 = 1 }), -- Level 1 → 2
	table.freeze({ Cat1 = 3, Cat2 = 2, Cat3 = 2 }), -- Level 2 → 3
} :: { LevelRequirement })

local UpgradeConfig: UpgradeConfig = table.freeze({
	CATEGORIES = CATEGORIES,
	UPGRADES = UPGRADES,
	LEVEL_UP = LEVEL_UP,
})

return UpgradeConfig
