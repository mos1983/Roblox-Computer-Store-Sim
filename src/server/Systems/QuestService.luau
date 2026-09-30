--!strict
--[[
	QuestService.luau — เควสตามลำดับใน QuestConfig ทีละอัน (1 เควสมีได้สูงสุด 3 task)

	นับความคืบหน้าด้วย ShopRules.taskProgress:
	- TalkToCustomer  : คุยกับลูกค้าจบกี่คนตั้งแต่เควสนี้เริ่ม (NPCService เรียก recordTalk)
	- PurchaseUpgrade : อัปเกรดที่มีอยู่ทั้งหมด (สะสมทั้งเกม) ซื้อล่วงหน้าไว้แล้วเควสขึ้นมาจะติ๊กเลย
	- ReachStoreLevel : Store Level ปัจจุบัน

	ทุก task เสร็จ → client เห็นติ๊กครบ → รอ NEXT_QUEST_DELAY → ได้เงินรางวัล → ขึ้นเควสถัดไป
	เควสถัดไปอาจเสร็จทันที (task แบบสะสม) ก็จะวนรอบเดิมต่อเอง
	ทำครบทุกเควส: questIndex เกินจำนวนเควส client แสดง "End of this Version"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopTypes = require(ReplicatedStorage.Shared.ShopTypes)
local QuestConfig = require(ReplicatedStorage.Shared.Config.QuestConfig)
local ShopState = require(script.Parent.ShopState)
local CurrencyService = require(script.Parent.CurrencyService)

type QuestDef = ShopTypes.QuestDef

local QuestService = {}

local completing: boolean = false -- ทำครบแล้ว กำลังรอขึ้นเควสใหม่ (ช่วงนี้ไม่นับอะไรเพิ่ม)

local function currentQuest(): QuestDef?
	return QuestConfig.QUESTS[ShopState.data.questIndex]
end

local function isComplete(quest: QuestDef): boolean
	local progress = ShopState.questProgress()
	for index, questTask in quest.tasks do
		if progress[index] < questTask.goal then
			return false
		end
	end
	return true
end

-- ได้เงินรางวัลของเควสที่เพิ่งทำครบ แล้วขึ้นเควสถัดไป (เรียกหลัง NEXT_QUEST_DELAY)
local function advance(): ()
	completing = false
	local quest = currentQuest()
	if quest == nil then
		return
	end
	local data = ShopState.data
	CurrencyService.add(quest.reward)
	data.questIndex += 1
	data.questTalks = 0
	ShopState.changed()
	QuestService.refresh()
end

-- เช็คเควสปัจจุบันหลังข้อมูลร้านเปลี่ยน (ซื้ออัปเกรด / อัปเลเวล / คุยกับลูกค้า) ครบแล้วนับเวลาขึ้นเควสใหม่
function QuestService.refresh(): ()
	local quest = currentQuest()
	if completing or quest == nil or not isComplete(quest) then
		return
	end
	completing = true
	task.delay(QuestConfig.NEXT_QUEST_DELAY, advance)
end

-- ผู้เล่นคุยกับลูกค้าจบ 1 คน (NPCService เรียกหลังกด Continue ท่อนสุดท้าย)
function QuestService.recordTalk(): ()
	if completing or currentQuest() == nil then
		return
	end
	ShopState.data.questTalks += 1
	ShopState.changed()
	QuestService.refresh()
end

return table.freeze(QuestService)
