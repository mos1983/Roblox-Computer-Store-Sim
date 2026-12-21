--!strict
--[[
	EconomyConfig.luau — ค่าเงินของร้านและของเริ่มต้นในคลัง (ยังไม่ใช้ DataStore ออกจากเกมแล้วเริ่มใหม่หมด)
	สูตรที่ใช้ค่าพวกนี้อยู่ใน EconomyRules ที่เดียว / ที่มาของแต่ละค่าอยู่ใน docs/CRITERIA.md ข้อ 2.10
	ราคาอัปเกรดอยู่ใน UpgradeConfig รางวัลเควสอยู่ใน QuestConfig
	freeze ไว้กันเผลอแก้ค่าตอน runtime
]]

export type EconomyConfig = {
	START_BALANCE: number,
	START_STOCK: { [string]: number }, -- partId → จำนวน
	COST_RATE: number,
	SELL_BACK_RATE: number,
	UNDER_SPEC_DEDUCTION: number,
	MAX_PART_QUANTITY: number,
}

-- เริ่มเกมคลังว่าง ผู้เล่นสั่งของเองทั้งหมด (อยากแจกของเริ่มต้นให้ใส่ เช่น cpu_intel_300 = 1)
local START_STOCK: { [string]: number } = table.freeze({} :: { [string]: number })

local EconomyConfig: EconomyConfig = table.freeze({
	START_BALANCE = 500, -- เงินตอนเริ่มเกม (ดอลลาร์) ต้องพอซื้อชุดของโจทย์ที่ถูกที่สุด (ต้นทุน 441) DevTest ข้อ 10 ตรวจให้
	START_STOCK = START_STOCK,

	-- ต้นทุนที่ร้านซื้อเข้า = ราคาในแคตตาล็อก × ค่านี้ (อัตรากำไรขั้นต้นของ Advice 10.32% ปัดเป็น 10%)
	COST_RATE = 0.90,
	-- ขายคืนผู้จำหน่ายได้กี่ส่วนของต้นทุน
	SELL_BACK_RATE = 0.80,
	-- เครื่องไม่ถึงสเปกที่ขอ (0 < Fit < 100) หักเพิ่มอีกเท่านี้จากเงินที่ลูกค้าจ่าย
	-- ต่ำกว่า 21% จะมีเครื่องต่ำกว่าสเปกที่กำไรมากกว่าเครื่องที่ตรงโจทย์ (DevTest ข้อ 10 ตรวจให้)
	UNDER_SPEC_DEDUCTION = 0.25,
	-- ซื้อหรือขายรุ่นเดียวกันได้ไม่เกินเท่านี้ต่อการกดยืนยัน 1 ครั้ง (ตะกร้าใน Shop & Ship และ server ใช้ค่าเดียวกัน)
	MAX_PART_QUANTITY = 10,
})

return EconomyConfig
