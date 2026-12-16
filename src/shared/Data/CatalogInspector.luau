--!strict
--[[
	CatalogInspector.luau — หาชุดคอมพิวเตอร์ที่ถูกที่สุดในร้านที่ตอบสเปกของลูกค้าได้จริง

	ชิ้นส่วน "ตอบโจทย์" ตามกติกาใน SpecRules (คะแนนหรือความจุต้องถึงค่าที่กำหนด)
	และต้องเข้ากันได้จริงทั้งเครื่องตาม CompatibilityRules (กติกาเดียวกับที่ตรวจเครื่องของผู้เล่น)
]]

local Types = require(script.Parent.Parent.Types)
local SpecRules = require(script.Parent.Parent.SpecRules)
local CompatibilityRules = require(script.Parent.Parent.CompatibilityRules)
local Components = require(script.Parent.Components)

-- ชุดคอมพิวเตอร์ที่ถูกที่สุดที่ตอบโจทย์ได้ครบ (GPU = nil คือใช้การ์ดจอออนบอร์ด)
export type ReferenceBuild = {
	CPU: Types.CPU,
	Mainboard: Types.Mainboard,
	RAM: Types.RAM,
	GPU: Types.GPU?,
	Storage: Types.Storage,
	PSU: Types.PSU,
	Case: Types.Case,
	totalPrice: number,
}

local CatalogInspector = {}

-- ไดรฟ์ที่ถูกที่สุดที่ความจุและชนิดผ่าน (ไม่ผูกกับชิ้นอื่น เลือกแยกได้)
local function cheapestStorage(spec: Types.SpecProfile): Types.Storage?
	local best: Types.Storage? = nil
	for _, storage in Components.Storage do
		if SpecRules.storageMeets(storage, spec) and (best == nil or storage.price < best.price) then
			best = storage
		end
	end
	return best
end

local function caseFits(case: Types.Case, board: Types.Mainboard, gpu: Types.GPU?): boolean
	return CompatibilityRules.boardFitsCase(board, case)
		and (gpu == nil or CompatibilityRules.gpuFitsCase(gpu, case))
end

-- เคสที่ถูกที่สุดที่ใส่เมนบอร์ดและการ์ดจอนี้ได้
local function cheapestCase(board: Types.Mainboard, gpu: Types.GPU?): Types.Case?
	local best: Types.Case? = nil
	for _, case in Components.Case do
		if caseFits(case, board, gpu) and (best == nil or case.price < best.price) then
			best = case
		end
	end
	return best
end

-- PSU ที่ถูกที่สุดที่จ่ายไฟพอ รวมส่วนที่เผื่อไว้และค่าที่ผู้ผลิตการ์ดจอแนะนำ
local function cheapestPsu(totalWatt: number, gpu: Types.GPU?): Types.PSU?
	local required = CompatibilityRules.requiredPsuWatt(totalWatt, gpu)
	local best: Types.PSU? = nil
	for _, psu in Components.PSU do
		if psu.wattOutput >= required and (best == nil or psu.price < best.price) then
			best = psu
		end
	end
	return best
end

--[[
	ซีพียู + แรม + เมนบอร์ดที่ถูกที่สุดสำหรับการ์ดจอที่กำหนด (nil = ใช้การ์ดจอออนบอร์ด)
	แล้วเติมเคสกับ PSU ให้ครบ คืนตัวที่ราคารวมต่ำสุด

	ต้องไล่ทุกคู่พร้อมกัน เพราะผูกกันด้วย socket และ ramType
	เลือกทีละอย่างแบบ "ถูกที่สุด" จะเจอทางตัน เช่นได้ซีพียู AM5 คู่กับแรม DDR4
	เคสกับ PSU ก็ขึ้นกับเมนบอร์ดและกำลังไฟ จึงคิดรวมในราคาด้วย
]]
local function solveWithGpu(spec: Types.SpecProfile, storage: Types.Storage, gpu: Types.GPU?): ReferenceBuild?
	local best: ReferenceBuild? = nil

	for _, cpu in Components.CPU do
		if not SpecRules.cpuMeets(cpu, spec) or not SpecRules.graphicsMeets(cpu, gpu, spec) then
			continue
		end
		for _, board in Components.Mainboard do
			if not CompatibilityRules.cpuFitsBoard(cpu, board)
				or not CompatibilityRules.cpuPowerFits(cpu, board)
				or not CompatibilityRules.storageFitsBoard(storage, board) then
				continue
			end
			local case = cheapestCase(board, gpu)
			if case == nil then
				continue
			end
			for _, ram in Components.RAM do
				if not SpecRules.ramMeets(ram, spec) or not CompatibilityRules.ramFitsBoard(ram, board) then
					continue
				end

				local psu = cheapestPsu(cpu.watt + board.watt + ram.watt + storage.watt
					+ (if gpu ~= nil then gpu.watt else 0), gpu)
				if psu == nil then
					continue
				end

				local totalPrice = cpu.price + board.price + ram.price + storage.price + case.price + psu.price
					+ (if gpu ~= nil then gpu.price else 0)
				if best == nil or totalPrice < best.totalPrice then
					best = {
						CPU = cpu,
						Mainboard = board,
						RAM = ram,
						GPU = gpu,
						Storage = storage,
						PSU = psu,
						Case = case,
						totalPrice = totalPrice,
					}
				end
			end
		end
	end

	return best
end

--[[
	หาชุดอ้างอิงของโจทย์ 1 ใบ: ชุดที่ถูกที่สุดที่ยังตอบ targetSpec ได้ครบและเข้ากันได้จริง
	ราคาเท่ากันใช้ตัวที่เจอก่อนตามลำดับในแคตตาล็อก ผลจึงเหมือนเดิมทุกครั้ง

	ใช้ 2 ที่:
	1. RequestGenerator — เอา totalPrice ไปคิดช่วงงบ
	2. RequestDialogue — เอาชื่อชิ้นส่วนไปให้ลูกค้าพูดในโจทย์ระดับ Easy
	ใช้ตัวเดียวกันทั้งคู่ ลูกค้าจึงขอของที่งบของตัวเองซื้อไหวเสมอ

	คืน nil เมื่อไม่มีชุดไหนในร้านตอบโจทย์ได้
]]
function CatalogInspector.findReferenceBuild(spec: Types.SpecProfile): ReferenceBuild?
	local storage = cheapestStorage(spec)
	if storage == nil then
		return nil
	end

	local best = solveWithGpu(spec, storage, nil)
	for _, gpu in Components.GPU do
		if gpu.perfScore < spec.GPU then
			continue
		end
		local build = solveWithGpu(spec, storage, gpu)
		if build ~= nil and (best == nil or build.totalPrice < best.totalPrice) then
			best = build
		end
	end
	return best
end

return table.freeze(CatalogInspector)
