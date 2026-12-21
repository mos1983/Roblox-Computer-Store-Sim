--!strict
--[[
	BalanceController.luau — ยอดเงินบน GUI ทุกจุด
		GUI.Main.Balance.Current                  หน้าร้าน
		GUI.Upgrade.Body.Header.BalanceBox.Current  หัวหน้า Upgrade
		GUI.Workshop.Balance.Current              หน้า Workshop
		GUI.AssembleDock.Dock.BalanceBox.Current  แผงซ้ายหน้า Assemble
		GUI.ShopShip ... Balance                  หัวแอป Shop & Ship (หาแบบ recursive)
	ค่ามาจาก snapshot ของ server (State/ShopState) จุดที่มีไอคอน $ อยู่แล้วแสดง "1,500" / หน้า Upgrade กับ Shop & Ship ไม่มีไอคอนจึงแสดง "$1,500"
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

	local labels: { TextLabel } = {} -- มีไอคอน $ ข้างๆ
	local signedLabels: { TextLabel } = {} -- ไม่มีไอคอน ต้องใส่ $ ในข้อความ
	findLabel(main, "Balance.Current", labels)
	findLabel(upgrade, "Body.Header.BalanceBox.Current", signedLabels)
	findLabel(workshop, "Balance.Current", labels)
	findLabel(assembleDock, "Dock.BalanceBox.Current", labels)
	local shopLabel = if shopShip ~= nil then UIKit.findIn(shopShip, "Balance", "TextLabel") :: TextLabel? else nil
	if shopLabel ~= nil then
		table.insert(signedLabels, shopLabel)
	end
	if #labels + #signedLabels == 0 then
		return
	end

	ShopState.subscribe(function(snapshot): ()
		local text = Format.number(snapshot.balance)
		for _, label in labels do
			label.Text = text
		end
		local signedText = Format.money(snapshot.balance)
		for _, label in signedLabels do
			label.Text = signedText
		end
	end)
end

return table.freeze(BalanceController)
