--!strict
--[[
	StockService.luau — คลังชิ้นส่วนของร้าน: สั่งของเข้า ขายคืน และตัดของตอนส่งเครื่อง

	client ส่งมาแค่ "อยากทำอะไร" server ตรวจเองทุกข้อก่อนทำจริง
	- Remotes.BuyPart (partId, จำนวน)  : มีรุ่นนี้ในแคตตาล็อก / จำนวนถูกต้อง / เงินพอ
	- Remotes.SellPart (partId, จำนวน) : จำนวนถูกต้อง / มีของในคลังพอ
	ไม่ผ่านข้อไหนจะไม่ทำอะไร ผ่านแล้ว snapshot ใหม่ (เงิน + คลัง) ส่งไป client เองผ่าน ShopState

	ชิ้นที่วางอยู่บนโต๊ะประกอบยังนับเป็นของในคลัง (โต๊ะอยู่ฝั่ง client) ตัดจริงตอนรับเครื่อง (NPCService)
	จำนวนเก็บใน ShopState.data.stock มีแต่ค่ามากกว่า 0 (หมดแล้วเอา key ออก)
	RemoteEvent สร้างไว้ใน Studio (ReplicatedStorage.Remotes) หาไม่เจอจะ warn แล้วข้ามเฉพาะตัวนั้น
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = require(ReplicatedStorage.Shared.Data.Components)
local EconomyConfig = require(ReplicatedStorage.Shared.Config.EconomyConfig)
local BuildRules = require(ReplicatedStorage.Shared.BuildRules)
local EconomyRules = require(ReplicatedStorage.Shared.EconomyRules)
local SafeFind = require(ReplicatedStorage.Shared.Util.SafeFind)
local ShopState = require(script.Parent.ShopState)
local CurrencyService = require(script.Parent.CurrencyService)

type BuildSelection = BuildRules.BuildSelection

local StockService = {}

local initialized: boolean = false

local function isValidQuantity(value: unknown): boolean
	if typeof(value) ~= "number" then
		return false
	end
	local quantity = value :: number
	return quantity >= 1 and quantity <= EconomyConfig.MAX_PART_QUANTITY and quantity == math.floor(quantity)
end

function StockService.getCount(partId: string): number
	return ShopState.data.stock[partId] or 0
end

-- เปลี่ยนจำนวนในคลัง (ผู้เรียกตรวจแล้วว่าไม่ติดลบ)
local function change(partId: string, amount: number): ()
	local count = StockService.getCount(partId) + amount
	ShopState.data.stock[partId] = if count > 0 then count else nil
	ShopState.changed()
end

-- ตัดชิ้นส่วนทุกชิ้นของเครื่องนี้ออกจากคลัง ขาดแม้แต่ชิ้นเดียว = ไม่ตัดอะไรเลย คืน false พร้อม id ที่ขาด
function StockService.consume(selection: BuildSelection): (boolean, string?)
	for _, partId in selection do
		if StockService.getCount(partId) < 1 then
			return false, partId
		end
	end
	for _, partId in selection do
		change(partId, -1)
	end
	return true, nil
end

-- ลูกค้าไม่รับเครื่อง: ชิ้นส่วนกลับเข้าคลังครบทุกชิ้น
function StockService.giveBack(selection: BuildSelection): ()
	for _, partId in selection do
		change(partId, 1)
	end
end

local function onBuyPart(player: Player, partId: unknown, quantity: unknown): ()
	if player ~= ShopState.getOwner() or typeof(partId) ~= "string" or not isValidQuantity(quantity) then
		return
	end
	local part = Components.getById(partId)
	if part == nil then
		return
	end
	local count = quantity :: number
	if CurrencyService.trySpend(EconomyRules.partCost(part) * count) then
		change(part.id, count)
	end
end

local function onSellPart(player: Player, partId: unknown, quantity: unknown): ()
	if player ~= ShopState.getOwner() or typeof(partId) ~= "string" or not isValidQuantity(quantity) then
		return
	end
	local part = Components.getById(partId)
	local count = quantity :: number
	if part == nil or StockService.getCount(part.id) < count then
		return
	end
	change(part.id, -count)
	CurrencyService.add(EconomyRules.sellPrice(part) * count)
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก init.server.luau (เรียกซ้ำไม่มีผล)
	หา RemoteEvent ใน background ไม่บล็อกระบบอื่น
]]
function StockService.init(): ()
	if initialized then
		return
	end
	initialized = true

	task.spawn(function(): ()
		local buy = SafeFind.path(ReplicatedStorage, "Remotes.BuyPart", "RemoteEvent") :: RemoteEvent?
		if buy ~= nil then
			buy.OnServerEvent:Connect(onBuyPart)
		end
	end)
	task.spawn(function(): ()
		local sell = SafeFind.path(ReplicatedStorage, "Remotes.SellPart", "RemoteEvent") :: RemoteEvent?
		if sell ~= nil then
			sell.OnServerEvent:Connect(onSellPart)
		end
	end)
end

return table.freeze(StockService)
