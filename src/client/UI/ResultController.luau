--!strict
--[[
	ResultController.luau — หน้าคะแนนหลังส่งเครื่อง (เกรด A-F) แสดงหลังคุยส่งมอบจบ กด Continue กลับหน้าร้าน

	⚠️ MOCKUP: ยังไม่มี UI จริงใน Studio ตอนนี้สร้าง Frame "Result" ด้วยโค้ดเป็น placeholder
	ทำ UI จริงเสร็จแล้ววาง Frame ชื่อ "Result" ไว้ใน StarterGui.GUI โมดูลนี้จะใช้ตัวนั้นแทนเอง ไม่ต้องแก้โค้ด
	ชื่อที่ใช้ใน Result (อยู่ลึกแค่ไหนก็ได้ ไม่มีตัวไหน = warn แล้วข้ามตัวนั้น)
		Grade        TextLabel  ตัวอักษรเกรด (AnchorPoint 0.5,0.5 จะเด้งขึ้นจากตรงกลาง)
		Total        TextLabel  คะแนนรวม "82"
		Summary      TextLabel  สรุปหนึ่งบรรทัดตามเกรด
		FitValue / BudgetValue  TextLabel  คะแนนย่อย 0-100
		FitFill / BudgetFill    GuiObject  แถบคะแนน ยาวตาม Size.X.Scale 0-1
		FitNote / BudgetNote    TextLabel  คำอธิบายใต้แถบ
		Reward       TextLabel  เงินที่ลูกค้าจ่าย (0 = ไม่รับเครื่อง)
		Cost         TextLabel  ต้นทุนชิ้นส่วนที่ใช้ไป
		Profit       TextLabel  กำไร = Reward − Cost
		Continue     GuiButton  กลับหน้าร้าน
		Step_A ... Step_F       GuiObject  แถวเกรดทั้งหมด ไฮไลต์อันที่ได้ (ไม่มีก็ได้)

	ข้อมูลมาจาก Attribute บน model ลูกค้า (ScoreConfig.ATTRIBUTES) ที่ server ติดไว้ตอนรับเครื่อง ไม่มี targetSpec
	แสดง/ซ่อนผ่าน UIController (ตาราง SCREENS แถว Result) เท่านั้น
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local ScoreConfig = require(Shared:WaitForChild("Config"):WaitForChild("ScoreConfig"))
local UIAnimator = require(script.Parent.UIAnimator)
local Format = require(script.Parent.Parent.Util.Format)

type Ui = {
	root: GuiObject,
	grade: TextLabel?,
	total: TextLabel?,
	summary: TextLabel?,
	fitValue: TextLabel?,
	fitFill: GuiObject?,
	fitNote: TextLabel?,
	budgetValue: TextLabel?,
	budgetFill: GuiObject?,
	budgetNote: TextLabel?,
	reward: TextLabel?,
	cost: TextLabel?,
	profit: TextLabel?,
	continueButton: GuiButton?,
	steps: { [string]: GuiObject },
}

local ROOT_NAME: string = "Result"
local CUSTOMERS_PATH: string = "NPCs.MainNPCs"
local MINUS: string = "−"
local REFUSED_SUMMARY: string = "Order refused. The parts are back in your stock."
local EDGE: UIAnimator.Edge = "Top"
local BAR_INFO = TweenInfo.new(0.8, Enum.EasingStyle.Quint, Enum.EasingDirection.Out, 0, false, 0.35)

-- สีชุดเดียวกับ GUI.Main / Workshop / AssembleDock
local PANEL = Color3.fromRGB(18, 33, 58) -- 12213a
local PANEL_SHADOW = Color3.fromRGB(24, 47, 77) -- 182f4d
local INNER = Color3.fromRGB(9, 38, 74) -- 09264a
local GREEN = Color3.fromRGB(63, 224, 122) -- 3fe07a
local GREEN_SHADOW = Color3.fromRGB(29, 156, 76) -- 1d9c4c
local BLUE = Color3.fromRGB(125, 187, 255) -- 7dbbff
local ORANGE = Color3.fromRGB(245, 181, 68) -- f5b544
local RED = Color3.fromRGB(226, 72, 61) -- e2483d
local MUTED = Color3.fromRGB(141, 141, 141) -- 8d8d8d
local WHITE = Color3.fromRGB(255, 255, 255)
local BLACK = Color3.fromRGB(0, 0, 0)

local GRADE_COLORS: { [string]: Color3 } = { A = GREEN, B = BLUE, C = ORANGE, D = ORANGE, F = RED }
local SUMMARIES: { [string]: string } = {
	A = "Exactly what the customer needed!",
	B = "A solid build with a little room to improve.",
	C = "It works, but the customer expected more.",
	D = "The customer is not really happy with this.",
	F = "This is not the PC the customer asked for.",
}

local ResultController = {}

local initialized: boolean = false
local ui: Ui? = nil
local customers: Instance? = nil -- Workspace.NPCs.MainNPCs
local fitRatio: number = 0
local budgetRatio: number = 0

-- ===== placeholder =====

local function addCorner(parent: Instance, radius: number): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

local function addShadow(parent: Instance, color: Color3, offset: number): ()
	local shadow = Instance.new("UIShadow")
	shadow.Color = color
	shadow.Transparency = 0
	shadow.BlurRadius = UDim.new(0, 0)
	shadow.Offset = UDim2.fromOffset(0, offset)
	shadow.Parent = parent
end

local function makeFrame(parent: Instance, name: string, position: Vector2, size: Vector2, color: Color3, radius: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Position = UDim2.fromOffset(position.X, position.Y)
	frame.Size = UDim2.fromOffset(size.X, size.Y)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	addCorner(frame, radius)
	frame.Parent = parent
	return frame
end

local function makeLabel(parent: Instance, name: string, position: Vector2, size: Vector2, textSize: number, color: Color3, text: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = UDim2.fromOffset(position.X, position.Y)
	label.Size = UDim2.fromOffset(size.X, size.Y)
	label.BackgroundTransparency = 1
	label.FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold)
	label.TextSize = textSize
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = text
	label.Parent = parent
	return label
end

-- กล่องคะแนนย่อย: ชื่อ + คะแนน + แถบ + คำอธิบาย (prefix = "Fit" / "Budget")
local function makeScoreBox(panel: Instance, prefix: string, title: string, y: number): ()
	local box = makeFrame(panel, prefix .. "Box", Vector2.new(320, y), Vector2.new(508, 104), INNER, 14)
	makeLabel(box, "Title", Vector2.new(18, 14), Vector2.new(340, 22), 17, MUTED, title)
	local value = makeLabel(box, prefix .. "Value", Vector2.new(390, 10), Vector2.new(100, 28), 24, WHITE, "0")
	value.TextXAlignment = Enum.TextXAlignment.Right
	local track = makeFrame(box, "Track", Vector2.new(18, 46), Vector2.new(472, 14), PANEL, 7)
	local fill = makeFrame(track, prefix .. "Fill", Vector2.zero, Vector2.zero, GREEN, 7)
	fill.Size = UDim2.fromScale(0, 1)
	makeLabel(box, prefix .. "Note", Vector2.new(18, 70), Vector2.new(472, 22), 16, MUTED, "")
end

local function buildPlaceholder(gui: Instance): GuiObject
	local root = Instance.new("Frame")
	root.Name = ROOT_NAME
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.Visible = false

	local panel = makeFrame(root, "Panel", Vector2.zero, Vector2.new(860, 520), PANEL, 22)
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	addShadow(panel, PANEL_SHADOW, 10)
	makeLabel(panel, "Header", Vector2.new(32, 26), Vector2.new(400, 28), 22, WHITE, "ORDER RESULT")

	local gradeBox = makeFrame(panel, "GradeBox", Vector2.new(32, 72), Vector2.new(256, 256), INNER, 18)
	-- TextSize ของ Roblox สูงสุด 100 จึงขยายต่อด้วย UIScale (popIn ใช้ค่านี้เป็นขนาดฐาน)
	local grade = makeLabel(gradeBox, "Grade", Vector2.zero, Vector2.new(100, 100), 100, GREEN, "A")
	grade.AnchorPoint = Vector2.new(0.5, 0.5)
	grade.Position = UDim2.fromScale(0.5, 0.5)
	grade.TextXAlignment = Enum.TextXAlignment.Center
	local gradeScale = Instance.new("UIScale")
	gradeScale.Scale = 2.4
	gradeScale.Parent = grade

	for index, step in ScoreConfig.GRADES do
		local chip = makeLabel(panel, `Step_{step.grade}`, Vector2.new(32 + (index - 1) * 53, 344), Vector2.new(44, 40), 20, MUTED, step.grade)
		chip.BackgroundTransparency = 0
		chip.BackgroundColor3 = INNER
		chip.TextXAlignment = Enum.TextXAlignment.Center
		addCorner(chip, 10)
	end

	local total = makeLabel(panel, "Total", Vector2.new(320, 66), Vector2.new(100, 56), 56, WHITE, "0")
	total.AutomaticSize = Enum.AutomaticSize.X
	total.Size = UDim2.fromOffset(0, 56)
	local outOf = makeLabel(panel, "OutOf", Vector2.new(728, 84), Vector2.new(100, 28), 20, MUTED, "out of 100")
	outOf.TextXAlignment = Enum.TextXAlignment.Right
	makeLabel(panel, "Summary", Vector2.new(320, 126), Vector2.new(508, 24), 19, WHITE, "")

	makeScoreBox(panel, "Fit", "PERFORMANCE", 164)
	makeScoreBox(panel, "Budget", "BUDGET", 280)

	-- เงินของออเดอร์นี้ 3 ช่องเรียงกัน
	for index, money in { { name = "Reward", title = "PAID" }, { name = "Cost", title = "PARTS COST" }, { name = "Profit", title = "PROFIT" } } do
		local x = 32 + (index - 1) * 180
		makeLabel(panel, money.name .. "Label", Vector2.new(x, 418), Vector2.new(170, 22), 17, MUTED, money.title)
		makeLabel(panel, money.name, Vector2.new(x, 444), Vector2.new(170, 40), 30, WHITE, "")
	end

	local continueButton = Instance.new("TextButton")
	continueButton.Name = "Continue"
	continueButton.Position = UDim2.fromOffset(588, 418)
	continueButton.Size = UDim2.fromOffset(240, 68)
	continueButton.BackgroundColor3 = GREEN
	continueButton.AutoButtonColor = false
	continueButton.FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold)
	continueButton.TextSize = 21
	continueButton.TextColor3 = BLACK
	continueButton.Text = "Continue"
	addCorner(continueButton, 34)
	addShadow(continueButton, GREEN_SHADOW, 6)
	continueButton.Parent = panel

	root.Parent = gui
	return root
end

-- ===== หา UI =====

local function findIn(root: Instance, name: string, className: string): Instance?
	local found = root:FindFirstChild(name, true)
	if found ~= nil and found:IsA(className) then
		return found
	end
	warn(`[ResultController] ไม่เจอ {className} ชื่อ "{name}" ใน {SafeFind.describe(root)} ข้ามส่วนนี้`)
	return nil
end

local function loadUi(root: GuiObject): Ui
	local steps: { [string]: GuiObject } = {}
	for _, step in ScoreConfig.GRADES do
		local chip = root:FindFirstChild(`Step_{step.grade}`, true)
		if chip ~= nil and chip:IsA("GuiObject") then
			steps[step.grade] = chip
		end
	end
	return {
		root = root,
		grade = findIn(root, "Grade", "TextLabel") :: TextLabel?,
		total = findIn(root, "Total", "TextLabel") :: TextLabel?,
		summary = findIn(root, "Summary", "TextLabel") :: TextLabel?,
		fitValue = findIn(root, "FitValue", "TextLabel") :: TextLabel?,
		fitFill = findIn(root, "FitFill", "GuiObject") :: GuiObject?,
		fitNote = findIn(root, "FitNote", "TextLabel") :: TextLabel?,
		budgetValue = findIn(root, "BudgetValue", "TextLabel") :: TextLabel?,
		budgetFill = findIn(root, "BudgetFill", "GuiObject") :: GuiObject?,
		budgetNote = findIn(root, "BudgetNote", "TextLabel") :: TextLabel?,
		reward = findIn(root, "Reward", "TextLabel") :: TextLabel?,
		cost = findIn(root, "Cost", "TextLabel") :: TextLabel?,
		profit = findIn(root, "Profit", "TextLabel") :: TextLabel?,
		continueButton = findIn(root, "Continue", "GuiButton") :: GuiButton?,
		steps = steps,
	}
end

-- ===== แสดงผล =====

local function setText(label: TextLabel?, text: string): ()
	if label ~= nil then
		label.Text = text
	end
end

local function barColor(score: number): Color3
	return if score >= 80 then GREEN elseif score >= 50 then ORANGE else RED
end

-- บอกแค่แนวทาง ไม่บอกค่าที่ลูกค้าต้องการ (targetSpec อยู่ server เท่านั้น)
local function fitNote(fit: number): string
	if fit >= 99.5 then
		return "Meets everything the customer asked for"
	elseif fit <= 0 then
		return "RAM, storage or graphics does not meet the minimum"
	end
	return "CPU or graphics is weaker than requested"
end

local function budgetNote(price: number, budgetMax: number): string
	if price <= budgetMax then
		return `{Format.number(price)} of {Format.number(budgetMax)} baht`
	end
	return `{Format.number(price)} baht, {Format.number(price - budgetMax)} over budget`
end

-- จำนวนเงินมีเครื่องหมายนำหน้า เช่น "+9,223" / "−5,805" / "0"
local function signed(amount: number): string
	if amount == 0 then
		return "0"
	end
	return if amount > 0 then `+{Format.number(amount)}` else MINUS .. Format.number(-amount)
end

local function showMoney(current: Ui, payment: number, cost: number): ()
	local profit = payment - cost
	setText(current.reward, signed(payment))
	setText(current.cost, signed(-cost))
	setText(current.profit, signed(profit))
	if current.profit ~= nil then
		current.profit.TextColor3 = if profit > 0 then GREEN elseif profit < 0 then RED else WHITE
	end
end

--[[
	เตรียมผลของลูกค้า npcId ใส่ลง UI (ยังไม่แสดง) คืน true = มีผลให้แสดง
	false = ลูกค้าคนนี้ยังไม่ได้ส่งเครื่อง (เพิ่งคุยรับออเดอร์จบ) หรือไม่มีผลคะแนน
]]
function ResultController.prepare(npcId: string): boolean
	local current = ui
	local model = if customers ~= nil then customers:FindFirstChild(npcId) else nil
	if current == nil or model == nil then
		return false
	end
	local names = ScoreConfig.ATTRIBUTES
	local grade = model:GetAttribute(names.GRADE)
	local total = model:GetAttribute(names.TOTAL)
	local fit = model:GetAttribute(names.FIT)
	local budget = model:GetAttribute(names.BUDGET)
	local price = model:GetAttribute(names.PRICE)
	local budgetMax = model:GetAttribute(names.BUDGET_MAX)
	local payment = model:GetAttribute(names.PAYMENT)
	local cost = model:GetAttribute(names.COST)
	if typeof(payment) ~= "number" or typeof(cost) ~= "number" then
		return false
	end
	if typeof(grade) ~= "string" or typeof(total) ~= "number" or typeof(fit) ~= "number"
		or typeof(budget) ~= "number" or typeof(price) ~= "number" or typeof(budgetMax) ~= "number" then
		return false
	end

	local gradeColor = GRADE_COLORS[grade] or WHITE
	local gradeLabel = current.grade
	if gradeLabel ~= nil then
		gradeLabel.Text = grade
		gradeLabel.TextColor3 = gradeColor
	end
	for stepGrade, chip in current.steps do
		local selected = stepGrade == grade
		chip.BackgroundColor3 = if selected then gradeColor else INNER
		if chip:IsA("TextLabel") then
			chip.TextColor3 = if selected then BLACK else MUTED
		end
	end
	setText(current.total, tostring(total))
	setText(current.summary, if payment > 0 then SUMMARIES[grade] or "" else REFUSED_SUMMARY)
	setText(current.fitValue, tostring(math.round(fit)))
	setText(current.fitNote, fitNote(fit))
	setText(current.budgetValue, tostring(math.round(budget)))
	setText(current.budgetNote, budgetNote(price, budgetMax))
	showMoney(current, payment, cost)

	fitRatio = math.clamp(fit / 100, 0, 1)
	budgetRatio = math.clamp(budget / 100, 0, 1)
	if current.fitFill ~= nil then
		current.fitFill.BackgroundColor3 = barColor(fit)
	end
	if current.budgetFill ~= nil then
		current.budgetFill.BackgroundColor3 = barColor(budget)
	end
	return true
end

-- แถบคะแนนวิ่งจาก 0 ขึ้นไปถึงค่าจริง
local function playBar(fill: GuiObject?, ratio: number): ()
	if fill == nil then
		return
	end
	local height = fill.Size.Y
	fill.Size = UDim2.new(UDim.new(0, 0), height)
	UIAnimator.tween(fill, BAR_INFO, { Size = UDim2.new(UDim.new(ratio, 0), height) })
end

-- แสดง/ซ่อนหน้าคะแนน (UIController เรียกตามตาราง SCREENS)
function ResultController.setShown(value: boolean, instant: boolean?): ()
	local current = ui
	if current == nil then
		return
	end
	if not value then
		UIAnimator.slideOut(current.root, EDGE, instant)
		return
	end
	UIAnimator.slideIn(current.root, EDGE, instant)
	if current.grade ~= nil then
		UIAnimator.popIn(current.grade, instant)
	end
	playBar(current.fitFill, fitRatio)
	playBar(current.budgetFill, budgetRatio)
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController (ผ่าน task.spawn เพราะ SafeFind อาจรอ)
	gui = PlayerGui.GUI (nil = หาไม่เจอ warn ไปแล้ว) / onContinue = กดปุ่ม Continue
]]
function ResultController.init(gui: Instance?, onContinue: () -> ()): ()
	if initialized or gui == nil then
		return
	end
	initialized = true

	local existing = gui:FindFirstChild(ROOT_NAME)
	local root: GuiObject = if existing ~= nil and existing:IsA("GuiObject") then existing else buildPlaceholder(gui)
	root.Visible = false
	local loaded = loadUi(root)
	if loaded.continueButton == nil then
		return -- ไม่มีปุ่มออก ห้ามแสดงหน้านี้ ไม่งั้นผู้เล่นติดอยู่ (prepare จะคืน false ตลอด)
	end
	loaded.continueButton.Activated:Connect(onContinue)
	ui = loaded
	customers = SafeFind.path(workspace, CUSTOMERS_PATH)
end

return table.freeze(ResultController)
