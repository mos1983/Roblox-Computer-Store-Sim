--!strict
--[[
	EconomyRules.luau — สูตรเงินของร้าน ที่เดียว ใช้ร่วมกันทั้ง client (แสดงผล) และ server (คิดเงินจริง)

		ต้นทุน      = ราคาในแคตตาล็อก × COST_RATE
		ขายคืน      = ต้นทุน × SELL_BACK_RATE
		ลูกค้าจ่าย   = budgetMax                                          เมื่อ Fit = 100
		            = budgetMax × Fit/100 × (1 − UNDER_SPEC_DEDUCTION)   เมื่อ 0 < Fit < 100
		            = 0 (ไม่รับเครื่อง ชิ้นส่วนกลับเข้าคลัง)                    เมื่อ Fit = 0
		กำไร        = ลูกค้าจ่าย − ต้นทุน

	ทุกค่าปัดเป็นดอลลาร์เต็ม ต้นทุนปัดทีละชิ้น ผลรวมจึงตรงกับเงินที่จ่ายตอนสั่งของเสมอ
	⚠️ Fit คิดที่ server เท่านั้น (ScoringService) ห้ามส่งให้ client ก่อนส่งเครื่อง
]]

local Types = require(script.Parent.Types)
local Enums = require(script.Parent.Data.Enums)
local EconomyConfig = require(script.Parent.Config.EconomyConfig)

local FULL_FIT: number = 100 - 1e-6 -- กันเศษทศนิยมจากค่าเฉลี่ยฮาร์มอนิก

local EconomyRules = {}

-- เงินที่ร้านจ่ายต่อชิ้นตอนสั่งของ
function EconomyRules.partCost(part: Types.AnyPart): number
	return math.round(part.price * EconomyConfig.COST_RATE)
end

-- เงินที่ได้ต่อชิ้นตอนขายคืนผู้จำหน่าย
function EconomyRules.sellPrice(part: Types.AnyPart): number
	return math.round(EconomyRules.partCost(part) * EconomyConfig.SELL_BACK_RATE)
end

-- เงินที่ลูกค้าจ่าย (0 = ไม่รับเครื่อง)
function EconomyRules.payment(budgetMax: number, fit: number): number
	if fit <= 0 then
		return 0
	elseif fit >= FULL_FIT then
		return budgetMax
	end
	return math.round(budgetMax * fit / 100 * (1 - EconomyConfig.UNDER_SPEC_DEDUCTION))
end

-- ต้นทุนรวมของชิ้นที่มีในเครื่อง (ประกอบไม่ครบก็ได้)
function EconomyRules.buildCost(build: Types.Build): number
	local total = 0
	for _, category in Enums.CategoryList do
		local part: Types.AnyPart? = (build :: any)[category]
		if part ~= nil then
			total += EconomyRules.partCost(part)
		end
	end
	return total
end

-- ต้องจ่ายอีกเท่าไรถึงจะมีของครบทำเครื่องนี้ (ชิ้นที่มีในคลังแล้วไม่คิดเงิน)
function EconomyRules.missingCost(build: Types.Build, stock: { [string]: number }): number
	local total = 0
	for _, category in Enums.CategoryList do
		local part: Types.AnyPart? = (build :: any)[category]
		if part ~= nil and (stock[part.id] or 0) < 1 then
			total += EconomyRules.partCost(part)
		end
	end
	return total
end

return table.freeze(EconomyRules)
