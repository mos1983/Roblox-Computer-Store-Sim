--!strict
--[[
	UpgradeService.luau — ซื้ออัปเกรดและอัปเลเวลร้านตามคำขอจาก client

	client ส่งมาแค่ "อยากทำอะไร" server ตรวจเองทุกข้อก่อนทำจริง (ค่าฝั่ง client แก้ในเครื่องได้ เชื่อไม่ได้)
	- Remotes.PurchaseUpgrade (upgradeId) : มีอัปเกรดนี้จริง / ยังไม่ได้ซื้อ / Store Level ถึง / เงินพอ
	- Remotes.UpgradeStore ()             : ยังไม่เต็มเลเวล / มีอัปเกรดครบตามเงื่อนไข (ไม่เสียเงิน)
	ไม่ผ่านข้อไหนจะไม่ทำอะไร (ปุ่มฝั่ง client กดได้เฉพาะตอนผ่านอยู่แล้ว มาถึงนี่ได้แปลว่าค่าช้าหรือโดนแก้)
	ผ่านแล้วให้ QuestService เช็ค task ต่อ snapshot ใหม่ส่งไป client เอง

	RemoteEvent สร้างไว้ใน Studio (ReplicatedStorage.Remotes) หาไม่เจอจะ warn แล้วข้ามเฉพาะตัวนั้น
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopRules = require(ReplicatedStorage.Shared.ShopRules)
local SafeFind = require(ReplicatedStorage.Shared.Util.SafeFind)
local ShopState = require(script.Parent.ShopState)
local CurrencyService = require(script.Parent.CurrencyService)
local QuestService = require(script.Parent.QuestService)

local UpgradeService = {}

local initialized: boolean = false

local function isOwner(player: Player): boolean
	return player == ShopState.getOwner()
end

local function onPurchaseUpgrade(player: Player, upgradeId: unknown): ()
	if not isOwner(player) or typeof(upgradeId) ~= "string" then
		return
	end
	local upgrade = ShopRules.getUpgrade(upgradeId)
	local data = ShopState.data
	if upgrade == nil or data.owned[upgrade.id] or upgrade.requiredLevel > data.storeLevel then
		return
	end
	if not CurrencyService.trySpend(upgrade.price) then
		return
	end
	data.owned[upgrade.id] = true
	ShopState.changed()
	QuestService.refresh()
end

local function onUpgradeStore(player: Player): ()
	if not isOwner(player) then
		return
	end
	local data = ShopState.data
	if not ShopRules.canLevelUp(data.owned, data.storeLevel) then
		return
	end
	data.storeLevel += 1
	ShopState.changed()
	QuestService.refresh()
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก init.server.luau (เรียกซ้ำไม่มีผล)
	หา RemoteEvent ใน background ไม่บล็อกระบบอื่น
]]
function UpgradeService.init(): ()
	if initialized then
		return
	end
	initialized = true

	task.spawn(function(): ()
		local purchase = SafeFind.path(ReplicatedStorage, "Remotes.PurchaseUpgrade", "RemoteEvent") :: RemoteEvent?
		if purchase ~= nil then
			purchase.OnServerEvent:Connect(onPurchaseUpgrade)
		end
	end)
	task.spawn(function(): ()
		local upgradeStore = SafeFind.path(ReplicatedStorage, "Remotes.UpgradeStore", "RemoteEvent") :: RemoteEvent?
		if upgradeStore ~= nil then
			upgradeStore.OnServerEvent:Connect(onUpgradeStore)
		end
	end)
end

return table.freeze(UpgradeService)
