--!strict
--[[
	CameraController.luau — กล้องของผู้เล่น (ปรับปรุงจาก FirstPersonCamera เดิม)

	เกมเป็น point-and-click ผู้เล่นไม่มีตัวละคร กล้องจึงยึดไว้กับ part ที่วางไว้ในแมพ
		โหมด Store    → Workspace.CamPart   (ห้อง Store)
		โหมด Workshop → Workspace.CamPart2  (ห้อง Workshop)
		โหมด Assemble → หมุนรอบเคสได้ (OrbitCamera) ไม่ใช้การเอียงตามเคอร์เซอร์
		                Workspace.CamPart3 ใช้เป็นตัวสำรองถ้ายังไม่มีมุมให้ไป
	เคอร์เซอร์อิสระ กล้องเอียงตามตำแหน่งเคอร์เซอร์ได้เล็กน้อย (UIController ปิดได้ตอนมีหน้าต่างเปิดอยู่)

	เปลี่ยนโหมด:
	- คนละห้อง → ย้ายไปจุดใหม่ทันที ไม่เลื่อนผ่านระหว่างทาง เพราะจะทะลุกำแพง
	  UIController ใช้ LoadingScreen.transition() บังจอตอนย้าย (กฎใน CLAUDE.md)
	- ห้องเดียวกัน → เลื่อนกล้องนุ่มๆ จากจุดปัจจุบันไปจุดใหม่ ไม่ต้องมีจอโหลด
	  คิดเองทุกเฟรมใน onRenderStep ไม่ใช้ TweenService เพราะไฟล์นี้ตั้ง CFrame กล้องทุกเฟรม tween จะแย่งกันคุม

	หา part ของทุกโหมดใน background ถ้าหาไม่เจอจะ warn และใช้โหมดนั้นไม่ได้ แต่ไม่ทำให้ระบบอื่นค้าง
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local SafeFind = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("SafeFind"))
local OrbitCamera = require(script.Parent.OrbitCamera)

export type CameraMode = "Store" | "Workshop" | "Assemble"

-- โหมดที่อยู่ห้องเดียวกันเลื่อนกล้องหากันได้เลย คนละห้องต้องผ่านจอโหลด
type Room = "Store" | "Workshop"

type ModeConfig = {
	partName: string, -- ชื่อ part ใต้ Workspace ที่กล้องไปยึด
	room: Room,
	maxYawLeft: number, -- หันซ้ายได้สูงสุด (เมื่อเคอร์เซอร์อยู่ขอบจอ)
	maxYawRight: number, -- หันขวาได้สูงสุด
	maxPitchUp: number, -- เงยได้สูงสุด (เมื่อเคอร์เซอร์อยู่ขอบบน)
	maxPitchDown: number, -- ก้มได้สูงสุด (เมื่อเคอร์เซอร์อยู่ขอบล่าง)
}

local MODES: { [CameraMode]: ModeConfig } = {
	-- หันซ้ายได้เยอะเพราะ Computer อยู่ฝั่งซ้ายของร้าน
	Store = {
		partName = "CamPart",
		room = "Store",
		maxYawLeft = math.rad(40), maxYawRight = math.rad(1),
		maxPitchUp = math.rad(10), maxPitchDown = math.rad(10),
	},
	-- หันซ้ายขวาได้เท่ากัน ก้มได้ลึกกว่าเงย
	Workshop = {
		partName = "CamPart2",
		room = "Workshop",
		maxYawLeft = math.rad(40), maxYawRight = math.rad(40),
		maxPitchUp = math.rad(10), maxPitchDown = math.rad(30),
	},
	-- ทุกทิศเท่ากัน (ค่าเฉลี่ยของมุมโหมด Workshop)
	Assemble = {
		partName = "CamPart3",
		room = "Workshop",
		maxYawLeft = math.rad(10), maxYawRight = math.rad(10),
		maxPitchUp = math.rad(10), maxPitchDown = math.rad(5),
	},
}

local LOOK_SMOOTHING: number = 8 -- ยิ่งมากยิ่งตามเคอร์เซอร์ไว
local MOVE_TIME: number = 0.5 -- วินาทีที่ใช้เลื่อนกล้องไปจุดใหม่ในห้องเดียวกัน
local RENDER_BIND_NAME: string = "CameraControllerUpdate"

local CameraController = {}

local initialized: boolean = false
local currentMode: CameraMode = "Store"
local lookEnabled: boolean = false

local parts: { [CameraMode]: BasePart } = {}
local missingParts: { [CameraMode]: boolean } = {} -- หาแล้วไม่เจอ = ใช้โหมดนั้นไม่ได้

local currentYaw: number = 0
local currentPitch: number = 0

-- กำลังเลื่อนกล้องในห้องเดียวกัน: moveFrom = จุดเริ่ม (nil = ไม่ได้เลื่อนอยู่)
local moveFrom: CFrame? = nil
local moveElapsed: number = 0

local function onRenderStep(deltaTime: number): ()
	local camera = workspace.CurrentCamera
	local part = parts[currentMode]
	if camera == nil or part == nil then
		return -- ยังหา part ของโหมดนี้ไม่เจอ ปล่อยกล้องไว้ที่เดิม
	end

	-- กันสคริปต์กล้องของ Roblox แย่งคุมกล้องคืน
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end

	-- แปลงตำแหน่งเคอร์เซอร์เป็นช่วง -1..1 (0 = กลางจอ) แล้วคิดมุมที่อยากเอียงไป
	local targetYaw = 0
	local targetPitch = 0
	local viewport = camera.ViewportSize
	if lookEnabled and viewport.X > 0 and viewport.Y > 0 then
		local mouse = UserInputService:GetMouseLocation()
		local normalizedX = math.clamp((mouse.X / viewport.X) * 2 - 1, -1, 1)
		local normalizedY = math.clamp((mouse.Y / viewport.Y) * 2 - 1, -1, 1)
		local config = MODES[currentMode]
		local maxYaw = if normalizedX > 0 then config.maxYawRight else config.maxYawLeft
		local maxPitch = if normalizedY > 0 then config.maxPitchDown else config.maxPitchUp
		targetYaw = -normalizedX * maxYaw
		targetPitch = -normalizedY * maxPitch
	end

	-- ค่อยๆ เอียงไปหาเป้าหมาย ไม่ให้กระตุก (ปิดการเอียงแล้วก็ค่อยๆ กลับมามองตรง)
	local alpha = math.min(deltaTime * LOOK_SMOOTHING, 1)
	currentYaw += (targetYaw - currentYaw) * alpha
	currentPitch += (targetPitch - currentPitch) * alpha

	local orbit = if currentMode == "Assemble" then OrbitCamera.step(deltaTime) else nil
	local target = orbit or part.CFrame * CFrame.Angles(0, currentYaw, 0) * CFrame.Angles(currentPitch, 0, 0)
	local from = moveFrom
	if from == nil then
		camera.CFrame = target
		return
	end

	-- เลื่อนจากจุดเริ่มไปหาเป้าหมาย (เป้าหมายขยับตามการเอียงได้ระหว่างทาง) ออกตัวช้า-ถึงช้า
	moveElapsed += deltaTime
	local progress = math.min(moveElapsed / MOVE_TIME, 1)
	local eased = progress * progress * (3 - 2 * progress)
	camera.CFrame = from:Lerp(target, eased)
	if progress >= 1 then
		moveFrom = nil
	end
end

--[[
	เริ่มระบบกล้อง เรียกครั้งเดียวจาก init.client.luau (เรียกซ้ำไม่มีผล)
	ไม่บล็อกผู้เรียก: หา part ใน background ระหว่างนั้นกล้องอยู่ที่เดิมไปก่อน
]]
function CameraController.init(): ()
	if initialized then
		return
	end
	initialized = true
	OrbitCamera.init()

	-- ตั้ง Scriptable ตอนรันเกมเท่านั้น (ถ้าตั้งใน Studio จะเลื่อนกล้อง edit mode ไม่ได้)
	local camera = workspace.CurrentCamera
	if camera ~= nil then
		camera.CameraType = Enum.CameraType.Scriptable
	end

	-- แยก task ต่อโหมด part ไหนหาไม่เจอจะได้ไม่หน่วงอีกโหมด
	for mode, config in MODES do
		task.spawn(function(): ()
			local found = SafeFind.path(workspace, config.partName, "BasePart")
			if found == nil then
				missingParts[mode] = true
				return
			end

			local part = found :: BasePart
			if not part.Anchored then
				warn(`[CameraController] {SafeFind.describe(part)} ควร Anchored ไม่งั้นกล้องจะร่วงตาม part`)
			end
			-- เป็นแค่ตัวบอกจุด กล้องหน้า Assemble หมุนไปเจอได้ ซ่อนไว้ไม่ให้บังภาพและการคลิก
			part.Transparency = 1
			part.CanQuery = false
			parts[mode] = part
		end)
	end

	RunService:BindToRenderStep(RENDER_BIND_NAME, Enum.RenderPriority.Camera.Value + 1, onRenderStep)
end

--[[
	เปลี่ยนโหมดกล้อง และรีเซ็ตการเอียงกลับมามองตรง
	- คนละห้อง: ย้ายทันที (เฟรมถัดไป) ต้องมีจอโหลดบังไว้ก่อน — UIController.goTo() จัดการให้
	- ห้องเดียวกัน: เลื่อนนุ่มๆ จากตำแหน่งกล้องตอนนี้ใน MOVE_TIME วินาที
	  สั่งกลับกลางทางก็เลื่อนกลับจากจุดนั้นเลย ไม่กระโดด
	ถ้า part ของโหมดนั้นหาไม่เจอ จะ warn แล้วอยู่โหมดเดิม
]]
function CameraController.setMode(mode: CameraMode): ()
	if missingParts[mode] then
		warn(`[CameraController] ใช้โหมด {mode} ไม่ได้ เพราะหา Workspace.{MODES[mode].partName} ไม่เจอ`)
		return
	end
	if mode == currentMode then
		-- โหมดเดิม (เช่น Store → Upgrade) ไม่รีเซ็ตการเอียง ไม่งั้นกล้องจะกระตุกกลับมามองตรง
		-- ปล่อยให้ setLookEnabled(false) ค่อยๆ หันกลับเอง
		return
	end

	local camera = workspace.CurrentCamera
	if CameraController.isSameRoom(currentMode, mode) and camera ~= nil then
		moveFrom = camera.CFrame
		moveElapsed = 0
	else
		moveFrom = nil
	end

	currentMode = mode
	OrbitCamera.setActive(mode == "Assemble")
	currentYaw = 0
	currentPitch = 0
end

-- สองโหมดนี้อยู่ห้องเดียวกันไหม (ไม่ใช่ = ย้ายกล้องต้องผ่านจอโหลด)
function CameraController.isSameRoom(a: CameraMode, b: CameraMode): boolean
	return MODES[a].room == MODES[b].room
end

-- เปิด/ปิดการเอียงกล้องตามเคอร์เซอร์ ปิดแล้วกล้องจะค่อยๆ กลับมามองตรง
function CameraController.setLookEnabled(enabled: boolean): ()
	lookEnabled = enabled
end

return table.freeze(CameraController)
