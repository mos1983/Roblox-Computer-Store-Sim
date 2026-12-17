--!strict
--[[
	ShopState.luau — ข้อมูลร้านของผู้เล่น: เงิน / Store Level / อัปเกรดที่ซื้อแล้ว / คลังชิ้นส่วน / เควส
	server เป็นเจ้าของข้อมูลที่เดียว client ได้แค่ snapshot ทาง Remotes.StateChanged เอาไว้แสดงผล

	เก็บในหน่วยความจำของ server เท่านั้น (ยังไม่ใช้ DataStore) ออกจากเกมแล้วเริ่มใหม่หมด
	ถ้าวันหน้าจะเซฟ: โหลดทับ data ตอนผู้เล่นเข้า แล้วเซฟตอนออก service อื่นไม่ต้องแก้

	service อื่นแก้ค่าใน ShopState.data ตรงๆ แล้วเรียก ShopState.changed()
	snapshot ส่งครั้งเดียวต่อเฟรม (task.defer) แก้หลายค่าติดกัน เช่น หักเงิน + ได้อัปเกรด
	client จะได้สถานะเดียวที่ครบแล้ว ไม่เห็นค่ากลางทาง

	เกมเป็น singleplayer: ผู้เล่นคนแรกที่ส่ง Remotes.GameStarted (กด Play) เป็นเจ้าของร้าน
	ส่ง snapshot แรกตอนนั้น RemoteEvent สร้างไว้ใน Studio หาไม่เจอจะ warn แล้วไม่ส่งอะไร
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopTypes = require(ReplicatedStorage.Shared.ShopTypes)
local ShopRules = require(ReplicatedStorage.Shared.ShopRules)
local SafeFind = require(ReplicatedStorage.Shared.Util.SafeFind)
local EconomyConfig = require(ReplicatedStorage.Shared.Config.EconomyConfig)
local QuestConfig = require(ReplicatedStorage.Shared.Config.QuestConfig)

type Snapshot = ShopTypes.Snapshot
type QuestDef = ShopTypes.QuestDef

export type Data = {
	balance: number,
	storeLevel: number,
	owned: { [string]: boolean }, -- upgradeId → ซื้อแล้ว
	stock: { [string]: number }, -- partId → จำนวนในคลัง เปลี่ยนผ่าน StockService เท่านั้น
	questIndex: number, -- เควสที่ทำอยู่ (เกินจำนวนเควส = ทำครบแล้ว)
	questTalks: number, -- คุยกับลูกค้าจบกี่คนตั้งแต่เควสนี้เริ่ม
}

local ShopState = {}

ShopState.data = {
	balance = EconomyConfig.START_BALANCE,
	storeLevel = 1,
	owned = {},
	stock = table.clone(EconomyConfig.START_STOCK),
	questIndex = 1,
	questTalks = 0,
} :: Data

local initialized: boolean = false
local owner: Player? = nil
local stateChanged: RemoteEvent? = nil
local pushScheduled: boolean = false

-- ความคืบหน้าของแต่ละ task ในเควสปัจจุบัน (ทำครบทุกเควสแล้ว = ตารางว่าง)
function ShopState.questProgress(): { number }
	local data = ShopState.data
	local quest: QuestDef? = QuestConfig.QUESTS[data.questIndex]
	local progress: { number } = {}
	if quest ~= nil then
		for index, questTask in quest.tasks do
			progress[index] = ShopRules.taskProgress(questTask, data.questTalks, data.owned, data.storeLevel)
		end
	end
	return progress
end

local function buildSnapshot(): Snapshot
	local data = ShopState.data
	return {
		balance = data.balance,
		storeLevel = data.storeLevel,
		owned = table.clone(data.owned),
		stock = table.clone(data.stock),
		quest = { index = data.questIndex, progress = ShopState.questProgress() },
	}
end

local function push(): ()
	pushScheduled = false
	local player = owner
	local remote = stateChanged
	if player == nil or remote == nil or player.Parent == nil then
		return -- ยังไม่มีคนกด Play หรือหา Remotes.StateChanged ไม่เจอ
	end
	remote:FireClient(player, buildSnapshot())
end

-- บอกว่าข้อมูลเปลี่ยนแล้ว snapshot ใหม่จะส่งไป client ท้ายเฟรมนี้ (เรียกกี่ครั้งก็ส่งครั้งเดียว)
function ShopState.changed(): ()
	if pushScheduled then
		return
	end
	pushScheduled = true
	task.defer(push)
end

-- ผู้เล่นที่เป็นเจ้าของร้าน (nil = ยังไม่มีใครกด Play) ใช้ตรวจว่าคำขอจาก client มาจากคนนี้
function ShopState.getOwner(): Player?
	return owner
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก init.server.luau (เรียกซ้ำไม่มีผล)
	หา RemoteEvent ใน background ไม่บล็อกระบบอื่น
]]
function ShopState.init(): ()
	if initialized then
		return
	end
	initialized = true

	task.spawn(function(): ()
		local remote = SafeFind.path(ReplicatedStorage, "Remotes.StateChanged", "RemoteEvent") :: RemoteEvent?
		local gameStarted = SafeFind.path(ReplicatedStorage, "Remotes.GameStarted", "RemoteEvent") :: RemoteEvent?
		if remote == nil or gameStarted == nil then
			return
		end
		stateChanged = remote
		gameStarted.OnServerEvent:Connect(function(player: Player): ()
			if owner == nil then
				owner = player
			end
			if player == owner then
				ShopState.changed()
			end
		end)
	end)
end

return table.freeze(ShopState)
