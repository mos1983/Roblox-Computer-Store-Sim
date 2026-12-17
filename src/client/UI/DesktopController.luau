--!strict
--[[
	DesktopController.luau — หน้าจอคอมที่เคาน์เตอร์ (คลิก Store.Furnitures.Computer) มีไอคอนแอปให้เลือก
		Shop & Ship  สั่งชิ้นส่วนและดูคลัง (ShopShipController)
		Upgrade      หน้า GUI.Upgrade เดิม (UpgradeController)
		Spec Search  ยังไม่ทำ ไอคอนสีจาง กดไม่ได้
	แอปเปิดทับบนหน้าจอนี้ ปิดแอปแล้วกลับมาที่นี่ / ปุ่ม Shut down กลับหน้าร้าน

	⚠️ MOCKUP: ยังไม่มี UI จริงใน Studio สร้าง Frame "Desktop" ด้วยโค้ด
	ทำ UI จริงเสร็จแล้ววาง Frame ชื่อ "Desktop" ไว้ใน StarterGui.GUI โมดูลนี้จะใช้ตัวนั้นแทนเอง
	ชื่อที่ใช้ข้างใน (ลึกแค่ไหนก็ได้ ไม่มีตัวไหน = warn แล้วข้ามตัวนั้น)
		App_ShopShip / App_Upgrade / App_SpecSearch  GuiButton  ไอคอนแอป
		ShutDown                                     GuiButton  กลับหน้าร้าน
	แสดง/ซ่อนผ่าน UIController (ตาราง SCREENS) เท่านั้น
]]

local UIAnimator = require(script.Parent.UIAnimator)
local UIKit = require(script.Parent.UIKit)

export type Callbacks = {
	onOpenShop: () -> (),
	onOpenUpgrade: () -> (),
	onShutDown: () -> (),
}

local ROOT_NAME: string = "Desktop"
local EDGE: UIAnimator.Edge = "Top"
local ROOT_ZINDEX: number = 0 -- อยู่ใต้ GUI.Upgrade และ ShopShip (แอปเปิดทับ)
local ICON_SIZE: number = 116
local COLORS = UIKit.COLORS
local CARDBOARD = Color3.fromRGB(205, 154, 97)
local CARDBOARD_DARK = Color3.fromRGB(168, 119, 68)
local TAPE = Color3.fromRGB(235, 205, 160)

local DesktopController = {}

local initialized: boolean = false
local root: GuiObject? = nil
local buttons: { GuiButton } = {} -- ปุ่มที่กดได้ ปิดไว้ระหว่างมีแอปเปิดทับ

-- ===== placeholder =====

-- ไอคอนแอปพร้อมชื่อข้างล่าง คืนปุ่มไว้ให้วาดรูปข้างใน
local function makeIcon(parent: Instance, name: string, title: string, index: number, color: Color3): TextButton
	local y = 44 + (index - 1) * 190
	local button = UIKit.button(parent, name, Vector2.new(56, y), Vector2.new(ICON_SIZE, ICON_SIZE), 20, color, 24, "")
	UIKit.shadow(button, COLORS.INNER, 6)
	local label = UIKit.label(parent, name .. "Title", Vector2.new(14, y + ICON_SIZE + 12), Vector2.new(200, 28), 22, COLORS.WHITE, title)
	label.TextXAlignment = Enum.TextXAlignment.Center
	return button
end

-- กล่องกระดาษ + เครื่องหมาย $ มุมขวาล่าง
local function drawShopIcon(button: Instance): ()
	UIKit.frame(button, "BoxBody", Vector2.new(22, 42), Vector2.new(72, 50), CARDBOARD, 5)
	UIKit.frame(button, "BoxLid", Vector2.new(17, 27), Vector2.new(82, 18), CARDBOARD_DARK, 4)
	UIKit.frame(button, "Tape", Vector2.new(51, 27), Vector2.new(14, 34), TAPE, 2)
	local coin = UIKit.frame(button, "Coin", Vector2.new(68, 66), Vector2.new(40, 40), COLORS.GREEN, 20)
	local dollar = UIKit.label(coin, "Dollar", Vector2.zero, Vector2.new(40, 40), 30, COLORS.BLACK, "$")
	dollar.TextXAlignment = Enum.TextXAlignment.Center
end

-- ลูกศรชี้ขึ้น: แท่ง + ปีกสองข้าง
local function drawUpgradeIcon(button: Instance): ()
	UIKit.frame(button, "Stem", Vector2.new(51, 38), Vector2.new(14, 54), COLORS.WHITE, 7)
	for index, rotation in { -45, 45 } do
		local wing = UIKit.frame(button, `Wing{index}`, Vector2.zero, Vector2.new(44, 14), COLORS.WHITE, 7)
		wing.AnchorPoint = Vector2.new(0.5, 0.5)
		wing.Position = UDim2.fromOffset(if index == 1 then 46 else 70, 42)
		wing.Rotation = rotation
	end
end

-- แว่นขยาย
local function drawSearchIcon(button: Instance): ()
	local lens = UIKit.frame(button, "Lens", Vector2.new(28, 26), Vector2.new(46, 46), COLORS.MUTED, 23)
	lens.BackgroundTransparency = 1
	local ring = Instance.new("UIStroke")
	ring.Color = COLORS.MUTED
	ring.Thickness = 8
	ring.Parent = lens
	local handle = UIKit.frame(button, "Handle", Vector2.zero, Vector2.new(34, 12), COLORS.MUTED, 6)
	handle.AnchorPoint = Vector2.new(0.5, 0.5)
	handle.Position = UDim2.fromOffset(81, 79)
	handle.Rotation = 45
end

local function buildPlaceholder(gui: Instance): GuiObject
	local screen = UIKit.screenRoot(gui, ROOT_NAME, ROOT_ZINDEX)

	-- กรอบจอใหญ่กว่าหน้า Upgrade (1700×900) นิดเดียว แอปเปิดแล้วจึงเหมือนเต็มจอคอม
	local monitor = UIKit.frame(screen, "Monitor", Vector2.zero, Vector2.new(1780, 980), COLORS.PANEL, 34)
	monitor.AnchorPoint = Vector2.new(0.5, 0.5)
	monitor.Position = UDim2.fromScale(0.5, 0.5)
	monitor.Active = true
	UIKit.shadow(monitor, COLORS.PANEL_SHADOW, 12)
	UIKit.fitToScreen(monitor, screen)

	local display = UIKit.frame(monitor, "Display", Vector2.new(40, 40), Vector2.new(1700, 900), COLORS.BLUE, 0)
	drawShopIcon(makeIcon(display, "App_ShopShip", "Shop & Ship", 1, COLORS.INNER))
	drawUpgradeIcon(makeIcon(display, "App_Upgrade", "Upgrade", 2, COLORS.GREEN))
	drawSearchIcon(makeIcon(display, "App_SpecSearch", "Spec Search", 3, COLORS.PANEL))
	local soon = UIKit.label(display, "SpecSearchNote", Vector2.new(14, 44 + 2 * 190 + ICON_SIZE + 38), Vector2.new(200, 22), 17, COLORS.WHITE, "Coming soon")
	soon.TextXAlignment = Enum.TextXAlignment.Center

	local taskbar = UIKit.frame(display, "Taskbar", Vector2.new(0, 828), Vector2.new(1700, 72), COLORS.INNER, 0)
	UIKit.label(taskbar, "ShopName", Vector2.new(28, 0), Vector2.new(600, 72), 24, COLORS.WHITE, "STORE COMPUTER")
	UIKit.button(taskbar, "ShutDown", Vector2.new(1496, 12), Vector2.new(180, 48), 21, COLORS.RED, 14, "Shut down")
	return screen
end

-- ===== API =====

-- แสดง/ซ่อนหน้าจอคอม / appOpen = มีแอปเปิดทับอยู่ ไอคอนข้างหลังกดไม่ได้
function DesktopController.setShown(value: boolean, appOpen: boolean, instant: boolean?): ()
	local current = root
	if current == nil then
		return
	end
	for _, button in buttons do
		button.Interactable = value and not appOpen
	end
	if value then
		UIAnimator.slideIn(current, EDGE, instant)
	else
		UIAnimator.slideOut(current, EDGE, instant)
	end
end

-- เริ่มระบบ เรียกครั้งเดียวจาก UIController (gui = PlayerGui.GUI) คืนตัวแม่ไว้ให้ UIController รีเซ็ตปุ่มตอนซ่อน
function DesktopController.init(gui: Instance?, callbacks: Callbacks): GuiObject?
	if initialized or gui == nil then
		return root
	end
	initialized = true

	local existing = gui:FindFirstChild(ROOT_NAME)
	local screen: GuiObject = if existing ~= nil and existing:IsA("GuiObject") then existing else buildPlaceholder(gui)
	screen.Visible = false
	root = screen

	local function bind(name: string, onActivated: () -> ()): ()
		local button = UIKit.findIn(screen, name, "GuiButton") :: GuiButton?
		if button ~= nil then
			table.insert(buttons, button)
			button.Activated:Connect(onActivated)
		end
	end
	bind("App_ShopShip", callbacks.onOpenShop)
	bind("App_Upgrade", callbacks.onOpenUpgrade)
	bind("ShutDown", callbacks.onShutDown)

	local specSearch = UIKit.findIn(screen, "App_SpecSearch", "GuiButton") :: GuiButton?
	if specSearch ~= nil then
		specSearch.Interactable = false -- ยังไม่ทำแอปนี้
	end
	return screen
end

return table.freeze(DesktopController)
