--!strict
-- EconomyConfig.luau — ค่าเงินของร้าน (ยังไม่ใช้ DataStore ออกจากเกมแล้วเริ่มจาก START_BALANCE ใหม่)
-- ราคาอัปเกรดอยู่ใน UpgradeConfig รางวัลเควสอยู่ใน QuestConfig
-- freeze ไว้กันเผลอแก้ค่าตอน runtime

export type EconomyConfig = {
	START_BALANCE: number,
	CUSTOMER_REWARD: number,
}

local EconomyConfig: EconomyConfig = table.freeze({
	START_BALANCE = 1000, -- เงินตอนเริ่มเกม
	-- คุยกับลูกค้าจบ 1 คน (กด Continue ท่อนสุดท้าย) ใช้แทนรายได้จากการขายเครื่องไปก่อน ตั้ง 0 = ปิด
	CUSTOMER_REWARD = 100,
})

return EconomyConfig
