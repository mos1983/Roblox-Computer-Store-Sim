--!strict
-- RequestConfig.luau — ค่าตั้งของระบบสุ่มโจทย์ลูกค้า
-- แยกออกมาเป็นไฟล์เดียวเพื่อให้ปรับสมดุลเกมได้โดยไม่ต้องแตะ logic
-- ทุกตาราง freeze ไว้กันเผลอแก้ค่าตอน runtime (ที่มาของแต่ละค่าอยู่ใน docs/CRITERIA.md ข้อ 6)

local Types = require(script.Parent.Parent.Types)

type UseCase = Types.UseCase
type Difficulty = Types.Difficulty
type SpecTier = Types.SpecTier

-- ช่วงตัวคูณงบประมาณ (คูณกับราคาชุดที่ถูกที่สุดที่ตอบโจทย์ได้)
export type BudgetMultiplier = {
	min: number,
	max: number,
}

--[[
	น้ำหนัก CPU กับ GPU ตามการใช้งาน ใช้เป็น weights ตอนคิด FitScore (รวมกันได้ 1.0)
	gaming มาจากสูตร 3DMark Time Spy ของ UL (graphics 0.85 / CPU 0.15)
	การใช้งานอื่นยังไม่มีแหล่งอ้างอิง จึงยังไม่มีค่า เพิ่มโปรแกรมหมวดอื่นเมื่อไรต้องหาแหล่งมาใส่ก่อน
]]
local UseCaseWeights: { [UseCase]: Types.FitWeights } = table.freeze({
	gaming = table.freeze({ CPU = 0.15, GPU = 0.85 }),
})

-- ระดับสเปกที่ลูกค้าขอได้ มีแค่สองระดับที่ผู้พัฒนาประกาศ (ไม่สร้างค่าระหว่างกลางเอง) สุ่มเท่าๆ กัน
local SpecTiers: { SpecTier } = table.freeze({ "Minimum", "Recommended" } :: { SpecTier })

--[[
	ตัวคูณช่วงงบตามระดับความยาก (กติกาออกแบบของเรา ไม่มีแหล่งภายนอก)
	min = 1.00 เสมอ ลูกค้าจึงไม่เสนองบที่ซื้อของครบไม่ได้ / max ยิ่งยากยิ่งแคบ เผื่อให้เลือกผิดได้น้อยลง
]]
local BudgetRange: { [Difficulty]: BudgetMultiplier } = table.freeze({
	Easy = table.freeze({ min = 1.00, max = 1.30 }),
	Normal = table.freeze({ min = 1.00, max = 1.20 }),
	Hard = table.freeze({ min = 1.00, max = 1.10 }),
})

-- ระดับความยากของลูกค้าคนแรกของเกม คนต่อไปสุ่มตามปกติ
local FIRST_CUSTOMER_DIFFICULTY: Difficulty = "Easy"

local RequestConfig = {
	UseCaseWeights = UseCaseWeights,
	SpecTiers = SpecTiers,
	BudgetRange = BudgetRange,
	FIRST_CUSTOMER_DIFFICULTY = FIRST_CUSTOMER_DIFFICULTY,
}

return table.freeze(RequestConfig)
