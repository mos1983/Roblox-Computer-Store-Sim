--!strict
-- PSU.luau — แคตตาล็อกพาวเวอร์ซัพพลาย 5 รุ่น
-- ตัว PSU ไม่ได้ "กิน" ไฟ แต่เป็นตัวจ่ายไฟ จึงใส่ watt = 0 เสมอ แล้วไปดู wattOutput แทน
--
-- เครื่องที่กินไฟที่สุดที่ประกอบได้ (i9-14900F + Z790 + RX 9070 XT + 64GB + Gen5)
--   = 219+65+304+14+9 = 611W -> x1.2 = 734W และการ์ดจอตัวบนแนะนำ 750W -> psu_750w และ psu_850w รองรับได้
-- ถ้าเพิ่มชิ้นส่วนที่กินไฟมากขึ้นในอนาคต ต้องกลับมาคิด worst case ใหม่ที่นี่
--
-- ราคาเป็นดอลลาร์สหรัฐ ณ วันที่ 3 ธ.ค. 2026 (Pangoly) ปัดเป็นดอลลาร์เต็ม ค่าก่อนปัดอยู่ท้ายบรรทัด
-- perfScore ต้องอยู่ในช่วงของ tier: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100

local Types = require(script.Parent.Parent.Parent.Types)

local PSUs: { Types.PSU } = {
	-- tier 1 — พอสำหรับเครื่องออฟฟิศที่ไม่มีการ์ดจอแยก หรือการ์ดจอที่ไม่ต้องต่อไฟเลี้ยง
	{
		id = "psu_500w_std",
		name = "Thermaltake Smart 500W 80+",
		category = "PSU",
		price = 40, -- 39.99 USD
		watt = 0,
		perfScore = 12,
		tier = 1,
		wattOutput = 500,
		efficiency = "80+",
		isModular = false,
	},

	-- tier 2 — เครื่องเกมระดับเริ่มต้น
	{
		id = "psu_550w_bronze",
		name = "MSI MAG A550BN 80+ Bronze",
		category = "PSU",
		price = 50, -- 49.99 USD
		watt = 0,
		perfScore = 30,
		tier = 2,
		wattOutput = 550,
		efficiency = "80+ Bronze",
		isModular = false,
	},

	-- tier 3 — ตัวยอดนิยม รองรับการ์ดจอระดับกลางได้สบาย
	{
		id = "psu_650w_bronze",
		name = "MSI MAG A650BN 80+ Bronze",
		category = "PSU",
		price = 60, -- 59.99 USD
		watt = 0,
		perfScore = 48,
		tier = 3,
		wattOutput = 650,
		efficiency = "80+ Bronze",
		isModular = false,
	},

	-- tier 4 — รองรับ worst case ของแคตตาล็อกนี้ได้ (750W) และเป็นโมดูลาร์ตัวแรก
	{
		id = "psu_750w_gold",
		name = "MSI MAG A750GL 80+ Gold",
		category = "PSU",
		price = 80, -- 79.99 USD
		watt = 0,
		perfScore = 70,
		tier = 4,
		wattOutput = 750,
		efficiency = "80+ Gold",
		isModular = true,
	},

	-- tier 5 — เผื่อหัวไว้เยอะ ประสิทธิภาพการแปลงไฟสูงสุด
	{
		id = "psu_850w_platinum",
		name = "be quiet! Power Zone 2 850W 80+ Platinum",
		category = "PSU",
		price = 130, -- 129.90 USD
		watt = 0,
		perfScore = 90,
		tier = 5,
		wattOutput = 850,
		efficiency = "80+ Platinum",
		isModular = true,
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, psu in PSUs do
	table.freeze(psu)
end

return table.freeze(PSUs)
