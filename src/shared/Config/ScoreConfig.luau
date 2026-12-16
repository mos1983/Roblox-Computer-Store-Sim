--!strict
--[[
	ScoreConfig.luau — ค่าตั้งของการคิดคะแนนเครื่องที่ส่งให้ลูกค้า (ใช้โดย ScoringService)
	ทุกค่าในไฟล์นี้เป็นกติกาออกแบบของเรา ไม่มีแหล่งภายนอก ต้องเขียนในเล่มตามนี้ (docs/CRITERIA.md ข้อ 6)
]]

export type Grade = "A" | "B" | "C" | "D" | "F"
export type GradeStep = { grade: Grade, min: number }

-- เกรดจากคะแนนรวมที่ปัดเป็นจำนวนเต็มแล้ว เรียงจากสูงไปต่ำ ตัวสุดท้ายต้อง min = 0
-- ตัด A ที่ 90 เพราะเครื่องที่อยู่ในงบแต่แรงแค่ 72% ของที่ขอ ยังได้คะแนนรวม 82
local GRADES: { GradeStep } = table.freeze({
	{ grade = "A" :: Grade, min = 90 },
	{ grade = "B" :: Grade, min = 80 },
	{ grade = "C" :: Grade, min = 70 },
	{ grade = "D" :: Grade, min = 60 },
	{ grade = "F" :: Grade, min = 0 },
})

-- ข้อมูลที่ server ติดไว้บน model ลูกค้าให้ client อ่าน ไม่มี targetSpec
-- BUDGET_MAX ติดตั้งแต่ตอนให้โจทย์ (BudgetController ใช้เป็นเงินของออเดอร์) ที่เหลือติดตอนรับเครื่อง (ResultController)
local ATTRIBUTES = table.freeze({
	GRADE = "ScoreGrade",
	TOTAL = "ScoreTotal",
	FIT = "ScoreFit",
	BUDGET = "ScoreBudget",
	PRICE = "ScorePrice",
	BUDGET_MAX = "OrderBudgetMax",
})

local ScoreConfig = {
	GRADES = GRADES,
	ATTRIBUTES = ATTRIBUTES,

	-- สัดส่วนคะแนนรวม = 50:30 เดิมหลังตัด BalanceScore (50/80 และ 30/80) รวมกันได้ 1.0
	-- ถ้าได้ผลจากผู้เชี่ยวชาญ (AHP) ให้แก้สองค่านี้ที่เดียว
	FIT_WEIGHT = 0.625,
	BUDGET_WEIGHT = 0.375,

	-- ซื้อเกินงบได้ไม่เกินกี่ส่วนของ budgetMax (0.10 = 10%) คะแนนงบลดเหลือ 0 ที่เพดานนี้พอดี
	OVERSPEND_CAP = 0.10,
}

return table.freeze(ScoreConfig)
