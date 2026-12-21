--!strict
--[[
	QuestController.luau — กล่องเควสใน GUI.Main.QuestBox (แสดงผลอย่างเดียว เควสนับที่ server)

	แถว N (1-3) = task ที่ N ของเควส
		Body.QuestN      ข้อความ task + ความคืบหน้า เช่น "Talk to 2 Customer(s) (1/2)"
		Body.StatusBoxN  กล่องสถานะ มี TextLabel "Symbol" (เครื่องหมายถูก) อยู่ข้างใน
		Body.LineN       เส้นขีดทับตอน task เสร็จ
	ยังไม่เสร็จ: กล่องเทา 99,99,99 / Symbol ซ่อน / ตัวอักษรขาว / เส้นใส (BackgroundTransparency 1)
	เสร็จแล้ว : กล่องเขียว 63,224,122 / Symbol หมุน+ขยายขึ้นมา / ตัวอักษรเทา 141 / เส้น 0.5
	เควสมี task ไม่ครบ 3 แถวที่เหลือซ่อนทั้ง QuestN, StatusBoxN, LineN
	QuestBox.Reward = เงินรางวัลของเควส

	task ซื้ออัปเกรดมักเสร็จตอนผู้เล่นอยู่หน้า Upgrade (Main ซ่อน) แล้ว server ก็ขึ้นเควสใหม่ไปเลยหลัง
	NEXT_QUEST_DELAY ถ้าแสดงตามทันทีผู้เล่นจะไม่เคยเห็นติ๊ก จึงพักการแสดงไว้ระหว่าง Main ซ่อน
	กลับมาหน้าร้านแล้วค่อยเล่นต่อ: ติ๊กเควสเก่าให้ครบ → ค้างไว้ NEXT_QUEST_DELAY → เควสถัดไป
	(ข้ามไปหลายเควสก็ไล่ทีละอัน) ทำครบทุกเควส: Quest1 = "End of this Version"
	แถวอื่น + StatusBox1 + Line1 ซ่อน และ Reward = "$999,999"
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local ShopTypes = require(Shared:WaitForChild("ShopTypes"))
local QuestConfig = require(Shared:WaitForChild("Config"):WaitForChild("QuestConfig"))
local UIAnimator = require(script.Parent.UIAnimator)
local ShopState = require(script.Parent.Parent.State.ShopState)
local Format = require(script.Parent.Parent.Util.Format)

type Snapshot = ShopTypes.Snapshot
type QuestDef = ShopTypes.QuestDef

-- ช่องของ task หนึ่งแถว (nil = หาไม่เจอ warn ไปแล้ว ข้ามเฉพาะชิ้นนั้น)
type Row = {
	label: TextLabel?,
	statusBox: GuiObject?,
	symbol: GuiObject?,
	line: GuiObject?,
}

local ROW_COUNT: number = 3

local PENDING_BOX_COLOR: Color3 = Color3.fromRGB(99, 99, 99)
local DONE_BOX_COLOR: Color3 = Color3.fromRGB(63, 224, 122)
local PENDING_TEXT_COLOR: Color3 = Color3.fromRGB(255, 255, 255)
local DONE_TEXT_COLOR: Color3 = Color3.fromRGB(141, 141, 141)
local PENDING_LINE_TRANSPARENCY: number = 1
local DONE_LINE_TRANSPARENCY: number = 0.5

-- ลูกของ Main มาพร้อม Main ถ้าหาไม่เจอแปลว่าชื่อผิด ไม่ต้องรอนาน
local CHILD_TIMEOUT: number = 2
local HIDDEN_POLL_INTERVAL: number = 0.1 -- เช็คว่า Main กลับมาแสดงหรือยัง
local RETURN_DELAY: number = 0.4 -- Main เพิ่งกลับมา รอเลื่อนขึ้นเสร็จ (UIAnimator slideIn 0.35) ก่อนติ๊ก

local END_INDEX: number = #QuestConfig.QUESTS + 1

local QuestController = {}

local initialized: boolean = false
local mainFrame: GuiObject? = nil
local rows: { Row } = {}
local rewardLabel: TextLabel? = nil

local target: Snapshot? = nil -- snapshot ล่าสุดจาก server
local shownIndex: number? = nil -- เควสที่แสดงอยู่ (nil = ยังไม่เคยแสดง)
local shownDone: { [number]: boolean } = {} -- แถวไหนแสดงเป็นเสร็จแล้ว
local running: boolean = false -- run() กำลังไล่แสดงอยู่

local function setRowVisible(row: Row, visible: boolean): ()
	local parts: { GuiObject? } = { row.label, row.statusBox, row.line }
	for slot = 1, 3 do
		local part = parts[slot]
		if part ~= nil then
			part.Visible = visible
		end
	end
end

-- สีและสัญลักษณ์ของแถว animate = เพิ่งเสร็จตอนผู้เล่นมองเห็น ให้ Symbol หมุน+ขยายขึ้นมา
local function setRowDone(row: Row, done: boolean, animate: boolean): ()
	local statusBox = row.statusBox
	if statusBox ~= nil then
		statusBox.BackgroundColor3 = if done then DONE_BOX_COLOR else PENDING_BOX_COLOR
	end
	local label = row.label
	if label ~= nil then
		label.TextColor3 = if done then DONE_TEXT_COLOR else PENDING_TEXT_COLOR
	end
	local line = row.line
	if line ~= nil then
		line.BackgroundTransparency = if done then DONE_LINE_TRANSPARENCY else PENDING_LINE_TRANSPARENCY
	end
	local symbol = row.symbol
	if symbol ~= nil then
		if done then
			UIAnimator.popIn(symbol, not animate)
		else
			symbol.Visible = false
		end
	end
end

-- ความคืบหน้าเต็มทุก task (ใช้ตอนติ๊กเควสที่ server ขึ้นเควสใหม่ไปแล้ว)
local function completedProgress(quest: QuestDef): { number }
	local progress: { number } = {}
	for index, questTask in quest.tasks do
		progress[index] = questTask.goal
	end
	return progress
end

-- แสดงเควส index คืน true ถ้ามีแถวที่เพิ่งติ๊ก (มี animation ให้ผู้เล่นดู)
local function showQuest(index: number, quest: QuestDef, progress: { number }): boolean
	if shownIndex ~= index then
		-- เควสใหม่: รีเซ็ตทุกแถวเป็นยังไม่เสร็จ แถวที่ไม่มี task ซ่อน
		shownIndex = index
		table.clear(shownDone)
		for slot, row in rows do
			local hasTask = quest.tasks[slot] ~= nil
			setRowVisible(row, hasTask)
			if hasTask then
				setRowDone(row, false, false)
			end
		end
		local reward = rewardLabel
		if reward ~= nil then
			reward.Text = Format.money(quest.reward)
		end
	end

	local popped = false
	for slot, row in rows do
		local questTask = quest.tasks[slot]
		if questTask ~= nil then
			local current = progress[slot] or 0
			local label = row.label
			if label ~= nil then
				label.Text = Format.task(questTask, current)
			end
			-- แตะสีเฉพาะแถวที่สถานะเปลี่ยน ไม่ให้ animation ของแถวที่เพิ่งติ๊กถูกตัด
			local done = current >= questTask.goal
			if done ~= (shownDone[slot] == true) then
				shownDone[slot] = done
				setRowDone(row, done, done)
				popped = popped or done
			end
		end
	end
	return popped
end

local function showEnd(): ()
	shownIndex = END_INDEX
	table.clear(shownDone)
	for _, row in rows do
		setRowVisible(row, false)
	end
	local first = rows[1]
	local label = if first ~= nil then first.label else nil
	if label ~= nil then
		label.Text = QuestConfig.END_TEXT
		label.TextColor3 = PENDING_TEXT_COLOR
		label.Visible = true
	end
	local reward = rewardLabel
	if reward ~= nil then
		reward.Text = QuestConfig.END_REWARD_TEXT
	end
end

-- แสดงเควส index หรือหน้าจบเวอร์ชัน คืน true ถ้ามีแถวที่เพิ่งติ๊ก
local function display(index: number, progress: { number }): boolean
	local quest: QuestDef? = QuestConfig.QUESTS[index]
	if quest == nil then
		showEnd()
		return false
	end
	return showQuest(index, quest, progress)
end

-- Main ซ่อนอยู่ (หน้า Upgrade / Workshop): รอจนกลับมาหน้าร้านแล้วรอเลื่อนขึ้นเสร็จ
local function waitUntilShown(): ()
	local main = mainFrame
	if main == nil or main.Visible then
		return
	end
	while not main.Visible do
		task.wait(HIDDEN_POLL_INTERVAL)
	end
	task.wait(RETURN_DELAY)
end

-- ไล่แสดงจากเควสบนจอจนถึง snapshot ล่าสุด (รันทีละตัว onSnapshot เป็นคนเริ่ม)
local function run(): ()
	while true do
		waitUntilShown()
		local snapshot = target
		if snapshot == nil then
			break
		end
		local index = snapshot.quest.index
		local shown = shownIndex
		local shownQuest: QuestDef? = if shown ~= nil then QuestConfig.QUESTS[shown] else nil

		if shown ~= nil and shownQuest ~= nil and shown < index then
			-- เควสบนจอเสร็จไปแล้ว (server ขึ้นเควสใหม่แล้ว) ติ๊กให้ครบ ค้างไว้ให้เห็น แล้วค่อยไปเควสถัดไป
			if showQuest(shown, shownQuest, completedProgress(shownQuest)) then
				task.wait(QuestConfig.NEXT_QUEST_DELAY)
			end
			local nextIndex = shown + 1
			display(nextIndex, if nextIndex == index then snapshot.quest.progress else {})
		else
			display(index, snapshot.quest.progress)
			if target == snapshot then
				break
			end
		end
	end
	running = false
end

local function onSnapshot(snapshot: Snapshot): ()
	target = snapshot
	if not running then
		running = true
		task.spawn(run)
	end
end

local function findRow(body: Instance, slot: number): Row
	local statusBox = SafeFind.path(body, `StatusBox{slot}`, "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	return {
		label = SafeFind.path(body, `Quest{slot}`, "TextLabel", CHILD_TIMEOUT) :: TextLabel?,
		statusBox = statusBox,
		symbol = if statusBox ~= nil
			then SafeFind.path(statusBox, "Symbol", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
			else nil,
		line = SafeFind.path(body, `Line{slot}`, "GuiObject", CHILD_TIMEOUT) :: GuiObject?,
	}
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController.init ผ่าน task.spawn (SafeFind อาจรอ)
	main = GUI.Main ที่ UIController หาไว้แล้ว (nil = หาไม่เจอ warn ไปแล้ว ข้ามทั้งระบบ)
]]
function QuestController.init(main: GuiObject?): ()
	if initialized then
		return
	end
	initialized = true
	if main == nil then
		return
	end
	mainFrame = main

	local body = SafeFind.path(main, "QuestBox.Body", "GuiObject", CHILD_TIMEOUT)
	if body ~= nil then
		for slot = 1, ROW_COUNT do
			rows[slot] = findRow(body, slot)
		end
	end
	rewardLabel = SafeFind.path(main, "QuestBox.Reward", "TextLabel", CHILD_TIMEOUT) :: TextLabel?

	ShopState.subscribe(onSnapshot)
end

return table.freeze(QuestController)
