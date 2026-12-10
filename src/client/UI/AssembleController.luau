--!strict
--[[
	AssembleController.luau — หน้า Assemble (โต๊ะประกอบ) ใช้ UI จริง GUI.AssembleDock
	เลือกหมวดจากแท็บ HARDWARE → คลิกการ์ดรุ่น → model ไปวางบนช่องของหมวดนั้นบนโต๊ะ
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
}

type StatBox = { label: TextLabel, value: TextLabel, unit: TextLabel }

type Ui = {
	root: GuiObject,
	spent: TextLabel,
	tabs: { [Category]: GuiButton },
	typeTitle: TextLabel,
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

local currentCategory: Category = Enums.CategoryList[1]
local cards: { [string]: GuiObject } = {} -- id → การ์ดของหมวดที่แสดงอยู่
local hoveredPart: AnyPart? = nil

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

local function removePlaced(category: Category): ()
	local model = placed[category]
	if model ~= nil then
		placed[category] = nil
		model:Destroy()
	end
	setSlotLabel(category, true)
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

-- วาง model ของหมวดนี้บนช่อง ให้ก้นของ model แตะผิวบนของช่องพอดี
local function placeModel(category: Category): ()
	removePlaced(category)
	local slot = slots[category]
	local template = partTemplate(category)
	if slot == nil or template == nil then
		return
	end

	local model = template:Clone()
	model:PivotTo(slot.CFrame)
	local boxCFrame, boxSize = model:GetBoundingBox()
	local bottom = boxCFrame.Position.Y - boxSize.Y / 2
	local surface = slot.Position.Y + slot.Size.Y / 2
	model:PivotTo(model:GetPivot() + Vector3.new(0, surface - bottom, 0))
	-- อยู่ใต้ช่อง: คลิกโดน model = คลิกช่อง (InteractionService ไล่หา target จาก parent ขึ้นไป)
	model.Parent = slot
	placed[category] = model
	setSlotLabel(category, false)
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

local function refreshAll(): ()
	refreshCards()
	refreshStats()
	refreshTotals()
	refreshSubmit()
end

-- คลิกการ์ด: เลือกรุ่นนี้ / คลิกรุ่นที่เลือกอยู่ซ้ำ = เอาออกจากโต๊ะ
local function toggle(category: Category, id: string): ()
	if selection[category] == id then
		selection[category] = nil
		removePlaced(category)
	else
		selection[category] = id
		placeModel(category)
	end
	refreshAll()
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
		selectButton.Activated:Connect(function(): ()
			toggle(part.category, part.id)
		end)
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

local function setTabSelected(tab: GuiButton, selected: boolean): ()
	tab.BackgroundColor3 = if selected then GREEN else INNER
	local label = tab:FindFirstChild("Label")
	if label ~= nil and label:IsA("TextLabel") then
		label.TextColor3 = if selected then BLACK else WHITE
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

-- เปลี่ยนหมวด: ไฮไลต์แท็บ แล้วสร้างการ์ดของหมวดนั้นใหม่ทั้งหมด
local function showCategory(category: Category): ()
	local current = ui
	if current == nil then
		return
	end
	currentCategory = category
	hoveredPart = nil
	for tabCategory, tab in current.tabs do
		setTabSelected(tab, tabCategory == category)
	end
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
	remote:FireServer(npcId, table.clone(selection))
	orderNpcId = nil
	clearTable()
	refreshAll()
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
	for _, category in Enums.CategoryList do
		local slot = SafeFind.path(folder, category, "BasePart", CHILD_TIMEOUT) :: BasePart?
		if slot ~= nil then
			slots[category] = slot
			InteractionService.register(slot, function(): ()
				if shown then
					showCategory(category)
				else
					local cb = callbacks
					if cb ~= nil then
						cb.onOpenTable()
					end
				end
			end)
		end
	end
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
		refreshAll()
		UIAnimator.slideIn(current.root, EDGE, instant)
	else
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
	prepareList(loaded)
	for category, tab in loaded.tabs do
		tab.Activated:Connect(function(): ()
			showCategory(category)
		end)
	end
	loaded.close.Activated:Connect(cb.onBack)
	loaded.submit.Activated:Connect(submit)
	showCategory(currentCategory)
	if shown then
		AssembleController.setShown(true, true) -- เข้าหน้า Assemble ก่อน init เสร็จ
	end

	task.spawn(loadPartFolders)
end

return table.freeze(AssembleController)
