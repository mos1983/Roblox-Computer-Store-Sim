--!strict
--[[
	SpecRules.luau — กติกาเทียบชิ้นส่วนกับสเปกที่ลูกค้าต้องการ (SpecProfile)
	ใช้ตัวเดียวกันทั้งตอนสร้างโจทย์ (CatalogInspector) และตอนคิดคะแนน (ScoringService)
	ชุดที่ระบบใช้คิดงบจึงได้ FitScore เต็มเสมอ

	Requirements คือค่าที่ต้องถึง จึงใช้ "มากกว่าหรือเท่ากับ" ทุกข้อ
]]

local Types = require(script.Parent.Types)

type SpecProfile = Types.SpecProfile

local SpecRules = {}

-- คะแนนกราฟิกของเครื่อง: มีการ์ดจอแยกใช้การ์ดแยก ไม่มีใช้การ์ดจอในตัวของซีพียู (ไม่มีทั้งคู่ = 0)
function SpecRules.graphicsScore(cpu: Types.CPU, gpu: Types.GPU?): number
	return if gpu ~= nil then gpu.perfScore else cpu.igpuScore
end

-- เครื่องมีภาพออกจอไหม (ต้องมีการ์ดจอแยก หรือการ์ดจอในตัวซีพียู อย่างใดอย่างหนึ่ง)
function SpecRules.hasDisplay(cpu: Types.CPU, gpu: Types.GPU?): boolean
	return gpu ~= nil or cpu.hasIGPU
end

function SpecRules.cpuMeets(cpu: Types.CPU, spec: SpecProfile): boolean
	return cpu.perfScore >= spec.CPU
end

function SpecRules.graphicsMeets(cpu: Types.CPU, gpu: Types.GPU?, spec: SpecProfile): boolean
	return SpecRules.hasDisplay(cpu, gpu) and SpecRules.graphicsScore(cpu, gpu) >= spec.GPU
end

function SpecRules.ramMeets(ram: Types.RAM, spec: SpecProfile): boolean
	return ram.sizeGB >= spec.ramGB
end

function SpecRules.storageMeets(storage: Types.Storage, spec: SpecProfile): boolean
	return storage.sizeGB >= spec.storageGB and (not spec.needsSSD or storage.storageKind ~= "HDD")
end

return table.freeze(SpecRules)
