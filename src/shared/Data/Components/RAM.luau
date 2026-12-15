--!strict
-- RAM.luau — แคตตาล็อกแรม 6 รุ่น (DDR4 3 รุ่น / DDR5 3 รุ่น) เรียงตามความจุ
-- ทุกรุ่นต้องมีเมนบอร์ดใน Mainboard.luau รองรับได้จริง ทั้ง ramType, ramSlots และ maxRamGB
-- หมายเหตุ: ตอนนี้มีบอร์ด DDR4 แค่รุ่นเดียว (mb_h610m_ddr4, 2 สล็อต, สูงสุด 64GB)
-- ชุด DDR4 จึงต้องเป็นแบบ 2 แถวและไม่เกิน 64GB เท่านั้น
-- ราคาเป็นบาท อ้างอิงราคาตลาดไทยโดยประมาณ (JIB/Advice) ไว้ปรับได้ที่นี่ที่เดียว
-- perfScore คือ "ความเร็ว" อย่างเดียว = 100 × Memory Threaded / 71,399 (Corsair 64GB 5600 = 100) ปัดครึ่งขึ้น
-- ความจุไม่รวมในคะแนน โจทย์ลูกค้าตรวจจาก sizeGB ตรงๆ (ดู SpecRules.luau)
-- ที่มาและสูตรทั้งหมดอยู่ใน docs/CRITERIA.md (ค่าจาก PassMark อัปเดต 14 ธ.ค. 2026)
-- tier คิดจาก perfScore: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100 (DevTest ตรวจให้)

local Types = require(script.Parent.Parent.Parent.Types)

local RAMs: { Types.RAM } = {
	-- 8GB
	{
		id = "ram_ddr4_8gb_3200",
		name = "Kingston FURY Beast DDR4 8GB (2x4GB) 3200",
		category = "RAM",
		price = 690,
		watt = 5,
		perfScore = 55, -- Threaded 39,407 MB/s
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
		price = 1190,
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
		price = 1890,
		watt = 8,
		perfScore = 89, -- Threaded 63,318 MB/s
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
		price = 2390,
		watt = 9,
		perfScore = 61, -- Threaded 43,593 MB/s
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
		price = 3690,
		watt = 10,
		perfScore = 96, -- Threaded 68,647 MB/s
		tier = 5,
		ramType = "DDR5",
		sizeGB = 32,
		sticks = 2,
		speedMHz = 6000,
	},

	-- 64GB — ใช้ครบ 4 แถว ต้องเป็นบอร์ด 4 สล็อตเท่านั้น
	{
		id = "ram_ddr5_64gb_5600",
		name = "Corsair Vengeance DDR5 64GB (4x16GB) 5600",
		category = "RAM",
		price = 7290,
		watt = 14,
		perfScore = 100, -- Threaded 71,399 MB/s
		tier = 5,
		ramType = "DDR5",
		sizeGB = 64,
		sticks = 4,
		speedMHz = 5600,
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, ram in RAMs do
	table.freeze(ram)
end

return table.freeze(RAMs)
