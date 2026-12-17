--!strict
--[[
	OrderController.luau — แผง CUSTOMER NEEDS (GUI.WorkshopHUD.Require) แสดงโจทย์ของลูกค้าที่รอเครื่องอยู่
	ผู้เล่นเดินเข้าห้องประกอบแล้วยังอ่านได้ว่าลูกค้าขออะไรและมีงบเท่าไร

	ข้อมูลมาจาก DialoguePayload (Remotes.DialogueShow) ก้อนเดียวกับที่กล่องคำพูดใช้ ไม่มี targetSpec
	ใช้ท่อนที่ 3 เป็นต้นไป: รายละเอียด → (หมายเหตุการ์ดจอออนบอร์ด) → งบ ข้ามคำทักทายกับคำเกริ่น

	แถว Reward = เงินสูงสุดที่ลูกค้าจ่ายถ้าเครื่องตรงโจทย์ (งบสูงสุด Attribute OrderBudgetMax บน model ลูกค้า)

	ช่อง Req1-4 และแถว Budget ซ่อนไว้ก่อน: payload มีแต่ข้อความ ยังไม่มีค่าแยกช่อง
	(ต้องเพิ่ม field ใน NPCTypes.DialoguePayload ถึงจะใส่ได้) ข้อความโจทย์แสดงใน label ที่สร้างด้วยโค้ดแทน

	ชื่อที่ใช้ใน WorkshopHUD.Require: CustomerName / UseCase / Reward (TextLabel), Avatar.Initials (TextLabel)
	หาไม่เจอ = warn แล้วข้ามเฉพาะตัวนั้น
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local SafeFind = require(Shared:WaitForChild("Util"):WaitForChild("SafeFind"))
local ScoreConfig = require(Shared:WaitForChild("Config"):WaitForChild("ScoreConfig"))
local Format = require(script.Parent.Parent.Util.Format)

local CUSTOMERS_PATH: string = "NPCs.MainNPCs"
local CHILD_TIMEOUT: number = 2
local FIRST_NEED_SECTION: number = 3 -- ท่อน 1 = ทักทาย, 2 = เกริ่น (ดู RequestDialogue.buildSections)
local HIDDEN_NAMES: { string } = { "Req1", "Req2", "Req3", "Req4", "BudgetLabel", "Budget" }

-- พื้นที่ของช่อง Req1-4 + แถว Budget ในแผงขนาด 432×365
local TEXT_POSITION: UDim2 = UDim2.fromOffset(24, 132)
local TEXT_SIZE: UDim2 = UDim2.fromOffset(384, 178)

local NO_ORDER_TEXT: string = "Talk to the customer at the counter to get an order."

local OrderController = {}

local initialized: boolean = false
local nameLabel: TextLabel? = nil
local statusLabel: TextLabel? = nil
local initialsLabel: TextLabel? = nil
local rewardLabel: TextLabel? = nil
local needsLabel: TextLabel? = nil
local onNeedsChanged: ((needs: string?) -> ())? = nil -- แอป Shop & Ship แสดงโจทย์เดียวกัน
local lastNpcId: string? = nil -- ลูกค้าคนล่าสุดที่รับออเดอร์ไปแล้ว

local function setText(label: TextLabel?, text: string): ()
	if label ~= nil then
		label.Text = text
	end
end

-- label ข้อความโจทย์ ใช้ฟอนต์เดียวกับ UseCase
local function createNeedsLabel(panel: GuiObject, style: TextLabel?): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "Needs"
	label.BackgroundTransparency = 1
	label.Position = TEXT_POSITION
	label.Size = TEXT_SIZE
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = 17
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextYAlignment = Enum.TextYAlignment.Top
	if style ~= nil then
		label.FontFace = style.FontFace
		label.ZIndex = style.ZIndex
	end
	label.Parent = panel
	return label
end

local function notify(needs: string?): ()
	local listener = onNeedsChanged
	if listener ~= nil then
		listener(needs)
	end
end

-- เงินที่ลูกค้าจ่ายถ้าเครื่องตรงโจทย์ครบ (server ติดไว้บน model ก่อนส่ง DialogueShow)
local function rewardText(npcId: string): string
	local model = SafeFind.path(workspace, `{CUSTOMERS_PATH}.{npcId}`)
	local budgetMax = if model ~= nil then model:GetAttribute(ScoreConfig.ATTRIBUTES.BUDGET_MAX) else nil
	return if typeof(budgetMax) == "number" then `up to {Format.number(budgetMax)}` else "-"
end

local function showOrder(npcId: string, npcType: string, needs: string): ()
	setText(nameLabel, npcType)
	setText(statusLabel, "Waiting for this PC")
	setText(initialsLabel, string.upper(string.sub(npcType, 1, 1)))
	setText(needsLabel, needs)
	setText(rewardLabel, rewardText(npcId))
	notify(needs)
end

-- ไม่มีลูกค้ารอเครื่อง (เริ่มเกม หรือเพิ่งส่งเครื่องไป)
function OrderController.clear(): ()
	setText(nameLabel, "NO ORDER")
	setText(statusLabel, "Waiting for a customer")
	setText(initialsLabel, "-")
	setText(needsLabel, NO_ORDER_TEXT)
	setText(rewardLabel, "-")
	notify(nil)
end

-- payload รูปแบบผิด: DialogueController warn ให้แล้ว ที่นี่แค่ข้าม
local function onDialogueShow(payload: any): ()
	if typeof(payload) ~= "table" or typeof(payload.npcId) ~= "string"
		or typeof(payload.npcType) ~= "string" or typeof(payload.info) ~= "table" then
		return
	end
	if payload.npcId == lastNpcId then
		return -- ลูกค้าคนเดิมคุยรอบสอง = บทสนทนาส่งมอบเครื่อง ไม่ใช่ออเดอร์ใหม่
	end
	lastNpcId = payload.npcId
	local sections: { string } = {}
	for index = FIRST_NEED_SECTION, #payload.info do
		local section = payload.info[index]
		if typeof(section) == "string" then
			table.insert(sections, section)
		end
	end
	showOrder(payload.npcId, payload.npcType, table.concat(sections, "\n\n"))
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController (ผ่าน task.spawn เพราะ SafeFind อาจรอ)
	workshopHud = GUI.WorkshopHUD (nil = หาไม่เจอ warn ไปแล้ว)
	needsChanged = เรียกทุกครั้งที่โจทย์เปลี่ยน (nil = ไม่มีลูกค้ารอเครื่อง)
]]
function OrderController.init(workshopHud: GuiObject?, needsChanged: (needs: string?) -> ()): ()
	if initialized or workshopHud == nil then
		return
	end
	initialized = true
	onNeedsChanged = needsChanged

	local panel = SafeFind.path(workshopHud, "Require", "GuiObject", CHILD_TIMEOUT) :: GuiObject?
	if panel == nil then
		return
	end
	nameLabel = SafeFind.path(panel, "CustomerName", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	statusLabel = SafeFind.path(panel, "UseCase", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	initialsLabel = SafeFind.path(panel, "Avatar.Initials", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	rewardLabel = SafeFind.path(panel, "Reward", "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	for _, name in HIDDEN_NAMES do
		local child = panel:FindFirstChild(name)
		if child ~= nil and child:IsA("GuiObject") then
			child.Visible = false -- ข้อมูลตัวอย่างจากดีไซน์ ไม่ใช่ของลูกค้าจริง
		end
	end
	needsLabel = createNeedsLabel(panel, statusLabel)
	OrderController.clear()

	local dialogueShow = SafeFind.path(ReplicatedStorage, "Remotes.DialogueShow", "RemoteEvent") :: RemoteEvent?
	if dialogueShow ~= nil then
		dialogueShow.OnClientEvent:Connect(onDialogueShow)
	end
end

return table.freeze(OrderController)
