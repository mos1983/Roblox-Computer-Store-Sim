--!strict
--[[
	UISound.luau — ไฟล์เดียวที่เล่นเสียงของ UI (กฎใน CLAUDE.md) ไฟล์อื่นเรียกผ่านฟังก์ชันในนี้

	เสียงสร้างไว้ใน Studio ใต้ SoundService (ไม่อยู่ใน Rojo)
	- click : Click1   กดปุ่ม GUI สำเร็จ (ButtonEffect ผูกกับ Activated ของทุกปุ่ม)
	- swipe : SwipeSFX frame เลื่อนเข้า-ออก (UIAnimator.slideIn / slideOut)
	- text  : TextSFX  ตัวอักษรใน Dialogue ขึ้นทีละตัว (DialogueController)

	ทุกเสียงเล่นใหม่ตั้งแต่ต้น เสียงเดิมที่ยังเล่นค้างอยู่ถูกตัด (แบบ Undertale)
	หาเสียงไม่เจอจะ warn path แล้วเงียบเฉพาะเสียงนั้น ระบบอื่นทำงานต่อได้
	ก่อน init หาเสียงเจอ เรียกฟังก์ชันเล่นเสียงได้ตามปกติ แค่ยังไม่มีเสียงออก
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local SafeFind = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("SafeFind"))

type SoundName = "Click1" | "SwipeSFX" | "TextSFX"

local SOUND_NAMES: { SoundName } = { "Click1", "SwipeSFX", "TextSFX" }

-- หลาย frame เลื่อนพร้อมกัน (เช่น Main ลง + Upgrade ขึ้น, กล่อง Dialogue + ปุ่ม 2 ตัว) ให้ได้ยินเสียงเดียว
local SWIPE_COOLDOWN: number = 0.1

local UISound = {}

local initialized: boolean = false
local sounds: { [SoundName]: Sound } = {}
local lastSwipeAt: number = -math.huge

local function play(name: SoundName): ()
	local sound = sounds[name]
	if sound ~= nil then
		sound.TimePosition = 0
		sound:Play()
	end
end

function UISound.click(): ()
	play("Click1")
end

-- เล่นซ้ำภายใน SWIPE_COOLDOWN จะไม่มีเสียง
function UISound.swipe(): ()
	local now = os.clock()
	if now - lastSwipeAt < SWIPE_COOLDOWN then
		return
	end
	lastSwipeAt = now
	play("SwipeSFX")
end

function UISound.text(): ()
	play("TextSFX")
end

--[[
	หาเสียงทั้งหมดใน SoundService เรียกครั้งเดียวจาก UIController.init (ไม่ yield)
	หาแต่ละเสียงแยก task กันเสียงที่หาไม่เจอหน่วงเสียงอื่นจนหมด timeout
]]
function UISound.init(): ()
	if initialized then
		return
	end
	initialized = true

	for _, name in SOUND_NAMES do
		task.spawn(function(): ()
			local sound = SafeFind.path(SoundService, name, "Sound") :: Sound?
			if sound ~= nil then
				sounds[name] = sound
			end
		end)
	end
end

return table.freeze(UISound)
