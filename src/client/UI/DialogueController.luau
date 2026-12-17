--!strict
--[[
	DialogueController.luau — กล่องคำพูดของ NPC ใน GUI.Main.Dialogue

	server ส่ง DialoguePayload มาทาง Remotes.DialogueShow แล้ว:
	- Dialogue เลื่อนขึ้นจากขอบล่าง ปุ่ม Setting กับ Workshop เลื่อนลงไปหลบ (คุยจบแล้วค่อยกลับมา)
	- Info แสดงข้อความทีละท่อน แต่ละท่อนพิมพ์ทีละตัวแบบ Undertale พร้อมเสียง TextSFX (UISound.text)
	  (เริ่มพิมพ์หลังกล่องเลื่อนขึ้นเสร็จ หยุดนานขึ้นหลังเครื่องหมายวรรคตอน ช่องว่างไม่มีเสียง)
	- กดตรงไหนของจอก็ได้ (ปุ่มใสเต็มจอ ClickAnywhere สร้างด้วยโค้ด)
	  ContinueButton ใน Studio ไม่ใช้แล้ว โค้ดซ่อนไว้ / clickToCon แสดง CONTINUE_TEXT ชิดมุมขวาล่างแทน
	  ระหว่างพิมพ์: แสดงข้อความเต็มทันที / พิมพ์จบแล้ว: ไปท่อนถัดไป
	  ระหว่างคุยจึงกดปุ่มอื่นหรือคลิกวัตถุ 3D ในหน้าร้านไม่ได้ จนกว่าจะคุยจบ
	- กดท่อนสุดท้าย: ปิดกล่อง แล้วส่ง npcId กลับทาง Remotes.DialogueFinished ให้ NPC เดินออก
	- NpcType แสดง payload.npcType ส่วน NPCPfp ยังข้ามไว้ก่อน
	- ท่อนที่ขึ้นต้นด้วย NPCConfig.PLAYER_LINE_PREFIX = ผู้เล่นพูด (บทส่งมอบเครื่อง): ตัดคำนั้นออก
	  แล้วเปลี่ยน Nametag.Name / NpcType เป็นของผู้เล่น ท่อนของลูกค้าใช้ข้อความเดิมใน Studio

	Dialogue อยู่ใน Main: ถ้าลูกค้ามาตอนผู้เล่นอยู่หน้า Upgrade/Workshop กล่องจะรออยู่ใน Main ที่ซ่อนอยู่
	แล้วโผล่เองตอนกลับมาหน้าร้าน ระหว่างนั้นการพิมพ์และเสียงหยุดพักไว้ กลับมาแล้วค่อยพิมพ์ต่อ
	RemoteEvent สร้างไว้ใน Studio (ReplicatedStorage.Remotes) หาไม่เจอจะ warn แล้วระบบนี้ไม่ทำงาน
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local UIAnimator = require(script.Parent.UIAnimator)
local UISound = require(script.Parent.UISound)
local ButtonEffect = require(script.Parent.ButtonEffect)
local NPCTypes = require(Shared:WaitForChild("NPCTypes"))
local NPCConfig = require(Shared:WaitForChild("Config"):WaitForChild("NPCConfig"))

type DialoguePayload = NPCTypes.DialoguePayload

-- กล่องขึ้นมาจากขอบล่าง ปุ่มลงไปหลบทางขอบล่าง
local DIALOGUE_EDGE: UIAnimator.Edge = "Bottom"
local BUTTON_EDGE: UIAnimator.Edge = "Bottom"
local HIDDEN_BUTTON_NAMES: { string } = { "SettingButton", "WorkshopButton" }

-- ลูกของ Main มาพร้อม Main ถ้าหาไม่เจอแปลว่าชื่อผิด ไม่ต้องรอนาน
local CHILD_TIMEOUT: number = 2

-- จังหวะพิมพ์ทีละตัว (วินาที)
local CHAR_INTERVAL: number = 0.03 -- รอหลังแต่ละตัวขึ้น (~33 ตัวต่อวินาที)
-- รอหลังเครื่องหมายนี้แทน CHAR_INTERVAL เฉพาะตอนตามด้วยช่องว่าง (ไม่หยุดกลางตัวเลขอย่าง "25,000")
local PUNCTUATION_PAUSES: { [string]: number } = {
	[","] = 0.12,
	["."] = 0.25,
	["!"] = 0.25,
	["?"] = 0.25,
}
local PLAYER_NAME: string = "You"
local PLAYER_TYPE: string = "SHOP OWNER"

local CONTINUE_TEXT: string = "Click anywhere to continue"
local CONTINUE_WIDTH: number = 285 -- ข้อความยาวกว่าเดิมใน Studio
local CONTINUE_RIGHT_MARGIN: number = 32 -- ขอบขวาเดิมของ ContinueButton

local CLICK_AREA_NAME: string = "ClickAnywhere"
local CLICK_AREA_ZINDEX: number = 100 -- เหนือทุกอย่างใน Main

local HIDDEN_POLL_INTERVAL: number = 0.1 -- เช็คว่า Main กลับมาแสดงหรือยัง ระหว่างพักการพิมพ์

local DialogueController = {}

local initialized: boolean = false
local mainFrame: GuiObject? = nil
local dialogueFrame: GuiObject? = nil
local clickArea: TextButton? = nil -- แสดงเฉพาะตอนมีบทสนทนา
local infoLabel: TextLabel? = nil
local npcTypeLabel: TextLabel? = nil
local nameLabel: TextLabel? = nil
local customerName: string = "" -- ข้อความเดิมของ Nametag.Name ใน Studio จดไว้ตอน init
local hiddenButtons: { GuiObject } = {}
local finishedRemote: RemoteEvent? = nil
local onFinished: ((npcId: string) -> ())? = nil

local active: DialoguePayload? = nil -- บทสนทนาที่กำลังแสดง (nil = ไม่มีลูกค้าคุยอยู่)
local sectionIndex: number = 0
local typingThread: thread? = nil -- thread ที่กำลังพิมพ์ท่อนปัจจุบัน (nil = พิมพ์จบแล้ว)

-- ตรวจรูปแบบของที่ server ส่งมา ไม่ตรงจะ warn แล้วทิ้ง ไม่ให้ GUI พังกลางบทสนทนา
local function parsePayload(value: any): DialoguePayload?
	local valid = typeof(value) == "table"
		and typeof(value.npcId) == "string"
		and typeof(value.npcType) == "string"
		and typeof(value.info) == "table"
		and #value.info > 0
	if valid then
		for _, section in value.info do
			if typeof(section) ~= "string" then
				valid = false
				break
			end
		end
	end
	if not valid then
		warn("[DialogueController] DialoguePayload จาก server รูปแบบไม่ถูกต้อง ข้ามบทสนทนานี้")
		return nil
	end
	return value :: DialoguePayload
end

local function setButtonsShown(shown: boolean): ()
	for _, button in hiddenButtons do
		if shown then
			UIAnimator.slideIn(button, BUTTON_EDGE)
		else
			UIAnimator.slideOut(button, BUTTON_EDGE)
		end
	end
end

-- Main ถูกซ่อนตอนผู้เล่นอยู่หน้า Upgrade/Workshop: พักการพิมพ์ไว้ ไม่ให้มีเสียงทั้งที่มองไม่เห็นกล่อง
local function waitWhileHidden(): ()
	local main = mainFrame
	while main ~= nil and not main.Visible do
		task.wait(HIDDEN_POLL_INTERVAL)
	end
end

local function isWhitespace(grapheme: string): boolean
	return string.match(grapheme, "^%s") ~= nil
end

--[[
	พิมพ์ text ใน label ทีละตัว (รันใน typingThread)
	ข้อความเต็มใส่ไว้ใน label ก่อนแล้ว แค่เพิ่ม MaxVisibleGraphemes ทีละตัว
	การตัดบรรทัดจึงคงที่ตั้งแต่ต้น คำท้ายบรรทัดไม่เด้งลงบรรทัดใหม่กลางคำ
	slideTween = กล่องที่กำลังเลื่อนขึ้น รอให้เสร็จก่อนค่อยเริ่มพิมพ์
]]
local function typeText(label: TextLabel, text: string, slideTween: Tween?): ()
	if slideTween ~= nil then
		while
			slideTween.PlaybackState ~= Enum.PlaybackState.Completed
			and slideTween.PlaybackState ~= Enum.PlaybackState.Cancelled
		do
			task.wait()
		end
	end

	-- นับเป็น grapheme ให้ตรงกับที่ MaxVisibleGraphemes นับ
	local graphemes: { string } = {}
	for first, last in utf8.graphemes(text) do
		table.insert(graphemes, string.sub(text, first, last))
	end

	for index, grapheme in graphemes do
		waitWhileHidden()
		label.MaxVisibleGraphemes = index
		if not isWhitespace(grapheme) then
			UISound.text()
		end
		local nextGrapheme = graphemes[index + 1]
		if nextGrapheme ~= nil then
			local pause = PUNCTUATION_PAUSES[grapheme]
			task.wait(if pause ~= nil and isWhitespace(nextGrapheme) then pause else CHAR_INTERVAL)
		end
	end

	label.MaxVisibleGraphemes = -1
	if typingThread == coroutine.running() then
		typingThread = nil
	end
end

-- หยุดพิมพ์แล้วแสดงข้อความเต็มทันที (ไม่ได้พิมพ์อยู่ = ไม่ทำอะไร)
local function finishTyping(): ()
	local thread = typingThread
	if thread == nil then
		return
	end
	typingThread = nil
	task.cancel(thread)
	local label = infoLabel
	if label ~= nil then
		label.MaxVisibleGraphemes = -1
	end
end

-- เปลี่ยนชื่อคนพูดตามท่อนนี้ คืนข้อความที่ตัด prefix ของผู้เล่นออกแล้ว
local function applySpeaker(payload: DialoguePayload, section: string): string
	local prefix = NPCConfig.PLAYER_LINE_PREFIX
	local isPlayer = string.sub(section, 1, #prefix) == prefix
	local name = nameLabel
	if name ~= nil then
		name.Text = if isPlayer then PLAYER_NAME else customerName
	end
	local typeLabel = npcTypeLabel
	if typeLabel ~= nil then
		typeLabel.Text = if isPlayer then PLAYER_TYPE else payload.npcType
	end
	return if isPlayer then string.sub(section, #prefix + 1) else section
end

-- แสดงท่อนที่ index โดยเริ่มพิมพ์ใหม่ทีละตัว (slideTween = รอกล่องเลื่อนขึ้นเสร็จก่อน)
local function showSection(payload: DialoguePayload, index: number, slideTween: Tween?): ()
	finishTyping()
	local label = infoLabel
	if label == nil then
		return
	end
	local text = applySpeaker(payload, payload.info[index])
	label.Text = text
	label.MaxVisibleGraphemes = 0

	-- ตั้ง typingThread ก่อนเริ่มรัน เผื่อข้อความสั้นจนพิมพ์จบก่อน task.spawn คืนค่า
	local thread = coroutine.create(typeText)
	typingThread = thread
	task.spawn(thread, label, text, slideTween)
end

-- ปุ่มใสเต็มจอ อยู่ใน Main จึงซ่อนไปพร้อม Main ตอนผู้เล่นอยู่หน้าอื่น
-- ใหญ่กว่า Main 2 เท่า เพราะ Main กว้างคงที่ 1919×1080 จอใหญ่กว่านั้นก็ยังเต็มจอ
local function buildClickArea(main: GuiObject): TextButton
	local button = Instance.new("TextButton")
	button.Name = CLICK_AREA_NAME
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromScale(0.5, 0.5)
	button.Size = UDim2.fromScale(2, 2)
	button.BackgroundTransparency = 1
	button.Text = ""
	button.AutoButtonColor = false
	button.Selectable = false
	button.ZIndex = CLICK_AREA_ZINDEX
	button.Visible = false
	button:SetAttribute("NoButtonEffect", true) -- มีแต่เสียงคลิก ไม่ขยาย/หด
	button.Parent = main
	return button
end

-- ซ่อนปุ่ม Continue เดิม แล้วขยายข้อความไปแทนที่ปุ่ม
local function prepareContinueHint(frame: GuiObject): ()
	local button = frame:FindFirstChild("ContinueButton") -- ลบออกจาก Studio แล้วก็ได้ จึงไม่ warn
	if button ~= nil and button:IsA("GuiObject") then
		button.Visible = false
	end
	local hint = SafeFind.path(frame, "clickToCon", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	if hint ~= nil then
		local position, size = hint.Position, hint.Size
		hint.AnchorPoint = Vector2.new(1, 0)
		hint.Position = UDim2.new(1, -CONTINUE_RIGHT_MARGIN, position.Y.Scale, position.Y.Offset)
		hint.Size = UDim2.new(0, CONTINUE_WIDTH, size.Y.Scale, size.Y.Offset)
		hint.TextXAlignment = Enum.TextXAlignment.Right
		hint.Text = CONTINUE_TEXT
	end
end

local function setClickAreaShown(value: boolean): ()
	if clickArea ~= nil then
		clickArea.Visible = value
	end
end

-- ลูกค้าเริ่มคุย: เลื่อนกล่องขึ้น ปุ่มลงไปหลบ แล้วพิมพ์ท่อนแรกหลังกล่องขึ้นเสร็จ
local function onDialogueShow(value: any): ()
	local payload = parsePayload(value)
	local frame = dialogueFrame
	if payload == nil or frame == nil then
		return
	end

	active = payload
	sectionIndex = 1

	-- ปุ่มที่กำลังจะหลบอาจค้างขนาด hover อยู่ (เคอร์เซอร์ชี้ค้างตอนกล่องเด้ง)
	local main = mainFrame
	if main ~= nil then
		ButtonEffect.resetWithin(main)
	end
	local slideTween = UIAnimator.slideIn(frame, DIALOGUE_EDGE)
	setButtonsShown(false)
	setClickAreaShown(true)
	showSection(payload, sectionIndex, slideTween)
end

-- กดจอ: กำลังพิมพ์ = แสดงเต็มทันที / พิมพ์จบแล้ว = ไปท่อนถัดไป
-- ถ้าเป็นท่อนสุดท้ายปิดกล่องแล้วบอก server ให้ NPC เดินออก
local function onContinue(): ()
	local payload = active
	if payload == nil then
		return -- ไม่มีบทสนทนา (เช่นกดรัวตอนกล่องกำลังเลื่อนลง)
	end
	if typingThread ~= nil then
		finishTyping()
		return
	end
	if sectionIndex < #payload.info then
		sectionIndex += 1
		showSection(payload, sectionIndex)
		return
	end

	active = nil
	setClickAreaShown(false)
	local frame = dialogueFrame
	if frame ~= nil then
		UIAnimator.slideOut(frame, DIALOGUE_EDGE)
	end
	setButtonsShown(true)

	local remote = finishedRemote
	if remote ~= nil then
		remote:FireServer(payload.npcId)
	end
	local callback = onFinished
	if callback ~= nil then
		callback(payload.npcId)
	end
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController.init ผ่าน task.spawn (SafeFind อาจรอ ไม่ให้หน่วง UI)
	main = GUI.Main ที่ UIController หาไว้แล้ว (nil = หาไม่เจอ warn ไปแล้ว ข้ามทั้งระบบ)
	finished = เรียกทุกครั้งที่กดท่อนสุดท้าย (ทั้งตอนรับออเดอร์และตอนส่งมอบเครื่อง)
]]
function DialogueController.init(main: GuiObject?, finished: ((npcId: string) -> ())?): ()
	if initialized then
		return
	end
	initialized = true
	onFinished = finished
	if main == nil then
		return
	end
	mainFrame = main

	local frame = SafeFind.path(main, "Dialogue", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	if frame == nil then
		return
	end
	dialogueFrame = frame
	infoLabel = SafeFind.path(frame, "Info", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	npcTypeLabel = SafeFind.path(frame, "NpcType", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	nameLabel = SafeFind.path(frame, "Nametag.Name", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	if nameLabel ~= nil then
		customerName = nameLabel.Text
	end
	for _, name in HIDDEN_BUTTON_NAMES do
		local button = SafeFind.path(main, name, "GuiObject", CHILD_TIMEOUT) :: GuiObject?
		if button ~= nil then
			table.insert(hiddenButtons, button)
		end
	end

	-- ซ่อนกล่องไว้จนกว่าลูกค้าจะมา ไม่ว่าใน Studio จะเปิดค้างไว้หรือไม่
	UIAnimator.slideOut(frame, DIALOGUE_EDGE, true)

	prepareContinueHint(frame)
	local area = buildClickArea(main)
	area.Activated:Connect(onContinue)
	clickArea = area

	finishedRemote = SafeFind.path(ReplicatedStorage, "Remotes.DialogueFinished", "RemoteEvent") :: RemoteEvent?
	local showRemote = SafeFind.path(ReplicatedStorage, "Remotes.DialogueShow", "RemoteEvent") :: RemoteEvent?
	if showRemote ~= nil then
		showRemote.OnClientEvent:Connect(onDialogueShow)
	end
end

return table.freeze(DialogueController)
