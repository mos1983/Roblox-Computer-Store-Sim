--!strict
--[[
	CompatibilityRules.luau — กติกาว่าชิ้นส่วนใส่ด้วยกันได้ไหม ใช้ตัวเดียวกันทุกที่
		client  AssembleController  ป้าย NO FIT / LOW PSU บนการ์ด, ห้ามวางชิ้นที่ใส่ไม่ได้
		server  BuildRules.validate ตรวจซ้ำตอนส่งเครื่อง
		shared  CatalogInspector    หาชุดที่ถูกที่สุด (งบลูกค้าจึงมาจากชุดที่ส่งได้จริงเสมอ)

	ปัญหามี 2 แบบ
		Fit    ใส่ไม่ได้ (ซ็อกเก็ต / กำลังไฟซีพียูเกินที่บอร์ดรองรับ / ชนิดแรม / จำนวนสล็อต / ความจุแรม / ขนาดบอร์ด / ความยาวการ์ดจอ / ช่อง M.2) → วางไม่ได้
		Power  ใส่ได้แต่ไฟไม่พอ → วางได้ แต่ส่งเครื่องไม่ได้จนกว่าจะเปลี่ยน PSU หรือลดสเปก

	ตรวจเฉพาะคู่ที่มีครบทั้งสองชิ้น เครื่องที่ยังประกอบไม่เสร็จจึงตรวจได้ตลอด
]]

local Types = require(script.Parent.Types)

type Build = Types.Build
type Category = Types.Category

export type IssueKind = "Fit" | "Power"

export type Issue = {
	kind: IssueKind,
	categories: { Category }, -- หมวดที่เกี่ยวข้องกับปัญหานี้
	message: string, -- ข้อความสั้นๆ ให้ผู้เล่นเห็น (ช่อง Models.Hint กว้างราว 34 ตัวอักษร)
}

local CompatibilityRules = {}

-- PSU ต้องจ่ายไฟได้อย่างน้อยกี่เท่าของที่เครื่องกินจริง (Seasonic แนะนำให้เผื่อ 20-30% ดู docs/CRITERIA.md ข้อ 6)
CompatibilityRules.PSU_HEADROOM = 1.2

-- ===== กติกาทีละคู่ =====

function CompatibilityRules.cpuFitsBoard(cpu: Types.CPU, board: Types.Mainboard): boolean
	return cpu.socket == board.socket
end

-- บอร์ดที่ผู้ผลิตไม่ได้ระบุเพดาน (maxCpuWatt = nil) ถือว่ารับได้ทุกตัวในซ็อกเก็ตเดียวกัน
function CompatibilityRules.cpuPowerFits(cpu: Types.CPU, board: Types.Mainboard): boolean
	local limit = board.maxCpuWatt
	return limit == nil or cpu.watt <= limit
end

function CompatibilityRules.ramTypeFits(ram: Types.RAM, board: Types.Mainboard): boolean
	return ram.ramType == board.ramType
end

function CompatibilityRules.ramSlotsFit(ram: Types.RAM, board: Types.Mainboard): boolean
	return ram.sticks <= board.ramSlots
end

function CompatibilityRules.ramCapacityFits(ram: Types.RAM, board: Types.Mainboard): boolean
	return ram.sizeGB <= board.maxRamGB
end

function CompatibilityRules.ramFitsBoard(ram: Types.RAM, board: Types.Mainboard): boolean
	return CompatibilityRules.ramTypeFits(ram, board)
		and CompatibilityRules.ramSlotsFit(ram, board)
		and CompatibilityRules.ramCapacityFits(ram, board)
end

function CompatibilityRules.boardFitsCase(board: Types.Mainboard, case: Types.Case): boolean
	return table.find(case.supportedFormFactors, board.formFactor) ~= nil
end

function CompatibilityRules.gpuFitsCase(gpu: Types.GPU, case: Types.Case): boolean
	return gpu.lengthMM <= case.maxGpuLengthMM
end

-- SATA SSD / HDD ต่อสาย SATA ได้ทุกบอร์ด มีแค่ NVMe ที่ต้องใช้ช่อง M.2
function CompatibilityRules.storageFitsBoard(storage: Types.Storage, board: Types.Mainboard): boolean
	return storage.storageKind ~= "NVMe" or board.m2Slots >= 1
end

--[[
	PSU ขั้นต่ำของเครื่อง = ค่าที่มากกว่าระหว่าง
		กำลังไฟรวม × PSU_HEADROOM
		ค่าที่ผู้ผลิตการ์ดจอแนะนำ (เผื่อไฟกระชากของการ์ด ซึ่งข้อแรกอย่างเดียวไม่พอ)
]]
function CompatibilityRules.requiredPsuWatt(totalWatt: number, gpu: Types.GPU?): number
	local withHeadroom = math.ceil(totalWatt * CompatibilityRules.PSU_HEADROOM)
	return if gpu ~= nil then math.max(withHeadroom, gpu.recommendedPsuWatt) else withHeadroom
end

-- ===== ทั้งเครื่อง =====

-- กำลังไฟรวมของชิ้นที่ใส่แล้ว (PSU กับเคสมี watt = 0 อยู่แล้ว)
function CompatibilityRules.totalWatt(build: Build): number
	local total = 0
	for _, part in (build :: any) :: { [string]: Types.AnyPart } do
		total += part.watt
	end
	return total
end

-- ปัญหาทั้งหมดของเครื่องนี้ เรียงลำดับคงที่ (ตารางว่าง = เข้ากันได้หมดเท่าที่ใส่มา)
function CompatibilityRules.check(build: Build): { Issue }
	local issues: { Issue } = {}
	local function add(kind: IssueKind, categories: { Category }, message: string): ()
		table.insert(issues, { kind = kind, categories = categories, message = message })
	end

	local cpu, board, ram, gpu = build.CPU, build.Mainboard, build.RAM, build.GPU
	local storage, psu, case = build.Storage, build.PSU, build.Case

	if cpu ~= nil and board ~= nil then
		if not CompatibilityRules.cpuFitsBoard(cpu, board) then
			add("Fit", { "CPU", "Mainboard" }, `{cpu.socket} CPU won't fit {board.socket} board`)
		elseif not CompatibilityRules.cpuPowerFits(cpu, board) then
			add("Fit", { "CPU", "Mainboard" }, `CPU is {cpu.watt}W, board max is {board.maxCpuWatt}W`)
		end
	end
	if ram ~= nil and board ~= nil then
		if not CompatibilityRules.ramTypeFits(ram, board) then
			add("Fit", { "RAM", "Mainboard" }, `{ram.ramType} RAM won't fit {board.ramType} board`)
		elseif not CompatibilityRules.ramSlotsFit(ram, board) then
			add("Fit", { "RAM", "Mainboard" }, `{ram.sticks} sticks, board has {board.ramSlots} slots`)
		elseif not CompatibilityRules.ramCapacityFits(ram, board) then
			add("Fit", { "RAM", "Mainboard" }, `{ram.sizeGB}GB RAM, board max is {board.maxRamGB}GB`)
		end
	end
	if board ~= nil and case ~= nil and not CompatibilityRules.boardFitsCase(board, case) then
		add("Fit", { "Mainboard", "Case" }, `{board.formFactor} board won't fit this case`)
	end
	if gpu ~= nil and case ~= nil and not CompatibilityRules.gpuFitsCase(gpu, case) then
		add("Fit", { "GPU", "Case" }, `GPU is {gpu.lengthMM}mm, case fits {case.maxGpuLengthMM}mm`)
	end
	if storage ~= nil and board ~= nil and not CompatibilityRules.storageFitsBoard(storage, board) then
		add("Fit", { "Storage", "Mainboard" }, "Board has no M.2 slot")
	end
	if psu ~= nil then
		local required = CompatibilityRules.requiredPsuWatt(CompatibilityRules.totalWatt(build), gpu)
		if psu.wattOutput < required then
			add("Power", { "PSU", "GPU", "CPU" }, `Needs {required}W PSU, has {psu.wattOutput}W`)
		end
	end
	return issues
end

-- ปัญหาที่จะเกิดถ้าใส่ part นี้ลงในเครื่อง (แทนชิ้นเดิมของหมวดเดียวกัน) นับเฉพาะปัญหาที่เกี่ยวกับหมวดของมัน
function CompatibilityRules.checkPart(build: Build, part: Types.AnyPart): { Issue }
	local trial = table.clone(build) :: any
	trial[part.category] = part
	local related: { Issue } = {}
	for _, issue in CompatibilityRules.check(trial :: Build) do
		if table.find(issue.categories, part.category) ~= nil then
			table.insert(related, issue)
		end
	end
	return related
end

-- ปัญหาแรกของแบบที่ระบุ (nil = ไม่มี)
function CompatibilityRules.firstOf(issues: { Issue }, kind: IssueKind): Issue?
	for _, issue in issues do
		if issue.kind == kind then
			return issue
		end
	end
	return nil
end

return table.freeze(CompatibilityRules)
