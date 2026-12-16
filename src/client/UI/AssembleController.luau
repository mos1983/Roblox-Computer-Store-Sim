--!strict
--[[
	AssembleController.luau — หน้า Assemble (โต๊ะประกอบ) ใช้ UI จริง GUI.AssembleDock
	ประกอบลงเคสจริง ลำดับล็อกไว้ ข้ามขั้นไม่ได้:
		1. Case       คลิกการ์ด → เคสนอนเปิดฝาข้างบนช่อง Case ของโต๊ะ
		2. Mainboard  ปลดล็อกเมื่อมี Case แล้ว คลิกการ์ด → บอร์ดลงจุด Snap_Mainboard ในเคส
		3. หมวดที่เหลือ (CPU / RAM / GPU / Storage / PSU) ปลดล็อกเมื่อมีทั้ง Case และ Mainboard
		   กดค้างที่การ์ดแล้วลาก จุดที่วางได้ขึ้นกรอบเขียว เข้าใกล้แล้วดูดเข้าที่ (snap) ปล่อย = วาง
		   ปล่อยนอกจุด = ยกเลิก / กดค้างที่ชิ้นที่วางแล้วลากออก = เอาออก
		   CPU, RAM, GPU, NVMe ลงบนเมนบอร์ด / PSU, SATA SSD (2.5"), HDD (3.5") ลงช่องในเคส
	เปลี่ยนรุ่นหรือเอา Case / Mainboard ออกไม่ได้ถ้ายังมีชิ้นที่ต้องวางหลังมันอยู่ (ต้องเอาออกให้หมดก่อน)
	คลิกการ์ดที่เลือกอยู่ซ้ำ = เอาออกจากโต๊ะ / คลิกชิ้นบนโต๊ะ = สลับไปแท็บหมวดนั้น
	ความเข้ากันได้ (CompatibilityRules): การ์ดที่ใส่กับของบนโต๊ะไม่ได้ขึ้นป้าย NO FIT วางไม่ได้ (ชี้หรือกดเพื่อดูเหตุผลใน Hint)
		ไฟไม่พอขึ้นป้าย LOW PSU วางได้ แต่ Submit ไม่ได้จนกว่าจะแก้ ("CHECK PSU")
	ครบแล้วกด Submit (ซีพียูมีการ์ดจอในตัว = ไม่ใส่ GPU ก็ได้) → ส่ง Remotes.SubmitBuild (npcId, BuildSelection) → server ตรวจซ้ำแล้วลูกค้าเดินออก

	instance ที่ใช้ (อยู่ในไฟล์ place ไม่อยู่ใน git)
		Workspace.Workshop.Furnitures.Assemble Table.Slots.Case  Part ล่องหน จุดวางเคส (ผิวบนของ part = พื้นเคส)
			Case.Label  SurfaceGui ชื่อหมวด แสดงตอนยังไม่มีเคส
		ReplicatedStorage.Model.Parts.<หมวด>.<แบบ>  Model หมวดละ 2-3 แบบ เลือกตามสเปก (ดู modelName)
			Case: Tower / Compact   Mainboard: ATX / mATX   CPU: Intel / AMD   RAM: DDR4 / DDR5 (1 แท่ง)
			GPU: Short / Long   Storage: NVMe / SATA_SSD / HDD   PSU: Standard / Modular
			pivot ของ model = จุดที่มันเสียบ จึง PivotTo(จุด snap) ได้ตรงๆ
			จุด snap เป็น Attachment ในเคส: Snap_Mainboard / Snap_PSU / Snap_SSD / Snap_HDD
			และในเมนบอร์ด: Snap_CPU / Snap_RAM1-4 / Snap_GPU / Snap_M2 (สล็อต RAM ชื่อ RamSlot1-4)
			(ใช้ทั้งวางบนโต๊ะและแสดงใน ViewportFrame ของการ์ด)
		ReplicatedStorage.Remotes.DialogueShow  รับ npcId ของลูกค้าที่กำลังสั่งเครื่อง
		ReplicatedStorage.Remotes.SubmitBuild   ส่งเครื่องที่ประกอบ

	ชื่อที่ต้องมีใน GUI.AssembleDock (หาไม่เจอ = warn แล้วหน้า Assemble ไม่มี UI แต่เกมไม่พัง)
		Dock.Models.Hint                            TextLabel  คำแนะนำขั้นปัจจุบัน / ข้อความเตือนตอนทำผิดลำดับ
		Dock.BalanceBox.Spent                       TextLabel  ซ่อนไว้ ราคารวมชิ้นส่วนไปแสดงในแผงงบลูกค้าแทน (BudgetController)
		Dock.Hardware.Tabs.Tab_<หมวด>               GuiButton ×7 มี Label (TextLabel) ข้างใน
		Dock.Models.TypeTitle                       TextLabel  ชื่อหมวดที่เลือก
		Dock.Models.List                            ScrollingFrame + UIGridLayout
			Card1                                   template ซ่อนไว้ clone เป็นการ์ดทุกรุ่น (Card อื่นใน Studio เป็นตัวอย่าง ถูกลบตอนเริ่ม)
				Preview (ViewportFrame) / ModelName / Spec / Price / Tag (TextLabel) / Select (GuiButton ทับเต็มการ์ด)
		Dock.Stats.StatTitle / StatName / BuildDraw / CpuTemp (RichText)
		Dock.Stats.Perf|Power|Heat .Label .Value .Unit  (กล่อง Heat แสดง TIER เพราะแคตตาล็อกไม่มีข้อมูลความร้อน)
		Submit (GuiButton มี Label) / CloseTable (GuiButton)

	ยังไม่ทำ: ปุ่ม Guidebook / Settings, กล่อง PC Case ตรงกลางจอ
	model ชิ้นส่วนที่วางบนโต๊ะสร้างฝั่ง client อย่างเดียว (เกม singleplayer) server รู้แค่ id ที่ส่งไปตอน Submit
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SafeFind = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("SafeFind"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local Enums = require(Shared:WaitForChild("Data"):WaitForChild("Enums"))
local Components = require(Shared:WaitForChild("Data"):WaitForChild("Components"))
local BuildRules = require(Shared:WaitForChild("BuildRules"))
local CompatibilityRules = require(Shared:WaitForChild("CompatibilityRules"))
local UIAnimator = require(script.Parent.UIAnimator)
local InteractionService = require(script.Parent.Parent.Interaction.InteractionService)
local Format = require(script.Parent.Parent.Util.Format)

type Category = Types.Category
type AnyPart = Types.AnyPart
type BuildSelection = BuildRules.BuildSelection

export type Callbacks = {
	onOpenTable: () -> (), -- คลิกช่องบนโต๊ะตอนยังไม่อยู่หน้า Assemble (ช่องบังโต๊ะอยู่ จึงต้องพาเข้าหน้า Assemble แทน)
	onBack: () -> (), -- ปุ่ม CloseTable (กลับหน้า Workshop)
	onSubmitted: () -> (), -- ส่งเครื่องแล้ว (กลับหน้าร้านไปดูลูกค้าเดินออก)
	onSpentChanged: (spent: number) -> (), -- ราคารวมชิ้นส่วนบนโต๊ะ (BudgetController เอาไปหักจากงบลูกค้า) เรียกซ้ำด้วยค่าเดิมได้
	setCameraLook: (enabled: boolean) -> (), -- ปิดการเอียงกล้องระหว่างลาก ไม่ให้โต๊ะเลื่อนหนีเคอร์เซอร์
}

type StatBox = { label: TextLabel, value: TextLabel, unit: TextLabel }

type Ui = {
	root: GuiObject,
	spent: TextLabel,
	tabs: { [Category]: GuiButton },
	typeTitle: TextLabel,
	hint: TextLabel?,
	list: ScrollingFrame,
	template: GuiObject,
	statTitle: TextLabel,
	statName: TextLabel,
	perf: StatBox,
	power: StatBox,
	tier: StatBox,
	buildDraw: TextLabel,
	partsCount: TextLabel,
	submit: GuiButton,
	submitLabel: TextLabel,
	close: GuiButton,
}

local ROOT_NAME: string = "AssembleDock"
local SLOTS_PATH: string = "Workshop.Furnitures.Assemble Table.Slots"
-- โฟลเดอร์ใน Workspace สร้างฝั่ง client เก็บชิ้นที่วางแล้ว (ไม่อยู่ใต้โต๊ะ ไม่งั้น Highlight ของโต๊ะตอนชี้จะทับทุกชิ้น)
local PLACED_FOLDER_NAME: string = "AssemblePlaced"
local PARTS_PATH: string = "Model.Parts"
local SLOT_LABEL_NAME: string = "Label"
local TAB_PREFIX: string = "Tab_"
local TEMPLATE_NAME: string = "Card1"
local EDGE: UIAnimator.Edge = "Bottom"
local CHILD_TIMEOUT: number = 2
local MAX_TIER: number = Enums.MAX_TIER

-- ลำดับการประกอบ: หมวดที่ต้องมีบนโต๊ะก่อนถึงจะเลือกหมวดนี้ได้ (ไม่อยู่ในตาราง = ไม่ต้องรออะไร)
local REQUIRES: { [Category]: { Category } } = {
	Mainboard = { "Case" },
	CPU = { "Case", "Mainboard" },
	RAM = { "Case", "Mainboard" },
	GPU = { "Case", "Mainboard" },
	Storage = { "Case", "Mainboard" },
	PSU = { "Case", "Mainboard" },
}
-- หมวดที่วางด้วยการคลิกการ์ด ที่เหลือใช้ลากวาง
local CLICK_CATEGORIES: { [Category]: boolean } = { Case = true, Mainboard = true }

-- ลากวาง
local DRAG_START_PIXELS: number = 6 -- ต้องลากเกินนี้ก่อนถึงนับเป็นการลาก (น้อยกว่า = คลิกธรรมดา)
local SNAP_RADIUS: number = 1.0 -- stud ระยะแนวราบจากกลางชิ้น (ตอนอยู่ที่จุด snap) ที่ดูดเข้าที่
local GHOST_LIFT: number = 0.4 -- stud ยก model ลอยเหนือจุดที่ชี้ตอนยังไม่เข้าที่
local MARKER_THICKNESS: number = 0.03
local MARKER_TRANSPARENCY: number = 0.55

-- เลือก model ตามสเปก (ค่าแบ่งดูจากแคตตาล็อก: การ์ดจอยาว 270mm ขึ้นไป / PSU 750W ขึ้นไปเป็นแบบ modular)
local GPU_LONG_MM: number = 270
local PSU_MODULAR_WATT: number = 750
local MAX_RAM_SLOTS: number = 4 -- สล็อต RAM ใน model เมนบอร์ด (บอร์ด 2 สล็อตซ่อนช่อง 3-4)
local GHOST_TRANSPARENCY: number = 0.35
local DRAG_BIND_NAME: string = "AssembleDrag"
local HINT_FLASH_TIME: number = 2 -- วินาทีที่ข้อความเตือนค้างก่อนกลับเป็นคำแนะนำปกติ
local HINT_COLOR: Color3 = Color3.fromRGB(141, 141, 141)
local WARN_COLOR: Color3 = Color3.fromRGB(226, 72, 61) -- e2483d
local LOW_COLOR: Color3 = Color3.fromRGB(245, 181, 68) -- f5b544 ไฟไม่พอ (วางได้แต่ส่งไม่ได้)

-- สีชุดเดียวกับ GUI.Main / Workshop / Upgrade
local GREEN: Color3 = Color3.fromRGB(63, 224, 122) -- 3fe07a
local GREEN_SHADOW: Color3 = Color3.fromRGB(29, 156, 76) -- 1d9c4c
local INNER: Color3 = Color3.fromRGB(9, 38, 74) -- 09264a
local GRAY: Color3 = Color3.fromRGB(99, 99, 99) -- 636363
local WHITE: Color3 = Color3.fromRGB(255, 255, 255)
local BLACK: Color3 = Color3.fromRGB(0, 0, 0)
local WHITE_HEX: string = "#FFFFFF"
local RED_HEX: string = "#E2483D"
local TAB_SHADOW_OFFSET: number = 5
local CARD_STROKE: number = 2
local PREVIEW_SPIN_TIME: number = 12 -- วินาทีต่อการหมุนครบ 360 องศา (มากขึ้น = ช้าลง)
local PREVIEW_DIRECTION: Vector3 = Vector3.new(1, 0.8, 1).Unit -- มุมกล้องเริ่มต้นเทียบกับกลาง model

local AssembleController = {}

local initialized: boolean = false
local ui: Ui? = nil
local callbacks: Callbacks? = nil
local shown: boolean = false

local slots: { [Category]: BasePart } = {}
local partFolders: { [Category]: Instance } = {}
local placed: { [Category]: Model } = {}
local placedClicks: { [Category]: () -> () } = {} -- ยกเลิกการลงทะเบียนคลิกของชิ้นที่วาง
local placedFolder: Instance? = nil
local warnedModels: { [string]: boolean } = {} -- warn model ที่หาไม่เจอครั้งเดียวพอ
local selection: BuildSelection = {}
local orderNpcId: string? = nil -- ลูกค้าที่กำลังรอเครื่อง (ได้จาก DialogueShow)
local lastOrderNpcId: string? = nil -- ลูกค้าคนล่าสุดที่รับออเดอร์ไปแล้ว (ส่งเครื่องแล้วก็ยังจำไว้)
local submitRemote: RemoteEvent? = nil

local currentCategory: Category = "Case"
local cards: { [string]: GuiObject } = {} -- id → การ์ดของหมวดที่แสดงอยู่
local hoveredPart: AnyPart? = nil
local hintVersion: number = 0 -- กันข้อความเตือนเก่ามาเขียนทับข้อความใหม่

type Drag = {
	part: AnyPart,
	fromTable: boolean, -- ลาก model ที่วางอยู่แล้วออกจากช่อง (ไม่ใช่ลากจากการ์ด)
	startPosition: Vector2,
	started: boolean, -- เลยระยะ DRAG_START_PIXELS แล้ว
	ghost: Model?,
	highlight: Highlight?,
	marker: BasePart?, -- กรอบเขียวตรงจุดที่วางได้
	centerOffset: Vector3, -- กลางกล่องของ model เทียบกับ pivot (ใช้วัดระยะ snap และให้ ghost อยู่ใต้เคอร์เซอร์)
	snapped: boolean,
}
local drag: Drag? = nil
local tableModel: Instance? = nil
local dragRayParams = RaycastParams.new()
dragRayParams.FilterType = Enum.RaycastFilterType.Include

-- ===== หา UI =====

local function findStatBox(stats: Instance, name: string): StatBox?
	local label = SafeFind.path(stats, `{name}.Label`, "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local value = SafeFind.path(stats, `{name}.Value`, "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local unit = SafeFind.path(stats, `{name}.Unit`, "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	if label == nil or value == nil or unit == nil then
		return nil
	end
	return { label = label, value = value, unit = unit }
end

local function loadUi(gui: Instance): Ui?
	local root = SafeFind.path(gui, ROOT_NAME, "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	if root == nil then
		return nil
	end

	local tabs: { [Category]: GuiButton } = {}
	for _, category in Enums.CategoryList do
		local tab = SafeFind.path(root, `Dock.Hardware.Tabs.{TAB_PREFIX}{category}`, "GuiButton", CHILD_TIMEOUT) :: GuiButton?
		if tab ~= nil then
			tabs[category] = tab
		end
	end

	local spent = SafeFind.path(root, "Dock.BalanceBox.Spent", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local typeTitle = SafeFind.path(root, "Dock.Models.TypeTitle", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local hint = SafeFind.path(root, "Dock.Models.Hint", "TextLabel", CHILD_TIMEOUT) :: TextLabel? -- ไม่มีก็แค่ไม่มีคำแนะนำ
	local list = SafeFind.path(root, "Dock.Models.List", "ScrollingFrame", CHILD_TIMEOUT) :: ScrollingFrame?
	local template = SafeFind.path(root, `Dock.Models.List.{TEMPLATE_NAME}`, "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	local stats = SafeFind.path(root, "Dock.Stats", "GuiObject", CHILD_TIMEOUT)
	local submit = SafeFind.path(root, "Submit", "GuiButton", CHILD_TIMEOUT) :: GuiButton?
	local submitLabel = SafeFind.path(root, "Submit.Label", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local close = SafeFind.path(root, "CloseTable", "GuiButton", CHILD_TIMEOUT) :: GuiButton?
	if spent == nil or typeTitle == nil or list == nil or template == nil or stats == nil
		or submit == nil or submitLabel == nil or close == nil then
		return nil
	end

	local statTitle = SafeFind.path(stats, "StatTitle", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local statName = SafeFind.path(stats, "StatName", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local buildDraw = SafeFind.path(stats, "BuildDraw", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local partsCount = SafeFind.path(stats, "CpuTemp", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local perf = findStatBox(stats, "Perf")
	local power = findStatBox(stats, "Power")
	local tier = findStatBox(stats, "Heat")
	if statTitle == nil or statName == nil or buildDraw == nil or partsCount == nil
		or perf == nil or power == nil or tier == nil then
		return nil
	end

	return {
		root = root,
		spent = spent,
		tabs = tabs,
		typeTitle = typeTitle,
		hint = hint,
		list = list,
		template = template,
		statTitle = statTitle,
		statName = statName,
		perf = perf,
		power = power,
		tier = tier,
		buildDraw = buildDraw,
		partsCount = partsCount,
		submit = submit,
		submitLabel = submitLabel,
		close = close,
	}
end

-- ===== ข้อความ =====

local function sizeText(sizeGB: number): string
	if sizeGB >= 1000 then
		return `{sizeGB / 1000}TB`
	end
	return `{sizeGB}GB`
end

-- สเปกสั้นๆ บนการ์ด แยกตามหมวด
local function specText(part: AnyPart): string
	if part.category == "CPU" then
		local cpu = part :: Types.CPU
		return `{cpu.cores}C / {cpu.threads}T · {cpu.socket}`
	elseif part.category == "Mainboard" then
		local board = part :: Types.Mainboard
		return `{board.socket} · {board.ramType} · {board.formFactor}`
	elseif part.category == "RAM" then
		local ram = part :: Types.RAM
		return `{ram.ramType} {ram.sizeGB}GB · {ram.speedMHz} MHz`
	elseif part.category == "GPU" then
		local gpu = part :: Types.GPU
		return `{gpu.vramGB}GB VRAM · {gpu.watt}W`
	elseif part.category == "Storage" then
		local storage = part :: Types.Storage
		local kind = if storage.storageKind == "SATA_SSD" then "SATA SSD" else storage.storageKind
		return `{kind} {sizeText(storage.sizeGB)}`
	elseif part.category == "PSU" then
		local psu = part :: Types.PSU
		return `{psu.wattOutput}W · {psu.efficiency}`
	end
	local case = part :: Types.Case
	return `{table.concat(case.supportedFormFactors, "/")} · GPU ≤{case.maxGpuLengthMM}mm`
end

-- ป้าย Tag บนการ์ด: Storage บอกชนิด (ผู้เล่นแยก SSD / HDD ได้) หมวดอื่นบอก tier
local function tagText(part: AnyPart): string
	if part.category == "Storage" then
		local kind = (part :: Types.Storage).storageKind
		return if kind == "NVMe" then "NVMe SSD" elseif kind == "SATA_SSD" then "SATA SSD" else "HDD"
	end
	return `TIER {part.tier}`
end

local function selectedPart(category: Category): AnyPart?
	local id = selection[category]
	return if id ~= nil then Components.getById(id) else nil
end

-- ===== ความเข้ากันได้ =====

-- ปัญหาถ้าใส่รุ่นนี้กับของที่อยู่บนโต๊ะตอนนี้: (ใส่ไม่ลง, ไฟไม่พอ) nil = ไม่มีปัญหา
local function partIssues(part: AnyPart): (CompatibilityRules.Issue?, CompatibilityRules.Issue?)
	local issues = CompatibilityRules.checkPart(BuildRules.toBuild(selection), part)
	return CompatibilityRules.firstOf(issues, "Fit"), CompatibilityRules.firstOf(issues, "Power")
end

-- ===== ลำดับการประกอบ =====

-- หมวดแรกที่ต้องมีก่อนแต่ยังไม่มีบนโต๊ะ (nil = เลือกหมวดนี้ได้แล้ว)
local function missingBefore(category: Category): Category?
	local required = REQUIRES[category]
	if required == nil then
		return nil
	end
	for _, need in required do
		if selection[need] == nil then
			return need
		end
	end
	return nil
end

local function isUnlocked(category: Category): boolean
	return missingBefore(category) == nil
end

-- หมวดที่วางอยู่และต้องมี category นี้ก่อน (มีอย่างน้อย 1 = เอา category นี้ออกไม่ได้)
local function placedDependents(category: Category): { Category }
	local dependents: { Category } = {}
	for _, other in Enums.CategoryList do
		local required = REQUIRES[other]
		if selection[other] ~= nil and required ~= nil and table.find(required, category) ~= nil then
			table.insert(dependents, other)
		end
	end
	return dependents
end

-- ขั้นบังคับที่ยังไม่ได้ทำ (nil = มี Case กับ Mainboard ครบแล้ว)
local function nextRequired(): Category?
	if selection.Case == nil then
		return "Case"
	elseif selection.Mainboard == nil then
		return "Mainboard"
	end
	return nil
end

local function lockedMessage(category: Category): string
	return `Place a {missingBefore(category) or category} first`
end

-- ข้อความเตือนถ้ายังมีชิ้นที่ต้องวางหลัง category นี้อยู่ (nil = เอาออก/เปลี่ยนรุ่นได้)
local function dependentsMessage(category: Category): string?
	local dependents = placedDependents(category)
	if #dependents == 1 then
		return `Remove {dependents[1]} first`
	elseif #dependents > 1 then
		return `Remove {#dependents} parts on it first`
	end
	return nil
end

-- ===== คำแนะนำใน Models.Hint =====

local hintColor: Color3 = Color3.fromRGB(141, 141, 141) -- สีเดิมใน Studio จดไว้ตอน init

local function refreshHint(): ()
	local current = ui
	local label = if current ~= nil then current.hint else nil
	if label == nil then
		return
	end
	hintVersion += 1
	label.TextColor3 = hintColor
	-- ชี้การ์ดที่มีปัญหา = บอกเหตุผล / ไม่ได้ชี้ = ปัญหาของเครื่องบนโต๊ะ (ถ้ามี) หรือคำแนะนำปกติ
	local hovered = hoveredPart
	if hovered ~= nil then
		local fitIssue, powerIssue = partIssues(hovered)
		local issue = fitIssue or powerIssue
		if issue ~= nil then
			label.Text = issue.message
			label.TextColor3 = if fitIssue ~= nil then WARN_COLOR else LOW_COLOR
			return
		end
	end
	local buildIssue = BuildRules.issues(selection)[1]
	if buildIssue ~= nil then
		label.Text = buildIssue.message
		label.TextColor3 = if buildIssue.kind == "Fit" then WARN_COLOR else LOW_COLOR
	elseif not isUnlocked(currentCategory) then
		label.Text = lockedMessage(currentCategory)
	elseif CLICK_CATEGORIES[currentCategory] then
		label.Text = "Click a card to place it"
	else
		label.Text = "Drag a card into the case"
	end
end

-- ข้อความเตือนสีแดงค้าง HINT_FLASH_TIME วินาที แล้วกลับเป็นคำแนะนำปกติ
local function flashHint(message: string): ()
	local current = ui
	local label = if current ~= nil then current.hint else nil
	if label == nil then
		return
	end
	hintVersion += 1
	local version = hintVersion
	label.Text = message
	label.TextColor3 = WARN_COLOR
	task.delay(HINT_FLASH_TIME, function(): ()
		if hintVersion == version then
			refreshHint()
		end
	end)
end

-- ===== แผง STATS / ยอดรวม / ปุ่ม Submit =====

local function showStats(part: AnyPart?, title: string): ()
	local current = ui
	if current == nil then
		return
	end
	current.statTitle.Text = title
	current.tier.label.Text = "TIER"
	current.tier.unit.Text = `of {MAX_TIER}`
	if part == nil then
		current.statName.Text = "—"
		current.perf.value.Text = "—"
		current.power.value.Text = "—"
		current.power.unit.Text = "W draw"
		current.tier.value.Text = "—"
		return
	end
	current.statName.Text = part.name
	current.perf.value.Text = if part.perfScore > 0 then tostring(part.perfScore) else "—"
	if part.category == "PSU" then
		current.power.value.Text = tostring((part :: Types.PSU).wattOutput)
		current.power.unit.Text = "W output"
	else
		current.power.value.Text = tostring(part.watt)
		current.power.unit.Text = "W draw"
	end
	current.tier.value.Text = tostring(part.tier)
end

-- STATS แสดงรุ่นที่ชี้อยู่ ไม่ได้ชี้ = รุ่นที่เลือกไว้ของหมวดปัจจุบัน
local function refreshStats(): ()
	local hovered = hoveredPart
	if hovered ~= nil then
		showStats(hovered, "STATS")
	else
		showStats(selectedPart(currentCategory), "SELECTED")
	end
end

local function refreshTotals(): ()
	local current = ui
	if current == nil then
		return
	end
	local spent = 0
	for _, category in Enums.CategoryList do
		local part = selectedPart(category)
		if part ~= nil then
			spent += part.price
		end
	end
	local build = BuildRules.toBuild(selection)
	local draw = CompatibilityRules.totalWatt(build)
	local cb = callbacks
	if cb ~= nil then
		cb.onSpentChanged(spent)
	end

	local psu = selectedPart("PSU")
	local capacity = if psu ~= nil then (psu :: Types.PSU).wattOutput else nil
	local lowPower = capacity ~= nil and capacity < CompatibilityRules.requiredPsuWatt(draw, build.GPU)
	-- ไฟไม่พอ = วัตต์ของ PSU เป็นสีแดง (เทียบกับค่าที่ต้องใช้ ไม่ใช่ draw ตรงๆ ตัวเลขที่ต้องใช้อยู่ใน Hint)
	local capText = if capacity == nil
		then "no PSU"
		elseif lowPower then `<font color="{RED_HEX}">PSU {capacity}W</font>`
		else `{capacity}W`
	current.buildDraw.Text = `BUILD DRAW <font color="{WHITE_HEX}">{draw}W</font> / {capText}`

	local filled = BuildRules.countFilled(selection)
	current.partsCount.Text = `PARTS <font color="{WHITE_HEX}">{filled}/{BuildRules.requiredCount(selection)}</font>`
end

local function refreshSubmit(): ()
	local current = ui
	if current == nil then
		return
	end
	local filled = BuildRules.countFilled(selection)
	local issue = BuildRules.issues(selection)[1]
	local complete = BuildRules.isComplete(selection)
	local ready = orderNpcId ~= nil and complete and issue == nil
	current.submitLabel.Text = if orderNpcId == nil
		then "NO ORDER"
		elseif complete and issue ~= nil then (if issue.kind == "Power" then "CHECK PSU" else "PARTS DON'T FIT")
		else `SUBMIT ({filled}/{BuildRules.requiredCount(selection)})`
	-- Interactable = false: ButtonEffect ไม่ขยายและไม่มีเสียง
	current.submit.Interactable = ready
	current.submit.BackgroundColor3 = if ready then GREEN else GRAY
	current.submitLabel.TextColor3 = if ready then BLACK else WHITE
	local shadow = current.submit:FindFirstChildOfClass("UIShadow")
	if shadow ~= nil then
		shadow.Enabled = ready
	end
end

-- ===== model บนโต๊ะ =====

local function setSlotLabel(category: Category, visible: boolean): ()
	local slot = slots[category]
	local label = if slot ~= nil then slot:FindFirstChild(SLOT_LABEL_NAME) else nil
	if label ~= nil and label:IsA("SurfaceGui") then
		label.Enabled = visible
	end
end

-- ป้ายบนช่องแสดงเฉพาะหมวดที่ปลดล็อกแล้วและยังว่าง ผู้เล่นเห็นว่าขั้นต่อไปวางตรงไหน
local function refreshSlotLabels(): ()
	for _, category in Enums.CategoryList do
		setSlotLabel(category, placed[category] == nil and isUnlocked(category))
	end
end

local function removePlaced(category: Category): ()
	local unregister = placedClicks[category]
	if unregister ~= nil then
		placedClicks[category] = nil
		unregister()
	end
	local model = placed[category]
	if model ~= nil then
		placed[category] = nil
		model:Destroy()
	end
end

-- ชื่อ model ใน Model.Parts.<หมวด> ของรุ่นนี้ (หมวดละ 2-3 แบบ เลือกจากสเปก)
local function modelName(part: AnyPart): string
	if part.category == "Case" then
		return if table.find((part :: Types.Case).supportedFormFactors, "ATX") ~= nil then "Tower" else "Compact"
	elseif part.category == "Mainboard" then
		return if (part :: Types.Mainboard).formFactor == "ATX" then "ATX" else "mATX"
	elseif part.category == "CPU" then
		return if (part :: Types.CPU).socket == "LGA1700" then "Intel" else "AMD"
	elseif part.category == "RAM" then
		return (part :: Types.RAM).ramType
	elseif part.category == "GPU" then
		return if (part :: Types.GPU).lengthMM >= GPU_LONG_MM then "Long" else "Short"
	elseif part.category == "Storage" then
		return (part :: Types.Storage).storageKind
	end
	return if (part :: Types.PSU).wattOutput >= PSU_MODULAR_WATT then "Modular" else "Standard"
end

local function partTemplate(part: AnyPart): Model?
	local folder = partFolders[part.category]
	if folder == nil then
		return nil -- หาไม่เจอตั้งแต่ตอน init (warn ไปแล้ว)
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
		warn(`[AssembleController] ไม่มี Model {key} ใช้ model ตัวแรกในหมวดแทน`)
	end
	return folder:FindFirstChildWhichIsA("Model")
end

-- ตำแหน่ง Attachment ชื่อ name ใน model ที่วางอยู่ (nil = ยังไม่ได้วาง หรือ model ไม่มีจุดนี้)
local function snapIn(model: Model?, name: string): CFrame?
	if model == nil then
		return nil
	end
	local attachment = model:FindFirstChild(name, true)
	if attachment ~= nil and attachment:IsA("Attachment") then
		return attachment.WorldCFrame
	end
	local key = `{model.Name}.{name}`
	if not warnedModels[key] then
		warnedModels[key] = true
		warn(`[AssembleController] ไม่มี Attachment {name} ใน model {model.Name} วางชิ้นที่ต้องใช้จุดนี้ไม่ได้`)
	end
	return nil
end

-- จุดที่ pivot ของรุ่นนี้ต้องไปอยู่ตอนวาง (เคส = ผิวบนของช่อง Case / ชิ้นอื่น = Attachment ในเคสหรือบอร์ด)
local function snapTarget(part: AnyPart): CFrame?
	local category = part.category
	if category == "Case" then
		local slot = slots.Case
		if slot == nil then
			return nil
		end
		-- หมุนตามแกนโลก (ไม่ใช่ตามช่อง) เพื่อให้ด้านบนของเคสชี้ขึ้นจอเสมอ
		return CFrame.new(slot.Position + Vector3.new(0, slot.Size.Y / 2, 0))
	elseif category == "Mainboard" then
		return snapIn(placed.Case, "Snap_Mainboard")
	elseif category == "CPU" then
		return snapIn(placed.Mainboard, "Snap_CPU")
	elseif category == "RAM" then
		return snapIn(placed.Mainboard, "Snap_RAM1")
	elseif category == "GPU" then
		return snapIn(placed.Mainboard, "Snap_GPU")
	elseif category == "PSU" then
		return snapIn(placed.Case, "Snap_PSU")
	end
	local kind = (part :: Types.Storage).storageKind
	if kind == "NVMe" then
		return snapIn(placed.Mainboard, "Snap_M2")
	end
	return snapIn(placed.Case, if kind == "HDD" then "Snap_HDD" else "Snap_SSD")
end

-- สล็อต RAM ที่ใช้ได้บนบอร์ดที่วางอยู่
local function boardRamSlots(): number
	local board = selectedPart("Mainboard")
	return if board ~= nil then math.min((board :: Types.Mainboard).ramSlots, MAX_RAM_SLOTS) else MAX_RAM_SLOTS
end

-- สร้าง model ของรุ่นนี้ (pivot = จุดเสียบ) RAM = หลายแท่งตาม sticks เรียงตามสล็อตบนบอร์ด
-- RAM เกินจำนวนสล็อตวางเท่าที่ลง (ปกติไม่เกิด เพราะ CompatibilityRules ไม่ให้วางตั้งแต่แรก)
local function buildModel(part: AnyPart): Model?
	local template = partTemplate(part)
	if template == nil then
		return nil
	end
	if part.category ~= "RAM" then
		return template:Clone()
	end
	local group = Instance.new("Model")
	group.Name = template.Name
	local first = snapIn(placed.Mainboard, "Snap_RAM1")
	local count = math.min((part :: Types.RAM).sticks, boardRamSlots())
	for index = 1, math.max(count, 1) do
		local slot = snapIn(placed.Mainboard, `Snap_RAM{index}`)
		local stick = template:Clone()
		stick:PivotTo(if first ~= nil and slot ~= nil then first:ToObjectSpace(slot) else CFrame.identity)
		stick.Parent = group
	end
	group.WorldPivot = CFrame.identity
	return group
end

-- บอร์ด 2 สล็อต: ซ่อนสล็อต RAM ที่เกิน
local function fitRamSlots(board: Model, ramSlots: number): ()
	for index = ramSlots + 1, MAX_RAM_SLOTS do
		local slot = board:FindFirstChild(`RamSlot{index}`, true)
		if slot ~= nil and slot:IsA("BasePart") then
			slot.Transparency = 1
		end
	end
end

local onPlacedClicked: (category: Category) -> () -- ประกาศไว้ก่อน ตัวจริงอยู่ข้างล่าง

local function getPlacedFolder(): Instance
	local folder = placedFolder
	if folder ~= nil and folder.Parent ~= nil then
		return folder
	end
	local created = Instance.new("Folder")
	created.Name = PLACED_FOLDER_NAME
	created.Parent = workspace
	placedFolder = created
	-- ray ของการลากโดนทั้งโต๊ะและชิ้นที่วางแล้ว (วางลงบนเคส/บอร์ดได้)
	local filter: { Instance } = { created }
	if tableModel ~= nil then
		table.insert(filter, tableModel)
	end
	dragRayParams.FilterDescendantsInstances = filter
	return created
end

-- วาง model ของรุ่นที่เลือกไว้ของหมวดนี้ลงจุด snap
local function placeModel(category: Category): ()
	removePlaced(category)
	local part = selectedPart(category)
	if part == nil then
		return
	end
	local target = snapTarget(part)
	local model = if target ~= nil then buildModel(part) else nil
	if target == nil or model == nil then
		return -- warn ไปแล้ว (selection ยังอยู่ ส่งเครื่องได้ตามปกติ)
	end
	model:PivotTo(target)
	if category == "Mainboard" then
		fitRamSlots(model, boardRamSlots())
	end
	model.Parent = getPlacedFolder()
	placed[category] = model
	placedClicks[category] = InteractionService.register(model, function(): ()
		onPlacedClicked(category)
	end)
end

local function clearTable(): ()
	for _, category in Enums.CategoryList do
		removePlaced(category)
	end
	table.clear(selection)
end

-- ===== การ์ดรุ่น =====

-- ภาพบนการ์ดหมุนรอบตัว: หมุนกล้องพร้อมทิศแสงรอบ model แทนการหมุน model (ผลที่เห็นเหมือนกัน แต่ไม่ต้องขยับทุก part ทุกเฟรม)
type PreviewSpin = { viewport: ViewportFrame, camera: Camera, center: Vector3, distance: number, light: Vector3 }
local previews: { PreviewSpin } = {} -- ของการ์ดที่แสดงอยู่ ล้างพร้อม cards
local previewAngle: number = 0 -- radian ใช้ร่วมกันทุกการ์ด เปลี่ยนหมวดแล้วหมุนต่อจากเดิม
local previewConnection: RBXScriptConnection? = nil

local function aimPreview(spin: PreviewSpin): ()
	local rotation = CFrame.Angles(0, -previewAngle, 0)
	local direction = rotation * PREVIEW_DIRECTION
	spin.camera.CFrame = CFrame.lookAt(spin.center + direction * spin.distance, spin.center)
	spin.viewport.LightDirection = rotation * spin.light
end

-- ใส่ model ของหมวดลงใน ViewportFrame แล้วตั้งกล้องให้เห็นทั้งชิ้น
local function fillPreview(preview: Instance?, part: AnyPart): ()
	if preview == nil or not preview:IsA("ViewportFrame") then
		return
	end
	local template = partTemplate(part)
	if template == nil then
		return
	end
	local camera = preview:FindFirstChildOfClass("Camera")
	if camera == nil then
		camera = Instance.new("Camera")
		camera.Parent = preview
	end
	preview.CurrentCamera = camera

	local model = template:Clone()
	model:PivotTo(CFrame.new())
	model.Parent = preview
	local boxCFrame, boxSize = model:GetBoundingBox()
	local radius = boxSize.Magnitude / 2
	local distance = radius / math.tan(math.rad(camera.FieldOfView / 2))
	local spin: PreviewSpin = {
		viewport = preview,
		camera = camera,
		center = boxCFrame.Position,
		distance = distance,
		light = preview.LightDirection,
	}
	table.insert(previews, spin)
	aimPreview(spin)
end

local function updatePreviews(deltaTime: number): ()
	previewAngle = (previewAngle + deltaTime * 2 * math.pi / PREVIEW_SPIN_TIME) % (2 * math.pi)
	for _, spin in previews do
		aimPreview(spin)
	end
end

-- หมุนเฉพาะตอนหน้า Assemble เปิดอยู่
local function setPreviewsSpinning(enabled: boolean): ()
	local connection = previewConnection
	if enabled and connection == nil then
		previewConnection = RunService.Heartbeat:Connect(updatePreviews)
	elseif not enabled and connection ~= nil then
		previewConnection = nil
		connection:Disconnect()
	end
end

local function setCardSelected(card: GuiObject, selected: boolean): ()
	local stroke = card:FindFirstChildOfClass("UIStroke")
	if stroke == nil then
		stroke = Instance.new("UIStroke")
		stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		stroke.Color = GREEN
		stroke.Thickness = CARD_STROKE
		stroke.Parent = card
	end
	stroke.Enabled = selected

	local tag = card:FindFirstChild("Tag")
	local part = Components.getById(card.Name)
	if tag ~= nil and tag:IsA("TextLabel") and part ~= nil then
		local fitIssue, powerIssue = partIssues(part)
		if fitIssue ~= nil then
			tag.Text = "NO FIT"
			tag.BackgroundColor3 = WARN_COLOR
			tag.TextColor3 = WHITE
		elseif powerIssue ~= nil then
			tag.Text = "LOW PSU"
			tag.BackgroundColor3 = LOW_COLOR
			tag.TextColor3 = BLACK
		else
			tag.Text = if selected then "PICKED" else tagText(part)
			tag.BackgroundColor3 = if selected then GREEN else GRAY
			tag.TextColor3 = if selected then BLACK else WHITE
		end
	end
end

local function refreshCards(): ()
	for id, card in cards do
		setCardSelected(card, selection[currentCategory] == id)
	end
end

local refreshTabs: () -> () -- ประกาศไว้ก่อน ตัวจริงอยู่ข้างล่าง

local function refreshAll(): ()
	refreshCards()
	refreshStats()
	refreshTotals()
	refreshSubmit()
	refreshSlotLabels()
	refreshHint()
	refreshTabs()
end

local showCategory: (category: Category) -> () -- ประกาศไว้ก่อน ตัวจริงอยู่ข้างล่าง

-- เอาหมวดนี้ออกจากโต๊ะ ไม่ได้ถ้ายังมีชิ้นที่ต้องวางหลังมันอยู่ (คืน false พร้อมข้อความเตือน)
local function tryRemove(category: Category): boolean
	local message = dependentsMessage(category)
	if message ~= nil then
		flashHint(message)
		return false
	end
	selection[category] = nil
	removePlaced(category)
	return true
end

-- วางรุ่น id ของหมวดนี้ (เปลี่ยนรุ่นได้ถ้าไม่มีชิ้นที่ต้องวางหลังมัน ผู้เรียกตรวจไว้แล้ว)
local function place(category: Category, id: string): ()
	selection[category] = id
	placeModel(category)
end

-- คลิกการ์ด: เลือกรุ่นนี้ / คลิกรุ่นที่เลือกอยู่ซ้ำ = เอาออกจากโต๊ะ
-- วางขั้นบังคับ (Case / Mainboard) เสร็จแล้วพาไปแท็บขั้นถัดไปให้เอง
local function toggle(category: Category, id: string): ()
	if not isUnlocked(category) then
		flashHint(lockedMessage(category))
		return
	end
	if selection[category] == id then
		if tryRemove(category) then
			refreshAll()
		end
		return
	end
	-- เปลี่ยนรุ่น Case / Mainboard ต้องถอดชิ้นที่อยู่บนมันออกให้หมดก่อน
	local blocked = if selection[category] ~= nil then dependentsMessage(category) else nil
	if blocked ~= nil then
		flashHint(blocked)
		return
	end
	local part = Components.getById(id)
	local fitIssue = if part ~= nil then partIssues(part) else nil
	if fitIssue ~= nil then
		flashHint(fitIssue.message)
		return
	end
	place(category, id)
	refreshAll()
	if CLICK_CATEGORIES[category] then
		-- ขั้นบังคับที่ยังขาด หรือครบแล้วไปหมวดแรกที่ยังว่าง (ตามลำดับแท็บ)
		local nextCategory = nextRequired()
		if nextCategory == nil then
			for _, other in Enums.CategoryList do
				if selection[other] == nil then
					nextCategory = other
					break
				end
			end
		end
		if nextCategory ~= nil and nextCategory ~= currentCategory then
			showCategory(nextCategory)
		end
	end
end

-- ===== ลากวาง (หมวดที่ไม่อยู่ใน CLICK_CATEGORIES) =====

local dragEndedClock: number = -math.huge -- เวลาที่ลากเสร็จล่าสุด กัน Activated ของการ์ดที่ตามมาหลังปล่อย

local function setCameraLook(enabled: boolean): ()
	local cb = callbacks
	if cb ~= nil then
		cb.setCameraLook(enabled)
	end
end

-- model โปร่งแสงที่ลอยตามเคอร์เซอร์ ray ทะลุได้ (ไม่บังการคลิกและการหาตำแหน่งบนโต๊ะ)
local function makeGhost(part: AnyPart): (Model?, Highlight?)
	local ghost = buildModel(part)
	if ghost == nil then
		return nil, nil
	end
	for _, descendant in ghost:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.Transparency = math.max(descendant.Transparency, GHOST_TRANSPARENCY)
		end
	end
	local highlight = Instance.new("Highlight")
	highlight.FillColor = GREEN
	highlight.FillTransparency = 1
	highlight.OutlineColor = WHITE
	highlight.Parent = ghost
	return ghost, highlight
end

-- กรอบเขียวบนจุดที่รุ่นนี้วางได้ ขนาดเท่าก้นของ model (ray ทะลุได้)
local function makeMarker(target: CFrame, centerOffset: Vector3, size: Vector3): BasePart
	local marker = Instance.new("Part")
	marker.Name = "AssembleSnapMarker"
	marker.Anchored = true
	marker.CanCollide = false
	marker.CanTouch = false
	marker.CanQuery = false
	marker.CastShadow = false
	marker.Material = Enum.Material.Neon
	marker.Color = GREEN
	marker.Transparency = MARKER_TRANSPARENCY
	marker.Size = Vector3.new(size.X, MARKER_THICKNESS, size.Z)
	marker.CFrame = target * CFrame.new(centerOffset.X, MARKER_THICKNESS, centerOffset.Z)
	marker.Parent = workspace
	return marker
end

-- ทุกเฟรมระหว่างกดค้าง: เลยระยะเริ่มแล้วสร้าง ghost, ยิง ray ลงโต๊ะ, ใกล้ช่องพอ = ดูดเข้าช่อง
local function updateDrag(_deltaTime: number): ()
	local current = drag
	if current == nil then
		return
	end
	local mouse = UserInputService:GetMouseLocation()
	local category = current.part.category

	if not current.started then
		if (mouse - current.startPosition).Magnitude < DRAG_START_PIXELS then
			return
		end
		current.started = true
		if current.fromTable then
			removePlaced(category) -- หยิบออกจากช่อง (selection ยังอยู่จนกว่าจะปล่อย)
			refreshSlotLabels()
		end
		current.ghost, current.highlight = makeGhost(current.part)
		local ghost = current.ghost
		if ghost ~= nil then
			local boxCFrame, boxSize = ghost:GetBoundingBox() -- ghost ยังอยู่ที่ identity = pivot
			current.centerOffset = boxCFrame.Position
			local target = snapTarget(current.part)
			if target ~= nil then
				current.marker = makeMarker(target, boxCFrame.Position, boxSize)
			end
		end
		setCameraLook(false)
	end

	local ghost = current.ghost
	local camera = workspace.CurrentCamera
	if ghost == nil or camera == nil then
		return
	end
	local ray = camera:ViewportPointToRay(mouse.X, mouse.Y)
	local result = workspace:Raycast(ray.Origin, ray.Direction * 100, dragRayParams)
	if result == nil then
		ghost.Parent = nil -- ชี้นอกโต๊ะ (หรือบนแผง Dock) ซ่อน ghost
		current.snapped = false
		return
	end

	-- วัดจากกลางชิ้นตอนอยู่ที่จุด snap ถึงจุดที่ชี้ (ชิ้นยาวอย่าง GPU จุดเสียบอยู่ปลาย ไม่ใช่กลาง)
	local target = snapTarget(current.part)
	local center = current.centerOffset
	local snapped = false
	if target ~= nil then
		local offset = result.Position - target:PointToWorldSpace(center)
		snapped = Vector3.new(offset.X, 0, offset.Z).Magnitude <= SNAP_RADIUS
	end
	if snapped and target ~= nil then
		ghost:PivotTo(target)
	else
		-- ลอยเหนือจุดที่ชี้ กลางชิ้นอยู่ใต้เคอร์เซอร์
		local rotation = if target ~= nil then target.Rotation else CFrame.identity
		local position = result.Position + Vector3.new(0, GHOST_LIFT, 0) - rotation:VectorToWorldSpace(Vector3.new(center.X, 0, center.Z))
		ghost:PivotTo(rotation + position)
	end
	current.snapped = snapped
	local highlight = current.highlight
	if highlight ~= nil then
		highlight.OutlineColor = if snapped then GREEN else WHITE
		highlight.FillTransparency = if snapped then 0.6 else 1
	end
	ghost.Parent = workspace
end

local function stopDrag(): Drag?
	local current = drag
	if current == nil then
		return nil
	end
	drag = nil
	RunService:UnbindFromRenderStep(DRAG_BIND_NAME)
	if current.ghost ~= nil then
		current.ghost:Destroy()
	end
	if current.marker ~= nil then
		current.marker:Destroy()
	end
	return current
end

-- เริ่มกดค้าง (ยังไม่นับเป็นการลากจนกว่าเคอร์เซอร์จะเลื่อนเกิน DRAG_START_PIXELS)
local function beginDrag(part: AnyPart, fromTable: boolean): ()
	if drag ~= nil or not shown or CLICK_CATEGORIES[part.category] or not isUnlocked(part.category) then
		return
	end
	-- ใส่กับของบนโต๊ะไม่ได้ = ลากไม่ขึ้น บอกเหตุผลแทน (ชิ้นที่วางอยู่แล้วลากออกได้เสมอ)
	local fitIssue = if fromTable then nil else (partIssues(part))
	if fitIssue ~= nil then
		flashHint(fitIssue.message)
		return
	end
	drag = {
		part = part,
		fromTable = fromTable,
		startPosition = UserInputService:GetMouseLocation(),
		started = false,
		ghost = nil,
		highlight = nil,
		marker = nil,
		centerOffset = Vector3.zero,
		snapped = false,
	}
	-- หลังกล้องอัปเดตแล้ว (CameraController = Camera + 1, InteractionService = Camera + 2)
	RunService:BindToRenderStep(DRAG_BIND_NAME, Enum.RenderPriority.Camera.Value + 3, updateDrag)
end

-- ปล่อยเมาส์: เข้าช่อง = วาง / ไม่เข้าช่อง = ยกเลิก (ถ้าหยิบมาจากโต๊ะ = เอาออก)
local function endDrag(): ()
	local finished = stopDrag()
	if finished == nil or not finished.started then
		return -- ไม่ได้ลากจริง เป็นคลิกธรรมดา (การ์ดจัดการผ่าน Activated)
	end
	dragEndedClock = os.clock()
	setCameraLook(shown)

	local category = finished.part.category
	if finished.snapped then
		place(category, finished.part.id)
	elseif finished.fromTable then
		selection[category] = nil -- หมวดที่ลากได้ไม่มีชิ้นไหนต้องวางหลังมัน เอาออกได้เลย
	end
	refreshAll()
end

-- ยกเลิกกลางทาง (ออกจากหน้า Assemble / ส่งเครื่อง) ชิ้นที่หยิบจากโต๊ะกลับเข้าช่องเดิม
local function cancelDrag(): ()
	local cancelled = stopDrag()
	if cancelled ~= nil and cancelled.started and cancelled.fromTable then
		placeModel(cancelled.part.category)
		refreshSlotLabels()
	end
end

local function onInputEnded(input: InputObject, _gameProcessedEvent: boolean): ()
	-- ไม่สน gameProcessedEvent: ปล่อยบน UI ก็ต้องจบการลาก
	local inputType = input.UserInputType
	if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
		endDrag()
	end
end

local function setText(card: GuiObject, name: string, text: string): ()
	local label = card:FindFirstChild(name)
	if label ~= nil and label:IsA("TextLabel") then
		label.Text = text
	end
end

local function makeCard(current: Ui, part: AnyPart, order: number): ()
	local card = current.template:Clone()
	card.Name = part.id
	card.LayoutOrder = order
	card.Visible = true
	setText(card, "ModelName", part.name)
	setText(card, "Spec", specText(part))
	setText(card, "Price", Format.number(part.price))
	fillPreview(card:FindFirstChild("Preview"), part)

	local selectButton = card:FindFirstChild("Select")
	if selectButton ~= nil and selectButton:IsA("GuiButton") then
		local dragged = not CLICK_CATEGORIES[part.category]
		selectButton.Activated:Connect(function(): ()
			if not dragged then
				toggle(part.category, part.id)
			elseif os.clock() - dragEndedClock < 0.2 then
				return -- เพิ่งลากเสร็จแล้วปล่อยบนการ์ด ไม่นับเป็นคลิก
			elseif selection[part.category] == part.id then
				toggle(part.category, part.id) -- คลิกรุ่นที่วางอยู่ซ้ำ = เอาออก
			elseif partIssues(part) == nil then -- ใส่ไม่ได้ = beginDrag บอกเหตุผลไปแล้ว
				flashHint("Drag the card onto the table")
			end
		end)
		if dragged then
			selectButton.InputBegan:Connect(function(input: InputObject): ()
				local inputType = input.UserInputType
				if inputType == Enum.UserInputType.MouseButton1 or inputType == Enum.UserInputType.Touch then
					beginDrag(part, false)
				end
			end)
		end
		selectButton.MouseEnter:Connect(function(): ()
			hoveredPart = part
			refreshStats()
			refreshHint()
		end)
		selectButton.MouseLeave:Connect(function(): ()
			if hoveredPart == part then
				hoveredPart = nil
				refreshStats()
				refreshHint()
			end
		end)
	else
		warn(`[AssembleController] ไม่มีปุ่ม Select ใน {current.template:GetFullName()} การ์ดคลิกไม่ได้`)
	end

	card.Parent = current.list
	cards[part.id] = card
end

-- แท็บที่ยังล็อก: ตัวหนังสือเทา (ยังกดได้ แต่จะขึ้นข้อความบอกว่าต้องวางอะไรก่อน)
local function setTabSelected(tab: GuiButton, selected: boolean, locked: boolean): ()
	tab.BackgroundColor3 = if selected then GREEN else INNER
	local label = tab:FindFirstChild("Label")
	if label ~= nil and label:IsA("TextLabel") then
		label.TextColor3 = if selected then BLACK elseif locked then hintColor else WHITE
	end
	local shadow = tab:FindFirstChildOfClass("UIShadow")
	if shadow == nil then
		shadow = Instance.new("UIShadow")
		shadow.Color = GREEN_SHADOW
		shadow.Transparency = 0
		shadow.BlurRadius = UDim.new(0, 0)
		shadow.Offset = UDim2.fromOffset(0, TAB_SHADOW_OFFSET)
		shadow.Parent = tab
	end
	shadow.Enabled = selected
end

function refreshTabs(): ()
	local current = ui
	if current == nil then
		return
	end
	for tabCategory, tab in current.tabs do
		setTabSelected(tab, tabCategory == currentCategory, not isUnlocked(tabCategory))
	end
end

-- เปลี่ยนหมวด: ไฮไลต์แท็บ แล้วสร้างการ์ดของหมวดนั้นใหม่ทั้งหมด
function showCategory(category: Category): ()
	local current = ui
	if current == nil then
		return
	end
	currentCategory = category
	hoveredPart = nil
	current.typeTitle.Text = category

	for _, card in cards do
		card:Destroy()
	end
	table.clear(cards)
	table.clear(previews)
	for index, part in Components.getByCategory(category) do
		makeCard(current, part, index)
	end
	current.list.CanvasPosition = Vector2.zero
	refreshAll()
end

-- ผู้เล่นขอเปลี่ยนหมวด (แท็บ / คลิกช่องบนโต๊ะ) หมวดที่ยังล็อกไม่เปลี่ยน แค่เตือน
local function requestCategory(category: Category): boolean
	if not isUnlocked(category) then
		flashHint(lockedMessage(category))
		return false
	end
	if category ~= currentCategory then
		showCategory(category)
	end
	return true
end

-- คลิกชิ้นที่วางอยู่: หน้า Assemble = ไปแท็บหมวดนั้น (หมวดที่ลากได้ กดค้างแล้วลากออกได้)
-- หน้าอื่น = เปิดโต๊ะ (ชิ้นบนโต๊ะบังช่องและตัวโต๊ะอยู่)
function onPlacedClicked(category: Category): ()
	if not shown then
		local cb = callbacks
		if cb ~= nil then
			cb.onOpenTable()
		end
		return
	end
	if requestCategory(category) then
		local part = selectedPart(category)
		if part ~= nil then
			beginDrag(part, true)
		end
	end
end

-- ลบการ์ดตัวอย่างที่วางไว้ใน Studio เหลือ template ตัวเดียว (ซ่อนไว้)
local function prepareList(current: Ui): ()
	for _, child in current.list:GetChildren() do
		if child:IsA("GuiObject") and child ~= current.template then
			child:Destroy()
		end
	end
	current.template.Visible = false
end

-- ===== ส่งเครื่อง =====

local function submit(): ()
	local npcId = orderNpcId
	local remote = submitRemote
	if npcId == nil or remote == nil or not BuildRules.isComplete(selection) or #BuildRules.issues(selection) > 0 then
		return
	end
	cancelDrag()
	remote:FireServer(npcId, table.clone(selection))
	orderNpcId = nil
	clearTable()
	showCategory("Case") -- โต๊ะว่างแล้ว เริ่มขั้นแรกใหม่
	local cb = callbacks
	if cb ~= nil then
		cb.onSubmitted()
	end
end

-- ===== instance ใน Workspace / ReplicatedStorage =====

local function loadSlots(): ()
	local folder = SafeFind.path(workspace, SLOTS_PATH)
	if folder == nil then
		return
	end
	-- ray ของการลากโดนแค่โต๊ะกับชิ้นที่วางอยู่ ไม่โดนของอื่นในห้อง
	tableModel = folder.Parent
	if tableModel ~= nil then
		local filter: { Instance } = { tableModel }
		if placedFolder ~= nil then
			table.insert(filter, placedFolder)
		end
		dragRayParams.FilterDescendantsInstances = filter
	end
	-- เหลือช่องเดียว (Case) ชิ้นอื่นวางลงจุดในเคส/บอร์ด
	local slot = SafeFind.path(folder, "Case", "BasePart", CHILD_TIMEOUT) :: BasePart?
	if slot ~= nil then
		slots.Case = slot
		InteractionService.register(slot, function(): ()
			if shown then
				requestCategory("Case")
			else
				local cb = callbacks
				if cb ~= nil then
					cb.onOpenTable()
				end
			end
		end)
	end
	refreshSlotLabels()
end

local function loadPartFolders(): ()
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
	-- การ์ดที่สร้างไปก่อนโหลด model เสร็จยังไม่มีภาพ สร้างหมวดปัจจุบันใหม่ให้มีภาพ
	if ui ~= nil then
		showCategory(currentCategory)
	end
end

-- ลูกค้าใหม่มาถึงเคาน์เตอร์ (DialogueShow) = มีคำสั่งเครื่องใหม่ เครื่องบนโต๊ะที่ค้างอยู่ยังใช้ต่อได้
local function listenOrders(): ()
	local dialogueShow = SafeFind.path(ReplicatedStorage, "Remotes.DialogueShow", "RemoteEvent") :: RemoteEvent?
	submitRemote = SafeFind.path(ReplicatedStorage, "Remotes.SubmitBuild", "RemoteEvent") :: RemoteEvent?
	if dialogueShow == nil then
		return
	end
	dialogueShow.OnClientEvent:Connect(function(payload: any): ()
		-- ลูกค้าคนเดิมคุยรอบสอง = บทสนทนาส่งมอบเครื่อง ไม่ใช่ออเดอร์ใหม่
		if typeof(payload) == "table" and typeof(payload.npcId) == "string" and payload.npcId ~= lastOrderNpcId then
			lastOrderNpcId = payload.npcId
			orderNpcId = payload.npcId
			refreshSubmit()
		end
	end)
end

-- ===== API =====

-- แสดง/ซ่อนหน้า Assemble (UIController เรียกตามตาราง SCREENS)
function AssembleController.setShown(value: boolean, instant: boolean?): ()
	shown = value
	local current = ui
	if current == nil then
		return
	end
	setPreviewsSpinning(value)
	if value then
		-- หมวดที่เปิดค้างไว้ถูกล็อก (เช่น โต๊ะเพิ่งถูกเคลียร์) พาไปขั้นที่ต้องทำ
		if not isUnlocked(currentCategory) then
			showCategory(nextRequired() or "Case")
		else
			refreshAll()
		end
		UIAnimator.slideIn(current.root, EDGE, instant)
	else
		cancelDrag()
		hoveredPart = nil
		UIAnimator.slideOut(current.root, EDGE, instant)
	end
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController (ผ่าน task.spawn เพราะ SafeFind อาจรอ)
	gui = PlayerGui.GUI (nil = หาไม่เจอ warn ไปแล้ว)
]]
function AssembleController.init(gui: Instance?, cb: Callbacks): ()
	if initialized or gui == nil then
		return
	end
	initialized = true
	callbacks = cb

	-- ช่องบนโต๊ะกับคำสั่งลูกค้าต้องทำงานแม้ UI จะหาไม่เจอ (คลิกโต๊ะยังพาเข้าหน้า Assemble ได้)
	task.spawn(listenOrders)
	task.spawn(loadSlots)

	local loaded = loadUi(gui)
	if loaded == nil then
		warn(`[AssembleController] GUI.{ROOT_NAME} ไม่ครบ หน้า Assemble จะไม่มี UI (ดูชื่อที่ต้องมีในหัวไฟล์)`)
		return
	end
	ui = loaded
	loaded.root.Visible = false
	loaded.spent.Visible = false -- ค่าชิ้นส่วนหักจากงบลูกค้า ไม่ใช่เงินร้านในกล่องนี้ (ดู BudgetController)
	if loaded.hint ~= nil then
		hintColor = loaded.hint.TextColor3
	end
	prepareList(loaded)
	for category, tab in loaded.tabs do
		tab.Activated:Connect(function(): ()
			requestCategory(category)
		end)
	end
	UserInputService.InputEnded:Connect(onInputEnded)
	loaded.close.Activated:Connect(cb.onBack)
	loaded.submit.Activated:Connect(submit)
	showCategory(currentCategory)
	if shown then
		AssembleController.setShown(true, true) -- เข้าหน้า Assemble ก่อน init เสร็จ
	end

	task.spawn(loadPartFolders)
end

return table.freeze(AssembleController)
