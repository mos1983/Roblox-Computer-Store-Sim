--!strict
--[[
	PartPreview.luau — เลือก model ของชิ้นส่วน และแสดงใน ViewportFrame แบบหมุนช้าๆ 360 องศา
	ใช้ร่วมกันหน้า Assemble (การ์ด + model บนโต๊ะ) และแอป Shop & Ship

	model อยู่ในไฟล์ place: ReplicatedStorage.Model.Parts.<หมวด>.<แบบ> หมวดละ 2-3 แบบ เลือกตามสเปก (modelName)
		CPU: LGA1700 / AM5 / AM4 ตามซ็อกเก็ต ชื่อรุ่นเขียนลงป้าย Nameplate ตอนสร้าง (ไม่มีในไฟล์ place = Intel / AMD)
		Case / Mainboard / GPU / RAM / PSU / Storage: model รายรุ่นตาม OWN_MODELS (ปั้นใน models/) RAM = 1 แท่ง
		ไม่มีในไฟล์ place = ใช้แบบรวมแทน (Case: Tower / Compact, Mainboard: ATX / mATX, GPU: Short / Long ตามความยาว, RAM: DDR4 / DDR5,
		PSU: Standard / Modular, Storage: NVMe / SATA_SSD / HDD ตาม storageKind)
	หาไม่เจอ = warn แล้วช่องภาพว่าง ระบบอื่นทำงานต่อได้
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local Types = require(Shared:WaitForChild("Types"))
local Enums = require(Shared:WaitForChild("Data"):WaitForChild("Enums"))

type Category = Types.Category
type AnyPart = Types.AnyPart

-- ภาพหมุนรอบตัว: หมุนกล้องพร้อมทิศแสงรอบ model แทนการหมุน model (ผลที่เห็นเหมือนกัน แต่ไม่ต้องขยับทุก part ทุกเฟรม)
type Spin = { viewport: ViewportFrame, camera: Camera, center: Vector3, distance: number, light: Vector3 }

-- ภาพชุดหนึ่งที่หมุนและหยุดพร้อมกัน (หน้าจอละชุด)
export type Group = {
	add: (viewport: Instance?, part: AnyPart) -> (),
	remove: (viewport: Instance?) -> (),
	clear: () -> (),
	setSpinning: (enabled: boolean) -> (), -- เปิดเฉพาะตอนหน้าจอนั้นแสดงอยู่
}

local PARTS_PATH: string = "Model.Parts"
local CHILD_TIMEOUT: number = 2
local SPIN_TIME: number = 12 -- วินาทีต่อการหมุนครบ 360 องศา (มากขึ้น = ช้าลง)
local DIRECTION: Vector3 = Vector3.new(1, 0.8, 1).Unit -- มุมกล้องเริ่มต้นเทียบกับกลาง model
-- เลือก model ตามสเปก (ค่าแบ่งดูจากแคตตาล็อก: การ์ดจอยาว 270mm ขึ้นไป / PSU 750W ขึ้นไปเป็นแบบ modular)
local GPU_LONG_MM: number = 270
local PSU_MODULAR_WATT: number = 750
-- model รายรุ่น: id ในแคตตาล็อก → ชื่อ model ใน Model.Parts.<หมวด> (เพิ่มรุ่นใหม่ต้องเพิ่มที่นี่ด้วย)
local OWN_MODELS: { [string]: string } = {
	case_air_903_base = "AIR_903_BASE",
	case_h5_flow = "NZXT_H5_Flow",
	case_4000d_airflow = "C4000D_AIRFLOW",
	case_lancool_216 = "LANCOOL_216",
	case_north = "FRACTAL_NORTH",
	mb_h610m_ddr4 = "H610M_K_D4",
	mb_a620m_ddr5 = "A620M_K",
	mb_b550m_ddr4 = "B550M_PRO_VDH",
	mb_b760m_ddr5 = "PRO_B760M_P",
	mb_b550_atx = "B550_TOMAHAWK",
	mb_b650_atx = "B650_EAGLE_AX",
	mb_b650i_itx = "B650I_LIGHTNING",
	mb_z790_atx = "Z790_TOMAHAWK",
	gpu_arc_a380 = "Arc_A380",
	gpu_rtx_3050_6gb = "RTX_3050_6GB",
	gpu_gtx_1660 = "GTX_1660",
	gpu_rx_7600 = "RX_7600",
	gpu_rtx_3060 = "RTX_3060_12GB",
	gpu_rx_9060xt = "RX_9060_XT",
	gpu_rtx_5060 = "RTX_5060",
	gpu_rx_9070 = "RX_9070",
	gpu_rx_9070xt = "RX_9070_XT",
	gpu_rtx_5070ti = "RTX_5070_Ti",
	ram_ddr4_8gb_3200 = "Crucial_DDR4",
	ram_ddr4_16gb_3200 = "FURY_Beast_DDR4",
	ram_ddr5_16gb_5600 = "FURY_Beast_DDR5",
	ram_ddr4_32gb_3600 = "Ripjaws_V",
	ram_ddr5_32gb_6000 = "Trident_Z5",
	ram_ddr5_64gb_6600 = "Vengeance_DDR5",
	psu_500w_std = "Smart_500W",
	psu_550w_bronze = "MAG_A550BN",
	psu_650w_bronze = "MAG_A650BN",
	psu_750w_gold = "MAG_A750GL",
	psu_850w_platinum = "Power_Zone_2_850W",
	sto_hdd_2tb = "BarraCuda_2TB",
	sto_sata_480gb = "A400_480GB",
	sto_sata_1tb = "BX500_1TB",
	sto_nvme_1tb_gen4 = "SN770_1TB",
	sto_nvme_2tb_gen5 = "PRO_9100_2TB",
}
local OWN_CATEGORIES: { [Category]: boolean } = { Case = true, Mainboard = true, GPU = true, RAM = true, PSU = true, Storage = true } -- หมวดที่ปั้นครบทุกรุ่นแล้ว (รุ่นที่ไม่อยู่ใน OWN_MODELS จะ warn)

local PartPreview = {}

local partFolders: { [Category]: Instance } = {}
local loadStarted: boolean = false
local loaded: boolean = false
local waiting: { () -> () } = {} -- รอ model โหลดเสร็จ
local namedCpus: { [string]: Model } = {} -- id ซีพียู → model ที่เขียนชื่อรุ่นลงป้ายแล้ว
local warnedModels: { [string]: boolean } = {} -- warn model ที่หาไม่เจอครั้งเดียวพอ

-- ชื่อ model ใน Model.Parts.<หมวด> ของรุ่นนี้
local function modelName(part: AnyPart): string
	if part.category == "Case" then
		return if table.find((part :: Types.Case).supportedFormFactors, "ATX") ~= nil then "Tower" else "Compact"
	elseif part.category == "Mainboard" then
		return if (part :: Types.Mainboard).formFactor == "ATX" then "ATX" else "mATX"
	elseif part.category == "CPU" then
		return if (part :: Types.CPU).socket == "LGA1700" then "Intel" else "AMD" -- แบบรวม ใช้เมื่อไม่มี model ตามซ็อกเก็ต
	elseif part.category == "RAM" then
		return (part :: Types.RAM).ramType
	elseif part.category == "GPU" then
		return if (part :: Types.GPU).lengthMM >= GPU_LONG_MM then "Long" else "Short"
	elseif part.category == "Storage" then
		return (part :: Types.Storage).storageKind
	end
	return if (part :: Types.PSU).wattOutput >= PSU_MODULAR_WATT then "Modular" else "Standard"
end

-- ข้อความบนฝาโลหะ 2 บรรทัด: "Intel Core i5-14400" → "Core" / "i5-14400", "Intel 300" → "Intel" / "300"
local function cpuPrint(name: string): string
	local short = name:gsub("^AMD ", ""):gsub("^Intel (.+ )", "%1")
	return (short:gsub(" (%S+)$", "\n%1"))
end

-- ซีพียูรุ่นที่ซ็อกเก็ตเดียวกันใช้ model เดียวกัน ต่างกันที่ชื่อบนป้าย (nil = ไฟล์ place ยังไม่มี model ของซ็อกเก็ตนี้)
local function cpuTemplate(folder: Instance, cpu: Types.CPU): Model?
	local named = namedCpus[cpu.id]
	if named ~= nil then
		return named
	end
	local base = folder:FindFirstChild(cpu.socket)
	if base == nil or not base:IsA("Model") then
		return nil
	end
	local model = base:Clone()
	local nameplate = model:FindFirstChild("Nameplate", true)
	local label = if nameplate ~= nil then nameplate:FindFirstChildWhichIsA("TextLabel", true) else nil
	if label ~= nil then
		label.Text = cpuPrint(cpu.name)
	else
		warn(`[PartPreview] ไม่มีป้าย Nameplate ใน {base:GetFullName()} ซีพียูไม่มีชื่อรุ่น`)
	end
	namedCpus[cpu.id] = model
	return model
end

-- model ต้นแบบของรุ่นนี้ ผู้เรียกต้อง Clone เอง (nil = ยังโหลดไม่เสร็จ หรือหาไม่เจอ)
function PartPreview.template(part: AnyPart): Model?
	local folder = partFolders[part.category]
	if folder == nil then
		return nil
	end
	if part.category == "CPU" then
		local model = cpuTemplate(folder, part :: Types.CPU)
		if model ~= nil then
			return model
		end
		local key = `{folder:GetFullName()}.<ซ็อกเก็ต>`
		if not warnedModels[key] then
			warnedModels[key] = true
			warn(`[PartPreview] ไม่มี model ซ็อกเก็ต {(part :: Types.CPU).socket} ใน {folder:GetFullName()} ใช้ {modelName(part)} แทน`)
		end
	end
	local own = OWN_MODELS[part.id]
	if own ~= nil or OWN_CATEGORIES[part.category] then
		local model = if own ~= nil then folder:FindFirstChild(own) else nil
		if model ~= nil and model:IsA("Model") then
			return model
		end
		-- ไฟล์ place ที่ยังไม่ได้ import model รายรุ่น: ใช้แบบรวมของหมวดแทน (warn ครั้งเดียวต่อหมวด)
		local key = `{folder:GetFullName()}.<รายรุ่น>`
		if not warnedModels[key] then
			warnedModels[key] = true
			warn(`[PartPreview] ไม่มี model รายรุ่น ({own or part.id}) ใน {folder:GetFullName()} ใช้ {modelName(part)} แทน`)
		end
	end
	local name = modelName(part)
	local template = folder:FindFirstChild(name)
	if template ~= nil and template:IsA("Model") then
		return template
	end
	-- ไม่มีแบบนี้: ใช้ model ตัวแรกในหมวดแทน (warn ครั้งเดียวต่อชื่อ)
	local key = `{folder:GetFullName()}.{name}`
	if not warnedModels[key] then
		warnedModels[key] = true
		warn(`[PartPreview] ไม่มี Model {key} ใช้ model ตัวแรกในหมวดแทน`)
	end
	return folder:FindFirstChildWhichIsA("Model")
end

local function aim(spin: Spin, angle: number): ()
	local rotation = CFrame.Angles(0, -angle, 0)
	local direction = rotation * DIRECTION
	spin.camera.CFrame = CFrame.lookAt(spin.center + direction * spin.distance, spin.center)
	spin.viewport.LightDirection = rotation * spin.light
end

-- ใส่ model ลงใน ViewportFrame แล้วตั้งกล้องให้เห็นทั้งชิ้น
local function fill(viewport: ViewportFrame, template: Model): Spin
	local camera = viewport:FindFirstChildOfClass("Camera")
	if camera == nil then
		camera = Instance.new("Camera")
		camera.Parent = viewport
	end
	viewport.CurrentCamera = camera

	local model = template:Clone()
	model:PivotTo(CFrame.new())
	model.Parent = viewport
	local boxCFrame, boxSize = model:GetBoundingBox()
	return {
		viewport = viewport,
		camera = camera,
		center = boxCFrame.Position,
		distance = boxSize.Magnitude / 2 / math.sin(math.rad(camera.FieldOfView / 2)), -- ทรงกลมรอบ model อยู่ในภาพพอดีทุกมุม
		light = viewport.LightDirection,
	}
end

-- ภาพอยู่ในส่วนของ list ที่มองเห็นไหม (เลื่อนพ้นไปแล้วไม่ต้องหมุน)
local function isInView(viewport: GuiObject, list: GuiObject): boolean
	local top, listTop = viewport.AbsolutePosition.Y, list.AbsolutePosition.Y
	return top + viewport.AbsoluteSize.Y > listTop and top < listTop + list.AbsoluteSize.Y
end

-- สร้างชุดภาพ (list = กรอบเลื่อนที่ภาพพวกนี้อยู่ข้างใน หมุนเฉพาะใบที่มองเห็น)
function PartPreview.newGroup(list: GuiObject): Group
	local spins: { [ViewportFrame]: Spin } = {}
	local angle = 0 -- radian ใช้ร่วมกันทุกภาพ เปลี่ยนหมวดแล้วหมุนต่อจากเดิม
	local connection: RBXScriptConnection? = nil

	local group = {}

	function group.add(viewport: Instance?, part: AnyPart): ()
		if viewport == nil or not viewport:IsA("ViewportFrame") then
			return
		end
		local template = PartPreview.template(part)
		if template == nil then
			return
		end
		local spin = fill(viewport, template)
		spins[viewport] = spin
		aim(spin, angle)
	end

	function group.remove(viewport: Instance?): ()
		if viewport ~= nil and viewport:IsA("ViewportFrame") then
			spins[viewport] = nil
		end
	end

	function group.clear(): ()
		table.clear(spins)
	end

	function group.setSpinning(enabled: boolean): ()
		local active = connection
		if enabled and active == nil then
			connection = RunService.Heartbeat:Connect(function(deltaTime: number): ()
				angle = (angle + deltaTime * 2 * math.pi / SPIN_TIME) % (2 * math.pi)
				for viewport, spin in spins do
					if isInView(viewport, list) then
						aim(spin, angle)
					end
				end
			end)
		elseif not enabled and active ~= nil then
			connection = nil
			active:Disconnect()
		end
	end

	return group
end

-- โหลดโฟลเดอร์ model (ครั้งแรกที่เรียก) แล้วเรียก onLoaded ไม่ yield / โหลดเสร็จแล้ว = เรียกทันที
function PartPreview.load(onLoaded: () -> ()): ()
	if loaded then
		onLoaded()
		return
	end
	table.insert(waiting, onLoaded)
	if loadStarted then
		return
	end
	loadStarted = true
	task.spawn(function(): ()
		local folder = SafeFind.path(ReplicatedStorage, PARTS_PATH)
		if folder == nil then
			return
		end
		for _, category in Enums.CategoryList do
			local categoryFolder = SafeFind.path(folder, category, nil, CHILD_TIMEOUT)
			if categoryFolder ~= nil then
				partFolders[category] = categoryFolder
			end
		end
		loaded = true
		for _, callback in waiting do
			task.spawn(callback)
		end
		table.clear(waiting)
	end)
end

return table.freeze(PartPreview)
