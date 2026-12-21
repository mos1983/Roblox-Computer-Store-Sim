--!strict
--[[
	OrbitCamera.luau — กล้องหมุนรอบเคสในหน้า Assemble (CameraController เรียก step ทุกเฟรมในโหมด Assemble)

	- คลิกขวาค้างแล้วลาก = หมุนรอบจุดที่มอง / ลูกกลิ้งเมาส์ = ซูมเข้า-ออก
	- setView = ย้ายไปมุมที่กำหนดแบบนุ่มๆ (ซูมไปที่ช่องที่กำลังติดตั้ง หรือถอยกลับมาเห็นทั้งเคส)
	  ผู้เล่นหมุนและซูมต่อจากมุมนั้นได้เลย
	- ยังไม่เคยเรียก setView = step คืน nil (CameraController ใช้ CamPart3 แทน)

	มุมเป็นองศา: yaw = -90 มองไปทาง +X (หันหน้าเข้าหาฝากระจกของเคสที่ตั้งอยู่)
	pitch = 90 มองลงตรงๆ จำกัดไว้ไม่ให้กล้องมุดใต้โต๊ะ
]]

local UserInputService = game:GetService("UserInputService")

export type View = {
	focus: Vector3, -- จุดที่กล้องมอง
	yaw: number,
	pitch: number,
	distance: number,
	minDistance: number, -- ซูมเข้าได้ใกล้สุด (กันกล้องทะลุเข้าไปในเคส)
}

local MIN_PITCH: number = 6
local MAX_PITCH: number = 88
local MAX_DISTANCE: number = 12 -- ห้องโล่งรอบโต๊ะอย่างน้อย 19 stud เพดานสูงจากโต๊ะราว 14 stud
local DEGREES_PER_PIXEL: number = 0.3
local ZOOM_STEP: number = 0.88 -- ลูกกลิ้ง 1 คลิก ระยะเหลือกี่เท่า
local SMOOTHING: number = 7 -- ยิ่งมากยิ่งเข้าหามุมใหม่ไว

local OrbitCamera = {}

local initialized: boolean = false
local active: boolean = false
local rotating: boolean = false
local goal: View? = nil
local current: View? = nil

local function stopRotating(): ()
	if rotating then
		rotating = false
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end

local function onInputBegan(input: InputObject, gameProcessedEvent: boolean): ()
	if active and not gameProcessedEvent and input.UserInputType == Enum.UserInputType.MouseButton2 then
		rotating = true
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
	end
end

local function onInputChanged(input: InputObject, gameProcessedEvent: boolean): ()
	local view = goal
	if not active or view == nil then
		return
	end
	if rotating and input.UserInputType == Enum.UserInputType.MouseMovement then
		view.yaw -= input.Delta.X * DEGREES_PER_PIXEL
		view.pitch = math.clamp(view.pitch + input.Delta.Y * DEGREES_PER_PIXEL, MIN_PITCH, MAX_PITCH)
	elseif input.UserInputType == Enum.UserInputType.MouseWheel and not gameProcessedEvent then
		-- เลื่อนลูกกลิ้งบนรายการชิ้นส่วน = เลื่อนรายการ ไม่ซูม (gameProcessedEvent)
		view.distance = math.clamp(view.distance * ZOOM_STEP ^ input.Position.Z, view.minDistance, MAX_DISTANCE)
	end
end

local function onInputEnded(input: InputObject, _gameProcessedEvent: boolean): ()
	if input.UserInputType == Enum.UserInputType.MouseButton2 then
		stopRotating()
	end
end

-- ผูกปุ่มเมาส์ เรียกครั้งเดียวจาก CameraController.init
function OrbitCamera.init(): ()
	if initialized then
		return
	end
	initialized = true
	UserInputService.InputBegan:Connect(onInputBegan)
	UserInputService.InputChanged:Connect(onInputChanged)
	UserInputService.InputEnded:Connect(onInputEnded)
	UserInputService.WindowFocusReleased:Connect(stopRotating)
end

-- เปิดเฉพาะตอนอยู่หน้า Assemble ปิดแล้วเมาส์กลับมาเป็นปกติ
function OrbitCamera.setActive(value: boolean): ()
	active = value
	if not value then
		stopRotating()
		return
	end
	-- เข้าหน้านี้ใหม่: CameraController เลื่อนกล้องมาให้อยู่แล้ว เริ่มที่มุมปลายทางเลย
	current = if goal ~= nil then table.clone(goal) else nil
end

-- ย้ายไปมุมใหม่ หมุนไปทางที่ใกล้ที่สุด (ผู้เล่นหมุนไว้หลายรอบก็ไม่หมุนย้อนกลับทั้งหมด)
function OrbitCamera.setView(view: View): ()
	local new = table.clone(view)
	new.pitch = math.clamp(new.pitch, MIN_PITCH, MAX_PITCH)
	local from = current
	if from == nil then
		current = table.clone(new)
	else
		new.yaw = from.yaw + ((new.yaw - from.yaw + 180) % 360 - 180)
	end
	goal = new
end

-- ตำแหน่งกล้องของเฟรมนี้ (nil = ยังไม่มีมุมให้ไป)
function OrbitCamera.step(deltaTime: number): CFrame?
	local from, to = current, goal
	if from == nil or to == nil then
		return nil
	end
	local alpha = 1 - math.exp(-SMOOTHING * deltaTime)
	from.focus = from.focus:Lerp(to.focus, alpha)
	from.yaw += (to.yaw - from.yaw) * alpha
	from.pitch += (to.pitch - from.pitch) * alpha
	from.distance += (to.distance - from.distance) * alpha
	return CFrame.new(from.focus)
		* CFrame.Angles(0, math.rad(from.yaw), 0)
		* CFrame.Angles(-math.rad(from.pitch), 0, 0)
		* CFrame.new(0, 0, from.distance)
end

return table.freeze(OrbitCamera)
