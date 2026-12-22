--!strict
--[[
	Installer.luau — ขั้นตอนติดตั้งชิ้นส่วนลงเคสในหน้า Assemble (เคสต้องนอนและเปิดฝาแล้ว AssembleController ตรวจให้)
	ทำทีละชิ้น กล้องซูมไปที่ช่องก่อนเสมอ แล้ว
	- CPU  คลิกจุดเขียวทีละขั้นตามของจริง
	       LGA1700 / AM5: ยกคาน → เปิดฝาโลหะ → วาง CPU → ปิดฝา (ฝาพลาสติกเด้งออก) → กดคาน
	       AM4: ยกคาน → วาง CPU → กดคาน
	       แล้วทาซิลิโคน คลิกหลอดที่ลอยอยู่ = บีบหยดขนาดเม็ดถั่วตรงกลางฝาโลหะ (ไม่มี model ThermalPaste = ข้าม)
	       แล้ววางพัดลมที่แถมมา คลิกพัดลมที่ลอยอยู่ = ลงบน CPU แล้วยึดเองทีละมุม (part Fastener1-4: 1 ทแยง 3, 2 ทแยง 4)
	       มุมแรกเลือกได้ มุมถัดไปต้องเป็นมุมทแยงของมุมที่เพิ่งยึด คลิกผิด = มุมนั้นไม่ขยับ + onWarn
	       Intel กดหมุดลง / AMD หมุนน็อตลง ขั้นนี้นับเป็นขั้นเดียว ข้อความบอก (ยึดแล้ว/4)
	       พัดลมแตะฝาแล้วหยดเปลี่ยนเป็นคราบที่ถูกกดแผ่ / บอร์ด AMD: ขายึดพลาสติกข้างซ็อกเก็ตจางหายตอนพัดลมลงมา
	       พัดลมและซิลิโคนอยู่ใน model ของ CPU เอา CPU ออกแล้วไปด้วย ไม่มีพัดลมในไฟล์ place = ข้ามทั้งขั้นทาและขั้นพัดลม
	- RAM  ทีละแท่ง: แท่งลอยเหนือช่อง กดค้างแล้วลากลงจนสลักสองข้างล็อก ช่วงท้ายฝืดเหมือนกดลงสล็อตจริง
	       ปล่อยก่อนล็อก = แท่งลอยกลับขึ้นไป (Snap_RAM1-2 = ช่องคู่ dual channel บนบอร์ด 4 ช่อง)
	- ที่เหลือ  เลื่อนลงเสียบเอง ไม่ต้องคลิก
	- พัดลมเคส (startFans ทำหลังใส่ชิ้นอื่นครบ) ทีละตัว: หลังก่อน แล้วหน้าบนลงล่าง กล้องหันไปด้านนอกเคสฝั่งนั้น
	       คลิกพัดลมที่ลอยอยู่ = ลงที่ช่อง แล้วน็อต 4 ตัวโผล่ด้านนอก ขันลำดับไหนก็ได้ (หนึ่งตัวนับเป็นขั้นเดียว)
	       พัดลมหน้า: หน้ากากเลื่อนออกเองก่อน แล้วกลับเข้าที่เมื่อติดพัดลมหน้าครบ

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
	onWarn: (text: string) -> (), -- ผู้เล่นทำผิดลำดับ (ไม่มีบทลงโทษ แค่บอก)
	onDone: () -> (), -- ติดตั้งเสร็จ (ไม่เรียกถ้าถูก cancel)
}

type Hinge = { part: BasePart, closed: CFrame, axis: Vector3, angle: number }
-- ชิ้นที่เรืองแสงตอนรอคลิก: ชิ้นเดียว หรือหลายชิ้น
type Glow = PVInstance | { PVInstance }

local HOTSPOT_COLOR: Color3 = Color3.fromRGB(63, 224, 122) -- 3fe07a
local HOTSPOT_PADDING: number = 0.05 -- stud ที่จุดเขียวใหญ่กว่าชิ้นจริง
local HOTSPOT_MIN_SIZE: number = 0.12 -- คานบางมาก ขยายให้คลิกง่าย
local HOTSPOT_PULSE = TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true) -- ครึ่งรอบกะพริบ 1.2 วินาที
-- ไฮไลต์ทุกตัวในหน้า Assemble (ชิ้นที่ต้องคลิก + สล็อตแรม): ขาว กะพริบระหว่างความใสสองค่า ขอบทึบ
local GLOW_COLOR: Color3 = Color3.fromRGB(255, 255, 255)
local GLOW_FILL_FROM: number = 1
local GLOW_FILL_TO: number = 0.75
local GLOW_OUTLINE: number = 0
local HINGE_TIME: number = 0.45
local DROP_TIME: number = 0.55
local DROP_HEIGHT: number = 1.4 -- stud ที่ชิ้นเริ่มลอยเหนือช่อง
local ZOOM_TIME: number = 0.5 -- รอกล้องซูมก่อนชิ้นเริ่มเลื่อนลง
local COVER_POP_HEIGHT: number = 0.7
local COOLER_HOVER: number = 0.75 -- พัดลมลอยรอเหนือ CPU เท่านี้
local FASTENER_PATTERN: string = "^Fastener"
local FASTENER_TRAVEL: number = 0.08 -- ระยะที่หมุด/น็อตกดลง
local PIN_PRESS_TIME: number = 0.25 -- Intel กดหมุดลงหนึ่งมุม
local SCREW_TIME: number = 0.6 -- AMD ขันน็อตหนึ่งมุม
local SCREW_TURNS: number = 3 -- รอบที่น็อตหมุนระหว่างขันลง

-- พัดลมเคส (หน่วย stud / องศา)
local FAN_HOVER: number = 1.0 -- พัดลมลอยรอเหนือช่องอย่างน้อยเท่านี้
local FAN_CLEARANCE: number = 0.25 -- และต้องลอยพ้นขอบเคสเท่านี้ (ไม่งั้นผนังเคสบังการคลิก)
local FAN_SCREW_OUT: number = 0.12 -- น็อตโผล่ออกจากรูเท่านี้ก่อนขัน
local FAN_SCREW_TIME: number = 0.5
local FAN_VIEW_PITCH: number = 30
local FAN_VIEW_DISTANCE: number = 3.6
local FAN_VIEW_FIT: number = 1.15 -- ถอยกล้องตามความสูงพัดลมที่ลอย + ขนาดพัดลม ให้เห็นทั้งพัดลมและน็อต
local FRONT_PANEL_TIME: number = 0.5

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
local fanJob: { Workbench.CaseFan }? = nil -- กำลังติดพัดลมเคส (ทุกตัวที่ติดในรอบนี้ ยกเลิกแล้วกลับเป็นยังไม่ติด)
local frontPanelOff: boolean = false
local worker: thread? = nil
local cancelAnimation: (() -> ())? = nil
local hotspots: { BasePart } = {} -- จุดเขียวที่คลิกได้ตอนนี้ (ยึดพัดลมมีพร้อมกันหลายจุด)
local unregisterHotspots: { () -> () } = {}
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
	for _, unregister in unregisterHotspots do
		unregister()
	end
	table.clear(unregisterHotspots)
	for _, part in hotspots do
		UIAnimator.cancel(part)
		part:Destroy()
	end
	table.clear(hotspots)
end

-- สร้างจุดเขียวหนึ่งจุด คลิกแล้วเรียก onClick (จุดยังอยู่ ผู้เรียกลบเอง)
-- glow = ชิ้นจริงที่ต้องคลิก (คาน / ฝา / แท่งแรม) เรืองแสงที่ตัวมัน กล่องล่องหนแค่รับคลิก / nil = ช่องว่าง แสดงเป็นกล่องเขียว
-- ส่งเป็นรายการได้ เมื่อชิ้นที่ต้องเรืองมีหลายชิ้น (กรอบ + ใบพัดของพัดลมเคส)
local function addHotspot(cframe: CFrame, size: Vector3, glow: Glow?, onClick: () -> ()): ()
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
	table.insert(hotspots, part)
	if glow ~= nil then
		local targets: { PVInstance } = if typeof(glow) == "table" then glow else { glow }
		for _, target in targets do
			local highlight = Instance.new("Highlight")
			highlight.Adornee = target
			highlight.FillColor = GLOW_COLOR
			highlight.OutlineColor = GLOW_COLOR
			highlight.OutlineTransparency = GLOW_OUTLINE
			highlight.FillTransparency = GLOW_FILL_FROM
			highlight.Parent = part
			UIAnimator.tween(highlight, HOTSPOT_PULSE, { FillTransparency = GLOW_FILL_TO })
		end
	else
		UIAnimator.tween(part, HOTSPOT_PULSE, { Transparency = 0.35 })
	end
	table.insert(unregisterHotspots, InteractionService.register(part, onClick))
end

-- แสดงจุดเขียวแล้วรอจนผู้เล่นคลิก
local function waitClick(cframe: CFrame, size: Vector3, glow: Glow?): ()
	local thread = coroutine.running()
	addHotspot(cframe, size, glow, function(): ()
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

-- ยึดหมุด/น็อตทีละมุม: มุมถัดไปต้องเป็นมุมทแยงของมุมที่เพิ่งยึด (ถ้ามุมนั้นยังไม่ได้ยึด) ผิดลำดับ = มุมไม่ขยับ + warn
-- fasten(part) = ท่ากดหรือขันมุมนั้นลง / progress(done) = อัปเดตข้อความ (ยึดแล้วกี่มุม)
local function fastenDiagonal(parts: { BasePart }, fasten: (part: BasePart) -> (), progress: (done: number) -> (),
	warn: (text: string) -> ()): ()
	local byNumber: { [number]: BasePart } = {}
	for _, part in parts do
		local number = tonumber(part.Name:match("%d+"))
		if number ~= nil then
			byNumber[number] = part
		end
	end
	local remaining = table.clone(parts)
	local last: number? = nil
	local done = 0
	while #remaining > 0 do
		progress(done)
		-- มุมทแยงของมุมล่าสุด: 1 ↔ 3, 2 ↔ 4
		local opposite = if last ~= nil then byNumber[(last + 1) % 4 + 1] else nil
		local required = if opposite ~= nil and table.find(remaining, opposite) ~= nil then opposite else nil
		local thread = coroutine.running()
		for _, part in remaining do
			addHotspot(part.CFrame, part.Size, part, function(): ()
				if required ~= nil and part ~= required then
					warn("Fasten the corner diagonal to the last one first")
					return
				end
				removeHotspot()
				task.spawn(thread, part)
			end)
		end
		local picked: BasePart = coroutine.yield()
		fasten(picked)
		table.remove(remaining, table.find(remaining, picked) :: number)
		last = tonumber(picked.Name:match("%d+"))
		done += 1
	end
end

-- พัดลมลอยรอเหนือ CPU คลิกแล้วเลื่อนลงแตะฝาโลหะ จากนั้นผู้เล่นยึดทีละมุม (step = แสดงขั้นตอนแล้วรอคลิก)
-- paste = หยดที่ทาไว้ พัดลมแตะฝาแล้วเปลี่ยนเป็นคราบที่ถูกกดแผ่ (ถ้าเหลือหยดไว้ พัดลมจะจมลงไปในหยด)
-- screws = AMD ขันน็อต (หมุนลง) / Intel กดหมุด
local function installCooler(template: Model, step: (cframe: CFrame, size: Vector3, glow: Model) -> (),
	paste: { dot: Model, spread: Model }?, screws: boolean, progress: (text: string) -> (), warn: (text: string) -> ()): ()
	local cpu, target = Workbench.get("CPU"), Workbench.coolerTarget()
	if cpu == nil or target == nil then
		return
	end
	OrbitCamera.setView(Workbench.closeUp(target.Position + Vector3.new(0, COOLER_HOVER / 2, 0), 3.4, 48))
	local cooler = template:Clone()
	local fasteners: { [BasePart]: CFrame } = {} -- ตำแหน่งที่กดลงสุด เทียบกับจุดหมุนพัดลม
	local list: { BasePart } = {}
	for _, descendant in cooler:GetDescendants() do
		if descendant:IsA("BasePart") and descendant.Name:find(FASTENER_PATTERN) ~= nil then
			fasteners[descendant] = cooler:GetPivot():ToObjectSpace(descendant.CFrame)
			table.insert(list, descendant)
		end
	end
	-- raised = 1 ยังไม่กด 0 = กดสุด / turn = มุมที่น็อตหมุนไปแล้ว (เรเดียน)
	local function placeFastener(fastener: BasePart, raised: number, turn: number): ()
		local pivot = cooler:GetPivot()
		local home = pivot * CFrame.new(0, FASTENER_TRAVEL * raised, 0) * fasteners[fastener]
		fastener.CFrame = CFrame.new(home.Position) * CFrame.fromAxisAngle(pivot.UpVector, turn) * home.Rotation
	end
	-- lift = พัดลมลอยเหนือ CPU กี่ stud (หมุด/น็อตที่ยังไม่ยึดลอยตาม)
	local function pose(lift: number): ()
		cooler:PivotTo(target + Vector3.new(0, lift, 0))
		for fastener in fasteners do
			placeFastener(fastener, 1, 0)
		end
	end
	pose(DROP_HEIGHT)
	cooler.Parent = cpu
	-- ขายึดพลาสติกของบอร์ด AMD ต้องถอดออกก่อนขันพัดลม: จางหายไปพร้อมกับที่พัดลมลงมา
	animate(HINGE_TIME, function(alpha: number): ()
		pose(DROP_HEIGHT + (COOLER_HOVER - DROP_HEIGHT) * alpha)
		Workbench.fadeBracket(alpha)
	end)
	local box, size = cooler:GetBoundingBox()
	step(box, size, cooler)
	animate(DROP_TIME, function(alpha: number): ()
		pose(COOLER_HOVER * (1 - alpha))
	end)
	if paste ~= nil then
		local spread = paste.spread:Clone()
		spread:PivotTo(target)
		spread.Parent = cpu
		paste.dot:Destroy()
	end
	local action = if screws then "Tighten the screws" else "Press the push pins"
	fastenDiagonal(list, function(fastener: BasePart): ()
		if screws then
			animate(SCREW_TIME, function(alpha: number): ()
				placeFastener(fastener, 1 - alpha, alpha * SCREW_TURNS * 2 * math.pi)
			end)
		else
			animate(PIN_PRESS_TIME, function(alpha: number): ()
				placeFastener(fastener, 1 - alpha, 0)
			end)
		end
	end, function(done: number): ()
		progress(`{action} in diagonal order ({done}/{#list})`)
	end, warn)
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
	-- เปลี่ยนข้อความของขั้นเดิม (ยึดพัดลมทีละมุมนับเป็นขั้นเดียว)
	local function progress(text: string): ()
		cb.onStep(index, total, text)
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
		end, if paste ~= nil and dot ~= nil then { dot = dot, spread = paste.spread } else nil,
			(part :: Types.CPU).socket ~= "LGA1700", progress, cb.onWarn)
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
	highlight.FillColor = GLOW_COLOR
	highlight.OutlineColor = GLOW_COLOR
	highlight.OutlineTransparency = GLOW_OUTLINE
	highlight.FillTransparency = GLOW_FILL_FROM
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded -- แรมที่เสียบแล้วบังสล็อตได้ตามจริง
	highlight.Parent = parent
	UIAnimator.tween(highlight, HOTSPOT_PULSE, { FillTransparency = GLOW_FILL_TO })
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

-- ===== พัดลมเคส =====

-- ทิศออกนอกเคสตามแกนพัดลม (ฝั่งที่หัวน็อตอยู่)
local function outwardOf(fan: Workbench.CaseFan): Vector3
	local frame = Workbench.fanHome(fan.frame)
	local axis = frame.LookVector -- แกนบางของกรอบ = แกนหมุนพัดลม
	local screw = fan.screws[1]
	local side = if screw ~= nil then (Workbench.fanHome(screw).Position - frame.Position):Dot(axis) else 0
	return if side < 0 then -axis else axis
end

-- ครึ่งความสูงในแกน Y ของกล่องที่หมุนอยู่
local function halfHeight(cframe: CFrame, size: Vector3): number
	return math.abs(cframe.RightVector.Y) * size.X / 2 + math.abs(cframe.UpVector.Y) * size.Y / 2
		+ math.abs(cframe.LookVector.Y) * size.Z / 2
end

-- ความสูงที่พัดลมลอยรอ: อย่างน้อย FAN_HOVER และพ้นขอบบนของเคส
-- (พัดลมหน้าบางเคสอยู่หลังผนังหน้า ลอยแค่ FAN_HOVER ยังโดนผนังบังการคลิก ทั้งที่ไฮไลต์แสดงทับให้เห็น)
local function fanLift(fan: Workbench.CaseFan): number
	local case = Workbench.get("Case")
	if case == nil then
		return FAN_HOVER
	end
	local fanParts: { [BasePart]: boolean } = {}
	local bottom = math.huge
	for _, part in fan.body do
		fanParts[part] = true
		local home = Workbench.fanHome(part)
		bottom = math.min(bottom, home.Position.Y - halfHeight(home, part.Size))
	end
	local top = -math.huge
	for _, descendant in case:GetDescendants() do
		-- ข้ามฝาที่ถอดแล้ว พัดลมทุกตัว และหน้ากากที่เลื่อนออก (ล่องหนหรือคลิกไม่ได้ ไม่บัง)
		if descendant:IsA("BasePart") and not fanParts[descendant] and descendant.Transparency < 1
			and descendant.CanQuery and descendant.Name:find("^Fan") == nil then
			top = math.max(top, descendant.Position.Y + halfHeight(descendant.CFrame, descendant.Size))
		end
	end
	if top == -math.huge or bottom == math.huge then
		return FAN_HOVER
	end
	return math.max(FAN_HOVER, top - bottom + FAN_CLEARANCE)
end

-- กล้องมองพัดลมจากด้านนอกเคสฝั่งเดียวกับน็อต
local function viewFan(fan: Workbench.CaseFan, outward: Vector3, lift: number): ()
	local size = fan.frame.Size
	local fanSize = math.max(size.X, size.Y, size.Z)
	OrbitCamera.setView({
		focus = Workbench.fanHome(fan.frame).Position + Vector3.new(0, lift / 2, 0),
		yaw = math.deg(math.atan2(outward.X, outward.Z)),
		pitch = FAN_VIEW_PITCH,
		-- พัดลมใหญ่ (LANCOOL 160 มม.) ลอยสูง ถ้าใช้ระยะเดิมขอบบนหลุดจอ
		distance = math.max(FAN_VIEW_DISTANCE, (lift + fanSize) * FAN_VIEW_FIT),
		minDistance = 1.5,
	})
end

local function slideFrontPanel(off: boolean): ()
	if frontPanelOff == off or not Workbench.hasFrontPanel() then
		return
	end
	frontPanelOff = off
	animate(FRONT_PANEL_TIME, function(alpha: number): ()
		Workbench.applyFrontPanel(if off then alpha else 1 - alpha)
	end)
end

-- ติดพัดลมหนึ่งตัว: คลิกพัดลมที่ลอยอยู่ แล้วขันน็อตทีละตัวลำดับไหนก็ได้
local function installFan(fan: Workbench.CaseFan, step: (text: string, cframe: CFrame, size: Vector3, glow: Glow?) -> (),
	progress: (text: string) -> ()): ()
	local outward = outwardOf(fan)
	local lift = fanLift(fan)
	viewFan(fan, outward, lift)
	local function poseBody(lift: number): ()
		for _, part in fan.body do
			part.CFrame = Workbench.fanHome(part) + Vector3.new(0, lift, 0)
		end
	end
	poseBody(lift + DROP_HEIGHT)
	for _, part in fan.body do
		Workbench.showFanPart(part, true)
	end
	animate(HINGE_TIME, function(alpha: number): ()
		poseBody(lift + DROP_HEIGHT * (1 - alpha))
	end)
	local label = fan.label:sub(1, 1):upper() .. fan.label:sub(2)
	local glowParts: { PVInstance } = {} -- เรืองทั้งกรอบ ใบพัด และวงไฟ
	for _, part in fan.body do
		table.insert(glowParts, part)
	end
	step(`Place the {fan.label}`, fan.frame.CFrame, fan.frame.Size, glowParts)
	animate(DROP_TIME, function(alpha: number): ()
		poseBody(lift * (1 - alpha))
	end)

	-- out = 1 โผล่ออกมา 0 = ขันสุด / turn = มุมที่หมุนไปแล้ว (เรเดียน)
	local function placeScrew(screw: BasePart, out: number, turn: number): ()
		local home = Workbench.fanHome(screw)
		screw.CFrame = CFrame.new(home.Position + outward * FAN_SCREW_OUT * out)
			* CFrame.fromAxisAngle(outward, turn) * home.Rotation
	end
	for _, screw in fan.screws do
		placeScrew(screw, 1, 0)
		Workbench.showFanPart(screw, true)
	end
	local remaining = table.clone(fan.screws)
	while #remaining > 0 do
		progress(`{label}: tighten the screws ({#fan.screws - #remaining}/{#fan.screws})`)
		local thread = coroutine.running()
		for _, screw in remaining do
			addHotspot(screw.CFrame, screw.Size, screw, function(): ()
				removeHotspot()
				task.spawn(thread, screw)
			end)
		end
		local picked: BasePart = coroutine.yield()
		table.remove(remaining, table.find(remaining, picked) :: number)
		animate(FAN_SCREW_TIME, function(alpha: number): ()
			placeScrew(picked, 1 - alpha, alpha * SCREW_TURNS * 2 * math.pi)
		end)
	end
	Workbench.setFanInstalled(fan, true)
end

-- ===== API =====

function Installer.isActive(): boolean
	return active ~= nil or fanJob ~= nil
end

-- ติดพัดลมเคสทุกตัวที่ยังไม่ได้ติด (เคสต้องนอนและเปิดฝาแล้ว) ไม่มีพัดลมให้ติด = onDone ทันที
function Installer.startFans(cb: Callbacks): ()
	if Installer.isActive() then
		return
	end
	local list: { Workbench.CaseFan } = {}
	for _, fan in Workbench.caseFans() do
		if not fan.installed then
			table.insert(list, fan)
		end
	end
	fanJob = list
	worker = task.spawn(function(): ()
		task.wait()
		for index, fan in list do
			local function step(text: string, cframe: CFrame, size: Vector3, glow: Glow?): ()
				cb.onStep(index, #list, text)
				waitClick(cframe, size, glow)
			end
			local function progress(text: string): ()
				cb.onStep(index, #list, text)
			end
			if fan.front then
				slideFrontPanel(true)
			end
			installFan(fan, step, progress)
			local nextFan = list[index + 1]
			if nextFan == nil or not nextFan.front then
				slideFrontPanel(false)
			end
		end
		worker = nil
		fanJob = nil
		cb.onDone()
	end)
end

-- เริ่มติดตั้ง ไม่มี model หรือจุดเสียบ = warn ไปแล้ว ถือว่าเสร็จเลย (ยังส่งเครื่องได้)
function Installer.start(part: AnyPart, cb: Callbacks): ()
	if Installer.isActive() then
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
-- ยกเลิกติดพัดลมเคส: ทุกตัวในรอบนี้กลับเป็นยังไม่ติด หน้ากากกลับเข้าที่
local function cancelFans(list: { Workbench.CaseFan }): ()
	fanJob = nil
	if cancelAnimation ~= nil then
		cancelAnimation()
		cancelAnimation = nil
	end
	if worker ~= nil then
		task.cancel(worker)
		worker = nil
	end
	removeHotspot()
	for _, fan in list do
		Workbench.setFanInstalled(fan, false)
	end
	frontPanelOff = false
	Workbench.applyFrontPanel(0)
end

function Installer.cancel(): ()
	local job = fanJob
	if job ~= nil then
		cancelFans(job)
		return
	end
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
