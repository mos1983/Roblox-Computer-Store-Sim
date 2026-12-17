--!strict
--[[
	CurrencyService.luau — เงินของร้าน (ตัวเลขเดียวกับ GUI.Main.Balance.Current ฝั่ง client)
	- เงินเข้า: ลูกค้าจ่ายค่าเครื่อง (NPCService), ขายชิ้นส่วนคืน (StockService), รางวัลเควส (QuestService)
	- เงินออก: สั่งชิ้นส่วน (StockService), ซื้ออัปเกรด (UpgradeService)
	เปลี่ยนยอดผ่านไฟล์นี้เท่านั้น ยอดติดลบไม่ได้ เปลี่ยนแล้ว client ได้ยอดใหม่ผ่าน snapshot ของ ShopState
]]

local ShopState = require(script.Parent.ShopState)

local CurrencyService = {}

-- ต้องเป็นจำนวนเต็มบวก กันค่าแปลกๆ (ติดลบ ทศนิยม NaN inf) ทำยอดเพี้ยน
local function isValidAmount(amount: number): boolean
	return amount > 0 and amount < math.huge and amount == math.floor(amount)
end

function CurrencyService.getBalance(): number
	return ShopState.data.balance
end

function CurrencyService.add(amount: number): ()
	if not isValidAmount(amount) then
		warn(`[CurrencyService] เพิ่มเงินไม่ได้ จำนวนไม่ถูกต้อง: {amount}`)
		return
	end
	ShopState.data.balance += amount
	ShopState.changed()
end

-- หักเงินถ้าพอแล้วคืน true / เงินไม่พอหรือจำนวนไม่ถูกต้อง คืน false และยอดไม่เปลี่ยน
function CurrencyService.trySpend(amount: number): boolean
	if not isValidAmount(amount) then
		warn(`[CurrencyService] หักเงินไม่ได้ จำนวนไม่ถูกต้อง: {amount}`)
		return false
	end
	local data = ShopState.data
	if data.balance < amount then
		return false
	end
	data.balance -= amount
	ShopState.changed()
	return true
end

return table.freeze(CurrencyService)
