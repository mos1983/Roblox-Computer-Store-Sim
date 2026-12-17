--!strict
--[[
	ShopShipController.luau — แอป Shop & Ship บนคอมที่เคาน์เตอร์ (แสดงผล + ส่งคำขอให้ server ตรวจและทำจริง)
		ORDER PARTS  ชิ้นส่วนทุกรุ่นแยกหมวด ราคาทุน จำนวนที่มี (ยืนยันแล้วส่ง Remotes.BuyPart)
		MY STOCK     เฉพาะของที่มีในคลัง ราคาขายคืน (ยืนยันแล้วส่ง Remotes.SellPart)
	สองหน้าทำงานเหมือนกัน: กด ADD TO CART บนการ์ด → ปรับจำนวนในตะกร้าด้านขวา → กดยืนยันทีเดียว
		ตะกร้าซื้อกับตะกร้าขายแยกกัน ปิดแอปแล้วของในตะกร้ายังอยู่ ยังไม่เสียเงินจนกว่าจะยืนยัน
		ส่งคำขอรุ่นละ 1 ครั้ง server ตรวจเงินและจำนวนซ้ำเองทุกครั้ง
	ชิ้นที่วางอยู่บนโต๊ะประกอบขายไม่ได้ (reservedCount) ต้องเอาออกจากโต๊ะก่อน
	แถบล่างแสดงโจทย์ของลูกค้าที่รออยู่ ไม่ต้องเดินกลับไปอ่านที่ห้องประกอบ

	⚠️ MOCKUP: ยังไม่มี UI จริงใน Studio สร้าง Frame "ShopShip" ด้วยโค้ดทั้งหน้า
	ทำ UI จริงเสร็จแล้ววาง Frame ชื่อ "ShopShip" ไว้ใน StarterGui.GUI โมดูลนี้จะใช้ตัวนั้นแทนเอง
	ชื่อที่ต้องมีข้างใน (ลึกแค่ไหนก็ได้)
		List            ScrollingFrame + UIGridLayout หรือ UIListLayout
		Card            GuiObject  template ข้างใน List ซ่อนไว้ตลอด
			Preview                                     ViewportFrame  ภาพหมุน (PartPreview)
			PartName / Spec / Price / Stock / Category  TextLabel
			Action                                      TextButton  ADD TO CART
		CartList        ScrollingFrame + UIListLayout
		CartRow         GuiObject  template ข้างใน CartList ซ่อนไว้ตลอด
			RowName / RowPrice / Quantity               TextLabel
			Minus / Plus                                TextButton  เหลือ 0 = เอาออกจากตะกร้า
		CartTitle / CartTotalTitle / CartTotal / CartAfter / CartEmpty  TextLabel
		Checkout                                        TextButton  ยืนยันซื้อหรือขายทั้งตะกร้า
		Mode_Order / Mode_Stock                         TextButton  สลับหน้า
		Filter_All / Filter_<หมวด>                      TextButton  ชื่อหมวดตาม Enums.CategoryList
		Close           GuiButton   กลับหน้า Desktop
		Balance / Empty / OrderText                     TextLabel
	ขาด List หรือ Card = warn แล้วไม่มีรายการ / ขาด CartList หรือ CartRow = ปรับจำนวนไม่ได้ ตัวอื่นขาดแค่ข้ามตัวนั้น
	แสดง/ซ่อนผ่าน UIController (ตาราง SCREENS) เท่านั้น
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local Types = require(Shared:WaitForChild("Types"))
local Enums = require(Shared:WaitForChild("Data"):WaitForChild("Enums"))
local Components = require(Shared:WaitForChild("Data"):WaitForChild("Components"))
local EconomyRules = require(Shared:WaitForChild("EconomyRules"))
local EconomyConfig = require(Shared:WaitForChild("Config"):WaitForChild("EconomyConfig"))
local ShopState = require(script.Parent.Parent.State.ShopState)
local Format = require(script.Parent.Parent.Util.Format)
local PartText = require(script.Parent.Parent.Util.PartText)
local UIAnimator = require(script.Parent.UIAnimator)
local UIKit = require(script.Parent.UIKit)
local PartPreview = require(script.Parent.PartPreview)

type AnyPart = Types.AnyPart
type Mode = "Order" | "Stock"

export type Callbacks = {
	onClose: () -> (),
	reservedCount: (partId: string) -> number, -- ชิ้นที่วางอยู่บนโต๊ะประกอบ ยังอยู่ในคลังแต่ขายไม่ได้
}

-- การ์ด 1 ใบ จำ label ไว้ ไม่ต้องหาใหม่ทุกครั้งที่ snapshot เปลี่ยน
type Card = {
	part: AnyPart,
	root: GuiObject,
	preview: Instance?,
	price: TextLabel?,
	stock: TextLabel?,
	action: TextButton?,
}

-- แถวในตะกร้า 1 แถว
type Row = {
	root: GuiObject,
	price: TextLabel?,
	quantity: TextLabel?,
	plus: TextButton?,
}

local ROOT_NAME: string = "ShopShip"
local CARD_NAME: string = "Card"
local ROW_NAME: string = "CartRow"
local ALL: string = "All"
local EDGE: UIAnimator.Edge = "Top"
local ROOT_ZINDEX: number = 1
local NO_ORDER_TEXT: string = "No customer order right now."
local COLORS = UIKit.COLORS

local ShopShipController = {}

local initialized: boolean = false
local root: GuiObject? = nil
local list: ScrollingFrame? = nil
local template: GuiObject? = nil
local emptyLabel: TextLabel? = nil
local orderLabel: TextLabel? = nil
local modeButtons: { [Mode]: TextButton } = {}
local filterButtons: { [string]: TextButton } = {}
local callbacks: Callbacks? = nil
local buyRemote: RemoteEvent? = nil
local sellRemote: RemoteEvent? = nil

local mode: Mode = "Order"
local filters: { [Mode]: string } = { Order = "CPU", Stock = ALL } -- แต่ละหน้าจำหมวดที่เลือกไว้แยกกัน
local cards: { [string]: Card } = {} -- partId → การ์ดที่แสดงอยู่
local previews: PartPreview.Group? = nil

local carts: { [Mode]: { [string]: number } } = { Order = {}, Stock = {} } -- partId → จำนวน (มากกว่า 0 เสมอ)
local rows: { [string]: Row } = {} -- partId → แถวในตะกร้าที่แสดงอยู่
local cartList: ScrollingFrame? = nil
local rowTemplate: GuiObject? = nil
local cartTitle: TextLabel? = nil
local cartTotalTitle: TextLabel? = nil
local cartTotal: TextLabel? = nil
local cartAfter: TextLabel? = nil
local cartEmpty: TextLabel? = nil
local checkoutButton: TextButton? = nil

-- ===== placeholder =====

-- แผงตะกร้าด้านขวา
local function buildCart(body: Instance): ()
	local cart = UIKit.frame(body, "Cart", Vector2.new(1300, 120), Vector2.new(400, 660), COLORS.PANEL, 0)
	UIKit.label(cart, "CartTitle", Vector2.new(22, 16), Vector2.new(356, 34), 26, COLORS.WHITE, "")

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "CartList"
	scroll.Position = UDim2.fromOffset(14, 62)
	scroll.Size = UDim2.fromOffset(380, 408)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 8
	scroll.ScrollBarImageColor3 = COLORS.WHITE
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = cart
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = scroll

	local row = UIKit.frame(scroll, ROW_NAME, Vector2.zero, Vector2.new(364, 88), COLORS.INNER, 12)
	local rowName = UIKit.label(row, "RowName", Vector2.new(14, 10), Vector2.new(336, 24), 18, COLORS.WHITE, "")
	rowName.TextTruncate = Enum.TextTruncate.AtEnd
	UIKit.label(row, "RowPrice", Vector2.new(14, 42), Vector2.new(170, 36), 22, COLORS.GREEN, "")
	UIKit.button(row, "Minus", Vector2.new(206, 42), Vector2.new(40, 36), 26, COLORS.GRAY, 10, "-")
	local quantity = UIKit.label(row, "Quantity", Vector2.new(250, 42), Vector2.new(56, 36), 24, COLORS.WHITE, "")
	quantity.TextXAlignment = Enum.TextXAlignment.Center
	UIKit.button(row, "Plus", Vector2.new(310, 42), Vector2.new(40, 36), 26, COLORS.GRAY, 10, "+")

	local empty = UIKit.label(cart, "CartEmpty", Vector2.new(22, 200), Vector2.new(356, 60), 19, COLORS.MUTED, "Your cart is empty.")
	empty.TextXAlignment = Enum.TextXAlignment.Center

	UIKit.frame(cart, "Line", Vector2.new(22, 484), Vector2.new(356, 3), COLORS.INNER, 0)
	UIKit.label(cart, "CartTotalTitle", Vector2.new(22, 498), Vector2.new(160, 34), 22, COLORS.WHITE, "")
	local total = UIKit.label(cart, "CartTotal", Vector2.new(180, 498), Vector2.new(198, 34), 28, COLORS.WHITE, "")
	total.TextXAlignment = Enum.TextXAlignment.Right
	UIKit.label(cart, "CartAfterTitle", Vector2.new(22, 536), Vector2.new(180, 28), 17, COLORS.MUTED, "BALANCE AFTER")
	local after = UIKit.label(cart, "CartAfter", Vector2.new(200, 536), Vector2.new(178, 28), 19, COLORS.MUTED, "")
	after.TextXAlignment = Enum.TextXAlignment.Right
	UIKit.button(cart, "Checkout", Vector2.new(22, 580), Vector2.new(356, 58), 24, COLORS.GRAY, 14, "")
end

local function buildPlaceholder(gui: Instance): GuiObject
	local screen = UIKit.screenRoot(gui, ROOT_NAME, ROOT_ZINDEX)
	local body = UIKit.frame(screen, "Body", Vector2.zero, Vector2.new(1700, 900), COLORS.BLUE, 0)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromScale(0.5, 0.5)
	body.Active = true
	UIKit.fitToScreen(body, screen)

	local header = UIKit.frame(body, "Header", Vector2.zero, Vector2.new(1700, 120), COLORS.INNER, 0)
	UIKit.label(header, "Title", Vector2.new(28, 0), Vector2.new(700, 120), 54, COLORS.WHITE, "SHOP & SHIP")
	local balanceBox = UIKit.frame(header, "BalanceBox", Vector2.new(1196, 26), Vector2.new(340, 68), COLORS.PANEL, 16)
	UIKit.label(balanceBox, "BalanceTitle", Vector2.new(24, 0), Vector2.new(110, 68), 24, COLORS.WHITE, "BALANCE")
	local balance = UIKit.label(balanceBox, "Balance", Vector2.new(130, 0), Vector2.new(188, 68), 36, COLORS.GREEN, "")
	balance.TextXAlignment = Enum.TextXAlignment.Right
	UIKit.button(header, "Close", Vector2.new(1580, 22), Vector2.new(76, 76), 40, COLORS.RED, 18, "X")

	-- แถบซ้าย: สลับหน้า แล้วตามด้วยหมวด
	local side = UIKit.frame(body, "Side", Vector2.new(0, 120), Vector2.new(300, 660), COLORS.PANEL, 0)
	UIKit.button(side, "Mode_Order", Vector2.new(20, 18), Vector2.new(260, 54), 23, COLORS.INNER, 14, "ORDER PARTS")
	UIKit.button(side, "Mode_Stock", Vector2.new(20, 82), Vector2.new(260, 54), 23, COLORS.INNER, 14, "MY STOCK")
	UIKit.frame(side, "Line", Vector2.new(20, 152), Vector2.new(260, 3), COLORS.INNER, 0)
	local names: { string } = { ALL }
	for _, category in Enums.CategoryList do
		table.insert(names, category)
	end
	for index, name in names do
		UIKit.button(side, `Filter_{name}`, Vector2.new(20, 170 + (index - 1) * 60), Vector2.new(260, 50), 21, COLORS.INNER, 12,
			if name == ALL then "All parts" else name)
	end

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "List"
	scroll.Position = UDim2.fromOffset(300, 120)
	scroll.Size = UDim2.fromOffset(1000, 660)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 10
	scroll.ScrollBarImageColor3 = COLORS.WHITE
	scroll.CanvasSize = UDim2.new()
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.Parent = body
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 24)
	padding.PaddingBottom = UDim.new(0, 24)
	padding.PaddingLeft = UDim.new(0, 24)
	padding.Parent = scroll
	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(304, 292)
	grid.CellPadding = UDim2.fromOffset(16, 16)
	grid.SortOrder = Enum.SortOrder.LayoutOrder
	grid.Parent = scroll

	local card = UIKit.frame(scroll, CARD_NAME, Vector2.zero, Vector2.new(304, 292), COLORS.INNER, 16)
	-- สีและแสงเดียวกับ Preview ของการ์ดในหน้า Assemble
	local preview = Instance.new("ViewportFrame")
	preview.Name = "Preview"
	preview.Position = UDim2.fromOffset(12, 12)
	preview.Size = UDim2.fromOffset(280, 122)
	preview.BackgroundColor3 = COLORS.PANEL
	preview.BorderSizePixel = 0
	preview.Ambient = Color3.fromRGB(200, 200, 200)
	preview.LightColor = Color3.fromRGB(140, 140, 140)
	preview.LightDirection = Vector3.new(-1, -1, -1)
	UIKit.corner(preview, 12)
	preview.Parent = card
	local category = UIKit.label(card, "Category", Vector2.new(22, 20), Vector2.new(110, 18), 15, COLORS.MUTED, "")
	category.ZIndex = 2 -- เหนือภาพ
	local stock = UIKit.label(card, "Stock", Vector2.new(122, 20), Vector2.new(160, 18), 16, COLORS.MUTED, "")
	stock.TextXAlignment = Enum.TextXAlignment.Right
	stock.ZIndex = 2
	local partName = UIKit.label(card, "PartName", Vector2.new(16, 142), Vector2.new(272, 26), 20, COLORS.WHITE, "")
	partName.TextTruncate = Enum.TextTruncate.AtEnd
	local spec = UIKit.label(card, "Spec", Vector2.new(16, 168), Vector2.new(272, 22), 16, COLORS.MUTED, "")
	spec.TextTruncate = Enum.TextTruncate.AtEnd
	UIKit.label(card, "Price", Vector2.new(16, 194), Vector2.new(272, 32), 25, COLORS.WHITE, "")
	UIKit.button(card, "Action", Vector2.new(16, 234), Vector2.new(272, 44), 20, COLORS.GREEN, 12, "")

	local empty = UIKit.label(body, "Empty", Vector2.new(300, 380), Vector2.new(1000, 60), 26, COLORS.WHITE, "")
	empty.TextXAlignment = Enum.TextXAlignment.Center
	buildCart(body)

	local footer = UIKit.frame(body, "Footer", Vector2.new(0, 780), Vector2.new(1700, 120), COLORS.INNER, 0)
	UIKit.label(footer, "OrderTitle", Vector2.new(28, 12), Vector2.new(260, 24), 18, COLORS.MUTED, "CUSTOMER NEEDS")
	local orderText = UIKit.label(footer, "OrderText", Vector2.new(300, 10), Vector2.new(1372, 102), 19, COLORS.WHITE, NO_ORDER_TEXT)
	orderText.TextWrapped = true
	orderText.TextYAlignment = Enum.TextYAlignment.Top
	return screen
end

-- ===== รายการที่แสดง =====

local function visibleParts(): { AnyPart }
	local filter = filters[mode]
	local parts: { AnyPart } = {}
	for _, part in Components.getAll() do
		if (filter == ALL or part.category == filter) and (mode == "Order" or ShopState.getStock(part.id) > 0) then
			table.insert(parts, part)
		end
	end
	return parts
end

local function setButton(button: TextButton, text: string, enabled: boolean): ()
	button.Text = text
	button.Interactable = enabled
	button.BackgroundColor3 = if enabled then COLORS.GREEN else COLORS.GRAY
	button.TextColor3 = if enabled then COLORS.BLACK else COLORS.WHITE
end

-- ===== ตะกร้า =====

local function unitPrice(part: AnyPart): number
	return if mode == "Order" then EconomyRules.partCost(part) else EconomyRules.sellPrice(part)
end

-- ชิ้นที่วางอยู่บนโต๊ะประกอบ (ไม่เกินที่มีในคลัง)
local function reservedOf(part: AnyPart): number
	local cb = callbacks
	return if cb ~= nil then math.min(cb.reservedCount(part.id), ShopState.getStock(part.id)) else 0
end

-- ใส่ตะกร้าของหน้านี้ได้มากสุดกี่ชิ้น (ยังไม่ดูเงิน)
local function maxQuantity(part: AnyPart): number
	local limit = EconomyConfig.MAX_PART_QUANTITY
	return if mode == "Order" then limit else math.min(limit, ShopState.getStock(part.id) - reservedOf(part))
end

local function cartQuantity(part: AnyPart): number
	return carts[mode][part.id] or 0
end

local function totalOfCart(): number
	local total = 0
	for partId, quantity in carts[mode] do
		local part = Components.getById(partId)
		if part ~= nil then
			total += unitPrice(part) * quantity
		end
	end
	return total
end

local function currentBalance(): number
	local snapshot = ShopState.get()
	return if snapshot ~= nil then snapshot.balance else 0
end

-- เงินพอใส่รุ่นนี้เพิ่มอีก 1 ชิ้นไหม (นับของที่อยู่ในตะกร้าแล้ว) หน้าขายไม่ต้องใช้เงิน
local function canAffordMore(part: AnyPart): boolean
	return mode == "Stock" or totalOfCart() + unitPrice(part) <= currentBalance()
end

local function canAddMore(part: AnyPart): boolean
	return cartQuantity(part) < maxQuantity(part) and canAffordMore(part)
end

local function refreshCard(card: Card): ()
	local part = card.part
	local owned = ShopState.getStock(part.id)
	local reserved = reservedOf(part)
	if card.stock ~= nil then
		card.stock.Text = if reserved > 0 then `{owned} ({reserved} on table)` else `{owned} in stock`
		card.stock.TextColor3 = if owned > 0 then COLORS.GREEN else COLORS.MUTED
	end
	if card.price ~= nil then
		card.price.Text = Format.number(unitPrice(part))
	end
	local action = card.action
	if action == nil then
		return
	end
	local inCart = cartQuantity(part)
	local text = if maxQuantity(part) <= 0 then "ON TABLE"
		elseif inCart >= maxQuantity(part) then `IN CART ({inCart})`
		elseif not canAffordMore(part) then "CAN'T AFFORD"
		elseif inCart > 0 then `ADD TO CART ({inCart})`
		else "ADD TO CART"
	setButton(action, text, canAddMore(part))
end

local refresh: () -> () -- ประกาศไว้ก่อน ตัวจริงอยู่ข้างล่าง

local function changeCart(part: AnyPart, amount: number): ()
	if amount > 0 and not canAddMore(part) then
		return
	end
	local quantity = cartQuantity(part) + amount
	carts[mode][part.id] = if quantity > 0 then quantity else nil
	refresh()
end

-- ยืนยันทั้งตะกร้า ส่งคำขอรุ่นละ 1 ครั้ง แล้วรอ snapshot ใหม่จาก server
local function checkout(): ()
	local remote = if mode == "Order" then buyRemote else sellRemote
	if remote == nil or (mode == "Order" and totalOfCart() > currentBalance()) then
		return
	end
	local cart = carts[mode]
	carts[mode] = {}
	for partId, quantity in cart do
		remote:FireServer(partId, quantity)
	end
	refresh()
end

local function findText(card: GuiObject, name: string): TextLabel?
	local label = card:FindFirstChild(name, true)
	return if label ~= nil and label:IsA("TextLabel") then label else nil
end

local function setText(label: TextLabel?, text: string): ()
	if label ~= nil then
		label.Text = text
	end
end

local function makeCard(source: GuiObject, parent: Instance, part: AnyPart): Card
	local frame = source:Clone()
	frame.Name = part.id
	frame.Visible = true
	setText(findText(frame, "PartName"), part.name)
	setText(findText(frame, "Spec"), PartText.spec(part))
	setText(findText(frame, "Category"), part.category)
	local action = frame:FindFirstChild("Action", true)
	local button = if action ~= nil and action:IsA("TextButton") then action else nil
	if button ~= nil then
		button.Activated:Connect(function(): ()
			changeCart(part, 1)
		end)
	end
	frame.Parent = parent
	local preview = frame:FindFirstChild("Preview", true)
	if previews ~= nil then
		previews.add(preview, part)
	end
	return {
		part = part,
		root = frame,
		preview = preview,
		price = findText(frame, "Price"),
		stock = findText(frame, "Stock"),
		action = button,
	}
end

local function removeCard(card: Card): ()
	cards[card.part.id] = nil
	if previews ~= nil then
		previews.remove(card.preview)
	end
	card.root:Destroy()
end

local function makeRow(source: GuiObject, parent: Instance, part: AnyPart): Row
	local frame = source:Clone()
	frame.Name = part.id
	frame.Visible = true
	setText(findText(frame, "RowName"), part.name)
	local plus: TextButton? = nil
	for name, amount in { Minus = -1, Plus = 1 } do
		local button = frame:FindFirstChild(name, true)
		if button ~= nil and button:IsA("TextButton") then
			button.Activated:Connect(function(): ()
				changeCart(part, amount)
			end)
			if name == "Plus" then
				plus = button
			end
		end
	end
	frame.Parent = parent
	return { root = frame, price = findText(frame, "RowPrice"), quantity = findText(frame, "Quantity"), plus = plus }
end

-- ปรับแถวในตะกร้าและยอดรวมให้ตรงกับหน้าที่เปิดอยู่
local function refreshCart(): ()
	-- หน้าขาย: ของอาจถูกส่งเครื่องหรือวางบนโต๊ะไปแล้ว ลดจำนวนในตะกร้าให้ไม่เกินที่ขายได้
	local cart = carts[mode]
	local source, parent = rowTemplate, cartList
	local count = 0
	for index, part in Components.getAll() do
		local quantity = math.min(cart[part.id] or 0, math.max(maxQuantity(part), 0))
		cart[part.id] = if quantity > 0 then quantity else nil
		count += quantity

		local row = rows[part.id]
		if quantity <= 0 then
			if row ~= nil then
				rows[part.id] = nil
				row.root:Destroy()
			end
			continue
		end
		if row == nil then
			if source == nil or parent == nil then
				continue
			end
			row = makeRow(source, parent, part)
			rows[part.id] = row
		end
		row.root.LayoutOrder = index
		setText(row.quantity, tostring(quantity))
		setText(row.price, Format.number(unitPrice(part) * quantity))
		if row.plus ~= nil then
			local enabled = canAddMore(part)
			row.plus.Interactable = enabled
			row.plus.TextTransparency = if enabled then 0 else 0.6
		end
	end

	local buying = mode == "Order"
	local total = totalOfCart()
	local balance = currentBalance()
	local after = if buying then balance - total else balance + total
	setText(cartTitle, `{if buying then "CART" else "SELL CART"} ({count})`)
	setText(cartTotalTitle, if buying then "TOTAL" else "YOU GET")
	setText(cartTotal, Format.number(total))
	setText(cartAfter, if after < 0 then `-{Format.number(-after)}` else Format.number(after))
	if cartAfter ~= nil then
		cartAfter.TextColor3 = if after < 0 then COLORS.RED else COLORS.MUTED
	end
	if cartEmpty ~= nil then
		cartEmpty.Visible = count == 0
	end
	local button = checkoutButton
	if button ~= nil then
		local remote = if buying then buyRemote else sellRemote
		local text = if after < 0 then "CAN'T AFFORD" elseif buying then "CHECK OUT" else "SELL"
		setButton(button, text, count > 0 and after >= 0 and remote ~= nil)
	end
end

-- ปรับการ์ดให้ตรงกับรายการล่าสุด ใบที่ยังอยู่ใช้ตัวเดิม (กดรัวๆ แล้วปุ่มและตำแหน่งที่เลื่อนไว้ไม่กระตุก)
local function refreshList(): ()
	local currentList = list
	local source = template
	if currentList == nil or source == nil then
		return
	end
	local parts = visibleParts()
	local wanted: { [string]: boolean } = {}
	for index, part in parts do
		wanted[part.id] = true
		local card = cards[part.id]
		if card == nil then
			card = makeCard(source, currentList, part)
			cards[part.id] = card
		end
		card.root.LayoutOrder = index
		refreshCard(card)
	end
	for partId, card in cards do
		if not wanted[partId] then
			removeCard(card)
		end
	end
	if emptyLabel ~= nil then
		emptyLabel.Visible = #parts == 0
		emptyLabel.Text = "Nothing in stock here. Order parts first."
	end
end

-- ตะกร้าก่อน เพราะอาจลดจำนวนลง แล้วการ์ดใช้จำนวนในตะกร้า
function refresh(): ()
	refreshCart()
	refreshList()
end

local function setSelected(button: TextButton, selected: boolean): ()
	button.BackgroundColor3 = if selected then COLORS.GREEN else COLORS.INNER
	button.TextColor3 = if selected then COLORS.BLACK else COLORS.WHITE
end

-- เปลี่ยนหน้าหรือหมวด: ไฮไลต์ปุ่ม เลื่อนกลับขึ้นบนสุด แล้วแสดงรายการใหม่
local function show(newMode: Mode, filter: string): ()
	mode = newMode
	filters[newMode] = filter
	for name, button in modeButtons do
		setSelected(button, name == newMode)
	end
	for name, button in filterButtons do
		setSelected(button, name == filter)
	end
	if list ~= nil then
		list.CanvasPosition = Vector2.zero
	end
	refresh()
end

-- ===== API =====

-- โจทย์ของลูกค้าที่รออยู่ (nil = ไม่มีออเดอร์)
function ShopShipController.setOrderText(text: string?): ()
	if orderLabel ~= nil then
		orderLabel.Text = if text ~= nil then string.gsub(text, "\n\n", "\n") else NO_ORDER_TEXT
	end
end

-- แสดง/ซ่อนแอป (UIController เรียกตามตาราง SCREENS)
function ShopShipController.setShown(value: boolean, instant: boolean?): ()
	local current = root
	if current == nil then
		return
	end
	if previews ~= nil then
		previews.setSpinning(value)
	end
	if value then
		refresh() -- ของบนโต๊ะประกอบอาจเปลี่ยนไปตั้งแต่เปิดครั้งก่อน
		UIAnimator.slideIn(current, EDGE, instant)
	else
		UIAnimator.slideOut(current, EDGE, instant)
	end
end

-- เริ่มระบบ เรียกครั้งเดียวจาก UIController (gui = PlayerGui.GUI) ไม่ yield หา RemoteEvent ใน background
function ShopShipController.init(gui: Instance?, cb: Callbacks): GuiObject?
	if initialized or gui == nil then
		return root
	end
	initialized = true
	callbacks = cb

	local existing = gui:FindFirstChild(ROOT_NAME)
	local screen: GuiObject = if existing ~= nil and existing:IsA("GuiObject") then existing else buildPlaceholder(gui)
	screen.Visible = false
	root = screen

	list = UIKit.findIn(screen, "List", "ScrollingFrame") :: ScrollingFrame?
	template = UIKit.findIn(screen, CARD_NAME, "GuiObject") :: GuiObject?
	if template ~= nil then
		template.Visible = false
	end
	if list ~= nil then
		previews = PartPreview.newGroup(list)
	end
	cartList = UIKit.findIn(screen, "CartList", "ScrollingFrame") :: ScrollingFrame?
	rowTemplate = UIKit.findIn(screen, ROW_NAME, "GuiObject") :: GuiObject?
	if rowTemplate ~= nil then
		rowTemplate.Visible = false
	end
	cartTitle = UIKit.findIn(screen, "CartTitle", "TextLabel") :: TextLabel?
	cartTotalTitle = UIKit.findIn(screen, "CartTotalTitle", "TextLabel") :: TextLabel?
	cartTotal = UIKit.findIn(screen, "CartTotal", "TextLabel") :: TextLabel?
	cartAfter = UIKit.findIn(screen, "CartAfter", "TextLabel") :: TextLabel?
	cartEmpty = UIKit.findIn(screen, "CartEmpty", "TextLabel") :: TextLabel?
	checkoutButton = UIKit.findIn(screen, "Checkout", "TextButton") :: TextButton?
	if checkoutButton ~= nil then
		checkoutButton.Activated:Connect(checkout)
	end
	emptyLabel = UIKit.findIn(screen, "Empty", "TextLabel") :: TextLabel?
	orderLabel = UIKit.findIn(screen, "OrderText", "TextLabel") :: TextLabel?

	for _, name in { "Order", "Stock" } :: { Mode } do
		local button = UIKit.findIn(screen, `Mode_{name}`, "TextButton") :: TextButton?
		if button ~= nil then
			modeButtons[name] = button
			button.Activated:Connect(function(): ()
				show(name, filters[name])
			end)
		end
	end
	local filterNames: { string } = { ALL }
	for _, category in Enums.CategoryList do
		table.insert(filterNames, category)
	end
	for _, name in filterNames do
		local button = UIKit.findIn(screen, `Filter_{name}`, "TextButton") :: TextButton?
		if button ~= nil then
			filterButtons[name] = button
			button.Activated:Connect(function(): ()
				show(mode, name)
			end)
		end
	end
	local close = UIKit.findIn(screen, "Close", "GuiButton") :: GuiButton?
	if close ~= nil then
		close.Activated:Connect(cb.onClose)
	end

	show(mode, filters[mode])
	ShopState.subscribe(refresh)
	-- การ์ดที่สร้างก่อนโหลด model เสร็จยังไม่มีภาพ สร้างใหม่ให้มีภาพ
	PartPreview.load(function(): ()
		for _, card in cards do
			removeCard(card)
		end
		refresh()
	end)

	task.spawn(function(): ()
		buyRemote = SafeFind.path(ReplicatedStorage, "Remotes.BuyPart", "RemoteEvent") :: RemoteEvent?
		refresh()
	end)
	task.spawn(function(): ()
		sellRemote = SafeFind.path(ReplicatedStorage, "Remotes.SellPart", "RemoteEvent") :: RemoteEvent?
		refresh()
	end)
	return screen
end

return table.freeze(ShopShipController)
