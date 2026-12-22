--!strict
--[[
	Installer.luau — ขั้นตอนติดตั้งชิ้นส่วนลงเคสในหน้า Assemble (เคสต้องนอนและเปิดฝาแล้ว AssembleController ตรวจให้)
	ทำทีละชิ้น กล้องซูมไปที่ช่องก่อนเสมอ แล้ว
	- CPU  คลิกจุดเขียวทีละขั้นตามของจริง
	       LGA1700 / AM5: ยกคาน → เปิดฝาโลหะ → วาง CPU → ปิดฝา (ฝาพลาสติกเด้งออก) → กดคาน
	       AM4: ยกคาน → วาง CPU → กดคาน
	       แล้วทาซิลิโคน คลิกหลอดที่ลอยอยู่ = บีบหยดขนาดเม็ดถั่วตรงกลางฝาโลหะ (ไม่มี model ThermalPaste = ข้าม)
	       แล้ววางพัดลมที่แถมมา คลิกพัดลมที่ลอยอยู่ = ลงบน CPU แล้วขายึดกดลงเอง (part ชื่อขึ้นต้น Fastener)
	       พัดลมแตะฝาแล้วหยดเปลี่ยนเป็นคราบที่ถูกกดแผ่ / บอร์ด AMD: ขายึดพลาสติกข้างซ็อกเก็ตจางหายตอนพัดลมลงมา
	       พัดลมและซิลิโคนอยู่ใน model ของ CPU เอา CPU ออกแล้วไปด้วย ไม่มีพัดลมในไฟล์ place = ข้ามทั้งขั้นทาและขั้นพัดลม
	- RAM  ทีละแท่ง: แท่งลอยเหนือช่อง กดค้างแล้วลากลงจนสลักสองข้างล็อก ช่วงท้ายฝืดเหมือนกดลงสล็อตจริง
	       ปล่อยก่อนล็อก = แท่งลอยกลับขึ้นไป (Snap_RAM1-2 = ช่องคู่ dual channel บนบอร์ด 4 ช่อง)
	- ที่เหลือ  เลื่อนลงเสียบเอง ไม่ต้องคลิก

	ชิ้นที่ขยับได้บนเมนบอร์ด (SocketLever / SocketPlate / RamLatch<N>A,B / PcieLatch) มี Attribute HingeAxis กับ OpenAngle
	จุดหมุนของ part = บานพับ ไม่มีชิ้นไหน = ข้ามขั้นนั้น
	cancel = คืนทุกอย่างเหมือนก่อนเริ่ม (ชิ้นที่กำลังใส่หายไป คานและฝาปิด)
]]

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared:WaitForChild("Types"))
local PartPreview = require(script.Parent.Parent.UI.PartPreview)
local UIAnimator = require(script.Parent.Parent.UI.UIAnimator)
local UISound = require(script.Parent.Parent.UI.UISound)
local OrbitCamera = require(script.Parent.Parent.Camera.OrbitCamera)
local InteractionService = require(script.Parent.Parent.Interaction.InteractionService)
local Workbench = require(script.Parent.Workbench)

type Category = Types.Category
type AnyPart = Types.AnyPart

export type Callbacks = {
	onStep: (index: number, total: number, text: string) -> (), -- รอผู้เล่นคลิกจุดเขียว
	onDone: () -> (), -- ติดตั้งเสร็จ (ไม่เรียกถ้าถูก cancel)
}

type Hinge = { part: BasePart, closed: CFrame, axis: Vector3, angle: number }

local HOTSPOT_COLOR: Color3 = Color3.fromRGB(63, 224, 122) -- 3fe07a
local HOTSPOT_PADDING: number = 0.05 -- stud ที่จุดเขียวใหญ่กว่าชิ้นจริง
local HOTSPOT_MIN_SIZE: number = 0.12 -- คานบางมาก ขยายให้คลิกง่าย
local HOTSPOT_PULSE = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local HINGE_TIME: number = 0.45
local DROP_TIME: number = 0.55
local DROP_HEIGHT: number = 1.4 -- stud ที่ชิ้นเริ่มลอยเหนือช่อง
local ZOOM_TIME: number = 0.5 -- รอกล้องซูมก่อนชิ้นเริ่มเลื่อนลง
local COVER_POP_HEIGHT: number = 0.7
local COOLER_HOVER: number = 0.75 -- พัดลมลอยรอเหนือ CPU เท่านี้
local FASTENER_PATTERN: string = "^Fastener"
local FASTENER_TRAVEL: number = 0.08 -- ระยะที่ขายึดกดลง

-- ทาซิลิโคน (หน่วย stud / วินาที)
local SYRINGE_HOVER: number = 0.3 -- ปลายหัวฉีดลอยรอเหนือฝาโลหะเท่านี้
local SYRINGE_GAP: number = 0.004 -- ปลายหัวฉีดห่างจากยอดหยดตอนบีบ
local SYRINGE_DOWN_TIME: number = 0.35
local SQUEEZE_TIME: number = 0.7
local PLUNGER_TRAVEL: number = 0.03 -- ก้านกดเลื่อนลงตอนบีบ
local PLUNGER_NAME: string = "Plunger"
local DOT_START_SCALE: number = 0.1 -- หยดเริ่มจากขนาดเท่านี้แล้วโตเต็ม

-- การลากแรมลงสล็อต (หน่วย stud)
local RAM_HOVER: number = 0.9 -- แท่งลอยรออยู่เหนือช่องเท่านี้
local RAM_SEAT: number = 0.12 -- ช่วงสุดท้ายที่ขาแรมเริ่มเข้าสล็อต สลักค่อยๆ หุบในช่วงนี้
local RAM_RESISTANCE: number = 4 -- ช่วงสุดท้ายต้องลากไกลกว่าปกติกี่เท่า
local RAM_PULL: number = RAM_HOVER - RAM_SEAT + RAM_SEAT * RAM_RESISTANCE -- ระยะลากทั้งหมดจนล็อก
local RAM_RETURN_TIME: number = 0.2 -- ปล่อยก่อนล็อก ลอยกลับขึ้นไปในกี่วินาที
local RAM_GRAB_PADDING = Vector3.new(0.05, 0.1, 0.2) -- แรมบางมาก ขยายกล่องให้จับง่าย
local RAM_VIEW_YAW: number = 75 -- องศาที่กล้องเฉียงไปทางหน้าเคส
local RAM_VIEW_PITCH: number = 34
local MIN_PIXELS_PER_STUD: number = 60 -- มองลงตรงๆ แกนตั้งแทบไม่มีความยาวบนจอ กันแท่งพุ่งลงจากการขยับนิดเดียว

local Installer = {}

local active: AnyPart? = nil
local worker: thread? = nil
local cancelAnimation: (() -> ())? = nil
local hotspot: BasePart? = nil
local unregisterHotspot: (() -> ())? = nil
local stopDrag: (() -> ())? = nil -- ผู้เล่นกำลังลากแรมอยู่
local hinges: { Hinge } = {} -- ทุกบานพับที่ขยับในรอบนี้ (คืนที่เดิมตอน cancel)

-- ===== รอ (เรียกจาก thread ของ worker เท่านั้น) =====

local function animate(seconds: number, onStep: (alpha: number) -> ()): ()
	local thread = coroutine.running()
	cancelAnimation = UIAnimator.animate(seconds, onStep, function(): ()
		cancelAnimation = nil
		task.spawn(thread)
	end)
	coroutine.yield()
end

local function removeHotspot(): ()
	if unregisterHotspot ~= nil then
		unregisterHotspot()
		unregisterHotspot = nil
	end
	local current = hotspot
	if current ~= nil then
		hotspot = nil
		UIAnimator.cancel(current)
		current:Destroy()
	end
end

-- แสดงจุดเขียวแล้วรอจนผู้เล่นคลิก
-- glow = ชิ้นจริงที่ต้องคลิก (คาน / ฝา / แท่งแรม) เรืองแสงที่ตัวมัน กล่องล่องหนแค่รับคลิก / nil = ช่องว่าง แสดงเป็นกล่องเขียว
local function waitClick(cframe: CFrame, size: Vector3, glow: PVInstance?): ()
	local thread = coroutine.running()
	local part = Instance.new("Part")
	part.Name = "InstallHotspot"
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = HOTSPOT_COLOR
	part.Transparency = if glow ~= nil then 1 else 0.75
	part.Size = (size + Vector3.one * HOTSPOT_PADDING):Max(Vector3.one * HOTSPOT_MIN_SIZE)
	part.CFrame = cframe
	part.Parent = Workbench.getFolder()
	hotspot = part
	if glow ~= nil then
		local highlight = Instance.new("Highlight")
		highlight.Adornee = glow
		highlight.FillColor = HOTSPOT_COLOR
		highlight.OutlineColor = HOTSPOT_COLOR
		-- ทั้งแท่งแรมย้อมสีบางๆ พอ ยังเห็นหน้าตาของรุ่นนั้น ส่วนคานกับฝาชิ้นเล็ก ย้อมเข้มให้หาเจอ
		local isModel = glow:IsA("Model")
		highlight.FillTransparency = if isModel then 1 else 0.7
		highlight.Parent = part
		UIAnimator.tween(highlight, HOTSPOT_PULSE, { FillTransparency = if isModel then 0.65 else 0.1 })
	else
		UIAnimator.tween(part, HOTSPOT_PULSE, { Transparency = 0.35 })
	end
	unregisterHotspot = InteractionService.register(part, function(): ()
		removeHotspot()
		task.spawn(thread)
	end)
	coroutine.yield()
end

-- ===== บานพับ =====

local function findHinge(name: string): Hinge?
	local board = Workbench.get("Mainboard")
	local part = if board ~= nil then board:FindFirstChild(name, true) else nil
	if part == nil or not part:IsA("BasePart") then
		return nil
	end
	local axis, angle = part:GetAttribute("HingeAxis"), part:GetAttribute("OpenAngle")
	if typeof(axis) ~= "Vector3" or typeof(angle) ~= "number" then
		return nil
	end
	local hinge: Hinge = { part = part, closed = part:GetPivot(), axis = axis, angle = angle }
	table.insert(hinges, hinge)
	return hinge
end

-- 0 = ปิด 1 = เปิดสุด
local function setHinge(hinge: Hinge, amount: number): ()
	hinge.part:PivotTo(hinge.closed * CFrame.fromAxisAngle(hinge.axis, math.rad(hinge.angle * amount)))
end

local function swing(list: { Hinge }, open: boolean, onStep: (() -> ())?): ()
	if #list == 0 then
		return
	end
	animate(HINGE_TIME, function(alpha: number): ()
		for _, hinge in list do
			setHinge(hinge, if open then alpha else 1 - alpha)
		end
		if onStep ~= nil then
			onStep()
		end
	end)
end

-- ===== วางชิ้น =====

-- เลื่อน model ลงจากเหนือช่องจนถึง target
local function drop(model: Model, target: CFrame): ()
	animate(DROP_TIME, function(alpha: number): ()
		model:PivotTo(target + Vector3.new(0, DROP_HEIGHT * (1 - alpha), 0))
	end)
end

local function dropPart(part: AnyPart, template: Model, target: CFrame): ()
	local model = template:Clone()
	model:PivotTo(target + Vector3.new(0, DROP_HEIGHT, 0))
	Workbench.attach(part.category, model)
	if part.category == "Mainboard" then
		Workbench.setBoard(part :: Types.Mainboard)
	end
	drop(model, target)
end

local function lookAt(part: AnyPart, template: Model, target: CFrame): ()
	local box, size = template:GetBoundingBox()
	local center = (target * template:GetPivot():ToObjectSpace(box)).Position
	local distance = math.clamp(size.Magnitude * 1.5, 2.2, 6.5)
	OrbitCamera.setView(Workbench.closeUp(center, distance, 62))
end

-- หลอดลอยรอเหนือ CPU คลิกแล้วลงมาบีบหยดขนาดเม็ดถั่วตรงกลางฝาโลหะ แล้วหลอดถอยออกและหายไป
-- คืนหยดที่ทาแล้ว (อยู่ใน model CPU เอา CPU ออกหรือ cancel แล้วหายไปด้วย) / nil = ข้ามขั้นนี้
local function applyPaste(templates: Workbench.PasteTemplates, step: (cframe: CFrame, size: Vector3, glow: Model) -> ()): Model?
	local cpu, target = Workbench.get("CPU"), Workbench.coolerTarget()
	if cpu == nil or target == nil then
		return nil
	end
	OrbitCamera.setView(Workbench.closeUp(target.Position + Vector3.new(0, SYRINGE_HOVER, 0), 2.6, 40))
	local syringe = templates.syringe:Clone()
	local found = syringe:FindFirstChild(PLUNGER_NAME)
	local plunger: BasePart? = if found ~= nil and found:IsA("BasePart") then found else nil
	local plungerHome = if plunger ~= nil then syringe:GetPivot():ToObjectSpace(plunger.CFrame) else CFrame.identity
	-- tip = ปลายหัวฉีดสูงจากฝาโลหะ / squeeze = 0 ยังไม่บีบ 1 ก้านกดลงสุด
	local function place(tip: number, squeeze: number): ()
		local pivot = target + Vector3.new(0, tip, 0)
		syringe:PivotTo(pivot)
		if plunger ~= nil then
			plunger.CFrame = pivot * CFrame.new(0, -PLUNGER_TRAVEL * squeeze, 0) * plungerHome
		end
	end
	place(DROP_HEIGHT, 0)
	syringe.Parent = cpu
	animate(HINGE_TIME, function(alpha: number): ()
		place(DROP_HEIGHT + (SYRINGE_HOVER - DROP_HEIGHT) * alpha, 0)
	end)
	local box, size = syringe:GetBoundingBox()
	step(box, size, syringe)

	local dot = templates.dot:Clone()
	local _, dotSize = dot:GetBoundingBox()
	local dotHeight = 0
	for _, descendant in dot:GetDescendants() do
		if descendant:IsA("BasePart") then
			dotHeight = math.max(dotHeight, dot:GetPivot():ToObjectSpace(descendant.CFrame).Y + descendant.Size.Y / 2)
		end
	end
	if dotHeight <= 0 then
		dotHeight = dotSize.Y
	end
	local startTip = dotHeight * DOT_START_SCALE + SYRINGE_GAP
	animate(SYRINGE_DOWN_TIME, function(alpha: number): ()
		place(SYRINGE_HOVER + (startTip - SYRINGE_HOVER) * alpha, 0)
	end)
	-- หยดโตจากฐาน (จุดหมุน) ขึ้นมา ปลายหัวฉีดค่อยๆ ยกตามยอดหยด
	dot:ScaleTo(DOT_START_SCALE)
	dot:PivotTo(target)
	dot.Parent = cpu
	animate(SQUEEZE_TIME, function(alpha: number): ()
		local scale = DOT_START_SCALE + (1 - DOT_START_SCALE) * alpha
		dot:ScaleTo(scale)
		dot:PivotTo(target)
		place(dotHeight * scale + SYRINGE_GAP, alpha)
	end)
	local from = dotHeight + SYRINGE_GAP
	animate(HINGE_TIME, function(alpha: number): ()
		place(from + (DROP_HEIGHT - from) * alpha, 1)
		for _, descendant in syringe:GetDescendants() do
			if descendant:IsA("BasePart") then
				descendant.LocalTransparencyModifier = alpha
			end
		end
	end)
	syringe:Destroy()
	return dot
end

-- พัดลมลอยรอเหนือ CPU คลิกแล้วเลื่อนลงแตะฝาโลหะ จากนั้นขายึดกดลง (step = แสดงขั้นตอนแล้วรอคลิก)
-- paste = หยดที่ทาไว้ พัดลมแตะฝาแล้วเปลี่ยนเป็นคราบที่ถูกกดแผ่ (ถ้าเหลือหยดไว้ พัดลมจะจมลงไปในหยด)
local function installCooler(template: Model, step: (cframe: CFrame, size: Vector3, glow: Model) -> (),
	paste: { dot: Model, spread: Model }?): ()
	local cpu, target = Workbench.get("CPU"), Workbench.coolerTarget()
	if cpu == nil or target == nil then
		return
	end
	OrbitCamera.setView(Workbench.closeUp(target.Position + Vector3.new(0, COOLER_HOVER / 2, 0), 3.4, 48))
	local cooler = template:Clone()
	local fasteners: { [BasePart]: CFrame } = {} -- ตำแหน่งที่กดลงสุด เทียบกับจุดหมุนพัดลม
	for _, descendant in cooler:GetDescendants() do
		if descendant:IsA("BasePart") and descendant.Name:find(FASTENER_PATTERN) ~= nil then
			fasteners[descendant] = cooler:GetPivot():ToObjectSpace(descendant.CFrame)
		end
	end
	-- lift = พัดลมลอยเหนือ CPU กี่ stud / raised = 1 ขายึดยังไม่กด 0 = กดสุด
	local function pose(lift: number, raised: number): ()
		local pivot = target + Vector3.new(0, lift, 0)
		cooler:PivotTo(pivot)
		for fastener, home in fasteners do
			fastener.CFrame = pivot * CFrame.new(0, FASTENER_TRAVEL * raised, 0) * home
		end
	end
	pose(DROP_HEIGHT, 1)
	cooler.Parent = cpu
	-- ขายึดพลาสติกของบอร์ด AMD ต้องถอดออกก่อนขันพัดลม: จางหายไปพร้อมกับที่พัดลมลงมา
	animate(HINGE_TIME, function(alpha: number): ()
		pose(DROP_HEIGHT + (COOLER_HOVER - DROP_HEIGHT) * alpha, 1)
		Workbench.fadeBracket(alpha)
	end)
	local box, size = cooler:GetBoundingBox()
	step(box, size, cooler)
	animate(DROP_TIME, function(alpha: number): ()
		pose(COOLER_HOVER * (1 - alpha), 1)
	end)
	if paste ~= nil then
		local spread = paste.spread:Clone()
		spread:PivotTo(target)
		spread.Parent = cpu
		paste.dot:Destroy()
	end
	animate(HINGE_TIME, function(alpha: number): ()
		pose(0, 1 - alpha)
	end)
end

local function installCpu(part: AnyPart, template: Model, target: CFrame, cb: Callbacks): ()
	OrbitCamera.setView(Workbench.closeUp(target.Position, 2.3, 58))
	local lever, plate = findHinge("SocketLever"), findHinge("SocketPlate")
	-- model CPU แบบรวม (ไฟล์ place เก่า) ไม่มีจุดวางพัดลม
	local cooler = if template:FindFirstChild("Snap_Cooler", true) ~= nil
		then Workbench.coolerTemplate((part :: Types.CPU).socket)
		else nil
	-- ซิลิโคนทาก่อนวางพัดลมเสมอ ไม่มีพัดลมก็ไม่ต้องทา
	local paste = if cooler ~= nil then Workbench.pasteTemplates() else nil
	local total = 1 + (if lever ~= nil then 2 else 0) + (if plate ~= nil then 2 else 0) + (if cooler ~= nil then 1 else 0)
		+ (if paste ~= nil then 1 else 0)
	local index = 0
	local function step(text: string, cframe: CFrame, size: Vector3, glow: PVInstance?): ()
		index += 1
		cb.onStep(index, total, text)
		waitClick(cframe, size, glow)
	end

	-- ฝาพลาสติกติดอยู่กับฝาโลหะ หมุนไปด้วยกัน
	local cover = Workbench.getSocketCover()
	local coverOffset = if cover ~= nil and plate ~= nil then plate.closed:ToObjectSpace(cover:GetPivot()) else CFrame.identity
	local function followPlate(): ()
		if cover ~= nil and plate ~= nil then
			cover:PivotTo(plate.part:GetPivot() * coverOffset)
		end
	end

	if lever ~= nil then
		step("Lift the socket lever", lever.part.CFrame, lever.part.Size, lever.part)
		swing({ lever }, true)
	end
	if plate ~= nil then
		step("Open the metal plate", plate.part.CFrame, plate.part.Size, plate.part)
		swing({ plate }, true, followPlate)
	end
	local box, size = template:GetBoundingBox()
	step("Place the CPU in the socket", target * template:GetPivot():ToObjectSpace(box), size)
	dropPart(part, template, target)
	if plate ~= nil then
		step("Close the metal plate", plate.part.CFrame, plate.part.Size, plate.part)
		swing({ plate }, false, followPlate)
		if cover ~= nil then
			-- ฝาพลาสติกเด้งออกเมื่อฝาโลหะกดลงบน CPU
			local from = cover:GetPivot()
			animate(HINGE_TIME, function(alpha: number): ()
				cover:PivotTo(from + Vector3.new(0, COVER_POP_HEIGHT * alpha, 0))
				for _, descendant in cover:GetDescendants() do
					if descendant:IsA("BasePart") then
						descendant.Transparency = alpha
					end
				end
			end)
			cover:Destroy()
		end
	end
	if lever ~= nil then
		step("Press the lever down to lock it", lever.part.CFrame, lever.part.Size, lever.part)
		swing({ lever }, false)
	end
	if cooler ~= nil then
		local dot = if paste ~= nil
			then applyPaste(paste, function(cframe: CFrame, size: Vector3, glow: Model): ()
				step("Apply thermal paste to the CPU", cframe, size, glow)
			end)
			else nil
		installCooler(cooler, function(cframe: CFrame, size: Vector3, glow: Model): ()
			step("Place the cooler on the CPU", cframe, size, glow)
		end, if paste ~= nil and dot ~= nil then { dot = dot, spread = paste.spread } else nil)
	end
end

-- ไฮไลต์ตัวสล็อตบนบอร์ดที่ต้องเสียบ (อยู่ใน model ของแรม ยกเลิกกลางทางแล้วหายไปพร้อมกัน)
local function highlightSlot(index: number, parent: Instance): Highlight?
	local board = Workbench.get("Mainboard")
	local slot = if board ~= nil then board:FindFirstChild(`RamSlot{index}`, true) else nil
	if slot == nil or not slot:IsA("BasePart") then
		return nil
	end
	local highlight = Instance.new("Highlight")
	highlight.Name = "SlotHighlight"
	highlight.Adornee = slot
	highlight.FillColor = HOTSPOT_COLOR
	highlight.OutlineColor = HOTSPOT_COLOR
	highlight.FillTransparency = 0.3
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded -- แรมที่เสียบแล้วบังสล็อตได้ตามจริง
	highlight.Parent = parent
	return highlight
end

-- เคอร์เซอร์ขยับ delta pixel = ลากลงกี่ stud ที่ตำแหน่งนี้ (ลากขึ้น = ติดลบ) คิดจากแกนตั้งที่เห็นบนจอ หมุนกล้องแล้วยังตรงมือ
local function pullOf(delta: Vector2, target: CFrame): number
	local camera = workspace.CurrentCamera
	if camera == nil then
		return 0
	end
	local top = camera:WorldToViewportPoint(target.Position + Vector3.new(0, RAM_HOVER, 0))
	local bottom = camera:WorldToViewportPoint(target.Position)
	local down = Vector2.new(bottom.X - top.X, bottom.Y - top.Y) / RAM_HOVER -- pixel ต่อ stud
	local direction = if down.Magnitude > 1 then down.Unit else Vector2.yAxis
	return delta:Dot(direction) / math.max(down.Magnitude, MIN_PIXELS_PER_STUD)
end

-- ให้ผู้เล่นกดแท่งค้างแล้วลากลงจนล็อก รอจนล็อกแล้วค่อยคืน
local function pushStick(stick: Model, target: CFrame, boxOffset: CFrame, size: Vector3, latches: { Hinge }): ()
	local thread = coroutine.running()
	local pull = 0 -- ลากลงมาแล้วกี่ stud (รวมช่วงฝืด)
	local free = RAM_HOVER - RAM_SEAT
	local function show(): ()
		local travel = if pull <= free then pull else free + (pull - free) / RAM_RESISTANCE
		local lift = math.max(RAM_HOVER - travel, 0)
		stick:PivotTo(target + Vector3.new(0, lift, 0))
		for _, latch in latches do
			setHinge(latch, math.min(lift / RAM_SEAT, 1))
		end
	end

	while true do
		waitClick(stick:GetPivot() * boxOffset, size + RAM_GRAB_PADDING, stick)
		stopDrag = InteractionService.drag(function(delta: Vector2): ()
			pull = math.clamp(pull + pullOf(delta, target), 0, RAM_PULL)
			show()
			if pull >= RAM_PULL then
				local stop = stopDrag
				if stop ~= nil then
					stopDrag = nil
					stop()
				end
				task.spawn(thread, true)
			end
		end, function(): ()
			stopDrag = nil
			task.spawn(thread, false)
		end)
		local locked: boolean = coroutine.yield()
		if locked then
			UISound.click()
			return
		end
		local from = pull
		animate(RAM_RETURN_TIME, function(alpha: number): ()
			pull = from * (1 - alpha)
			show()
		end)
	end
end

local function installRam(part: AnyPart, template: Model, first: CFrame, cb: Callbacks): ()
	-- มองเฉียงจากด้านข้างและเงยกว่าตอนใส่ CPU ให้เห็นหน้ากว้างของแท่งและเห็นมันเลื่อนลงบนจอชัด
	local view = Workbench.closeUp(first.Position + Vector3.new(0, RAM_HOVER / 2, 0), 3.2, RAM_VIEW_PITCH)
	view.yaw += RAM_VIEW_YAW
	OrbitCamera.setView(view)
	local group = Instance.new("Model")
	group.Name = template.Name
	group.WorldPivot = first
	Workbench.attach("RAM", group)

	-- RAM เกินจำนวนสล็อตวางเท่าที่ลง (ปกติไม่เกิด CompatibilityRules ไม่ให้เลือกตั้งแต่แรก)
	local total = math.max(math.min((part :: Types.RAM).sticks, Workbench.ramSlots()), 1)
	local box, size = template:GetBoundingBox()
	local boxOffset = template:GetPivot():ToObjectSpace(box)
	for index = 1, total do
		local target = Workbench.ramTarget(index)
		if target ~= nil then
			cb.onStep(index, total, `Hold RAM stick {index} and drag it down until it locks`)
			local latches: { Hinge } = {}
			for _, side in { "A", "B" } do
				local latch = findHinge(`RamLatch{index}{side}`)
				if latch ~= nil then
					table.insert(latches, latch)
				end
			end
			local slotHighlight = highlightSlot(index, group)
			local stick = template:Clone()
			stick:PivotTo(target + Vector3.new(0, DROP_HEIGHT, 0))
			stick.Parent = group
			-- แท่งลงมาลอยรอเหนือช่องพร้อมกับสลักที่เปิดออก
			animate(HINGE_TIME, function(alpha: number): ()
				stick:PivotTo(target + Vector3.new(0, DROP_HEIGHT + (RAM_HOVER - DROP_HEIGHT) * alpha, 0))
				for _, latch in latches do
					setHinge(latch, alpha)
				end
			end)
			pushStick(stick, target, boxOffset, size, latches)
			if slotHighlight ~= nil then
				slotHighlight:Destroy()
			end
		end
	end
end

local function installOther(part: AnyPart, template: Model, target: CFrame): ()
	lookAt(part, template, target)
	task.wait(ZOOM_TIME)
	local latch = if part.category == "GPU" then findHinge("PcieLatch") else nil
	if latch ~= nil then
		swing({ latch }, true)
	end
	dropPart(part, template, target)
	if latch ~= nil then
		swing({ latch }, false)
	end
end

-- ===== API =====

function Installer.isActive(): boolean
	return active ~= nil
end

-- เริ่มติดตั้ง ไม่มี model หรือจุดเสียบ = warn ไปแล้ว ถือว่าเสร็จเลย (ยังส่งเครื่องได้)
function Installer.start(part: AnyPart, cb: Callbacks): ()
	if active ~= nil then
		return
	end
	active = part
	worker = task.spawn(function(): ()
		-- yield ก่อนเสมอ ให้ worker ถูกตั้งค่าและผู้เรียกทำงานเสร็จก่อน onStep / onDone
		task.wait()
		local template = PartPreview.template(part)
		local target = Workbench.snapTarget(part)
		if template ~= nil and target ~= nil then
			if part.category == "CPU" then
				installCpu(part, template, target, cb)
			elseif part.category == "RAM" then
				installRam(part, template, target, cb)
			else
				installOther(part, template, target)
			end
		end
		table.clear(hinges)
		worker = nil
		active = nil
		cb.onDone()
	end)
end

-- หยุดกลางทางแล้วคืนสภาพเดิม
function Installer.cancel(): ()
	local part = active
	if part == nil then
		return
	end
	active = nil
	if cancelAnimation ~= nil then
		cancelAnimation()
		cancelAnimation = nil
	end
	if stopDrag ~= nil then
		stopDrag()
		stopDrag = nil
	end
	if worker ~= nil then
		task.cancel(worker)
		worker = nil
	end
	removeHotspot()
	for _, hinge in hinges do
		hinge.part:PivotTo(hinge.closed)
	end
	table.clear(hinges)
	Workbench.remove(part.category)
	if part.category == "CPU" then
		local cover = Workbench.getSocketCover()
		if cover ~= nil then
			cover:Destroy() -- อาจค้างอยู่กลางทาง ใส่อันใหม่ให้ตรงที่
		end
		Workbench.addSocketCover()
	end
end

return table.freeze(Installer)
