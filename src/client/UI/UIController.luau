--!strict
--[[
	UIController.luau — ศูนย์กลางของหน้าจอทั้งหมด
	เปลี่ยนหน้าจอผ่าน UIController.goTo() เท่านั้น (กฎใน CLAUDE.md)

	หน้าจอแต่ละหน้ากำหนดไว้ในตาราง SCREENS ที่เดียว: UI ไหนแสดง กล้องอยู่โหมดไหน
	เอียงกล้องตามเคอร์เซอร์ได้ไหม คลิกวัตถุ 3D ได้ไหม — จะเพิ่มหน้าใหม่ก็แค่เพิ่มแถว
	ถ้าหน้าใหม่กล้องอยู่คนละห้องกับหน้าเดิม goTo จะใช้ LoadingScreen.transition() บังจอให้เอง
	(ห้องเดียวกันแต่คนละจุด เช่น Workshop ↔ Assemble กล้องเลื่อนไปเองโดยไม่มีจอโหลด)

	GUI อยู่บน Roblox cloud: หา instance ผ่าน SafeFind ถ้าไม่เจอจะ warn แล้วข้ามเฉพาะส่วนนั้น
	ปุ่มทุกตัวผูกจากไฟล์นี้ ห้ามฝัง LocalScript ไว้ในปุ่ม
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local SafeFind = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("SafeFind"))
local UIAnimator = require(script.Parent.UIAnimator)
local UISound = require(script.Parent.UISound)
local ButtonEffect = require(script.Parent.ButtonEffect)
local LoadingScreen = require(script.Parent.LoadingScreen)
local DialogueController = require(script.Parent.DialogueController)
local BalanceController = require(script.Parent.BalanceController)
local QuestController = require(script.Parent.QuestController)
local UpgradeController = require(script.Parent.UpgradeController)
local AssembleController = require(script.Parent.AssembleController)
local OrderController = require(script.Parent.OrderController)
local BudgetController = require(script.Parent.BudgetController)
local ResultController = require(script.Parent.ResultController)
local DesktopController = require(script.Parent.DesktopController)
local ShopShipController = require(script.Parent.ShopShipController)
local CameraController = require(script.Parent.Parent.Camera.CameraController)
local InteractionService = require(script.Parent.Parent.Interaction.InteractionService)

export type ScreenName = "Title" | "Store" | "Desktop" | "ShopShip" | "Upgrade" | "Workshop" | "Assemble" | "Result"

type ScreenState = {
	title: boolean, -- PlayerGui.Title.Enabled
	main: boolean, -- GUI.Main.Visible
	upgrade: boolean, -- GUI.Upgrade.Visible
	workshop: boolean, -- GUI.Workshop.Visible
	workshopHud: boolean, -- GUI.WorkshopHUD.Visible (Day + Require ใช้ร่วมกันหน้า Workshop / Assemble)
	assemble: boolean, -- GUI.AssembleDock (AssembleController คุม)
	result: boolean, -- GUI.Result หน้าคะแนน (ResultController คุม)
	desktop: boolean?, -- GUI.Desktop หน้าจอคอม (DesktopController คุม) ไม่ใส่ = ซ่อน
	shopShip: boolean?, -- GUI.ShopShip แอปสั่งของ (ShopShipController คุม) ไม่ใส่ = ซ่อน
	blur: boolean, -- เบลอฉากหลัง (BlurEffect "UIBlur" ใน Lighting)
	camera: CameraController.CameraMode,
	look: boolean, -- เอียงกล้องตามเคอร์เซอร์
	interact: boolean, -- คลิกวัตถุ 3D ได้
	loadingText: string?, -- ข้อความบนจอโหลด ตอนเข้าหน้านี้จากหน้าที่กล้องอยู่คนละห้อง
}

--[[
	สถานะของทุกหน้าจอ (GUI.Enabled เปิดค้างตลอด จึงไม่อยู่ในตาราง)
	- Desktop : คลิกคอมที่เคาน์เตอร์ Main เลื่อนลงไปหลบ ฉากหลังเบลอ มีไอคอนแอปให้เลือก Shut down กลับ Store
	- ShopShip / Upgrade: แอปเปิดทับบน Desktop (Desktop แสดงค้างอยู่ข้างหลัง) ปิดแอปแล้วกลับ Desktop
	- Workshop: เข้า-ออกจาก Store ผ่านจอโหลดเสมอ (กล้องคนละห้อง) Main ซ่อน Workshop แสดง เอียงกล้องได้
	  ปุ่ม Workshop.BackToShopButton กลับ Store ผ่านจอโหลดด้วย loadingText ของ Store
	  คลิก Assemble Table ได้ (ไปหน้า Assemble)
	- WorkshopHUD (Day + Require) แสดงทั้งหน้า Workshop และ Assemble ตอนสลับสองหน้านี้จึงอยู่นิ่ง ไม่เลื่อนเข้า-ออก
	- Assemble: คลิกโต๊ะประกอบแล้วกล้องเลื่อนจาก CamPart2 ไป CamPart3 (ห้องเดียวกัน ไม่มีจอโหลด)
	  GUI.Workshop ซ่อน (Balance / ปุ่ม / ข้อความ hint ไม่บังโต๊ะ) เหลือ WorkshopHUD กับ UI ของ AssembleController
	  เปิดการคลิก 3D ไว้ให้คลิกช่องบนโต๊ะ (Slots) สลับหมวดใน AssembleDock (AssembleController)
	  กด Q หรือปุ่ม CloseTable ของ GUI.AssembleDock กลับหน้า Workshop / Submit แล้วกลับ Store
	- Result  : หน้าคะแนน แสดงหลังคุยส่งมอบเครื่องจบ Main ซ่อน (ลูกค้าคนใหม่ที่มาถึงจะรอใน Main เหมือนหน้า Upgrade)
	  กด Continue กลับ Store
	- Main.SettingButton ยังไม่มีหน้า Setting ปล่อยไว้ไม่ผูกอะไร
]]
local SCREENS: { [ScreenName]: ScreenState } = {
	Title = {
		title = true, main = false, upgrade = false, workshop = false, workshopHud = false, assemble = false, result = false, blur = false,
		camera = "Store", look = false, interact = false,
	},
	Store = {
		title = false, main = true, upgrade = false, workshop = false, workshopHud = false, assemble = false, result = false, blur = false,
		camera = "Store", look = true, interact = true,
		loadingText = "กำลังกลับสู่หน้าร้าน",
	},
	Desktop = {
		title = false, main = false, upgrade = false, workshop = false, workshopHud = false, assemble = false, result = false, blur = true,
		desktop = true,
		camera = "Store", look = false, interact = false,
	},
	ShopShip = {
		title = false, main = false, upgrade = false, workshop = false, workshopHud = false, assemble = false, result = false, blur = true,
		desktop = true, shopShip = true,
		camera = "Store", look = false, interact = false,
	},
	Upgrade = {
		title = false, main = false, upgrade = true, workshop = false, workshopHud = false, assemble = false, result = false, blur = true,
		desktop = true,
		camera = "Store", look = false, interact = false,
	},
	Workshop = {
		title = false, main = false, upgrade = false, workshop = true, workshopHud = true, assemble = false, result = false, blur = false,
		camera = "Workshop", look = true, interact = true,
		loadingText = "กำลังเข้าสู่ห้องประกอบ",
	},
	Assemble = {
		title = false, main = false, upgrade = false, workshop = false, workshopHud = true, assemble = true, result = false, blur = false,
		camera = "Assemble", look = true, interact = true,
	},
	Result = {
		title = false, main = false, upgrade = false, workshop = false, workshopHud = false, assemble = false, result = true, blur = true,
		camera = "Store", look = false, interact = false,
	},
}

-- ปุ่มออกจากหน้า Assemble กลับ Workshop (ชั่วคราวจนกว่าจะมีปุ่มบน UI)
local LEAVE_ASSEMBLE_KEY: Enum.KeyCode = Enum.KeyCode.Q

-- ขอบจอที่ frame เลื่อนเข้า-ออก: Main หลบลงขอบล่าง ส่วน Upgrade ลงมาจากขอบบน
-- Workshop เลื่อนลงขอบล่างตอนเข้าหน้า Assemble (ห้องเดียวกัน ไม่มีจอโหลด) ส่วนเข้า-ออกจาก Store เปลี่ยนหลังจอโหลด
-- WorkshopHUD เปลี่ยนหลังจอโหลดเสมอ (Workshop ↔ Assemble แสดงค้าง) ใส่ขอบไว้เพราะ slideIn/slideOut ต้องใช้
local MAIN_EDGE: UIAnimator.Edge = "Bottom"
local UPGRADE_EDGE: UIAnimator.Edge = "Top"
local WORKSHOP_EDGE: UIAnimator.Edge = "Bottom"
local WORKSHOP_HUD_EDGE: UIAnimator.Edge = "Top"

-- ScreenGui ถูก clone มาทั้งก้อน ถ้าตัวแม่มาแล้วแต่หาลูกไม่เจอ แปลว่าชื่อผิด ไม่ต้องรอนาน
local CHILD_TIMEOUT: number = 2

local UIController = {}

local initialized: boolean = false
local current: ScreenName? = nil
local transitioning: boolean = false -- กำลังอยู่หลังจอโหลด
local pendingScreen: ScreenName? = nil -- คำสั่ง goTo ที่เข้ามาระหว่างจอโหลด ทำต่อหลังจอโหลดหายไป

local titleGui: ScreenGui? = nil
local mainFrame: GuiObject? = nil
local upgradeFrame: GuiObject? = nil
local workshopFrame: GuiObject? = nil
local workshopHudFrame: GuiObject? = nil
local desktopFrame: GuiObject? = nil
local shopShipFrame: GuiObject? = nil

local function setFrameShown(frame: GuiObject?, shown: boolean, edge: UIAnimator.Edge, instant: boolean?): ()
	if frame == nil then
		return -- หาไม่เจอตั้งแต่ตอน init (SafeFind warn ไปแล้ว)
	end
	if shown then
		UIAnimator.slideIn(frame, edge, instant)
	else
		UIAnimator.slideOut(frame, edge, instant)
		ButtonEffect.resetWithin(frame)
	end
end

-- ใช้สถานะของหน้าจอ ยกเว้น interact ที่ goTo คุมเอง เพราะต้องปิดไว้ตลอดช่วงจอโหลด
local function applyScreen(state: ScreenState, instant: boolean?): ()
	-- Title เป็น ScreenGui ใช้ .Enabled (tween ไม่ได้)
	local title = titleGui
	if title ~= nil then
		title.Enabled = state.title
		if not state.title then
			ButtonEffect.resetWithin(title)
		end
	end
	setFrameShown(mainFrame, state.main, MAIN_EDGE, instant)
	setFrameShown(upgradeFrame, state.upgrade, UPGRADE_EDGE, instant)
	setFrameShown(workshopFrame, state.workshop, WORKSHOP_EDGE, instant)
	setFrameShown(workshopHudFrame, state.workshopHud, WORKSHOP_HUD_EDGE, instant)
	AssembleController.setShown(state.assemble, instant)
	ResultController.setShown(state.result, instant)
	local desktop, shopShip = state.desktop == true, state.shopShip == true
	DesktopController.setShown(desktop, shopShip or state.upgrade, instant)
	ShopShipController.setShown(shopShip, instant)
	if desktopFrame ~= nil and (not desktop or shopShip or state.upgrade) then
		ButtonEffect.resetWithin(desktopFrame) -- ไอคอนที่เพิ่งกดถูกแอปทับ ไม่ให้ค้างขนาด hover
	end
	if shopShipFrame ~= nil and not shopShip then
		ButtonEffect.resetWithin(shopShipFrame)
	end
	if state.blur then
		UIAnimator.blurIn(instant)
	else
		UIAnimator.blurOut(instant)
	end

	CameraController.setMode(state.camera)
	CameraController.setLookEnabled(state.look)
end

--[[
	เปลี่ยนไปหน้าจอ screen (instant = ข้าม animation ทั้งหมด ใช้ตอนเริ่มเกม)
	ถ้ากล้องต้องย้ายห้อง (เช่น Store → Workshop) จะเอา LoadingScreen บังจอ แล้วเปลี่ยนทุกอย่างทันทีหลังจอ
	ห้ามเลื่อนกล้องข้ามห้องเพราะจะทะลุกำแพง (กฎใน CLAUDE.md) ระหว่างนั้นปิดการคลิกวัตถุ 3D ไว้
	ห้องเดียวกัน (เช่น Workshop → Assemble) ไม่มีจอโหลด CameraController เลื่อนกล้องไปจุดใหม่เอง
	ไม่ yield: จอโหลดทำงานใน task แยก ผู้เรียกไม่ต้องรอ
	เรียกซ้อนได้ ผลสุดท้ายเป็นของคำสั่งล่าสุดเสมอ (ระหว่างจอโหลด คำสั่งใหม่จะรอทำต่อหลังจอโหลดหายไป)
]]
function UIController.goTo(screen: ScreenName, instant: boolean?): ()
	local state = SCREENS[screen]
	if state == nil then
		warn(`[UIController] ไม่รู้จักหน้าจอ "{screen}"`)
		return
	end
	if transitioning then
		pendingScreen = screen
		return
	end
	if screen == current and not instant then
		return
	end
	local previous = current
	current = screen

	local roomChanges = previous ~= nil and not CameraController.isSameRoom(SCREENS[previous].camera, state.camera)
	if instant or not roomChanges then
		applyScreen(state, instant)
		InteractionService.setEnabled(state.interact)
		return
	end

	transitioning = true
	InteractionService.setEnabled(false)
	task.spawn(function(): ()
		LoadingScreen.transition(state.loadingText, function(): ()
			applyScreen(state, true) -- อยู่หลังจอโหลดแล้ว ไม่ต้องมี animation
		end)
		transitioning = false
		InteractionService.setEnabled(state.interact)

		local pending = pendingScreen
		pendingScreen = nil
		if pending ~= nil then
			UIController.goTo(pending)
		end
	end)
end

-- หน้าจอที่แสดงอยู่ตอนนี้ (nil = ยังไม่ได้ init)
function UIController.getCurrent(): ScreenName?
	return current
end

-- ผูกปุ่มจาก path ใต้ parent (parent เป็น nil = หาตัวแม่ไม่เจอ warn ไปแล้ว ข้ามได้เลย)
local function bindButton(parent: Instance?, path: string, onActivated: () -> ()): ()
	if parent == nil then
		return
	end
	local button = SafeFind.path(parent, path, "GuiButton", CHILD_TIMEOUT) :: GuiButton?
	if button ~= nil then
		button.Activated:Connect(onActivated)
	end
end

-- ใส่ ButtonEffect ให้ทุกปุ่มใต้ root รวมถึงปุ่มที่ถูกสร้างเพิ่มทีหลัง
local function applyButtonEffects(root: Instance): ()
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("GuiButton") then
			ButtonEffect.apply(descendant)
		end
	end
	root.DescendantAdded:Connect(function(descendant: Instance): ()
		if descendant:IsA("GuiButton") then
			ButtonEffect.apply(descendant)
		end
	end)
end

-- เตือนถ้ายังมีสคริปต์ฝังอยู่ใน GUI (เช่น OnClick ใน Title.Buttons.Play) ต้องไปลบเองใน Studio
local function warnEmbeddedScripts(root: Instance): ()
	for _, descendant in root:GetDescendants() do
		if descendant:IsA("BaseScript") then
			warn(`[UIController] เจอสคริปต์ฝังอยู่ใน GUI: {SafeFind.describe(descendant)} ควรลบใน Studio เพราะปุ่มทุกตัวคุมผ่าน UIController แล้ว`)
		end
	end
end

-- บอก server ว่าผู้เล่นกด Play แล้ว (เริ่มนับเวลา spawn ลูกค้า) เรียกผ่าน task.spawn เพราะ SafeFind อาจรอ
local function notifyGameStarted(): ()
	local remote = SafeFind.path(ReplicatedStorage, "Remotes.GameStarted", "RemoteEvent") :: RemoteEvent?
	if remote ~= nil then
		remote:FireServer()
	end
end

--[[
	ลงทะเบียนวัตถุ 3D ใต้ Workspace ที่คลิกแล้วไปหน้า screen (ต้องมี Highlight เป็นลูกตรงถึงจะไฮไลต์ตอนชี้)
	อยู่ใน Workspace อาจต้องรอโหลด จึงเรียกผ่าน task.spawn ไม่ให้หน่วงส่วน UI
]]
local function registerClickable(path: string, screen: ScreenName): ()
	local target = SafeFind.path(workspace, path)
	if target == nil then
		return
	end
	-- ไม่มี Highlight ก็ยังคลิกได้ แค่ไม่มีไฮไลต์ตอนชี้
	local highlight = SafeFind.path(target, "Highlight", "Highlight", CHILD_TIMEOUT) :: Highlight?
	InteractionService.register(target, function(): ()
		UIController.goTo(screen)
	end, highlight)
end

-- กดปุ่มออกตอนอยู่หน้า Assemble กลับ Workshop (ไม่นับตอนพิมพ์ในช่องข้อความ = gameProcessedEvent)
local function onInputBegan(input: InputObject, gameProcessedEvent: boolean): ()
	if gameProcessedEvent then
		return
	end
	if input.KeyCode == LEAVE_ASSEMBLE_KEY and current == "Assemble" then
		UIController.goTo("Workshop")
	end
end

--[[
	เริ่มระบบ UI เรียกครั้งเดียวจาก init.client.luau หลัง CameraController และ InteractionService
	ลำดับ: เริ่มหาเสียง UI → หา ScreenGui/frame หลัก → เตรียมจอโหลด → เข้าหน้า Title ทันที → ผูกปุ่ม
	→ ใส่เอฟเฟกต์ปุ่ม → ลงทะเบียน Computer / Assemble Table → ปุ่ม Q
	→ เริ่ม DialogueController / BalanceController / QuestController / UpgradeController / OrderController
	ปุ่ม Play ส่ง Remotes.GameStarted ให้ server เริ่มส่งลูกค้าและส่งข้อมูลร้าน (เงิน / อัปเกรด / เควส)
]]
function UIController.init(): ()
	if initialized then
		return
	end
	initialized = true

	UISound.init() -- ไม่ yield หาเสียงใน background (ยังหาไม่เจอ = เงียบไปก่อน)

	local playerGui = SafeFind.path(Players.LocalPlayer, "PlayerGui", "PlayerGui")
	if playerGui == nil then
		return
	end

	titleGui = SafeFind.path(playerGui, "Title", "ScreenGui") :: ScreenGui?
	local gui = SafeFind.path(playerGui, "GUI", "ScreenGui") :: ScreenGui?
	if gui ~= nil then
		gui.Enabled = true -- เปิดค้างไว้ตลอด สลับหน้าด้วย Visible ของ frame ข้างในแทน
		mainFrame = SafeFind.path(gui, "Main", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
		upgradeFrame = SafeFind.path(gui, "Upgrade", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
		workshopFrame = SafeFind.path(gui, "Workshop", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
		workshopHudFrame = SafeFind.path(gui, "WorkshopHUD", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
		desktopFrame = DesktopController.init(gui, {
			onOpenShop = function(): ()
				UIController.goTo("ShopShip")
			end,
			onOpenUpgrade = function(): ()
				UIController.goTo("Upgrade")
			end,
			onShutDown = function(): ()
				UIController.goTo("Store")
			end,
		})
		shopShipFrame = ShopShipController.init(gui, {
			onClose = function(): ()
				UIController.goTo("Desktop")
			end,
			reservedCount = AssembleController.countOnTable,
		})
	end

	-- ต้องมาหลังหา Title/GUI เจอ: ของใน StarterGui มาพร้อมกัน PlayerGui.Loading ตัวจริง (ถ้ามี) จะมาถึงแล้ว
	LoadingScreen.init(playerGui)

	-- เข้าหน้า Title ทันที ไม่ว่าใน Studio จะเปิด/ปิด frame ไหนค้างไว้
	UIController.goTo("Title", true)

	bindButton(titleGui, "Buttons.Play", function(): ()
		UIController.goTo("Store")
		task.spawn(notifyGameStarted)
	end)
	bindButton(mainFrame, "WorkshopButton", function(): ()
		UIController.goTo("Workshop")
	end)
	bindButton(upgradeFrame, "Body.Header.Close", function(): ()
		UIController.goTo("Desktop")
	end)
	bindButton(workshopFrame, "BackToShopButton", function(): ()
		UIController.goTo("Store")
	end)

	local title = titleGui
	if title ~= nil then
		applyButtonEffects(title)
		warnEmbeddedScripts(title)
	end
	if gui ~= nil then
		applyButtonEffects(gui)
		warnEmbeddedScripts(gui)
	end

	task.spawn(registerClickable, "Store.Furnitures.Computer", "Desktop")
	task.spawn(registerClickable, "Workshop.Furnitures.Assemble Table", "Assemble")
	UserInputService.InputBegan:Connect(onInputBegan)
	task.spawn(ResultController.init, gui, function(): ()
		UIController.goTo("Store")
	end)
	-- คุยจบแล้วมีผลคะแนน (= เพิ่งคุยส่งมอบเครื่อง) ไปหน้าคะแนนก่อน / คุยรับออเดอร์จบ = อยู่หน้าร้านต่อ
	task.spawn(DialogueController.init, mainFrame, function(npcId: string): ()
		if ResultController.prepare(npcId) then
			UIController.goTo("Result")
		end
	end)
	local assembleDock = if gui ~= nil then SafeFind.path(gui, "AssembleDock", "GuiObject", CHILD_TIMEOUT) :: GuiObject? else nil
	task.spawn(BalanceController.init, mainFrame, upgradeFrame, workshopFrame, assembleDock, shopShipFrame)
	task.spawn(QuestController.init, mainFrame)
	task.spawn(UpgradeController.init, upgradeFrame)
	task.spawn(OrderController.init, workshopHudFrame, ShopShipController.setOrderText)
	task.spawn(BudgetController.init, workshopHudFrame)
	task.spawn(AssembleController.init, gui, {
		onOpenTable = function(): ()
			UIController.goTo("Assemble")
		end,
		onBack = function(): ()
			UIController.goTo("Workshop")
		end,
		onSubmitted = function(): ()
			OrderController.clear()
			BudgetController.clear()
			UIController.goTo("Store")
		end,
		onSpentChanged = BudgetController.setSpent,
		-- ระหว่างลากชิ้นส่วนปิดการเอียงกล้อง ปล่อยแล้วกลับเป็นค่าของหน้าที่อยู่ตอนนี้
		setCameraLook = function(enabled: boolean): ()
			local screen = current
			CameraController.setLookEnabled(enabled and screen ~= nil and SCREENS[screen].look)
		end,
	})
end

return table.freeze(UIController)
