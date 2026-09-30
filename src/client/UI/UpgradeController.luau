--!strict
--[[
	UpgradeController.luau — หน้า GUI.Upgrade (แสดงผล + ส่งคำขอให้ server ตรวจและทำจริง)

	Body.Category.Cat1-Cat3  ปุ่มเลือกหมวด (เลือกอยู่ = เขียว 63,224,122 + เปิด UIShadow / ไม่ได้เลือก = ขาว ใส 0.8 + ปิด UIShadow)
		CatN.CategoryN = ชื่อหมวด, CatN.UpgradeNo = ซื้อแล้ว/ทั้งหมดในหมวด
	Body.Grid  การ์ดอัปเกรดของหมวดที่เลือก clone จาก template UNLOCKED / LOCKED (template ซ่อนไว้ตลอด)
		UNLOCKED (Store Level ถึงแล้ว): UpgradeTitle, UpgradeDesc, PriceTag, PurchaseButton
			ซื้อแล้ว = ปุ่มขึ้น "OWNED" สีเทา กดไม่ได้ / เงินไม่พอ = ปุ่มสีเทา กดไม่ได้
			PurchaseButton.UIShadow เปิดเฉพาะตอนกดซื้อได้
		LOCKED (ยังไม่ถึง): Requirement = "Locked · Level N"
		ลำดับ: UNLOCKED ก่อนเสมอ (ซื้อแล้วขึ้นก่อน แล้วราคามาก → น้อย) ตามด้วย LOCKED (Level น้อย → มาก)
	Body.Footer  Title = "STORE LEVEL 1 → 2", Desc = เงื่อนไขทีละบรรทัดพร้อมความคืบหน้า
		UpgradeStore ครบเงื่อนไข = เขียวกดได้ / ยังไม่ครบหรือเต็มเลเวลแล้ว = หน้าตาเดิมใน Studio กดไม่ได้

	การ์ดสร้างใหม่ทั้งหมดทุกครั้งที่ snapshot เปลี่ยนหรือเปลี่ยนหมวด (หมวดละไม่กี่ใบ ง่ายกว่าไล่แก้ทีละใบ)
	ปุ่มที่กดไม่ได้ใช้ Interactable = false: ไม่มีเสียงคลิก และ ButtonEffect ไม่ขยาย
	ส่วนไหนหาไม่เจอจะ warn แล้วข้ามเฉพาะส่วนนั้น
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local ShopTypes = require(Shared:WaitForChild("ShopTypes"))
local ShopRules = require(Shared:WaitForChild("ShopRules"))
local UpgradeConfig = require(Shared:WaitForChild("Config"):WaitForChild("UpgradeConfig"))
local ShopState = require(script.Parent.Parent.State.ShopState)
local Format = require(script.Parent.Parent.Util.Format)

type Snapshot = ShopTypes.Snapshot
type CategoryId = ShopTypes.CategoryId
type UpgradeDef = ShopTypes.UpgradeDef

type CategoryButton = {
	id: CategoryId,
	button: GuiButton,
	nameLabel: TextLabel?,
	countLabel: TextLabel?,
	shadow: UIShadow?, -- CatN.UIShadow เปิดเฉพาะหมวดที่เลือกอยู่
}

local SELECTED_COLOR: Color3 = Color3.fromRGB(63, 224, 122)
local SELECTED_TRANSPARENCY: number = 0
local UNSELECTED_COLOR: Color3 = Color3.fromRGB(255, 255, 255)
local UNSELECTED_TRANSPARENCY: number = 0.8
local DISABLED_BUTTON_COLOR: Color3 = Color3.fromRGB(99, 99, 99)
local STORE_READY_COLOR: Color3 = Color3.fromRGB(63, 224, 122)
local STORE_READY_TRANSPARENCY: number = 0

local SHADOW_NAME: string = "UIShadow" -- ลูกตรงของปุ่มหมวดและ PurchaseButton
local OWNED_TEXT: string = "OWNED"
local MAX_LEVEL_DESC: string = "Max Store Level reached"

-- ชื่อของใน template (หาแบบ recursive เพราะในการ์ดอาจจัดกลุ่มเป็น frame ย่อย)
local UNLOCKED_PARTS: { [string]: string } = {
	UpgradeTitle = "TextLabel",
	UpgradeDesc = "TextLabel",
	PriceTag = "TextLabel",
	PurchaseButton = "GuiButton",
}
local LOCKED_PARTS: { [string]: string } = {
	Requirement = "TextLabel",
}

-- GUI ถูก clone มาทั้งก้อน ถ้าตัวแม่มาแล้วแต่หาลูกไม่เจอ แปลว่าชื่อผิด ไม่ต้องรอนาน
local CHILD_TIMEOUT: number = 2

local UpgradeController = {}

local initialized: boolean = false
local selectedCategory: CategoryId = UpgradeConfig.CATEGORIES[1].id
local categoryButtons: { CategoryButton } = {}

local grid: GuiObject? = nil
local unlockedTemplate: GuiObject? = nil
local lockedTemplate: GuiObject? = nil
local cards: { GuiObject } = {}

local footerTitle: TextLabel? = nil
local footerDesc: TextLabel? = nil
local storeButton: GuiButton? = nil
local storeLockedColor: Color3 = DISABLED_BUTTON_COLOR -- หน้าตาเดิมใน Studio จดไว้ตอน init
local storeLockedTransparency: number = 0

local purchaseRemote: RemoteEvent? = nil
local upgradeStoreRemote: RemoteEvent? = nil

local function findIn(card: Instance, name: string, className: string): Instance?
	local found = card:FindFirstChild(name, true)
	if found ~= nil and found:IsA(className) then
		return found
	end
	return nil
end

local function setCardText(card: Instance, name: string, text: string): ()
	local label = findIn(card, name, "TextLabel") :: TextLabel?
	if label ~= nil then
		label.Text = text
	end
end

-- ปุ่มเป็น TextButton ก็เปลี่ยนตรงๆ ถ้าเป็น ImageButton เปลี่ยน TextLabel ตัวแรกข้างใน
local function setButtonText(button: GuiButton, text: string): ()
	if button:IsA("TextButton") then
		(button :: TextButton).Text = text
		return
	end
	local label = button:FindFirstChildWhichIsA("TextLabel", true)
	if label ~= nil then
		label.Text = text
	end
end

-- UIShadow ที่เป็นลูกตรงของปุ่ม (หาเฉพาะลูกตรง เพราะตัวการ์ดเองอาจมีเงาชื่อเดียวกัน)
local function shadowOf(button: GuiButton): UIShadow?
	local shadow = button:FindFirstChild(SHADOW_NAME)
	if shadow ~= nil and shadow:IsA("UIShadow") then
		return shadow :: UIShadow
	end
	return nil
end

-- template ขาดชิ้นไหน warn ครั้งเดียวตอน init (การ์ดยังสร้างได้ แค่ชิ้นนั้นไม่ถูกเปลี่ยนค่า)
local function checkTemplate(template: Instance, parts: { [string]: string }): ()
	for name, className in parts do
		if findIn(template, name, className) == nil then
			warn(`[UpgradeController] ไม่มี {className} "{name}" ใน {SafeFind.describe(template)} ข้ามส่วนนี้ของการ์ด`)
		end
	end
end

local function purchase(upgradeId: string): ()
	local remote = purchaseRemote
	if remote ~= nil then
		remote:FireServer(upgradeId)
	end
end

local function upgradeStore(): ()
	local remote = upgradeStoreRemote
	if remote ~= nil then
		remote:FireServer()
	end
end

local function renderCategories(snapshot: Snapshot): ()
	for _, entry in categoryButtons do
		local selected = entry.id == selectedCategory
		entry.button.BackgroundColor3 = if selected then SELECTED_COLOR else UNSELECTED_COLOR
		entry.button.BackgroundTransparency = if selected then SELECTED_TRANSPARENCY else UNSELECTED_TRANSPARENCY
		local nameLabel = entry.nameLabel
		if nameLabel ~= nil then
			nameLabel.Text = ShopRules.getCategoryName(entry.id)
		end
		local countLabel = entry.countLabel
		if countLabel ~= nil then
			countLabel.Text = `{ShopRules.countOwned(snapshot.owned, entry.id)}/{ShopRules.countInCategory(entry.id)}`
		end
		local shadow = entry.shadow
		if shadow ~= nil then
			shadow.Enabled = selected
		end
	end
end

-- อัปเกรดของหมวดที่เลือก แยกเป็นซื้อได้แล้ว (UNLOCKED) กับยังล็อก (LOCKED) เรียงตามที่ตกลงไว้
local function sortedUpgrades(snapshot: Snapshot): ({ UpgradeDef }, { UpgradeDef })
	local unlocked: { UpgradeDef } = {}
	local locked: { UpgradeDef } = {}
	local configOrder: { [string]: number } = {} -- ค่าเท่ากันหมด เรียงตามลำดับใน UpgradeConfig
	for index, upgrade in UpgradeConfig.UPGRADES do
		if upgrade.category == selectedCategory then
			configOrder[upgrade.id] = index
			table.insert(if upgrade.requiredLevel <= snapshot.storeLevel then unlocked else locked, upgrade)
		end
	end

	table.sort(unlocked, function(a: UpgradeDef, b: UpgradeDef): boolean
		local aOwned = snapshot.owned[a.id] == true
		local bOwned = snapshot.owned[b.id] == true
		if aOwned ~= bOwned then
			return aOwned
		end
		if a.price ~= b.price then
			return a.price > b.price
		end
		return configOrder[a.id] < configOrder[b.id]
	end)
	table.sort(locked, function(a: UpgradeDef, b: UpgradeDef): boolean
		if a.requiredLevel ~= b.requiredLevel then
			return a.requiredLevel < b.requiredLevel
		end
		return configOrder[a.id] < configOrder[b.id]
	end)
	return unlocked, locked
end

local function addCard(template: GuiObject, name: string, layoutOrder: number): GuiObject
	local card = template:Clone()
	card.Name = name
	card.LayoutOrder = layoutOrder
	card.Visible = true
	table.insert(cards, card)
	return card
end

local function createUnlockedCard(template: GuiObject, upgrade: UpgradeDef, snapshot: Snapshot, layoutOrder: number): GuiObject
	local card = addCard(template, upgrade.id, layoutOrder)
	setCardText(card, "UpgradeTitle", upgrade.title)
	setCardText(card, "UpgradeDesc", upgrade.description)
	setCardText(card, "PriceTag", Format.number(upgrade.price))

	local button = findIn(card, "PurchaseButton", "GuiButton") :: GuiButton?
	if button ~= nil then
		local owned = snapshot.owned[upgrade.id] == true
		if owned then
			setButtonText(button, OWNED_TEXT)
		end
		local buyable = not owned and snapshot.balance >= upgrade.price
		if buyable then
			button.Activated:Connect(function(): ()
				purchase(upgrade.id)
			end)
		else
			button.BackgroundColor3 = DISABLED_BUTTON_COLOR
			button.Interactable = false
		end
		-- เงาเปิดเฉพาะปุ่มที่กดซื้อได้
		local shadow = shadowOf(button)
		if shadow ~= nil then
			shadow.Enabled = buyable
		end
	end
	return card
end

local function createLockedCard(template: GuiObject, upgrade: UpgradeDef, layoutOrder: number): GuiObject
	local card = addCard(template, upgrade.id, layoutOrder)
	setCardText(card, "Requirement", `Locked · Level {upgrade.requiredLevel}`)
	return card
end

local function renderGrid(snapshot: Snapshot): ()
	for _, card in cards do
		card:Destroy()
	end
	table.clear(cards)

	local parent = grid
	if parent == nil then
		return
	end
	local unlocked, locked = sortedUpgrades(snapshot)
	local layoutOrder = 0

	local unlockedCard = unlockedTemplate
	if unlockedCard ~= nil then
		for _, upgrade in unlocked do
			layoutOrder += 1
			createUnlockedCard(unlockedCard, upgrade, snapshot, layoutOrder).Parent = parent
		end
	end
	local lockedCard = lockedTemplate
	if lockedCard ~= nil then
		for _, upgrade in locked do
			layoutOrder += 1
			createLockedCard(lockedCard, upgrade, layoutOrder).Parent = parent
		end
	end
end

local function setStoreButtonReady(ready: boolean): ()
	local button = storeButton
	if button == nil then
		return
	end
	button.BackgroundColor3 = if ready then STORE_READY_COLOR else storeLockedColor
	button.BackgroundTransparency = if ready then STORE_READY_TRANSPARENCY else storeLockedTransparency
	button.Interactable = ready
end

local function renderFooter(snapshot: Snapshot): ()
	local level = snapshot.storeLevel
	local requirement = ShopRules.getLevelUpRequirement(level)
	local title = footerTitle
	local desc = footerDesc

	if requirement == nil then
		if title ~= nil then
			title.Text = `STORE LEVEL {level} (MAX)`
		end
		if desc ~= nil then
			desc.Text = MAX_LEVEL_DESC
		end
		setStoreButtonReady(false)
		return
	end

	if title ~= nil then
		title.Text = `STORE LEVEL {level} → {level + 1}`
	end
	if desc ~= nil then
		local lines: { string } = {}
		for _, category in UpgradeConfig.CATEGORIES do
			local need = requirement[category.id]
			if need ~= nil and need > 0 then
				local have = ShopRules.countOwned(snapshot.owned, category.id)
				table.insert(lines, `{Format.purchase(need, category.id)} {Format.progress(have, need)}`)
			end
		end
		desc.Text = table.concat(lines, "\n")
	end
	setStoreButtonReady(ShopRules.canLevelUp(snapshot.owned, level))
end

local function render(): ()
	local snapshot = ShopState.get()
	if snapshot == nil then
		return -- server ยังไม่ส่งข้อมูลมา (ยังไม่กด Play)
	end
	renderCategories(snapshot)
	renderGrid(snapshot)
	renderFooter(snapshot)
end

local function initCategories(body: Instance): ()
	for index, category in UpgradeConfig.CATEGORIES do
		local button = SafeFind.path(body, `Category.{category.id}`, "GuiButton", CHILD_TIMEOUT) :: GuiButton?
		if button ~= nil then
			table.insert(categoryButtons, {
				id = category.id,
				button = button,
				nameLabel = SafeFind.path(button, `Category{index}`, "TextLabel", CHILD_TIMEOUT) :: TextLabel?,
				countLabel = SafeFind.path(button, "UpgradeNo", "TextLabel", CHILD_TIMEOUT) :: TextLabel?,
				shadow = SafeFind.path(button, SHADOW_NAME, "UIShadow", CHILD_TIMEOUT) :: UIShadow?,
			})
			button.Activated:Connect(function(): ()
				selectedCategory = category.id
				render()
			end)
		end
	end
end

local function initGrid(body: Instance): ()
	local found = SafeFind.path(body, "Grid", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	if found == nil then
		return
	end
	grid = found

	-- การ์ดเรียงตาม LayoutOrder ที่ renderGrid ตั้งให้
	local layout = found:FindFirstChildOfClass("UIGridLayout")
	if layout ~= nil then
		layout.SortOrder = Enum.SortOrder.LayoutOrder
	else
		warn(`[UpgradeController] ไม่มี UIGridLayout ใน {SafeFind.describe(found)} การ์ดอาจไม่เรียงเป็นตาราง`)
	end

	local unlocked = SafeFind.path(found, "UNLOCKED", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	if unlocked ~= nil then
		unlocked.Visible = false
		checkTemplate(unlocked, UNLOCKED_PARTS)
		local purchaseButton = findIn(unlocked, "PurchaseButton", "GuiButton") :: GuiButton?
		if purchaseButton ~= nil and shadowOf(purchaseButton) == nil then
			warn(`[UpgradeController] ไม่มี UIShadow "{SHADOW_NAME}" ใน {SafeFind.describe(purchaseButton)} ปุ่ม BUY จะไม่เปิดปิดเงา`)
		end
		unlockedTemplate = unlocked
	end
	local locked = SafeFind.path(found, "LOCKED", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	if locked ~= nil then
		locked.Visible = false
		checkTemplate(locked, LOCKED_PARTS)
		lockedTemplate = locked
	end
end

local function initFooter(body: Instance): ()
	footerTitle = SafeFind.path(body, "Footer.Title", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	footerDesc = SafeFind.path(body, "Footer.Desc", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	local button = SafeFind.path(body, "Footer.UpgradeStore", "GuiButton", CHILD_TIMEOUT) :: GuiButton?
	if button ~= nil then
		storeLockedColor = button.BackgroundColor3
		storeLockedTransparency = button.BackgroundTransparency
		button.Interactable = false -- เปิดเมื่อ snapshot บอกว่าครบเงื่อนไข
		button.Activated:Connect(upgradeStore)
		storeButton = button
	end
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController.init ผ่าน task.spawn (SafeFind อาจรอ)
	upgrade = GUI.Upgrade ที่ UIController หาไว้แล้ว (nil = หาไม่เจอ warn ไปแล้ว ข้ามทั้งระบบ)
]]
function UpgradeController.init(upgrade: GuiObject?): ()
	if initialized then
		return
	end
	initialized = true
	if upgrade == nil then
		return
	end

	local body = SafeFind.path(upgrade, "Body", "GuiObject", CHILD_TIMEOUT)
	if body == nil then
		return
	end
	initCategories(body)
	initGrid(body)
	initFooter(body)

	task.spawn(function(): ()
		purchaseRemote = SafeFind.path(ReplicatedStorage, "Remotes.PurchaseUpgrade", "RemoteEvent") :: RemoteEvent?
	end)
	task.spawn(function(): ()
		upgradeStoreRemote = SafeFind.path(ReplicatedStorage, "Remotes.UpgradeStore", "RemoteEvent") :: RemoteEvent?
	end)

	ShopState.subscribe(function(): ()
		render()
	end)
end

return table.freeze(UpgradeController)
