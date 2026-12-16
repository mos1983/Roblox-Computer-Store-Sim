--!strict
--[[
	ScoringService.luau — คิดคะแนนเครื่องที่ผู้เล่นส่งให้ลูกค้า 1 ราย (ฟังก์ชันล้วน ไม่มีสถานะ)

	คะแนนรวม = FitScore × 62.5% + BudgetScore × 37.5%   (สัดส่วนอยู่ใน ScoreConfig)

	FitScore — เครื่องแรงพอกับสเปกที่ลูกค้าขอไหม
		S = min(1, คะแนนชิ้นส่วน / คะแนนที่ต้องการ)  ต่อ CPU และ GPU (ต้องการ 0 = ผ่านเสมอ)
		Fit = 100 / (w_gpu / S_gpu + w_cpu / S_cpu)   ค่าเฉลี่ยฮาร์มอนิกแบบเดียวกับ 3DMark Time Spy ของ UL
		ตัวที่เป็นคอขวดจึงดึงคะแนนลงแรงกว่าค่าเฉลี่ยธรรมดา
		แรมหรือไดรฟ์ไม่ผ่านเงื่อนไข หรือเครื่องไม่มีภาพ = 0

	BudgetScore — อยู่ในงบของลูกค้าไหม
		ไม่เกิน budgetMax = 100 / เกินแล้วลดเป็นเส้นตรงจนเหลือ 0 ที่เพดาน OVERSPEND_CAP
		(ถูกกว่างบไม่ได้โบนัส งบที่เหลือคืนลูกค้า)

	ที่มาของสูตรอยู่ใน docs/CRITERIA.md ข้อ 2.5-2.7
	⚠️ ใช้ targetSpec (เฉลย) ต้องอยู่ฝั่ง server เท่านั้น
	ยังไม่ผูกกับเงินรางวัล / ไม่ตรวจความเข้ากันได้ที่นี่ BuildRules.validate ตรวจก่อนแล้ว
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Types = require(Shared.Types)
local ScoreConfig = require(Shared.Config.ScoreConfig)
local SpecRules = require(Shared.SpecRules)
local BuildRules = require(Shared.BuildRules)
local Components = require(Shared.Data.Components)

export type ScoreResult = {
	total: number, -- 0-100
	grade: ScoreConfig.Grade, -- A-F จาก total (ScoreConfig.GRADES)
	fit: number, -- 0-100
	budget: number, -- 0-100
	totalPrice: number, -- ราคารวมของเครื่อง
	withinCap: boolean, -- false = เกินเพดาน OVERSPEND_CAP (ระบบส่งเครื่องต้องไม่รับ)
}

local ScoringService = {}

-- ได้กี่ส่วนของที่ต้องการ (0-1) เกินความต้องการไม่ได้เพิ่ม
local function satisfaction(score: number, target: number): number
	if target <= 0 then
		return 1
	end
	return math.clamp(score / target, 0, 1)
end

function ScoringService.fitScore(
	spec: Types.SpecProfile,
	weights: Types.FitWeights,
	cpu: Types.CPU,
	gpu: Types.GPU?,
	ram: Types.RAM,
	storage: Types.Storage
): number
	if not SpecRules.hasDisplay(cpu, gpu)
		or not SpecRules.ramMeets(ram, spec)
		or not SpecRules.storageMeets(storage, spec) then
		return 0
	end

	local cpuPart = satisfaction(cpu.perfScore, spec.CPU)
	local gpuPart = satisfaction(SpecRules.graphicsScore(cpu, gpu), spec.GPU)
	if cpuPart <= 0 or gpuPart <= 0 then
		return 0 -- กันหารด้วย 0
	end
	return 100 / (weights.GPU / gpuPart + weights.CPU / cpuPart)
end

function ScoringService.budgetScore(totalPrice: number, budgetMax: number): number
	if totalPrice <= budgetMax then
		return 100
	end
	local overspend = (totalPrice - budgetMax) / budgetMax
	return 100 * math.clamp(1 - overspend / ScoreConfig.OVERSPEND_CAP, 0, 1)
end

-- เกรดของคะแนนรวม ปัดเป็นจำนวนเต็มก่อนเทียบ เกรดจึงตรงกับตัวเลขที่ผู้เล่นเห็นเสมอ
function ScoringService.gradeOf(total: number): ScoreConfig.Grade
	local rounded = math.round(total)
	for _, step in ScoreConfig.GRADES do
		if rounded >= step.min then
			return step.grade
		end
	end
	return "F"
end

--[[
	คิดคะแนนของเครื่องที่ผ่าน BuildRules.validate แล้ว (id ทุกตัวมีจริงและตรงหมวด)
	คืน nil เมื่อ selection ขาดหมวดที่ต้องใช้คิดคะแนน
]]
function ScoringService.evaluate(request: Types.CustomerRequest, selection: BuildRules.BuildSelection): ScoreResult?
	local function partOf(category: Types.Category): Types.AnyPart?
		local id = selection[category]
		return if id ~= nil then Components.getById(id) else nil
	end

	local cpu = partOf("CPU") :: Types.CPU?
	local ram = partOf("RAM") :: Types.RAM?
	local storage = partOf("Storage") :: Types.Storage?
	if cpu == nil or ram == nil or storage == nil then
		return nil
	end

	local totalPrice = 0
	for category in selection do
		local part = partOf(category)
		if part ~= nil then
			totalPrice += part.price
		end
	end

	local fit = ScoringService.fitScore(
		request.targetSpec, request.weights, cpu, partOf("GPU") :: Types.GPU?, ram, storage)
	local budget = ScoringService.budgetScore(totalPrice, request.budgetMax)

	local total = fit * ScoreConfig.FIT_WEIGHT + budget * ScoreConfig.BUDGET_WEIGHT

	return {
		total = total,
		grade = ScoringService.gradeOf(total),
		fit = fit,
		budget = budget,
		totalPrice = totalPrice,
		withinCap = totalPrice <= request.budgetMax * (1 + ScoreConfig.OVERSPEND_CAP),
	}
end

return table.freeze(ScoringService)
