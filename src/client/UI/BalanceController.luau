--!strict
--[[
	BalanceController.luau — ยอดเงินบน GUI ทุกจุด
		GUI.Main.Balance.Current                  หน้าร้าน
		GUI.Upgrade.Body.Header.BalanceBox.Current  หัวหน้า Upgrade
		GUI.Workshop.Balance.Current              หน้า Workshop
		GUI.AssembleDock.Dock.BalanceBox.Current  แผงซ้ายหน้า Assemble
		GUI.ShopShip ... Balance                  หัวแอป Shop & Ship (หาแบบ recursive)
	ค่ามาจาก snapshot ของ server (State/ShopState) แสดงแบบมีจุลภาค ไม่มีสัญลักษณ์เงิน เช่น "1,500"
	ก่อน snapshot แรกมาถึง (ยังไม่กด Play) label แสดงค่าที่ตั้งไว้ใน Studio
	label ไหนหาไม่เจอจะ warn แล้วข้ามเฉพาะตัวนั้น
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local SafeFind = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Util"):WaitForChild("SafeFind"))
local ShopState = require(script.Parent.Parent.State.ShopState)
local Format = require(script.Parent.Parent.Util.Format)
local UIKit = require(script.Parent.UIKit)

-- ลูกของ frame มาพร้อม frame ถ้าหาไม่เจอแปลว่าชื่อผิด ไม่ต้องรอนาน
local CHILD_TIMEOUT: number = 2

local BalanceController = {}

local initialized: boolean = false

-- หา label ยอดเงินใต้ frame (frame เป็น nil = หาไม่เจอตั้งแต่ UIController warn ไปแล้ว)
local function findLabel(frame: GuiObject?, path: string, labels: { TextLabel }): ()
	if frame == nil then
		return
	end
	local label = SafeFind.path(frame, path, "TextLabel", CHILD_TIMEOUT) :: TextLabel?
	if label ~= nil then
		table.insert(labels, label)
	end
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก UIController.init ผ่าน task.spawn (SafeFind อาจรอ)
	main / upgrade / workshop / assembleDock / shopShip = frame ใต้ GUI ที่ UIController หาไว้แล้ว
]]
function BalanceController.init(
	main: GuiObject?,
	upgrade: GuiObject?,
	workshop: GuiObject?,
	assembleDock: GuiObject?,
	shopShip: GuiObject?
): ()
	if initialized then
		return
	end
	initialized = true

	local labels: { TextLabel } = {}
	findLabel(main, "Balance.Current", labels)
	findLabel(upgrade, "Body.Header.BalanceBox.Current", labels)
	findLabel(workshop, "Balance.Current", labels)
	findLabel(assembleDock, "Dock.BalanceBox.Current", labels)
	local shopLabel = if shopShip ~= nil then UIKit.findIn(shopShip, "Balance", "TextLabel") :: TextLabel? else nil
	if shopLabel ~= nil then
		table.insert(labels, shopLabel)
	end
	if #labels == 0 then
		return
	end

	ShopState.subscribe(function(snapshot): ()
		local text = Format.number(snapshot.balance)
		for _, label in labels do
			label.Text = text
		end
	end)
end

return table.freeze(BalanceController)
