--!strict
--[[
	AssembleController.luau — หน้า Assemble (โต๊ะประกอบ) เวอร์ชันเทส
	คลิกช่องบนโต๊ะ → เลือกชิ้นส่วนจากแคตตาล็อกหมวดนั้น → model ไปวางบนช่อง
	ครบ 7 หมวดแล้วกด Submit → ส่ง Remotes.SubmitBuild (npcId, BuildSelection) → server ตรวจซ้ำแล้วลูกค้าเดินออก

	instance ที่ใช้ (อยู่ในไฟล์ place ไม่อยู่ใน git)
		Workspace.Workshop.Furnitures.Assemble Table.Slots.<หมวด>  Part ล่องหน 1 ชิ้นต่อหมวด
			<หมวด>.Label  SurfaceGui ชื่อหมวดบนช่อง ซ่อนตอนมีชิ้นส่วนวางอยู่
		ReplicatedStorage.Model.Parts.<หมวด>  Folder มี Model 1 ตัว (ตัวแรกที่เจอ) ใช้กับทุกรุ่นในหมวด
		ReplicatedStorage.Remotes.DialogueShow  รับ npcId ของลูกค้าที่กำลังสั่งเครื่อง
		ReplicatedStorage.Remotes.SubmitBuild   ส่งเครื่องที่ประกอบ

	UI: ถ้ามี GUI.Assemble ใน Studio จะใช้ตัวนั้น ถ้าไม่มีจะสร้าง placeholder ด้วยโค้ด (แบบเดียวกับ LoadingScreen)
	ชื่อที่ต้องมีใน GUI จริง:
		Assemble (Frame เต็มจอ โปร่งใส)
			Bar.Status (TextLabel) / Bar.Submit (GuiButton) / Bar.Back (GuiButton)
			Picker (Frame) > Title (TextLabel) / Close (GuiButton) / List (ScrollingFrame + UIListLayout)
	ปุ่มในรายการ Picker.List สร้างด้วยโค้ดเสมอ (TextButton)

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
type BuildSelection = BuildRules.BuildSelection

export type Callbacks = {
	onOpenTable: () -> (), -- คลิกช่องบนโต๊ะตอนยังไม่อยู่หน้า Assemble (ช่องบังโต๊ะอยู่ จึงต้องพาเข้าหน้า Assemble แทน)
	onBack: () -> (), -- ปุ่ม Back (กลับหน้า Workshop)
	onSubmitted: () -> (), -- ส่งเครื่องแล้ว (กลับหน้าร้านไปดูลูกค้าเดินออก)
}

type Ui = {
	root: GuiObject,
	status: TextLabel,
	submit: GuiButton,
	back: GuiButton,
	picker: GuiObject,
	pickerTitle: TextLabel,
	pickerList: ScrollingFrame,
	pickerClose: GuiButton,
}

local SLOTS_PATH: string = "Workshop.Furnitures.Assemble Table.Slots"
local PARTS_PATH: string = "Model.Parts"
local SLOT_LABEL_NAME: string = "Label"
local EDGE: UIAnimator.Edge = "Bottom"
local CHILD_TIMEOUT: number = 2

-- หน้าตา placeholder
local PANEL_COLOR: Color3 = Color3.fromRGB(25, 30, 40)
local TEXT_COLOR: Color3 = Color3.fromRGB(235, 240, 250)
local READY_COLOR: Color3 = Color3.fromRGB(63, 224, 122)
local DISABLED_COLOR: Color3 = Color3.fromRGB(99, 99, 99)
local BUTTON_COLOR: Color3 = Color3.fromRGB(60, 70, 90)
local FONT: Enum.Font = Enum.Font.GothamMedium
local ITEM_HEIGHT: number = 44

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
local pickerCategory: Category? = nil
local submitRemote: RemoteEvent? = nil

-- ===== สร้าง placeholder UI =====

local function makeLabel(name: string, parent: Instance, text: string, size: UDim2, position: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.BackgroundTransparency = 1
	label.Font = FONT
	label.TextColor3 = TEXT_COLOR
	label.TextScaled = true
	label.Text = text
	label.Size = size
	label.Position = position
	label.Parent = parent
	return label
end

local function makeButton(name: string, parent: Instance, text: string, size: UDim2, position: UDim2): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.AutoButtonColor = false
	button.BackgroundColor3 = BUTTON_COLOR
	button.Font = FONT
	button.TextColor3 = TEXT_COLOR
	button.TextScaled = true
	button.Text = text
	button.Size = size
	button.Position = position
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingBottom = UDim.new(0, 6)
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = button
	button.Parent = parent
	return button
end

local function makePanel(name: string, parent: Instance, size: UDim2, position: UDim2, anchor: Vector2): Frame
	local panel = Instance.new("Frame")
	panel.Name = name
	panel.BackgroundColor3 = PANEL_COLOR
	panel.BackgroundTransparency = 0.1
	panel.Size = size
	panel.Position = position
	panel.AnchorPoint = anchor
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = panel
	panel.Parent = parent
	return panel
end

local function buildPlaceholder(gui: Instance): Frame
	local root = Instance.new("Frame")
	root.Name = "Assemble"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Visible = false

	-- แถบล่าง: สถานะ + Back + Submit (ขอบล่างของจอว่างอยู่ โต๊ะกินพื้นที่แนวตั้งราว 80%)
	local bar = makePanel("Bar", root, UDim2.fromOffset(640, 64), UDim2.new(0.5, 0, 1, -16), Vector2.new(0.5, 1))
	makeLabel("Status", bar, "", UDim2.new(0, 320, 1, -20), UDim2.fromOffset(16, 10)).TextXAlignment = Enum.TextXAlignment.Left
	makeButton("Back", bar, "BACK (Q)", UDim2.new(0, 120, 1, -16), UDim2.fromOffset(350, 8))
	makeButton("Submit", bar, "SUBMIT", UDim2.new(0, 140, 1, -16), UDim2.fromOffset(484, 8))

	-- กล่องเลือกชิ้นส่วน: โผล่ด้านขวาตอนคลิกช่อง
	local picker = makePanel("Picker", root, UDim2.fromOffset(380, 460), UDim2.new(1, -24, 0.5, 0), Vector2.new(1, 0.5))
	picker.Visible = false
	makeLabel("Title", picker, "", UDim2.new(1, -80, 0, 36), UDim2.fromOffset(16, 12)).TextXAlignment = Enum.TextXAlignment.Left
	makeButton("Close", picker, "X", UDim2.fromOffset(44, 36), UDim2.new(1, -56, 0, 12))
	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.BackgroundTransparency = 1
	list.BorderSizePixel = 0
	list.Size = UDim2.new(1, -24, 1, -68)
	list.Position = UDim2.fromOffset(12, 56)
	list.ScrollBarThickness = 6
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
	list.Parent = picker

	root.Parent = gui
	return root
end

-- หา GUI.Assemble ตัวจริง ไม่มีก็สร้าง placeholder แล้วดึงลูกตามชื่อที่ตกลงไว้
local function loadUi(gui: Instance): Ui?
	local existing = gui:FindFirstChild("Assemble")
	local root: Instance = if existing ~= nil and existing:IsA("GuiObject") then existing else buildPlaceholder(gui)

	local status = SafeFind.path(root, "Bar.Status", "TextLabel", CHILD_TIMEOUT)
	local submit = SafeFind.path(root, "Bar.Submit", "GuiButton", CHILD_TIMEOUT)
	local back = SafeFind.path(root, "Bar.Back", "GuiButton", CHILD_TIMEOUT)
	local picker = SafeFind.path(root, "Picker", "GuiObject", CHILD_TIMEOUT)
	local pickerTitle = SafeFind.path(root, "Picker.Title", "TextLabel", CHILD_TIMEOUT)
	local pickerList = SafeFind.path(root, "Picker.List", "ScrollingFrame", CHILD_TIMEOUT)
	local pickerClose = SafeFind.path(root, "Picker.Close", "GuiButton", CHILD_TIMEOUT)
	if status == nil or submit == nil or back == nil or picker == nil or pickerTitle == nil or pickerList == nil or pickerClose == nil then
		return nil
	end
	return {
		root = root :: GuiObject,
		status = status :: TextLabel,
		submit = submit :: GuiButton,
		back = back :: GuiButton,
		picker = picker :: GuiObject,
		pickerTitle = pickerTitle :: TextLabel,
		pickerList = pickerList :: ScrollingFrame,
		pickerClose = pickerClose :: GuiButton,
	}
end

-- ===== สถานะ =====

local function refreshStatus(): ()
	local current = ui
	if current == nil then
		return
	end
	local filled = BuildRules.countFilled(selection)
	local ready = orderNpcId ~= nil and filled == BuildRules.REQUIRED_COUNT

	if orderNpcId == nil then
		current.status.Text = `ยังไม่มีลูกค้าสั่งเครื่อง ({filled}/{BuildRules.REQUIRED_COUNT})`
	elseif ready then
		current.status.Text = "ครบแล้ว กด SUBMIT ส่งเครื่อง"
	else
		current.status.Text = `ประกอบแล้ว {filled}/{BuildRules.REQUIRED_COUNT} หมวด`
	end
	-- Interactable = false: ButtonEffect ไม่ขยายและไม่มีเสียง
	current.submit.Interactable = ready
	current.submit.BackgroundColor3 = if ready then READY_COLOR else DISABLED_COLOR
end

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

-- วาง model ของหมวดนี้บนช่อง ให้ก้นของ model แตะผิวบนของช่องพอดี
local function placeModel(category: Category): ()
	removePlaced(category)
	local slot = slots[category]
	local folder = partFolders[category]
	if slot == nil or folder == nil then
		return -- หาไม่เจอตั้งแต่ตอน init (warn ไปแล้ว)
	end
	local template = folder:FindFirstChildWhichIsA("Model")
	if template == nil then
		warn(`[AssembleController] ไม่มี Model ใน {folder:GetFullName()} ข้ามการวาง {category}`)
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

local function closePicker(): ()
	pickerCategory = nil
	local current = ui
	if current ~= nil then
		current.picker.Visible = false
	end
end

local function choose(category: Category, id: string): ()
	selection[category] = id
	placeModel(category)
	closePicker()
	refreshStatus()
end

-- เปิดรายการชิ้นส่วนของหมวด (รุ่นที่เลือกอยู่มีเครื่องหมาย ✓)
local function openPicker(category: Category): ()
	local current = ui
	if current == nil then
		return
	end
	pickerCategory = category
	current.pickerTitle.Text = `เลือก {category}`

	for _, child in current.pickerList:GetChildren() do
		if child:IsA("GuiButton") then
			child:Destroy()
		end
	end
	for index, part in Components.getByCategory(category) do
		local mark = if selection[category] == part.id then "✓ " else ""
		local button = makeButton(
			part.id,
			current.pickerList,
			`{mark}{part.name}  ฿{Format.number(part.price)}`,
			UDim2.new(1, -10, 0, ITEM_HEIGHT),
			UDim2.new()
		)
		button.TextXAlignment = Enum.TextXAlignment.Left
		button.LayoutOrder = index
		button.Activated:Connect(function(): ()
			choose(category, part.id)
		end)
	end
	UIAnimator.popIn(current.picker)
end

local function submit(): ()
	local npcId = orderNpcId
	local remote = submitRemote
	if npcId == nil or remote == nil or BuildRules.countFilled(selection) < BuildRules.REQUIRED_COUNT then
		return
	end
	remote:FireServer(npcId, table.clone(selection))
	orderNpcId = nil
	clearTable()
	closePicker()
	refreshStatus()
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
					openPicker(category)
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
			refreshStatus()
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
		refreshStatus()
		UIAnimator.slideIn(current.root, EDGE, instant)
	else
		closePicker()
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

	local loaded = loadUi(gui)
	if loaded == nil then
		return
	end
	ui = loaded
	loaded.root.Visible = false
	loaded.picker.Visible = false
	loaded.back.Activated:Connect(cb.onBack)
	loaded.submit.Activated:Connect(submit)
	loaded.pickerClose.Activated:Connect(closePicker)
	refreshStatus()
	if shown then
		AssembleController.setShown(true, true) -- เข้าหน้า Assemble ก่อน init เสร็จ
	end

	task.spawn(listenOrders)
	task.spawn(loadPartFolders)
	task.spawn(loadSlots)
end

return table.freeze(AssembleController)
