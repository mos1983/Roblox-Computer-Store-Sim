--!strict
-- RAM.luau — แคตตาล็อกแรม 6 รุ่น (DDR4 3 รุ่น / DDR5 3 รุ่น) เรียงตามความจุ
-- ทุกรุ่นต้องมีเมนบอร์ดใน Mainboard.luau รองรับได้จริง ทั้ง ramType, ramSlots และ maxRamGB
-- บอร์ด DDR4 มี 3 รุ่น: mb_h610m_ddr4 (2 สล็อต สูงสุด 64GB), mb_b550m_ddr4 และ mb_b550_atx (4 สล็อต สูงสุด 128GB)
-- ราคาเป็นดอลลาร์สหรัฐ ณ วันที่ 3 ธ.ค. 2026 (Pangoly) ปัดเป็นดอลลาร์เต็ม ค่าก่อนปัดอยู่ท้ายบรรทัด
-- (ยกเว้น Crucial 8GB: ไม่มีราคาวันนั้น ใช้ราคาวันที่ใกล้ที่สุดคือ 17 พ.ย. 2026)
-- perfScore คือ "ความเร็ว" อย่างเดียว = 100 × Memory Threaded / 70,520 (Corsair 64GB 6600 = 100) ปัดครึ่งขึ้น
-- ความจุไม่รวมในคะแนน โจทย์ลูกค้าตรวจจาก sizeGB ตรงๆ (ดู SpecRules.luau)
-- ที่มาและสูตรทั้งหมดอยู่ใน docs/CRITERIA.md (ค่าจาก PassMark วันที่ 14 และ 21 ธ.ค. 2026)
-- tier คิดจาก perfScore: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100 (DevTest ตรวจให้)

local Types = require(script.Parent.Parent.Parent.Types)

local RAMs: { Types.RAM } = {
	-- 8GB
	{
		id = "ram_ddr4_8gb_3200",
		name = "Crucial DDR4 8GB (2x4GB) 3200",
		category = "RAM",
		price = 73, -- 72.88 USD
		watt = 5,
		perfScore = 51, -- Threaded 35,617 MB/s ของ Corsair CMK8GX4M2B3200C16 (Crucial ไม่มีผลวัด ใช้ชุดสเปกเดียวกันแทน)
		tier = 3,
		ramType = "DDR4",
		sizeGB = 8,
		sticks = 2,
		speedMHz = 3200,
	},

	-- 16GB
	{
		id = "ram_ddr4_16gb_3200",
		name = "Kingston FURY Beast DDR4 16GB (2x8GB) 3200",
		category = "RAM",
		price = 240, -- 239.99 USD
		watt = 7,
		perfScore = 56, -- Threaded 39,824 MB/s
		tier = 3,
		ramType = "DDR4",
		sizeGB = 16,
		sticks = 2,
		speedMHz = 3200,
	},
	{
		id = "ram_ddr5_16gb_5600",
		name = "Kingston FURY Beast DDR5 16GB (2x8GB) 5600",
		category = "RAM",
		price = 400, -- 399.99 USD
		watt = 8,
		perfScore = 97, -- Threaded 68,715 MB/s
		tier = 5,
		ramType = "DDR5",
		sizeGB = 16,
		sticks = 2,
		speedMHz = 5600,
	},

	-- 32GB
	{
		id = "ram_ddr4_32gb_3600",
		name = "G.SKILL Ripjaws V DDR4 32GB (2x16GB) 3600",
		category = "RAM",
		price = 250, -- 249.99 USD
		watt = 9,
		perfScore = 62, -- Threaded 43,593 MB/s
		tier = 4,
		ramType = "DDR4",
		sizeGB = 32,
		sticks = 2,
		speedMHz = 3600,
	},
	{
		id = "ram_ddr5_32gb_6000",
		name = "G.SKILL Trident Z5 DDR5 32GB (2x16GB) 6000",
		category = "RAM",
		price = 563, -- 562.99 USD
		watt = 10,
		perfScore = 97, -- Threaded 68,647 MB/s
		tier = 5,
		ramType = "DDR5",
		sizeGB = 32,
		sticks = 2,
		speedMHz = 6000,
	},

	-- 64GB — ใช้ครบ 4 แถว ต้องเป็นบอร์ด 4 สล็อตเท่านั้น
	{
		id = "ram_ddr5_64gb_6600",
		name = "Corsair Vengeance DDR5 64GB (4x16GB) 6600",
		category = "RAM",
		price = 1348, -- 1,347.99 USD
		watt = 14,
		perfScore = 100, -- Threaded 70,520 MB/s
		tier = 5,
		ramType = "DDR5",
		sizeGB = 64,
		sticks = 4,
		speedMHz = 6600,
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, ram in RAMs do
	table.freeze(ram)
end

return table.freeze(RAMs)
