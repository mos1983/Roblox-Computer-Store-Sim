--!strict
--[[
	Workbench.luau — ของ 3D บนโต๊ะประกอบ: เคสและชิ้นที่วางแล้ว (UI และกติกาอยู่ใน UI/AssembleController)

	ท่าของเคส
	- วางเคสแล้วเคสตั้งอยู่และปิดฝา (ฝากระจกหันหาผู้เล่น) ถอดฝากับนอนเคสทำลำดับไหนก่อนก็ได้
	- setLying เอนเคสพร้อมทุกชิ้นข้างใน / setLidOff เลื่อนชิ้นที่ชื่อขึ้นต้นด้วย "Lid" ออกแล้วซ่อน
	- ชิ้นอื่นวางได้เฉพาะตอนเคสนอนและเปิดฝา (AssembleController ตรวจ) เพราะจุดเสียบคิดจากเคสที่นอนอยู่
	- เคสที่ไม่มีชิ้น Lid* (แบบรวม Tower / Compact) ถือว่าเปิดฝาอยู่ตลอด

	แกนของ model เคส: ด้านบนเคส = +X ฝากระจก = +Y หน้าเครื่อง = +Z จุดหมุน = กลางพื้น (ผนังฝั่งหลังเมนบอร์ด)
	model ชิ้นส่วนสร้างฝั่ง client อย่างเดียว (เกม singleplayer) server รู้แค่ id ที่ส่งไปตอน Submit

	instance ที่ใช้ (อยู่ในไฟล์ place)
		จุด snap เป็น Attachment ในเคส: Snap_Mainboard / Snap_PSU / Snap_SSD / Snap_HDD
		และในเมนบอร์ด: Snap_CPU / Snap_RAM1-4 / Snap_GPU / Snap_M2 (สล็อต RAM ชื่อ RamSlot1-4)
		ReplicatedStorage.Model.Parts.SocketCover.<ซ็อกเก็ต>  ฝาพลาสติกบนซ็อกเก็ต (ไม่มี = ข้าม)
		ReplicatedStorage.Model.Parts.Cooler.<ซ็อกเก็ต>       พัดลมซีพียูที่แถมมากับ CPU วางที่ Snap_Cooler ของ CPU (ไม่มี = warn แล้วข้าม)
		ReplicatedStorage.Model.Parts.ThermalPaste.Syringe / Dot / Spread  หลอด หยด และคราบซิลิโคน (ไม่มี = warn แล้วข้ามขั้นทา)
			Syringe จุดหมุน = ปลายหัวฉีด / Dot และ Spread จุดหมุน = กลางฐาน วางที่ Snap_Cooler
		part Bracket / BracketScrew ในบอร์ด AMD  ขายึดข้างซ็อกเก็ต หายไปตอนวางพัดลม กลับมาเมื่อเอา CPU ออก (ไม่มี = ข้าม)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local PartPreview = require(script.Parent.Parent.UI.PartPreview)
local UIAnimator = require(script.Parent.Parent.UI.UIAnimator)
local OrbitCamera = require(script.Parent.Parent.Camera.OrbitCamera)
local InteractionService = require(script.Parent.Parent.Interaction.InteractionService)

type Category = Types.Category
type AnyPart = Types.AnyPart

export type Callbacks = {
	onPlacedClicked: (category: Category) -> (),
	onLidClicked: () -> (),
}

export type PasteTemplates = { syringe: Model, dot: Model, spread: Model }

type LidPart = { part: BasePart, home: CFrame, shown: number } -- home = เทียบกับจุดหมุนเคส, shown = ความใสตอนปิดฝา

-- โฟลเดอร์ใน Workspace (ไม่อยู่ใต้โต๊ะ ไม่งั้น Highlight ของโต๊ะตอนชี้จะทับทุกชิ้น)
local FOLDER_NAME: string = "AssemblePlaced"
local LID_PATTERN: string = "^Lid"
local LID_GLASS_NAME: string = "LidGlass"
local LID_GLASS_TRANSPARENCY: number = 0.65
local LID_SLIDE: number = 1.6 -- stud ที่ฝาเลื่อนออกมาก่อนหายไป
local LID_TIME: number = 0.45
local TILT_TIME: number = 0.8 -- วินาทีที่เคสใช้เอนลงหรือตั้งขึ้น
local MAX_RAM_SLOTS: number = 4 -- สล็อต RAM ใน model เมนบอร์ด (บอร์ด 2 สล็อตซ่อนช่อง 3-4)
local COVER_NAME: string = "SocketCover"
local COOLER_NAME: string = "Cooler"
local PASTE_NAME: string = "ThermalPaste"
local BRACKET_NAME: string = "Bracket" -- ขายึดพลาสติกของบอร์ด AMD
local BRACKET_SCREW_NAME: string = "BracketScrew"
local STANDING_FOCUS: number = 2.6 -- กลางเคสที่ตั้งอยู่ (ค่าเดียวทุกรุ่น เปลี่ยนเคสแล้วกล้องไม่ขยับ)
local FACING_YAW: number = -90 -- มองเข้าหาฝากระจก ด้านบนเคสอยู่ด้านบนจอทั้งตอนตั้งและตอนนอน

local Workbench = {}

local callbacks: Callbacks? = nil
local origin: Vector3? = nil -- จุดวางเคส (ผิวบนของช่อง Case)
local folder: Folder? = nil
local placed: { [Category]: Model } = {}
local clicks: { [Category]: () -> () } = {} -- ยกเลิกการลงทะเบียนคลิก
local boardPart: Types.Mainboard? = nil
local warned: { [string]: boolean } = {}

local lying: boolean = false
local tilt: number = 1 -- 1 = ตั้ง 0 = นอน
local caseBottom: number = 0 -- ระยะจากจุดหมุนถึงก้นเคส (stud)
local caseDepth: number = 0 -- ความหนาของเคสตามแกนฝากระจก
local lidParts: { LidPart } = {}
local lidClicks: { () -> () } = {}
local lidOff: boolean = false

local cancelMotion: (() -> ())? = nil -- เคสกำลังเอนหรือฝากำลังเลื่อน

-- ===== ช่วยหา =====

local function getFolder(): Folder
	local existing = folder
	if existing ~= nil and existing.Parent ~= nil then
		return existing
	end
	local created = Instance.new("Folder")
	created.Name = FOLDER_NAME
	created.Parent = workspace
	folder = created
	return created
end

-- ตำแหน่ง Attachment ชื่อ name ใน model ที่วางอยู่ (nil = ยังไม่ได้วาง หรือ model ไม่มีจุดนี้)
local function snapIn(model: Model?, name: string): CFrame?
	if model == nil then
		return nil
	end
	local attachment = model:FindFirstChild(name, true)
	if attachment ~= nil and attachment:IsA("Attachment") then
		return attachment.WorldCFrame
	end
	local key = `{model.Name}.{name}`
	if not warned[key] then
		warned[key] = true
		warn(`[Workbench] ไม่มี Attachment {name} ใน model {model.Name} วางชิ้นที่ต้องใช้จุดนี้ไม่ได้`)
	end
	return nil
end

-- จุดที่ pivot ของรุ่นนี้ต้องไปอยู่ตอนวาง (nil = ยังไม่มีเคสหรือบอร์ด)
function Workbench.snapTarget(part: AnyPart): CFrame?
	local category = part.category
	if category == "Mainboard" then
		return snapIn(placed.Case, "Snap_Mainboard")
	elseif category == "CPU" then
		return snapIn(placed.Mainboard, "Snap_CPU")
	elseif category == "RAM" then
		return snapIn(placed.Mainboard, "Snap_RAM1")
	elseif category == "GPU" then
		return snapIn(placed.Mainboard, "Snap_GPU")
	elseif category == "PSU" then
		return snapIn(placed.Case, "Snap_PSU")
	elseif category == "Storage" then
		local kind = (part :: Types.Storage).storageKind
		if kind == "NVMe" then
			return snapIn(placed.Mainboard, "Snap_M2")
		end
		return snapIn(placed.Case, if kind == "HDD" then "Snap_HDD" else "Snap_SSD")
	end
	return nil
end

function Workbench.ramTarget(index: number): CFrame?
	return snapIn(placed.Mainboard, `Snap_RAM{index}`)
end

-- สล็อต RAM ที่ใช้ได้บนบอร์ดที่วางอยู่
function Workbench.ramSlots(): number
	local board = boardPart
	return if board ~= nil then math.min(board.ramSlots, MAX_RAM_SLOTS) else MAX_RAM_SLOTS
end

function Workbench.get(category: Category): Model?
	return placed[category]
end

function Workbench.getFolder(): Folder
	return getFolder()
end

-- ===== วางและเอาออก =====

local function unregister(category: Category): ()
	local undo = clicks[category]
	if undo ~= nil then
		clicks[category] = nil
		undo()
	end
end

-- เก็บ model ที่อยู่ถูกตำแหน่งแล้วเป็นชิ้นที่วางของหมวดนี้ (คลิกได้ และขยับตามเคส)
function Workbench.attach(category: Category, model: Model): ()
	Workbench.remove(category)
	model.Parent = getFolder()
	placed[category] = model
	clicks[category] = InteractionService.register(model, function(): ()
		local cb = callbacks
		if cb ~= nil then
			cb.onPlacedClicked(category)
		end
	end)
end

function Workbench.remove(category: Category): ()
	unregister(category)
	local model = placed[category]
	if model ~= nil then
		placed[category] = nil
		model:Destroy()
	end
	if category == "CPU" then
		Workbench.fadeBracket(0) -- พัดลมไปกับ CPU แล้ว ขายึดกลับมาเหมือนเดิม
	elseif category == "Mainboard" then
		boardPart = nil
	elseif category == "Case" then
		for _, undo in lidClicks do
			undo()
		end
		table.clear(lidClicks)
		table.clear(lidParts)
		if cancelMotion ~= nil then
			cancelMotion()
			cancelMotion = nil
		end
	end
end

function Workbench.clear(): ()
	for _, category in { "CPU", "RAM", "GPU", "Storage", "PSU", "Mainboard", "Case" } :: { Category } do
		Workbench.remove(category)
	end
end

-- ===== ของที่แยกตามซ็อกเก็ต (ไม่ใช่ชิ้นในแคตตาล็อก) =====

-- ReplicatedStorage.Model.Parts.<folderName>.<ซ็อกเก็ต>
local function socketTemplate(folderName: string, socket: string): Model?
	local root = ReplicatedStorage:FindFirstChild("Model")
	local templates = if root ~= nil then root:FindFirstChild(folderName, true) else nil
	local template = if templates ~= nil then templates:FindFirstChild(socket) else nil
	return if template ~= nil and template:IsA("Model") then template else nil
end

-- พัดลมที่แถมมากับซีพียูซ็อกเก็ตนี้ ผู้เรียกต้อง Clone เอง
function Workbench.coolerTemplate(socket: string): Model?
	local template = socketTemplate(COOLER_NAME, socket)
	if template == nil and not warned[COOLER_NAME] then
		warned[COOLER_NAME] = true
		warn(`[Workbench] ไม่มี Model ReplicatedStorage.Model.Parts.{COOLER_NAME}.{socket} ข้ามขั้นใส่พัดลมซีพียู`)
	end
	return template
end

-- หลอด หยด และคราบซิลิโคน (ใช้ชุดเดียวทุกซ็อกเก็ต) ผู้เรียกต้อง Clone เอง / ขาดชิ้นไหน = warn ครั้งเดียวแล้วข้ามขั้นทา
function Workbench.pasteTemplates(): PasteTemplates?
	local root = ReplicatedStorage:FindFirstChild("Model")
	local templates = if root ~= nil then root:FindFirstChild(PASTE_NAME, true) else nil
	local found: { [string]: Model } = {}
	for _, name in { "Syringe", "Dot", "Spread" } do
		local template = if templates ~= nil then templates:FindFirstChild(name) else nil
		if template == nil or not template:IsA("Model") then
			if not warned[PASTE_NAME] then
				warned[PASTE_NAME] = true
				warn(`[Workbench] ไม่มี Model ReplicatedStorage.Model.Parts.{PASTE_NAME}.{name} ข้ามขั้นทาซิลิโคน`)
			end
			return nil
		end
		found[name] = template
	end
	return { syringe = found.Syringe, dot = found.Dot, spread = found.Spread }
end

-- จุดวางพัดลมบนฝาโลหะของซีพียูที่วางอยู่ (หยดซิลิโคนก็วางที่จุดนี้)
function Workbench.coolerTarget(): CFrame?
	return snapIn(placed.CPU, "Snap_Cooler")
end

-- ===== ฝาพลาสติกบนซ็อกเก็ต =====

-- ใส่ฝาพลาสติกบนซ็อกเก็ตที่ยังไม่มีซีพียู (AM4 ไม่มีฝา / ไฟล์ place ไม่มี model = ข้าม)
function Workbench.addSocketCover(): ()
	local model, board = placed.Mainboard, boardPart
	if model == nil or board == nil or model:FindFirstChild(COVER_NAME) ~= nil
		or model:FindFirstChild("SocketPlate", true) == nil then
		return
	end
	local template = socketTemplate(COVER_NAME, board.socket)
	local target = snapIn(model, "Snap_CPU")
	if template == nil or target == nil then
		return
	end
	local cover = template:Clone()
	cover.Name = COVER_NAME
	cover:PivotTo(target)
	cover.Parent = model
end

function Workbench.getSocketCover(): Model?
	local model = placed.Mainboard
	return if model ~= nil then model:FindFirstChild(COVER_NAME) :: Model? else nil
end

-- ขายึดพลาสติกข้างซ็อกเก็ต AMD (part ชื่อ Bracket / BracketScrew ในบอร์ด) ต้องถอดออกก่อนขันพัดลมที่แถมมา
-- amount 0 = เห็นปกติ 1 = หายไป (ระหว่างนั้นจางลง) / บอร์ด Intel หรือบอร์ดแบบเก่าไม่มีชิ้นนี้ = ไม่ทำอะไร
function Workbench.fadeBracket(amount: number): ()
	local model = placed.Mainboard
	if model == nil then
		return
	end
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") and (descendant.Name == BRACKET_NAME or descendant.Name == BRACKET_SCREW_NAME) then
			descendant.Transparency = amount
			descendant.CanQuery = amount < 1 -- หายแล้วคลิกทะลุได้
		end
	end
end

-- เตรียมเมนบอร์ดที่เพิ่งวาง: ซ่อนสล็อต RAM ที่เกิน และใส่ฝาพลาสติก
function Workbench.setBoard(part: Types.Mainboard): ()
	boardPart = part
	local model = placed.Mainboard
	if model == nil then
		return
	end
	for index = Workbench.ramSlots() + 1, MAX_RAM_SLOTS do
		local slot = model:FindFirstChild(`RamSlot{index}`, true)
		if slot ~= nil and slot:IsA("BasePart") then
			slot.Transparency = 1
		end
	end
	Workbench.addSocketCover()
end

-- ===== ท่าของเคส =====

-- ตำแหน่งเคสที่ท่า amount (1 = ตั้ง 0 = นอน) ก้นเคสด้านล่างแตะโต๊ะพอดีตลอดทาง
local function casePose(amount: number): CFrame
	local angle = amount * math.pi / 2
	local base = origin or Vector3.zero
	return CFrame.new(base + Vector3.new(caseDepth / 2 * math.sin(angle), caseBottom * math.sin(angle), 0))
		* CFrame.Angles(0, 0, angle)
end

-- หมุนเคสพร้อมทุกชิ้นที่วางอยู่
local function applyTilt(amount: number): ()
	tilt = amount
	local case = placed.Case
	if case == nil then
		return
	end
	local from = case:GetPivot()
	local to = casePose(amount)
	for _, model in placed do
		model:PivotTo(to * from:ToObjectSpace(model:GetPivot()))
	end
end

-- ขนาดของเคสเทียบกับจุดหมุน: (ระยะถึงก้นเคสตาม -X, ความหนาตาม +Y)
local function measureCase(model: Model): (number, number)
	local pivot = model:GetPivot()
	local minX, maxY = 0, 0
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			local relative = pivot:ToObjectSpace(descendant.CFrame)
			local half = descendant.Size / 2
			local extentX = math.abs(relative.RightVector.X) * half.X + math.abs(relative.UpVector.X) * half.Y
				+ math.abs(relative.LookVector.X) * half.Z
			local extentY = math.abs(relative.RightVector.Y) * half.X + math.abs(relative.UpVector.Y) * half.Y
				+ math.abs(relative.LookVector.Y) * half.Z
			minX = math.min(minX, relative.X - extentX)
			maxY = math.max(maxY, relative.Y + extentY)
		end
	end
	return -minX, maxY
end

-- ฝาที่ระยะเปิด amount (0 = ปิดสนิท 1 = ออกไปแล้ว มองไม่เห็น)
local function applyLid(amount: number): ()
	local case = placed.Case
	if case == nil then
		return
	end
	local pivot = case:GetPivot()
	for _, lid in lidParts do
		lid.part.CFrame = pivot * CFrame.new(0, LID_SLIDE * amount, 0) * lid.home
		lid.part.Transparency = lid.shown + (1 - lid.shown) * amount
	end
end

-- จบการเลื่อนฝา: เปิดอยู่ = กลับไปที่เดิมแบบล่องหน (จะได้ขยับตามเคส) และ ray ทะลุได้
local function settleLid(): ()
	applyLid(0)
	for _, lid in lidParts do
		lid.part.Transparency = if lidOff then 1 else lid.shown
		lid.part.CanQuery = not lidOff
	end
end

-- วางเคสใหม่: ตั้งอยู่และปิดฝา คืน false ถ้าไม่มี model หรือหาโต๊ะไม่เจอ
function Workbench.placeCase(part: AnyPart): boolean
	Workbench.remove("Case")
	local template = PartPreview.template(part)
	if template == nil or origin == nil then
		return false
	end
	local model = template:Clone()
	model:PivotTo(CFrame.new(origin))
	caseBottom, caseDepth = measureCase(model)
	Workbench.attach("Case", model) -- ต้องมาก่อนจดชิ้นฝา เพราะ attach ล้างของเคสเก่า

	local pivot = model:GetPivot()
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") and descendant.Name:find(LID_PATTERN) ~= nil then
			table.insert(lidParts, {
				part = descendant,
				home = pivot:ToObjectSpace(descendant.CFrame),
				shown = if descendant.Name == LID_GLASS_NAME then LID_GLASS_TRANSPARENCY else 0,
			})
			-- ลงทะเบียนแยกจากตัวเคส คลิกโดนฝาจึงได้ onLidClicked
			table.insert(lidClicks, InteractionService.register(descendant, function(): ()
				local cb = callbacks
				if cb ~= nil then
					cb.onLidClicked()
				end
			end))
		end
	end
	lying = false
	lidOff = #lidParts == 0
	applyTilt(1)
	settleLid()
	return true
end

function Workbench.isLying(): boolean
	return lying
end

function Workbench.isLidOff(): boolean
	return lidOff
end

function Workbench.hasLid(): boolean
	return #lidParts > 0
end

-- วางชิ้นในเคสได้แล้ว (เคสที่ไม่มี model = ข้ามขั้นถอดฝาและนอนเคส ไม่งั้นจะไปต่อไม่ได้)
function Workbench.isReady(): boolean
	return placed.Case == nil or (lying and lidOff and cancelMotion == nil)
end

-- เคสกำลังขยับอยู่ (ห้ามสั่งซ้อน)
function Workbench.isMoving(): boolean
	return cancelMotion ~= nil
end

local function startMotion(seconds: number, onStep: (alpha: number) -> (), onDone: () -> ()): ()
	cancelMotion = UIAnimator.animate(seconds, onStep, function(): ()
		cancelMotion = nil
		onDone()
	end)
end

-- เอนเคสลงนอน / ตั้งขึ้น onDone เรียกเสมอ (อยู่ท่านั้นแล้วเรียกทันที)
function Workbench.setLying(value: boolean, onDone: () -> ()): ()
	if cancelMotion ~= nil or placed.Case == nil then
		return
	end
	if lying == value then
		onDone()
		return
	end
	lying = value
	local from, to = tilt, if value then 0 else 1
	startMotion(TILT_TIME, function(alpha: number): ()
		applyTilt(from + (to - from) * alpha)
	end, onDone)
end

-- ถอดฝา / ปิดฝา
function Workbench.setLidOff(value: boolean, onDone: () -> ()): ()
	if cancelMotion ~= nil or placed.Case == nil then
		return
	end
	if lidOff == value or #lidParts == 0 then
		onDone()
		return
	end
	lidOff = value
	startMotion(LID_TIME, function(alpha: number): ()
		applyLid(if value then alpha else 1 - alpha)
	end, function(): ()
		settleLid()
		onDone()
	end)
end

-- ===== มุมกล้อง =====

-- มุมที่เห็นทั้งเคสตามท่าปัจจุบัน (มองจากด้านบนเฉพาะตอนเคสนอน ยังไม่มีเคสใช้มุมเดียวกับเคสตั้ง)
function Workbench.overview(): OrbitCamera.View?
	local base = origin
	if base == nil then
		return nil
	end
	if placed.Case ~= nil and lying then
		return { focus = base + Vector3.new(0, 0.9, 0), yaw = FACING_YAW, pitch = 80, distance = 7, minDistance = 3 }
	end
	return { focus = base + Vector3.new(0, STANDING_FOCUS, 0), yaw = FACING_YAW, pitch = 14, distance = 8.5, minDistance = 4.5 }
end

-- มุมซูมไปที่จุดหนึ่งบนเคสที่นอนอยู่
function Workbench.closeUp(focus: Vector3, distance: number, pitch: number): OrbitCamera.View
	return { focus = focus, yaw = FACING_YAW, pitch = pitch, distance = distance, minDistance = math.min(distance, 1.5) }
end

-- ===== เริ่ม =====

-- slot = part ล่องหนบนโต๊ะ ผิวบนของ part = พื้นเคส
function Workbench.init(slot: BasePart, cb: Callbacks): ()
	origin = slot.Position + Vector3.new(0, slot.Size.Y / 2, 0)
	callbacks = cb
end

return table.freeze(Workbench)
