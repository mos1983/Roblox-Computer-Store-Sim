--!strict
--[[
	BudgetController.luau — ราคาเครื่องบนโต๊ะเทียบกับงบของลูกค้า และกำไรที่จะได้
		ส่วนต่าง = งบสูงสุดของลูกค้า − ราคาแคตตาล็อกรวมของชิ้นบนโต๊ะ (เกินงบ = ติดลบ ตัวเลขแดง คะแนน BUDGET ลด)
		กำไร     = งบสูงสุดของลูกค้า − ต้นทุนของชิ้นบนโต๊ะ เมื่อเครื่องตรงโจทย์ (เครื่องไม่ถึงสเปกได้น้อยกว่านี้)
	ไม่ใช่เงินที่ใช้ซื้อของ: ชิ้นส่วนจ่ายด้วยเงินร้านไปแล้วตอนสั่งในแอป Shop & Ship
	ไม่รู้ว่าเครื่องตรงโจทย์จริงไหม (เฉลยอยู่ server) ข้อความกำไรจึงบอกว่า "if it fits the request" เสมอ

	แสดงผลอย่างเดียว: server คิดราคารวมจากเครื่องที่ส่งเองตอนให้คะแนน (ScoringService) ไม่เชื่อตัวเลขจากที่นี่

	ข้อมูล
		งบ       Attribute ScoreConfig.ATTRIBUTES.BUDGET_MAX บน model ลูกค้า (server ติดก่อนส่ง DialogueShow)
		ราคา/ต้นทุน  AssembleController → UIController → setSpent

	⚠️ MOCKUP: ยังไม่มี UI จริงใน Studio สร้าง Frame "OrderBudget" ด้วยโค้ดใต้แผง CUSTOMER NEEDS
	ทำ UI จริงเสร็จแล้ววาง Frame ชื่อ "OrderBudget" ไว้ใน GUI.WorkshopHUD โมดูลนี้จะใช้ตัวนั้นแทนเอง
	ชื่อที่ใช้ข้างใน (อยู่ลึกแค่ไหนก็ได้ ไม่มีตัวไหน = warn แล้วข้ามตัวนั้น)
		Header     TextLabel  "UNDER BUDGET BY" / "OVER BUDGET BY"
		Remaining  TextLabel  ส่วนต่างจากงบ "13,370" / เกินงบ "−1,740"
		Change     TextLabel  ยอดที่เพิ่งเปลี่ยน "−3,290" / "+3,290" ขึ้นมาแล้วจางหาย
		Equation   TextLabel  "28,400 budget − 15,030 PC price"
		Profit     TextLabel  "Profit 14,873 if it fits the request"
		Fill       GuiObject  แถบงบที่เหลือ ยาวตาม Size.X.Scale 0-1
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local ScoreConfig = require(Shared:WaitForChild("Config"):WaitForChild("ScoreConfig"))
local UIAnimator = require(script.Parent.UIAnimator)
local Format = require(script.Parent.Parent.Util.Format)

local PANEL_NAME: string = "OrderBudget"
local CUSTOMERS_PATH: string = "NPCs.MainNPCs"
local MINUS: string = "−"
local UNDER_TITLE: string = "UNDER BUDGET BY"
local OVER_TITLE: string = "OVER BUDGET BY"

local BAR_INFO = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local CHANGE_FADE_INFO = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 1.2) -- ค้าง 1.2 วินาทีแล้วจาง

-- สีชุดเดียวกับแผง CUSTOMER NEEDS
local PANEL = Color3.fromRGB(18, 33, 58) -- 12213a
local PANEL_SHADOW = Color3.fromRGB(24, 47, 77) -- 182f4d
local INNER = Color3.fromRGB(9, 38, 74) -- 09264a
local GREEN = Color3.fromRGB(63, 224, 122) -- 3fe07a
local ORANGE = Color3.fromRGB(245, 181, 68) -- f5b544
local RED = Color3.fromRGB(226, 72, 61) -- e2483d
local MUTED = Color3.fromRGB(141, 141, 141) -- 8d8d8d
local WHITE = Color3.fromRGB(255, 255, 255)

local BudgetController = {}

local initialized: boolean = false
local remainingLabel: TextLabel? = nil
local changeLabel: TextLabel? = nil
local equationLabel: TextLabel? = nil
local headerLabel: TextLabel? = nil
local profitLabel: TextLabel? = nil
local fill: GuiObject? = nil

local budget: number? = nil -- nil = ไม่มีออเดอร์
local spent: number = 0 -- ราคาแคตตาล็อกรวมของชิ้นบนโต๊ะ
local partsCost: number = 0 -- ต้นทุนรวมของชิ้นบนโต๊ะ
local lastNpcId: string? = nil -- ลูกค้าคนล่าสุดที่รับออเดอร์ไปแล้ว

-- ===== placeholder =====

local function addCorner(parent: Instance, radius: number): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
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

-- แผงกว้างเท่า Require วางต่อข้างล่างพอดี (WorkshopHUD ขนาดคงที่ 1919×1080)
local function buildPlaceholder(workshopHud: Instance): GuiObject
	local panel = Instance.new("Frame")
	panel.Name = PANEL_NAME
	panel.AnchorPoint = Vector2.new(1, 0)
	panel.Position = UDim2.new(0.991, 0, 0, 462)
	panel.Size = UDim2.fromOffset(432, 176)
	panel.BackgroundColor3 = PANEL
	panel.BorderSizePixel = 0
	addCorner(panel, 22)
	local shadow = Instance.new("UIShadow")
	shadow.Color = PANEL_SHADOW
	shadow.Transparency = 0
	shadow.BlurRadius = UDim.new(0, 0)
	shadow.Offset = UDim2.fromOffset(0, 10)
	shadow.Parent = panel

	makeLabel(panel, "Header", Vector2.new(24, 18), Vector2.new(240, 19), 14, MUTED, UNDER_TITLE)
	makeLabel(panel, "Remaining", Vector2.new(24, 40), Vector2.new(230, 44), 42, WHITE, "-")
	local change = makeLabel(panel, "Change", Vector2.new(238, 46), Vector2.new(170, 34), 24, ORANGE, "")
	change.TextXAlignment = Enum.TextXAlignment.Right

	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.fromOffset(24, 94)
	track.Size = UDim2.fromOffset(384, 10)
	track.BackgroundColor3 = INNER
	track.BorderSizePixel = 0
	addCorner(track, 5)
	track.Parent = panel
	local bar = Instance.new("Frame")
	bar.Name = "Fill"
	bar.Size = UDim2.fromScale(0, 1)
	bar.BackgroundColor3 = GREEN
	bar.BorderSizePixel = 0
	addCorner(bar, 5)
	bar.Parent = track

	makeLabel(panel, "Equation", Vector2.new(24, 114), Vector2.new(384, 22), 16, MUTED, "")
	makeLabel(panel, "Profit", Vector2.new(24, 140), Vector2.new(384, 22), 16, WHITE, "")
	panel.Parent = workshopHud
	return panel
end

-- ===== แสดงผล =====

local function findIn(root: Instance, name: string, className: string): Instance?
	local found = root:FindFirstChild(name, true)
	if found ~= nil and found:IsA(className) then
		return found
	end
	warn(`[BudgetController] ไม่เจอ {className} ชื่อ "{name}" ใน {SafeFind.describe(root)} ข้ามส่วนนี้`)
	return nil
end

local function signed(amount: number): string
	return if amount < 0 then MINUS .. Format.number(-amount) else Format.number(amount)
end

local function render(): ()
	local total = budget
	local remaining = if total ~= nil then total - spent else 0
	if remainingLabel ~= nil then
		remainingLabel.Text = if total ~= nil then signed(remaining) else "-"
		remainingLabel.TextColor3 = if remaining < 0 then RED else WHITE
	end
	if equationLabel ~= nil then
		equationLabel.Text = if total ~= nil
			then `{Format.number(total)} budget {MINUS} {Format.number(spent)} PC price`
			else "No order yet"
	end
	if headerLabel ~= nil then
		headerLabel.Text = if remaining < 0 then OVER_TITLE else UNDER_TITLE
	end
	if profitLabel ~= nil then
		-- ยังไม่วางอะไรเลย = ยังไม่มีกำไรให้บอก
		local profit = if total ~= nil then total - partsCost else 0
		profitLabel.Text = if total == nil or partsCost == 0
			then ""
			elseif profit < 0 then `Loss {Format.number(-profit)} even if it fits the request`
			else `Profit {Format.number(profit)} if it fits the request`
		profitLabel.TextColor3 = if profit < 0 then RED else WHITE
	end
	local bar = fill
	if bar ~= nil then
		local ratio = if total ~= nil and total > 0 then math.clamp(remaining / total, 0, 1) else 0
		UIAnimator.tween(bar, BAR_INFO, { Size = UDim2.new(UDim.new(ratio, 0), bar.Size.Y) })
	end
end

local function hideChange(): ()
	local label = changeLabel
	if label ~= nil then
		UIAnimator.cancel(label)
		label.Text = ""
	end
end

-- ราคาเครื่องที่เพิ่งเพิ่ม (ส้ม) หรือลด (เขียว) ขึ้นมาแล้วจางหาย
local function showChange(amount: number): ()
	local label = changeLabel
	if label == nil then
		return
	end
	label.Text = if amount > 0 then "+" .. Format.number(amount) else signed(amount)
	label.TextColor3 = if amount > 0 then GREEN else ORANGE
	label.TextTransparency = 0
	UIAnimator.tween(label, CHANGE_FADE_INFO, { TextTransparency = 1 })
end

-- ===== API =====

-- ราคาแคตตาล็อกและต้นทุนรวมของชิ้นบนโต๊ะตอนนี้ (เรียกซ้ำด้วยค่าเดิมได้ ไม่มีผล)
function BudgetController.setSpent(value: number, cost: number): ()
	if value == spent and cost == partsCost then
		return
	end
	local change = spent - value
	spent = value
	partsCost = cost
	render()
	if budget ~= nil and change ~= 0 then
		showChange(change)
	end
end

-- ไม่มีออเดอร์แล้ว (เพิ่งส่งเครื่อง)
function BudgetController.clear(): ()
	budget = nil
	hideChange()
	render()
end

-- ลูกค้าใหม่ให้โจทย์ = เทียบกับงบของคนใหม่ (รวมชิ้นที่วางค้างบนโต๊ะ)
local function onDialogueShow(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.npcId) ~= "string" or payload.npcId == lastNpcId then
		return -- รูปแบบผิด (DialogueController warn ให้แล้ว) หรือลูกค้าคนเดิมคุยรอบส่งมอบเครื่อง
	end
	lastNpcId = payload.npcId
	local model = SafeFind.path(workspace, `{CUSTOMERS_PATH}.{payload.npcId}`)
	local value = if model ~= nil then model:GetAttribute(ScoreConfig.ATTRIBUTES.BUDGET_MAX) else nil
	if typeof(value) ~= "number" then
		warn(`[BudgetController] ไม่มีงบของ {payload.npcId} แผงงบจะไม่แสดงยอด`)
		BudgetController.clear()
		return
	end
	budget = value
	hideChange()
	render()
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController (ผ่าน task.spawn เพราะ SafeFind อาจรอ)
	workshopHud = GUI.WorkshopHUD (nil = หาไม่เจอ warn ไปแล้ว)
]]
function BudgetController.init(workshopHud: GuiObject?): ()
	if initialized or workshopHud == nil then
		return
	end
	initialized = true

	local existing = workshopHud:FindFirstChild(PANEL_NAME)
	local panel: Instance = if existing ~= nil then existing else buildPlaceholder(workshopHud)
	remainingLabel = findIn(panel, "Remaining", "TextLabel") :: TextLabel?
	changeLabel = findIn(panel, "Change", "TextLabel") :: TextLabel?
	equationLabel = findIn(panel, "Equation", "TextLabel") :: TextLabel?
	headerLabel = findIn(panel, "Header", "TextLabel") :: TextLabel?
	profitLabel = findIn(panel, "Profit", "TextLabel") :: TextLabel?
	fill = findIn(panel, "Fill", "GuiObject") :: GuiObject?
	hideChange()
	render()

	local dialogueShow = SafeFind.path(ReplicatedStorage, "Remotes.DialogueShow", "RemoteEvent") :: RemoteEvent?
	if dialogueShow ~= nil then
		dialogueShow.OnClientEvent:Connect(onDialogueShow)
	end
end

return table.freeze(BudgetController)
