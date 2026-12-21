--!strict
-- Case.luau — แคตตาล็อกเคส 5 รุ่น (ATX Mid Tower ทั้งหมด)
-- เคสไม่กินไฟ ใส่ watt = 0 เสมอ
--
-- ทุกรุ่นใส่บอร์ดได้ทั้ง ATX, mATX, Mini-ITX และใช้ PSU ขนาด ATX ยาวได้อย่างน้อย 200mm (PSU ในแคตตาล็อกเป็น ATX ทั้งหมด)
-- (เคส Mini-ITX เดิม NR200P ใช้ได้แค่ PSU แบบ SFX จึงเอาออก)
--
-- การ์ดจอที่ยาวที่สุดในแคตตาล็อกคือ RX 9070 XT 320mm ใส่ได้ทุกเคส
-- จะเพิ่มเคสที่เล็กเกินการ์ดจอบางใบทีหลัง ต้องเช็คด้วยว่าใช้ PSU ขนาด ATX ได้
--
-- สเปก (ขนาด, maxGpuLengthMM, fanSlots) มาจากหน้าผู้ผลิต ราคาเป็นดอลลาร์สหรัฐ ใช้ราคาเฉลี่ยใน Pangoly ดู docs/CRITERIA.md ข้อ 3
-- fanSlots = จำนวนพัดลม 120mm ที่ติดได้สูงสุด
-- perfScore ต้องอยู่ในช่วงของ tier: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100

local Types = require(script.Parent.Parent.Parent.Types)

local Cases: { Types.Case } = {
	-- tier 1 — ถูกที่สุด ช่องกว้าง ลมผ่านดี
	{
		id = "case_air_903_base",
		name = "Montech AIR 903 BASE",
		category = "Case",
		price = 65, -- 65 USD
		watt = 0,
		perfScore = 14,
		tier = 1,
		supportedFormFactors = { "ATX", "mATX", "Mini-ITX" },
		maxGpuLengthMM = 400,
		fanSlots = 9,
	},

	-- tier 2 — ตัวยอดนิยม ขนาดกะทัดรัด
	{
		id = "case_h5_flow",
		name = "NZXT H5 Flow (2024)",
		category = "Case",
		price = 88, -- 88 USD
		watt = 0,
		perfScore = 34,
		tier = 2,
		supportedFormFactors = { "ATX", "mATX", "Mini-ITX" },
		maxGpuLengthMM = 410,
		fanSlots = 8,
	},

	-- tier 3 — เคสมาตรฐานที่คนประกอบเครื่องใช้กันเยอะ
	{
		id = "case_4000d_airflow",
		name = "Corsair 4000D Airflow",
		category = "Case",
		price = 99, -- 99 USD
		watt = 0,
		perfScore = 46,
		tier = 3,
		supportedFormFactors = { "ATX", "mATX", "Mini-ITX" },
		maxGpuLengthMM = 360,
		fanSlots = 6,
	},

	-- tier 3 — ติดพัดลมได้มากที่สุดในร้าน
	{
		id = "case_lancool_216",
		name = "Lian Li LANCOOL 216",
		category = "Case",
		price = 114, -- 114 USD
		watt = 0,
		perfScore = 54,
		tier = 3,
		supportedFormFactors = { "ATX", "mATX", "Mini-ITX" },
		maxGpuLengthMM = 392,
		fanSlots = 10,
	},

	-- tier 4 — จ่ายเพิ่มเพื่อวัสดุและหน้าตา (หน้าไม้วอลนัท) ไม่ได้ใส่การ์ดยาวขึ้น
	{
		id = "case_north",
		name = "Fractal Design North",
		category = "Case",
		price = 148, -- 148 USD
		watt = 0,
		perfScore = 70,
		tier = 4,
		supportedFormFactors = { "ATX", "mATX", "Mini-ITX" },
		maxGpuLengthMM = 355,
		fanSlots = 8,
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, case in Cases do
	table.freeze(case.supportedFormFactors) -- freeze array ข้างในด้วย เพราะ table.freeze เป็นแบบตื้น
	table.freeze(case)
end

return table.freeze(Cases)
