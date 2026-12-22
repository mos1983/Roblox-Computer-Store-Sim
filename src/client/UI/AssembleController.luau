--!strict
--[[
	AssembleController.luau — หน้า Assemble (โต๊ะประกอบ) ใช้ UI จริง GUI.AssembleDock
	ประกอบลงเคสจริง (Assemble V2 ดู docs/ASSEMBLE_V2.md) ลำดับล็อกไว้ ข้ามขั้นไม่ได้:
		1. Case       คลิกการ์ด → เคสตั้งอยู่และปิดฝา ผู้เล่นถอดฝา (คลิกฝาหรือปุ่ม) และกดปุ่มนอนเคสเอง ลำดับไหนก่อนก็ได้
		2. Mainboard  ปลดล็อกเมื่อมี Case แล้ว คลิกการ์ด → บอร์ดเลื่อนลงในเคส
		3. หมวดที่เหลือ (CPU / RAM / GPU / Storage / PSU) ปลดล็อกเมื่อมีทั้ง Case และ Mainboard
		   คลิกการ์ด → กล้องซูมไปที่ช่อง CPU คลิกจุดเขียวทีละขั้น RAM กดค้างลากลงจนล็อกทีละแท่ง ชิ้นอื่นลงเสียบเอง (Assemble/Installer)
		   CPU, RAM, GPU, NVMe ลงบนเมนบอร์ด / PSU, SATA SSD (2.5"), HDD (3.5") ลงช่องในเคส
			4. พัดลมเคส  ใส่ชิ้นอื่นครบแล้วปุ่ม INSTALL FANS ใน BenchBar เป็นสีเขียว กดแล้วติดพัดลมที่แถมมากับเคสทีละตัว (Installer.startFans)
			   ยังไม่ครบ = Submit ไม่ได้ ("INSTALL FANS") ตรวจฝั่ง client อย่างเดียว / ติดแล้วถอดชิ้นอื่นได้ พัดลมยังอยู่
		ข้อ 2-4 ทำได้เฉพาะตอนเคสนอนและเปิดฝา
	กล้อง: คลิกขวาค้างลาก = หมุน / ลูกกลิ้ง = ซูม (Camera/OrbitCamera) ของ 3D บนโต๊ะอยู่ใน Assemble/Workbench
	แถบปุ่มล่างกลางจอ (ซ่อนแผง / ฝา / ท่าเคส) และแถบบอกขั้นตอน สร้างด้วยโค้ด รอ UI จริงใน Studio
	Submit แล้วเคสปิดฝาและตั้งขึ้นเองก่อนส่ง
	เปลี่ยนรุ่นหรือเอา Case / Mainboard ออกไม่ได้ถ้ายังมีชิ้นที่ต้องวางหลังมันอยู่ (ต้องเอาออกให้หมดก่อน)
	คลิกการ์ดที่เลือกอยู่ซ้ำ = เอาออกจากโต๊ะ / คลิกชิ้นบนโต๊ะ = สลับไปแท็บหมวดนั้น
	ความเข้ากันได้ (CompatibilityRules): การ์ดที่ใส่กับของบนโต๊ะไม่ได้ขึ้นป้าย NO FIT วางไม่ได้ (ชี้หรือกดเพื่อดูเหตุผลใน Hint)
		ไฟไม่พอขึ้นป้าย LOW PSU วางได้ แต่ Submit ไม่ได้จนกว่าจะแก้ ("CHECK PSU")
	คลัง (State/ShopState): การ์ดบอกจำนวนที่เหลือหลังหักชิ้นที่วางบนโต๊ะแล้ว เหลือ 0 = การ์ดเป็นสีเทา OUT OF STOCK วางไม่ได้
		ต้องไปสั่งในแอป Shop & Ship ก่อน ของบนโต๊ะไม่หายระหว่างออกไปสั่ง / server ตัดของจริงตอน Submit
	ครบแล้วกด Submit (ซีพียูมีการ์ดจอในตัว = ไม่ใส่ GPU ก็ได้) → ส่ง Remotes.SubmitBuild (npcId, BuildSelection) → server ตรวจซ้ำแล้วลูกค้าเดินออก

	instance ที่ใช้ (อยู่ในไฟล์ place ไม่อยู่ใน git)
		Workspace.Workshop.Furnitures.Assemble Table.Slots.Case  Part ล่องหน จุดวางเคส (ผิวบนของ part = พื้นเคส)
			Case.Label  SurfaceGui ชื่อหมวด แสดงตอนยังไม่มีเคส
		ReplicatedStorage.Model.Parts.<หมวด>.<แบบ>  model ของแต่ละรุ่น (เลือกแบบและแสดงภาพหมุนบนการ์ดผ่าน PartPreview)
			pivot ของ model = จุดที่มันเสียบ ชื่อจุด snap และชิ้นที่ขยับได้ดูหัวไฟล์ Workbench / Installer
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
				Stock (TextLabel) จำนวนที่เหลือ ไม่มีใน Studio = สร้างด้วยโค้ดมุมขวาบน
				SoldOut (GuiObject) ทับทั้งการ์ดตอนของหมด ไม่มีใน Studio = สร้างด้วยโค้ด
		Dock.Stats.StatTitle / StatName / BuildDraw / CpuTemp (RichText)
		Dock.Stats.Perf|Power|Heat .Label .Value .Unit  (กล่อง Heat แสดง TIER เพราะแคตตาล็อกไม่มีข้อมูลความร้อน)
		Submit (GuiButton มี Label) / CloseTable (GuiButton)

	ยังไม่ทำ: ปุ่ม Guidebook / Settings, กล่อง PC Case ตรงกลางจอ
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SafeFind = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("SafeFind"))
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local Enums = require(Shared:WaitForChild("Data"):WaitForChild("Enums"))
local Components = require(Shared:WaitForChild("Data"):WaitForChild("Components"))
local BuildRules = require(Shared:WaitForChild("BuildRules"))
local CompatibilityRules = require(Shared:WaitForChild("CompatibilityRules"))
local EconomyRules = require(Shared:WaitForChild("EconomyRules"))
local UIAnimator = require(script.Parent.UIAnimator)
local UIKit = require(script.Parent.UIKit)
local PartPreview = require(script.Parent.PartPreview)
local Workbench = require(script.Parent.Parent.Assemble.Workbench)
local Installer = require(script.Parent.Parent.Assemble.Installer)
local OrbitCamera = require(script.Parent.Parent.Camera.OrbitCamera)
local InteractionService = require(script.Parent.Parent.Interaction.InteractionService)
local ShopState = require(script.Parent.Parent.State.ShopState)
local Format = require(script.Parent.Parent.Util.Format)
local PartText = require(script.Parent.Parent.Util.PartText)

type Category = Types.Category
type AnyPart = Types.AnyPart
type BuildSelection = BuildRules.BuildSelection

export type Callbacks = {
	onOpenTable: () -> (), -- คลิกช่องบนโต๊ะตอนยังไม่อยู่หน้า Assemble (ช่องบังโต๊ะอยู่ จึงต้องพาเข้าหน้า Assemble แทน)
	onBack: () -> (), -- ปุ่ม CloseTable (กลับหน้า Workshop)
	onSubmitted: () -> (), -- ส่งเครื่องแล้ว (กลับหน้าร้านไปดูลูกค้าเดินออก)
	onSpentChanged: (price: number, cost: number) -> (), -- ราคาขายและต้นทุนรวมของชิ้นบนโต๊ะ (BudgetController) เรียกซ้ำด้วยค่าเดิมได้
}

type StatBox = { label: TextLabel, value: TextLabel, unit: TextLabel }

-- แถบล่างกลางจอ (สร้างด้วยโค้ด)
type BenchBar = {
	controls: Frame, -- ปุ่มปกติ ซ่อนระหว่างติดตั้งทีละขั้น
	panel: TextButton,
	lid: TextButton,
	tilt: TextButton,
	fans: TextButton,
	steps: Frame,
	stepCount: TextLabel,
	stepText: TextLabel,
	cancel: TextButton,
}

type Ui = {
	root: GuiObject,
	dock: GuiObject,
	bench: BenchBar,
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
local SLOT_LABEL_NAME: string = "Label"
local TAB_PREFIX: string = "Tab_"
local TEMPLATE_NAME: string = "Card1"
local STOCK_LABEL_NAME: string = "Stock"
local SOLD_OUT_NAME: string = "SoldOut"
local EDGE: UIAnimator.Edge = "Bottom"
local PANEL_EDGE: UIAnimator.Edge = "Left"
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

local AssembleController = {}

local initialized: boolean = false
local ui: Ui? = nil
local callbacks: Callbacks? = nil
local shown: boolean = false

local slots: { [Category]: BasePart } = {}
local tableModel: Instance? = nil
local tableHighlight: Highlight? = nil
local panelHidden: boolean = false -- ผู้เล่นซ่อนแผงซ้ายไว้
local stepping: boolean = false -- กำลังรอคลิกทีละขั้น (แผงซ้ายซ่อนชั่วคราว)
local submitting: boolean = false -- กำลังปิดฝาและตั้งเคสก่อนส่ง
local selection: BuildSelection = {}
local orderNpcId: string? = nil -- ลูกค้าที่กำลังรอเครื่อง (ได้จาก DialogueShow)
local lastOrderNpcId: string? = nil -- ลูกค้าคนล่าสุดที่รับออเดอร์ไปแล้ว (ส่งเครื่องแล้วก็ยังจำไว้)
local submitRemote: RemoteEvent? = nil

local currentCategory: Category = "Case"
local cards: { [string]: GuiObject } = {} -- id → การ์ดของหมวดที่แสดงอยู่
local hoveredPart: AnyPart? = nil
local hintVersion: number = 0 -- กันข้อความเตือนเก่ามาเขียนทับข้อความใหม่
local stepTextNow: string = "" -- ข้อความขั้นปัจจุบัน (คืนให้หลังข้อความเตือนในแถบขั้นตอนหมดเวลา)
local stepWarnVersion: number = 0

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

-- แถบปุ่มล่างกลางจอ อยู่ใน root จึงเลื่อนเข้า-ออกพร้อมแผงซ้าย
local function createBenchBar(root: GuiObject): BenchBar
	local bar = Instance.new("Frame")
	bar.Name = "BenchBar"
	bar.AnchorPoint = Vector2.new(0.5, 1)
	bar.Position = UDim2.new(0.5, 15, 1, -29)
	bar.Size = UDim2.fromOffset(820, 77)
	bar.BackgroundTransparency = 1
	bar.Parent = root
	UIKit.fitToScreen(bar, root)

	local colors = UIKit.COLORS
	local controls = UIKit.frame(bar, "Controls", Vector2.zero, Vector2.new(820, 77), colors.PANEL, 0)
	controls.BackgroundTransparency = 1
	local function button(name: string, order: number): TextButton
		local created = UIKit.button(controls, name, Vector2.new(order * 208, 0), Vector2.new(194, 70), 22, colors.BLUE, 12, "")
		UIKit.shadow(created, colors.PANEL_SHADOW, 7)
		return created
	end

	local steps = UIKit.frame(bar, "Steps", Vector2.zero, Vector2.new(820, 77), colors.PANEL, 12)
	UIKit.shadow(steps, colors.PANEL_SHADOW, 7)
	steps.Visible = false
	local stepCount = UIKit.label(steps, "Count", Vector2.new(24, 0), Vector2.new(120, 77), 24, colors.GREEN, "")
	local stepText = UIKit.label(steps, "Text", Vector2.new(140, 0), Vector2.new(510, 77), 26, colors.WHITE, "")
	stepText.TextWrapped = true
	local cancel = UIKit.button(steps, "Cancel", Vector2.new(664, 12), Vector2.new(140, 53), 24, colors.RED, 10, "CANCEL")
	return {
		controls = controls,
		panel = button("Panel", 0),
		lid = button("Lid", 1),
		tilt = button("Tilt", 2),
		fans = button("Fans", 3),
		steps = steps,
		stepCount = stepCount,
		stepText = stepText,
		cancel = cancel,
	}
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

	local dock = SafeFind.path(root, "Dock", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	local spent = SafeFind.path(root, "Dock.BalanceBox.Spent", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local typeTitle = SafeFind.path(root, "Dock.Models.TypeTitle", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local hint = SafeFind.path(root, "Dock.Models.Hint", "TextLabel", CHILD_TIMEOUT) :: TextLabel? -- ไม่มีก็แค่ไม่มีคำแนะนำ
	local list = SafeFind.path(root, "Dock.Models.List", "ScrollingFrame", CHILD_TIMEOUT) :: ScrollingFrame?
	local template = SafeFind.path(root, `Dock.Models.List.{TEMPLATE_NAME}`, "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	local stats = SafeFind.path(root, "Dock.Stats", "GuiObject", CHILD_TIMEOUT)
	local submit = SafeFind.path(root, "Submit", "GuiButton", CHILD_TIMEOUT) :: GuiButton?
	local submitLabel = SafeFind.path(root, "Submit.Label", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local close = SafeFind.path(root, "CloseTable", "GuiButton", CHILD_TIMEOUT) :: GuiButton?
	if dock == nil or spent == nil or typeTitle == nil or list == nil or template == nil or stats == nil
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
		dock = dock,
		bench = createBenchBar(root),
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

-- ===== คลัง =====

-- จำนวนที่ยังหยิบมาวางได้: ของในคลังหักชิ้นที่วางบนโต๊ะแล้ว
local function remainingStock(part: AnyPart): number
	local onTable = if selection[part.category] == part.id then 1 else 0
	return math.max(ShopState.getStock(part.id) - onTable, 0)
end

-- วางรุ่นนี้ไม่ได้เพราะของหมด (รุ่นที่วางอยู่แล้วไม่นับ)
local function isOutOfStock(part: AnyPart): boolean
	return selection[part.category] ~= part.id and remainingStock(part) < 1
end

-- มีชิ้นบนโต๊ะที่ไม่มีในคลังแล้วไหม (ปกติไม่เกิด Shop & Ship ไม่ให้ขายชิ้นที่วางอยู่ / server ตรวจซ้ำตอนส่ง)
local function tableMissingStock(): boolean
	for _, id in selection do
		if ShopState.getStock(id) < 1 then
			return true
		end
	end
	return false
end

-- เหตุผลที่วางรุ่นนี้ไม่ได้ (nil = วางได้)
local function blockedMessage(part: AnyPart): string?
	local fitIssue = partIssues(part)
	if fitIssue ~= nil then
		return fitIssue.message
	end
	return if isOutOfStock(part) then "Out of stock, order it in Shop & Ship" else nil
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

-- เคสยังไม่พร้อมให้วางชิ้นข้างใน: บอกสิ่งที่ต้องทำก่อน (nil = พร้อม)
local function benchMessage(category: Category): string?
	if category == "Case" or selection.Case == nil or Workbench.isReady() then
		return nil
	elseif not Workbench.isLidOff() then
		return "Remove the case lid first"
	end
	return "Lay the case down first"
end

-- ห้ามสั่งอะไรเพิ่ม: กำลังติดตั้ง ส่งเครื่อง หรือเคสกำลังขยับ
local function isBusy(): boolean
	return submitting or Installer.isActive() or Workbench.isMoving()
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
	if submitting then
		label.Text = "Closing the case..."
		return
	end
	-- ชี้การ์ดที่มีปัญหา = บอกเหตุผล / ไม่ได้ชี้ = ปัญหาของเครื่องบนโต๊ะ (ถ้ามี) หรือคำแนะนำปกติ
	local hovered = hoveredPart
	if hovered ~= nil then
		local blocked = blockedMessage(hovered)
		if blocked ~= nil then
			label.Text = blocked
			label.TextColor3 = WARN_COLOR
			return
		end
		local _, issue = partIssues(hovered)
		if issue ~= nil then
			label.Text = issue.message
			label.TextColor3 = LOW_COLOR
			return
		end
	end
	local buildIssue = BuildRules.issues(selection)[1]
	if buildIssue ~= nil then
		label.Text = buildIssue.message
		label.TextColor3 = if buildIssue.kind == "Fit" then WARN_COLOR else LOW_COLOR
	elseif BuildRules.isComplete(selection) and not Workbench.fansInstalled() then
		label.Text = benchMessage(currentCategory) or "Press INSTALL FANS to fit the case fans"
	elseif not isUnlocked(currentCategory) then
		label.Text = lockedMessage(currentCategory)
	else
		label.Text = benchMessage(currentCategory)
			or (if selection[currentCategory] ~= nil then "Click the picked card to remove it" else "Click a card to install it")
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
		cb.onSpentChanged(spent, EconomyRules.buildCost(build))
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
	local missingStock = tableMissingStock()
	local fansDone = Workbench.fansInstalled()
	local ready = orderNpcId ~= nil and complete and issue == nil and not missingStock and fansDone and not isBusy()
	current.submitLabel.Text = if orderNpcId == nil
		then "NO ORDER"
		elseif missingStock then "OUT OF STOCK"
		elseif complete and issue ~= nil then (if issue.kind == "Power" then "CHECK PSU" else "PARTS DON'T FIT")
		elseif complete and not fansDone then "INSTALL FANS"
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
		setSlotLabel(category, Workbench.get(category) == nil and isUnlocked(category))
	end
end

-- ===== การ์ดรุ่น =====

local previews: PartPreview.Group? = nil -- ภาพหมุนบนการ์ด สร้างตอน init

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
			tag.Text = if selected then "PICKED" else PartText.tag(part)
			tag.BackgroundColor3 = if selected then GREEN else GRAY
			tag.TextColor3 = if selected then BLACK else WHITE
		end
	end

	local stock = card:FindFirstChild(STOCK_LABEL_NAME)
	if stock ~= nil and stock:IsA("TextLabel") and part ~= nil then
		local remaining = remainingStock(part)
		stock.Text = `x{remaining}`
		stock.TextColor3 = if remaining > 0 then GREEN else hintColor
	end

	local cover = card:FindFirstChild(SOLD_OUT_NAME)
	if cover ~= nil and cover:IsA("GuiObject") and part ~= nil then
		cover.Visible = isOutOfStock(part)
	end
end

local function refreshCards(): ()
	for id, card in cards do
		setCardSelected(card, selection[currentCategory] == id)
	end
end

-- ===== แถบปุ่มล่างกลางจอ =====

local function setBenchButton(button: TextButton, text: string, enabled: boolean, highlighted: boolean): ()
	button.Text = text
	button.Interactable = enabled
	button.BackgroundColor3 = if not enabled then GRAY elseif highlighted then GREEN else UIKit.COLORS.BLUE
	button.TextColor3 = if enabled and highlighted then BLACK else WHITE
end

-- ปุ่มเขียว = สิ่งที่ต้องทำก่อนวางชิ้นต่อไป
local function refreshBench(): ()
	local current = ui
	if current == nil then
		return
	end
	local bench = current.bench
	local enabled = Workbench.get("Case") ~= nil and not isBusy()
	local lidOff, lying = Workbench.isLidOff(), Workbench.isLying()
	setBenchButton(bench.panel, if panelHidden then "SHOW PARTS" else "HIDE PARTS", true, false)
	setBenchButton(bench.lid, if lidOff then "CLOSE LID" else "REMOVE LID", enabled and Workbench.hasLid(), not lidOff)
	setBenchButton(bench.tilt, if lying then "STAND CASE UP" else "LAY CASE DOWN", enabled, not lying)
	-- พัดลมเคสติดเป็นขั้นสุดท้าย: ใส่ชิ้นอื่นครบ และเคสนอนเปิดฝาอยู่
	local fanCount = #Workbench.caseFans()
	local fansDone = Workbench.fansInstalled()
	local canFit = enabled and fanCount > 0 and not fansDone and Workbench.isReady() and BuildRules.isComplete(selection)
	setBenchButton(bench.fans, if fanCount > 0 and fansDone then "FANS INSTALLED" else "INSTALL FANS", canFit, canFit)
	bench.controls.Visible = not stepping
	bench.steps.Visible = stepping
end

-- แผงซ้ายซ่อนเมื่อผู้เล่นสั่งซ่อน หรือกำลังคลิกทีละขั้น (จบแล้วกลับมาเอง)
local function applyPanel(instant: boolean?): ()
	local current = ui
	if current == nil then
		return
	end
	if panelHidden or stepping then
		UIAnimator.slideOut(current.dock, PANEL_EDGE, instant)
	else
		UIAnimator.slideIn(current.dock, PANEL_EDGE, instant)
	end
end

local function showOverview(): ()
	local view = Workbench.overview()
	if view ~= nil then
		OrbitCamera.setView(view)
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
	refreshBench()
end

local showCategory: (category: Category) -> () -- ประกาศไว้ก่อน ตัวจริงอยู่ข้างล่าง

-- เอาหมวดนี้ออกจากโต๊ะ ไม่ได้ถ้ายังมีชิ้นที่ต้องวางหลังมันอยู่ (คืน false พร้อมข้อความเตือน)
local function tryRemove(category: Category): boolean
	local message = dependentsMessage(category)
	if message ~= nil then
		flashHint(message)
		return false
	end
	local wasLying = Workbench.isLying()
	selection[category] = nil
	Workbench.remove(category)
	if category == "CPU" then
		Workbench.addSocketCover() -- ซ็อกเก็ตว่างแล้ว ใส่ฝาพลาสติกกลับ
	elseif category == "Case" and wasLying then
		showOverview()
	end
	return true
end

-- วางเสร็จแล้วไปแท็บถัดไป: ขั้นบังคับที่ยังขาด หรือหมวดแรกที่ยังว่าง (ครบแล้วอยู่แท็บเดิม)
local function goToNextCategory(): ()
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
	else
		refreshAll()
	end
end

-- ออกจากโหมดคลิกทีละขั้น แผงกลับมาและกล้องถอยออก
local function endInstall(): ()
	stepping = false
	applyPanel()
	showOverview()
end

local function cancelInstall(): ()
	if Installer.isActive() then
		Installer.cancel()
		endInstall()
		refreshAll()
	end
end

-- Installer รอคลิกขั้นถัดไป: แถบขั้นตอนแทนที่ปุ่ม แผงซ้ายหลบ
local function onInstallStep(index: number, total: number, text: string): ()
	local current = ui
	if current == nil then
		return
	end
	current.bench.stepCount.Text = `STEP {index}/{total}`
	stepTextNow = text
	stepWarnVersion += 1
	current.bench.stepText.Text = text
	current.bench.stepText.TextColor3 = UIKit.COLORS.WHITE
	if not stepping then
		stepping = true
		applyPanel()
		refreshBench()
	end
end

-- ระหว่างทำทีละขั้นแผงซ้าย (Hint) ซ่อนอยู่ ข้อความเตือนจึงขึ้นในแถบขั้นตอนแทน แล้วกลับเป็นข้อความขั้นเดิม
local function onInstallWarn(text: string): ()
	local current = ui
	if current == nil then
		return
	end
	local label = current.bench.stepText
	stepWarnVersion += 1
	local version = stepWarnVersion
	label.Text = text
	label.TextColor3 = WARN_COLOR
	task.delay(HINT_FLASH_TIME, function(): ()
		if stepWarnVersion == version then
			label.Text = stepTextNow
			label.TextColor3 = UIKit.COLORS.WHITE
		end
	end)
end

-- ติดตั้งรุ่นนี้ (ผู้เรียกตรวจแล้วว่าวางได้) selection เปลี่ยนเมื่อติดตั้งเสร็จ ยกเลิกกลางทาง = หมวดนี้ว่าง
local function install(part: AnyPart): ()
	local category = part.category
	if category == "Case" then
		-- เลือกเคสแล้วกล้องอยู่ที่เดิม ยกเว้นเปลี่ยนรุ่นตอนเคสเก่านอนอยู่ (เคสใหม่ตั้งขึ้น)
		local wasLying = selection.Case ~= nil and Workbench.isLying()
		selection.Case = part.id
		Workbench.placeCase(part)
		if wasLying then
			showOverview()
		end
		goToNextCategory()
		return
	end
	if selection[category] ~= nil then
		tryRemove(category)
	end
	Installer.start(part, {
		onStep = onInstallStep,
		onWarn = onInstallWarn,
		onDone = function(): ()
			selection[category] = part.id
			endInstall()
			goToNextCategory()
		end,
	})
	refreshAll()
end

-- คลิกการ์ด: ติดตั้งรุ่นนี้ / คลิกรุ่นที่ติดตั้งอยู่ซ้ำ = เอาออกจากโต๊ะ
local function toggle(category: Category, id: string): ()
	if isBusy() then
		return
	end
	if not isUnlocked(category) then
		flashHint(lockedMessage(category))
		return
	end
	local notReady = benchMessage(category)
	if notReady ~= nil then
		flashHint(notReady)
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
	local message = if part ~= nil then blockedMessage(part) else nil
	if message ~= nil then
		flashHint(message)
		return
	end
	if part ~= nil then
		install(part)
	end
end

-- ปุ่ม INSTALL FANS: ติดพัดลมเคสทุกตัวที่ยังไม่ได้ติด (ปุ่มกดได้เฉพาะตอนพร้อม refreshBench ตรวจ)
local function installFans(): ()
	if isBusy() or not Workbench.isReady() or not BuildRules.isComplete(selection) or Workbench.fansInstalled() then
		return
	end
	Installer.startFans({
		onStep = onInstallStep,
		onWarn = onInstallWarn,
		onDone = function(): ()
			endInstall()
			refreshAll()
		end,
	})
	refreshAll()
end

local function toggleLid(): ()
	if isBusy() then
		return
	end
	Workbench.setLidOff(not Workbench.isLidOff(), refreshAll)
	refreshAll() -- ปิดปุ่มระหว่างฝาเลื่อน
end

local function toggleTilt(): ()
	if isBusy() then
		return
	end
	Workbench.setLying(not Workbench.isLying(), refreshAll)
	showOverview()
	refreshAll()
end

local function togglePanel(): ()
	panelHidden = not panelHidden
	applyPanel()
	refreshBench()
end

local function setText(card: GuiObject, name: string, text: string): ()
	local label = card:FindFirstChild(name)
	if label ~= nil and label:IsA("TextLabel") then
		label.Text = text
	end
end

-- ป้ายจำนวนที่เหลือมุมขวาบน (template ใน Studio มี TextLabel "Stock" แล้วใช้ตัวนั้น)
local function addStockLabel(card: GuiObject): ()
	if card:FindFirstChild(STOCK_LABEL_NAME) ~= nil then
		return
	end
	local label = Instance.new("TextLabel")
	label.Name = STOCK_LABEL_NAME
	label.AnchorPoint = Vector2.new(1, 0)
	label.Position = UDim2.new(1, -20, 0, 18)
	label.Size = UDim2.fromOffset(60, 20)
	label.BackgroundTransparency = 1
	label.FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold)
	label.TextSize = 18
	label.TextXAlignment = Enum.TextXAlignment.Right
	label.ZIndex = 2 -- เหนือภาพ Preview
	label.Parent = card
end

-- แผ่นเทาทับทั้งการ์ดตอนของหมด (template ใน Studio มี GuiObject "SoldOut" แล้วใช้ตัวนั้น)
-- ไม่รับคลิก ปุ่ม Select ข้างใต้ยังชี้หรือกดเพื่อดูเหตุผลใน Hint ได้
local function addSoldOutCover(card: GuiObject): ()
	if card:FindFirstChild(SOLD_OUT_NAME) ~= nil then
		return
	end
	local cover = Instance.new("TextLabel")
	cover.Name = SOLD_OUT_NAME
	cover.Size = UDim2.fromScale(1, 1)
	cover.BackgroundColor3 = GRAY
	cover.BackgroundTransparency = 0.35 -- ยังอ่านชื่อรุ่นข้างใต้ออก จะได้รู้ว่าต้องไปสั่งอะไร
	cover.BorderSizePixel = 0
	cover.FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold)
	cover.Text = "OUT OF\nSTOCK"
	cover.TextSize = 38
	cover.TextYAlignment = Enum.TextYAlignment.Top -- ทับแค่ภาพ ไม่ทับชื่อรุ่น
	cover.TextColor3 = WHITE
	cover.ZIndex = 3 -- เหนือภาพและป้ายจำนวน
	cover.Visible = false
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.Parent = cover
	local cardCorner = card:FindFirstChildOfClass("UICorner")
	if cardCorner ~= nil then
		cardCorner:Clone().Parent = cover
	end
	cover.Parent = card
end

local function makeCard(current: Ui, part: AnyPart, order: number): ()
	local card = current.template:Clone()
	card.Name = part.id
	card.LayoutOrder = order
	card.Visible = true
	setText(card, "ModelName", part.name)
	setText(card, "Spec", PartText.spec(part))
	setText(card, "Price", Format.money(part.price))
	if previews ~= nil then
		previews.add(card:FindFirstChild("Preview"), part)
	end
	addStockLabel(card)
	addSoldOutCover(card)

	local selectButton = card:FindFirstChild("Select")
	if selectButton ~= nil and selectButton:IsA("GuiButton") then
		selectButton.Activated:Connect(function(): ()
			toggle(part.category, part.id)
		end)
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
	if previews ~= nil then
		previews.clear()
	end
	for index, part in Components.getByCategory(category) do
		makeCard(current, part, index)
	end
	current.list.CanvasPosition = Vector2.zero
	refreshAll()
end

-- ผู้เล่นขอเปลี่ยนหมวด (แท็บ / คลิกช่องบนโต๊ะ) หมวดที่ยังล็อกไม่เปลี่ยน แค่เตือน
local function requestCategory(category: Category): ()
	if submitting or Installer.isActive() then
		return
	end
	if not isUnlocked(category) then
		flashHint(lockedMessage(category))
	elseif category ~= currentCategory then
		showCategory(category)
	end
end

local function openTable(): ()
	local cb = callbacks
	if cb ~= nil then
		cb.onOpenTable()
	end
end

-- คลิกชิ้นที่วางอยู่: หน้า Assemble = ไปแท็บหมวดนั้น / หน้าอื่น = เปิดโต๊ะ (ชิ้นบนโต๊ะบังช่องและตัวโต๊ะอยู่)
local function onPlacedClicked(category: Category): ()
	if shown then
		requestCategory(category)
	else
		openTable()
	end
end

local function onLidClicked(): ()
	if shown then
		toggleLid()
	else
		openTable()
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

-- เคสปิดฝาและตั้งขึ้นแล้ว: ส่งให้ server เคลียร์โต๊ะ กลับหน้าร้าน
local function sendBuild(npcId: string, remote: RemoteEvent): ()
	submitting = false
	remote:FireServer(npcId, table.clone(selection))
	orderNpcId = nil
	Workbench.clear()
	table.clear(selection)
	showCategory("Case") -- โต๊ะว่างแล้ว เริ่มขั้นแรกใหม่
	local cb = callbacks
	if cb ~= nil then
		cb.onSubmitted()
	end
end

local function submit(): ()
	local npcId = orderNpcId
	local remote = submitRemote
	if npcId == nil or remote == nil or not BuildRules.isComplete(selection) or #BuildRules.issues(selection) > 0
		or tableMissingStock() or isBusy() then
		return
	end
	submitting = true
	if Workbench.get("Case") == nil then
		sendBuild(npcId, remote) -- เคสไม่มี model ไม่มีอะไรให้ปิด
		return
	end
	Workbench.setLidOff(false, function(): ()
		Workbench.setLying(false, function(): ()
			sendBuild(npcId, remote)
		end)
		showOverview()
	end)
	refreshAll()
end

-- ===== instance ใน Workspace / ReplicatedStorage =====

-- อยู่หน้า Assemble แล้ว ไม่ต้องไฮไลต์โต๊ะตอนชี้ (สีของมันทับเคสและชิ้นส่วน)
-- ถอดออกจากโต๊ะแทนการตั้ง Enabled เพราะ UIAnimator.highlightIn เปิด Enabled กลับทุกครั้งที่ชี้
local function refreshTableHighlight(): ()
	if tableHighlight ~= nil then
		tableHighlight.Parent = if shown then nil else tableModel
	end
end

local function loadSlots(): ()
	local folder = SafeFind.path(workspace, SLOTS_PATH)
	if folder == nil then
		return
	end

	tableModel = folder.Parent
	tableHighlight = if tableModel ~= nil then tableModel:FindFirstChildOfClass("Highlight") else nil
	refreshTableHighlight()
	-- เหลือช่องเดียว (Case) ชิ้นอื่นวางลงจุดในเคส/บอร์ด
	local slot = SafeFind.path(folder, "Case", "BasePart", CHILD_TIMEOUT) :: BasePart?
	if slot ~= nil then
		slots.Case = slot
		Workbench.init(slot, { onPlacedClicked = onPlacedClicked, onLidClicked = onLidClicked })
		InteractionService.register(slot, function(): ()
			onPlacedClicked("Case")
		end)
		if shown then
			showOverview()
		end
	end
	refreshSlotLabels()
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

-- รุ่นนี้วางอยู่บนโต๊ะกี่ชิ้น (Shop & Ship ไม่ให้ขายชิ้นที่วางอยู่)
function AssembleController.countOnTable(partId: string): number
	for _, id in selection do
		if id == partId then
			return 1 -- หมวดละชิ้น และ id ไม่ซ้ำข้ามหมวด
		end
	end
	return 0
end

-- แสดง/ซ่อนหน้า Assemble (UIController เรียกตามตาราง SCREENS)
function AssembleController.setShown(value: boolean, instant: boolean?): ()
	shown = value
	refreshTableHighlight()
	local current = ui
	if current == nil then
		return
	end
	if previews ~= nil then
		previews.setSpinning(value)
	end
	if value then
		showOverview()
		-- หมวดที่เปิดค้างไว้ถูกล็อก (เช่น โต๊ะเพิ่งถูกเคลียร์) พาไปขั้นที่ต้องทำ
		if not isUnlocked(currentCategory) then
			showCategory(nextRequired() or "Case")
		else
			refreshAll()
		end
		UIAnimator.slideIn(current.root, EDGE, instant)
	else
		cancelInstall() -- ออกกลางทาง ชิ้นที่ยังใส่ไม่เสร็จกลับเข้าคลัง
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
	loaded.spent.Visible = false -- ชิ้นส่วนจ่ายเงินไปแล้วตอนสั่งของ ราคารวมดูในแผงงบลูกค้า (BudgetController)
	if loaded.hint ~= nil then
		hintColor = loaded.hint.TextColor3
	end
	prepareList(loaded)
	previews = PartPreview.newGroup(loaded.list)
	for category, tab in loaded.tabs do
		tab.Activated:Connect(function(): ()
			requestCategory(category)
		end)
	end
	loaded.bench.panel.Activated:Connect(togglePanel)
	loaded.bench.lid.Activated:Connect(toggleLid)
	loaded.bench.tilt.Activated:Connect(toggleTilt)
	loaded.bench.fans.Activated:Connect(installFans)
	loaded.bench.cancel.Activated:Connect(cancelInstall)
	loaded.close.Activated:Connect(function(): ()
		if not submitting then
			cb.onBack()
		end
	end)
	loaded.submit.Activated:Connect(submit)
	showCategory(currentCategory)
	ShopState.subscribe(refreshAll) -- ของในคลังเปลี่ยน (สั่งของ / ขาย / ส่งเครื่อง)
	if shown then
		AssembleController.setShown(true, true) -- เข้าหน้า Assemble ก่อน init เสร็จ
	end

	-- การ์ดที่สร้างไปก่อนโหลด model เสร็จยังไม่มีภาพ สร้างหมวดปัจจุบันใหม่ให้มีภาพ
	PartPreview.load(function(): ()
		showCategory(currentCategory)
	end)
end

return table.freeze(AssembleController)
