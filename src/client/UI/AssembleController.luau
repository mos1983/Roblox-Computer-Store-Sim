--!strict
--[[
	AssembleController.luau — หน้า Assemble (โต๊ะประกอบ) ใช้ UI จริง GUI.AssembleDock
	ลำดับการประกอบ (ล็อกไว้ ข้ามขั้นไม่ได้):
		1. Case       คลิกการ์ด → วางบนช่อง Case
		2. Mainboard  ปลดล็อกเมื่อมี Case แล้ว คลิกการ์ด → วางบนช่อง Mainboard
		3. หมวดที่เหลือ (CPU / RAM / GPU / Storage / PSU) ปลดล็อกเมื่อมีทั้ง Case และ Mainboard
		   กดค้างที่การ์ดแล้วลากไปบนโต๊ะ เข้าใกล้ช่องของหมวดนั้นจะดูดเข้าช่อง (snap) ปล่อย = วาง
		   ปล่อยนอกช่อง = ยกเลิก / ลาก model ที่วางแล้วออกจากช่อง = เอาออก
	เปลี่ยนรุ่น Case / Mainboard ได้ตลอด (ชิ้นอื่นอยู่ที่เดิม Compatibility ตรวจทีหลัง)
	แต่เอาออกไม่ได้ถ้ายังมีชิ้นที่ต้องวางหลังมันอยู่บนโต๊ะ (ต้องเอาชิ้นพวกนั้นออกก่อน เหมือนประกอบจริง)
	คลิกการ์ดที่เลือกอยู่ซ้ำ = เอาออกจากโต๊ะ / คลิกช่องบนโต๊ะ = สลับไปแท็บหมวดนั้น
	ครบ 7 หมวดแล้วกด Submit → ส่ง Remotes.SubmitBuild (npcId, BuildSelection) → server ตรวจซ้ำแล้วลูกค้าเดินออก

	instance ที่ใช้ (อยู่ในไฟล์ place ไม่อยู่ใน git)
		Workspace.Workshop.Furnitures.Assemble Table.Slots.<หมวด>  Part ล่องหน 1 ชิ้นต่อหมวด
			<หมวด>.Label  SurfaceGui ชื่อหมวดบนช่อง ซ่อนตอนมีชิ้นส่วนวางอยู่
		ReplicatedStorage.Model.Parts.<หมวด>  Folder มี Model 1 ตัว (ตัวแรกที่เจอ) ใช้กับทุกรุ่นในหมวด
			(ใช้ทั้งวางบนโต๊ะและแสดงใน ViewportFrame ของการ์ด)
		ReplicatedStorage.Remotes.DialogueShow  รับ npcId ของลูกค้าที่กำลังสั่งเครื่อง
		ReplicatedStorage.Remotes.SubmitBuild   ส่งเครื่องที่ประกอบ

	ชื่อที่ต้องมีใน GUI.AssembleDock (หาไม่เจอ = warn แล้วหน้า Assemble ไม่มี UI แต่เกมไม่พัง)
		Dock.Models.Hint                            TextLabel  คำแนะนำขั้นปัจจุบัน / ข้อความเตือนตอนทำผิดลำดับ
		Dock.BalanceBox.Spent                       TextLabel  ผลรวมราคาชิ้นส่วนบนโต๊ะ (ยอดเงินคุมโดย BalanceController)
		Dock.Hardware.Tabs.Tab_<หมวด>               GuiButton ×7 มี Label (TextLabel) ข้างใน
		Dock.Models.TypeTitle                       TextLabel  ชื่อหมวดที่เลือก
		Dock.Models.List                            ScrollingFrame + UIGridLayout
			Card1                                   template ซ่อนไว้ clone เป็นการ์ดทุกรุ่น (Card อื่นใน Studio เป็นตัวอย่าง ถูกลบตอนเริ่ม)
				Preview (ViewportFrame) / ModelName / Spec / Price / Tag (TextLabel) / Select (GuiButton ทับเต็มการ์ด)
		Dock.Stats.StatTitle / StatName / BuildDraw / CpuTemp (RichText)
		Dock.Stats.Perf|Power|Heat .Label .Value .Unit  (กล่อง Heat แสดง TIER เพราะแคตตาล็อกไม่มีข้อมูลความร้อน)
		Submit (GuiButton มี Label) / CloseTable (GuiButton)

	ยังไม่ทำ: ตรวจ Compatibility (tag FITS / NO FIT), ปุ่ม Guidebook / Settings, กล่อง PC Case ตรงกลางจอ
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
local SNAP_RADIUS: number = 1.8 -- stud ระยะแนวราบจากกลางช่องที่ดูดเข้าช่อง
local GHOST_LIFT: number = 0.4 -- stud ยก model ลอยเหนือโต๊ะตอนยังไม่เข้าช่อง
local GHOST_TRANSPARENCY: number = 0.35
local DRAG_BIND_NAME: string = "AssembleDrag"
local HINT_FLASH_TIME: number = 2 -- วินาทีที่ข้อความเตือนค้างก่อนกลับเป็นคำแนะนำปกติ
local HINT_COLOR: Color3 = Color3.fromRGB(141, 141, 141)
local WARN_COLOR: Color3 = Color3.fromRGB(226, 72, 61) -- e2483d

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

local AssembleController = {}

local initialized: boolean = false
local ui: Ui? = nil
local callbacks: Callbacks? = nil
local shown: boolean = false

local slots: { [Category]: BasePart } = {}
local partFolders: { [Category]: Instance } = {}
local placed: { [Category]: Model } = {}
local selection: BuildSelection = {}
local orderNpcId: string? = nil -- ลูกค้าที่กำลังรอเครื่อง (ได้จาก DialogueShow)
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

local function selectedPart(category: Category): AnyPart?
	local id = selection[category]
	return if id ~= nil then Components.getById(id) else nil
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
	if not isUnlocked(currentCategory) then
		label.Text = lockedMessage(currentCategory)
	elseif CLICK_CATEGORIES[currentCategory] then
		label.Text = "Click a card to place it"
	else
		label.Text = "Drag a card onto its slot"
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
	local draw = 0
	for _, category in Enums.CategoryList do
		local part = selectedPart(category)
		if part ~= nil then
			spent += part.price
			if part.category ~= "PSU" then
				draw += part.watt
			end
		end
	end
	current.spent.Text = `−{Format.number(spent)}`

	local psu = selectedPart("PSU")
	local capacity = if psu ~= nil then (psu :: Types.PSU).wattOutput else nil
	local drawColor = if capacity ~= nil and draw > capacity then RED_HEX else WHITE_HEX
	local capText = if capacity ~= nil then `{capacity}W` else "no PSU"
	current.buildDraw.Text = `BUILD DRAW <font color="{drawColor}">{draw}W</font> / {capText}`

	local filled = BuildRules.countFilled(selection)
	current.partsCount.Text = `PARTS <font color="{WHITE_HEX}">{filled}/{BuildRules.REQUIRED_COUNT}</font>`
end

local function refreshSubmit(): ()
	local current = ui
	if current == nil then
		return
	end
	local filled = BuildRules.countFilled(selection)
	local ready = orderNpcId ~= nil and filled == BuildRules.REQUIRED_COUNT
	current.submitLabel.Text = if orderNpcId == nil
		then "NO ORDER"
		else `SUBMIT ({filled}/{BuildRules.REQUIRED_COUNT})`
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
	local model = placed[category]
	if model ~= nil then
		placed[category] = nil
		model:Destroy()
	end
end

local function partTemplate(category: Category): Model?
	local folder = partFolders[category]
	if folder == nil then
		return nil -- หาไม่เจอตั้งแต่ตอน init (warn ไปแล้ว)
	end
	local template = folder:FindFirstChildWhichIsA("Model")
	if template == nil then
		warn(`[AssembleController] ไม่มี Model ใน {folder:GetFullName()} ข้ามการแสดง {category}`)
	end
	return template
end

-- วาง model ที่ตำแหน่ง/ทิศ cframe แล้วยกให้ก้นของ model อยู่ที่ความสูง surfaceY พอดี
local function seatAt(model: Model, cframe: CFrame, surfaceY: number): ()
	model:PivotTo(cframe)
	local boxCFrame, boxSize = model:GetBoundingBox()
	local bottom = boxCFrame.Position.Y - boxSize.Y / 2
	model:PivotTo(model:GetPivot() + Vector3.new(0, surfaceY - bottom, 0))
end

local function seatOnSlot(model: Model, slot: BasePart): ()
	seatAt(model, slot.CFrame, slot.Position.Y + slot.Size.Y / 2)
end

-- วาง model ของหมวดนี้บนช่อง ให้ก้นของ model แตะผิวบนของช่องพอดี
local function placeModel(category: Category): ()
	removePlaced(category)
	local slot = slots[category]
	local template = partTemplate(category)
	if slot == nil or template == nil then
		return
	end

	local model = template:Clone()
	seatOnSlot(model, slot)
	-- อยู่ใต้ช่อง: คลิกโดน model = คลิกช่อง (InteractionService ไล่หา target จาก parent ขึ้นไป)
	model.Parent = slot
	placed[category] = model
end

local function clearTable(): ()
	for _, category in Enums.CategoryList do
		removePlaced(category)
	end
	table.clear(selection)
end

-- ===== การ์ดรุ่น =====

-- ใส่ model ของหมวดลงใน ViewportFrame แล้วตั้งกล้องให้เห็นทั้งชิ้น
local function fillPreview(preview: Instance?, category: Category): ()
	if preview == nil or not preview:IsA("ViewportFrame") then
		return
	end
	local template = partTemplate(category)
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
	local direction = Vector3.new(1, 0.8, 1).Unit
	camera.CFrame = CFrame.lookAt(boxCFrame.Position + direction * distance, boxCFrame.Position)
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
		tag.Text = if selected then "PICKED" else `TIER {part.tier}`
		tag.BackgroundColor3 = if selected then GREEN else GRAY
		tag.TextColor3 = if selected then BLACK else WHITE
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
	local dependents = placedDependents(category)
	if #dependents == 1 then
		flashHint(`Remove {dependents[1]} first`)
		return false
	elseif #dependents > 1 then
		flashHint(`Remove {#dependents} parts on it first`)
		return false
	end
	selection[category] = nil
	removePlaced(category)
	return true
end

-- วางรุ่น id ลงช่องของหมวด (เปลี่ยนรุ่นได้เสมอ ชิ้นอื่นอยู่ที่เดิม)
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
local function makeGhost(category: Category): (Model?, Highlight?)
	local template = partTemplate(category)
	if template == nil then
		return nil, nil
	end
	local ghost = template:Clone()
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
		current.ghost, current.highlight = makeGhost(category)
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

	local slot = slots[category]
	local snapped = false
	if slot ~= nil then
		local offset = result.Position - slot.Position
		snapped = Vector3.new(offset.X, 0, offset.Z).Magnitude <= SNAP_RADIUS
	end
	if snapped and slot ~= nil then
		seatOnSlot(ghost, slot)
	else
		local rotation = if slot ~= nil then slot.CFrame.Rotation else CFrame.identity
		seatAt(ghost, rotation + result.Position, result.Position.Y + GHOST_LIFT)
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
	return current
end

-- เริ่มกดค้าง (ยังไม่นับเป็นการลากจนกว่าเคอร์เซอร์จะเลื่อนเกิน DRAG_START_PIXELS)
local function beginDrag(part: AnyPart, fromTable: boolean): ()
	if drag ~= nil or not shown or CLICK_CATEGORIES[part.category] or not isUnlocked(part.category) then
		return
	end
	drag = {
		part = part,
		fromTable = fromTable,
		startPosition = UserInputService:GetMouseLocation(),
		started = false,
		ghost = nil,
		highlight = nil,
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
	fillPreview(card:FindFirstChild("Preview"), part.category)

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
			else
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
		end)
		selectButton.MouseLeave:Connect(function(): ()
			if hoveredPart == part then
				hoveredPart = nil
				refreshStats()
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
	if npcId == nil or remote == nil or BuildRules.countFilled(selection) < BuildRules.REQUIRED_COUNT then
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
	-- ray ของการลากโดนแค่โต๊ะ (รวมช่องและ model ที่วางอยู่) ไม่โดนของอื่นในห้อง
	tableModel = folder.Parent
	if tableModel ~= nil then
		dragRayParams.FilterDescendantsInstances = { tableModel }
	end
	for _, category in Enums.CategoryList do
		local slot = SafeFind.path(folder, category, "BasePart", CHILD_TIMEOUT) :: BasePart?
		if slot ~= nil then
			slots[category] = slot
			InteractionService.register(slot, function(): ()
				if shown then
					-- คลิกช่อง = ไปแท็บหมวดนั้น / ช่องที่มีชิ้นแบบลากได้วางอยู่ = กดค้างแล้วลากออกได้
					if requestCategory(category) then
						local part = selectedPart(category)
						if part ~= nil then
							beginDrag(part, true)
						end
					end
				else
					local cb = callbacks
					if cb ~= nil then
						cb.onOpenTable()
					end
				end
			end)
		end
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
		if typeof(payload) == "table" and typeof(payload.npcId) == "string" then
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
