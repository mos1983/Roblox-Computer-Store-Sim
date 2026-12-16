--!strict
-- CPU.luau — แคตตาล็อกซีพียู 12 รุ่น (LGA1700 6 รุ่น / AM5 4 รุ่น / AM4 2 รุ่น) เรียงตามคะแนนจากน้อยไปมาก
-- ราคาเป็นบาท = ราคา USD วันที่ 3 ธ.ค. 2026 (Pangoly) × 33.973 (อัตราอ้างอิง ธปท. วันเดียวกัน) ปัดเป็นหลักสิบ
-- watt = กำลังไฟสูงสุดที่ใช้เช็ค PSU: Intel ใช้ Maximum Turbo Power / AMD ใช้ Default TDP
-- perfScore = 100 × CPU Mark / 65,679 (Ryzen 9 9950X = 100) ปัดครึ่งขึ้น
-- igpuScore = คะแนนการ์ดจอในตัว สเกลเดียวกับ GPU.luau: 100 × G3D Mark / 32,339 (ไม่มี = 0)
-- ที่มาและสูตรทั้งหมดอยู่ใน docs/CRITERIA.md (ค่าจาก PassMark วันที่ 16 ธ.ค. 2026)
-- tier คิดจาก perfScore: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100 (DevTest ตรวจให้)

local Types = require(script.Parent.Parent.Parent.Types)

local CPUs: { Types.CPU } = {
	-- tier 1
	{
		id = "cpu_intel_300",
		name = "Intel 300",
		category = "CPU",
		price = 3740, -- 109.99 USD
		watt = 46,
		perfScore = 11, -- CPU Mark 7,231
		tier = 1,
		socket = "LGA1700",
		cores = 2,
		threads = 4,
		boostClockGHz = 3.9,
		hasIGPU = true,
		igpuScore = 3, -- G3D Mark 1,044
	},
	-- tier 2
	{
		id = "cpu_i3_12100f",
		name = "Intel Core i3-12100F",
		category = "CPU",
		price = 4960, -- 145.99 USD
		watt = 89,
		perfScore = 21, -- CPU Mark 13,948
		tier = 2,
		socket = "LGA1700",
		cores = 4,
		threads = 8,
		boostClockGHz = 4.3,
		hasIGPU = false,
		igpuScore = 0,
	},
	{
		id = "cpu_r5_5600",
		name = "AMD Ryzen 5 5600",
		category = "CPU",
		price = 4200, -- 123.56 USD
		watt = 65,
		perfScore = 33, -- CPU Mark 21,490
		tier = 2,
		socket = "AM4",
		cores = 6,
		threads = 12,
		boostClockGHz = 4.4,
		hasIGPU = false,
		igpuScore = 0,
	},
	{
		id = "cpu_i5_14400",
		name = "Intel Core i5-14400",
		category = "CPU",
		price = 5770, -- 169.97 USD
		watt = 148,
		perfScore = 38, -- CPU Mark 24,899
		tier = 2,
		socket = "LGA1700",
		cores = 10,
		threads = 16,
		boostClockGHz = 4.7,
		hasIGPU = true,
		igpuScore = 5, -- G3D Mark 1,545
	},
	{
		id = "cpu_r5_7500f",
		name = "AMD Ryzen 5 7500F",
		category = "CPU",
		price = 3880, -- 114.21 USD
		watt = 65,
		perfScore = 40, -- CPU Mark 26,487
		tier = 2,
		socket = "AM5",
		cores = 6,
		threads = 12,
		boostClockGHz = 5.0,
		hasIGPU = false,
		igpuScore = 0,
	},
	-- tier 3
	{
		id = "cpu_r5_7600",
		name = "AMD Ryzen 5 7600",
		category = "CPU",
		price = 10560, -- 310.73 USD
		watt = 65,
		perfScore = 41, -- CPU Mark 26,961
		tier = 3,
		socket = "AM5",
		cores = 6,
		threads = 12,
		boostClockGHz = 5.1,
		hasIGPU = true,
		igpuScore = 5, -- G3D Mark 1,662
	},
	{
		id = "cpu_r7_5800x3d",
		name = "AMD Ryzen 7 5800X3D",
		category = "CPU",
		price = 12570, -- 369.99 USD
		watt = 105,
		perfScore = 43, -- CPU Mark 28,294
		tier = 3,
		socket = "AM4",
		cores = 8,
		threads = 16,
		boostClockGHz = 4.5,
		hasIGPU = false,
		igpuScore = 0,
	},
	{
		id = "cpu_r7_7800x3d",
		name = "AMD Ryzen 7 7800X3D",
		category = "CPU",
		price = 11520, -- 339.00 USD
		watt = 120,
		perfScore = 52, -- CPU Mark 34,283
		tier = 3,
		socket = "AM5",
		cores = 8,
		threads = 16,
		boostClockGHz = 5.0,
		hasIGPU = true,
		igpuScore = 5, -- G3D Mark 1,758
	},
	{
		id = "cpu_i5_14600kf",
		name = "Intel Core i5-14600KF",
		category = "CPU",
		price = 7800, -- 229.63 USD
		watt = 181,
		perfScore = 58, -- CPU Mark 38,188
		tier = 3,
		socket = "LGA1700",
		cores = 14,
		threads = 20,
		boostClockGHz = 5.3,
		hasIGPU = false,
		igpuScore = 0,
	},
	-- tier 4
	{
		id = "cpu_i7_14700f",
		name = "Intel Core i7-14700F",
		category = "CPU",
		price = 10360, -- 304.99 USD
		watt = 219,
		perfScore = 63, -- CPU Mark 41,239
		tier = 4,
		socket = "LGA1700",
		cores = 20,
		threads = 28,
		boostClockGHz = 5.4,
		hasIGPU = false,
		igpuScore = 0,
	},
	{
		id = "cpu_i9_14900f",
		name = "Intel Core i9-14900F",
		category = "CPU",
		price = 18480, -- 544.00 USD
		watt = 219,
		perfScore = 71, -- CPU Mark 46,412
		tier = 4,
		socket = "LGA1700",
		cores = 24,
		threads = 32,
		boostClockGHz = 5.8,
		hasIGPU = false,
		igpuScore = 0,
	},
	-- tier 5
	{
		id = "cpu_r9_9950x",
		name = "AMD Ryzen 9 9950X",
		category = "CPU",
		price = 16610, -- 489.00 USD
		watt = 170,
		perfScore = 100, -- CPU Mark 65,679
		tier = 5,
		socket = "AM5",
		cores = 16,
		threads = 32,
		boostClockGHz = 5.7,
		hasIGPU = true,
		igpuScore = 5, -- G3D Mark 1,770
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, cpu in CPUs do
	table.freeze(cpu)
end

return table.freeze(CPUs)
