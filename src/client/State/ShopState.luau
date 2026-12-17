--!strict
--[[
	ShopState.luau (client) — snapshot ล่าสุดของร้านที่ server ส่งมาทาง Remotes.StateChanged
	(เงิน / Store Level / อัปเกรดที่ซื้อแล้ว / คลัง / เควส) ใช้แสดงผลอย่างเดียว การเปลี่ยนค่าจริงทำที่ server เท่านั้น

	controller ที่ต้องใช้ข้อมูลเรียก subscribe ได้ตั้งแต่ก่อน snapshot แรกมาถึง
	(server ส่ง snapshot แรกตอนผู้เล่นกด Play) listener แต่ละตัวรันใน task แยก ตัวไหนพังไม่ลามตัวอื่น
	RemoteEvent สร้างไว้ใน Studio หาไม่เจอจะ warn แล้วหน้าจอที่ใช้ข้อมูลร้านจะค้างค่าจาก Studio ไว้
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local ShopTypes = require(Shared:WaitForChild("ShopTypes"))

type Snapshot = ShopTypes.Snapshot
export type Listener = (snapshot: Snapshot) -> ()

local ShopState = {}

local initialized: boolean = false
local latest: Snapshot? = nil
local listeners: { Listener } = {}

local function isNumberList(value: any): boolean
	if typeof(value) ~= "table" then
		return false
	end
	for _, item in value do
		if typeof(item) ~= "number" then
			return false
		end
	end
	return true
end

-- ตรวจรูปแบบของที่ server ส่งมา ไม่ตรงจะ warn แล้วทิ้ง ไม่ให้ GUI พังตาม
local function parseSnapshot(value: any): Snapshot?
	local valid = typeof(value) == "table"
		and typeof(value.balance) == "number"
		and typeof(value.storeLevel) == "number"
		and typeof(value.owned) == "table"
		and typeof(value.stock) == "table"
		and typeof(value.quest) == "table"
		and typeof(value.quest.index) == "number"
		and isNumberList(value.quest.progress)
	if valid then
		for upgradeId, owned in value.owned do
			if typeof(upgradeId) ~= "string" or owned ~= true then
				valid = false
				break
			end
		end
		for partId, count in value.stock do
			if typeof(partId) ~= "string" or typeof(count) ~= "number" then
				valid = false
				break
			end
		end
	end
	if not valid then
		warn("[ShopState] snapshot จาก server รูปแบบไม่ถูกต้อง ข้ามไป")
		return nil
	end
	return value :: Snapshot
end

local function onStateChanged(value: any): ()
	local snapshot = parseSnapshot(value)
	if snapshot == nil then
		return
	end
	latest = snapshot
	for _, listener in listeners do
		task.spawn(listener, snapshot)
	end
end

-- snapshot ล่าสุด (nil = server ยังไม่ส่งมา)
function ShopState.get(): Snapshot?
	return latest
end

-- จำนวนของรุ่นนี้ในคลัง รวมชิ้นที่วางอยู่บนโต๊ะประกอบ (0 = ไม่มี หรือ server ยังไม่ส่งข้อมูลมา)
function ShopState.getStock(partId: string): number
	local snapshot = latest
	return if snapshot ~= nil then snapshot.stock[partId] or 0 else 0
end

-- เรียก listener ทุกครั้งที่ snapshot เปลี่ยน ถ้ามี snapshot อยู่แล้วจะเรียกทันทีหนึ่งครั้ง
function ShopState.subscribe(listener: Listener): ()
	table.insert(listeners, listener)
	local snapshot = latest
	if snapshot ~= nil then
		task.spawn(listener, snapshot)
	end
end

-- เริ่มระบบ เรียกครั้งเดียวจาก init.client.luau (ไม่ yield หา RemoteEvent ใน background)
function ShopState.init(): ()
	if initialized then
		return
	end
	initialized = true

	task.spawn(function(): ()
		local remote = SafeFind.path(ReplicatedStorage, "Remotes.StateChanged", "RemoteEvent") :: RemoteEvent?
		if remote ~= nil then
			remote.OnClientEvent:Connect(onStateChanged)
		end
	end)
end

return table.freeze(ShopState)
