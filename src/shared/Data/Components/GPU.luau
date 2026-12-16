--!strict
-- GPU.luau — แคตตาล็อกการ์ดจอ 10 รุ่น เรียงตามคะแนนจากน้อยไปมาก
-- ราคาเป็นบาท = ราคา USD วันที่ 3 ธ.ค. 2026 (Pangoly) × 33.973 (อัตราอ้างอิง ธปท. วันเดียวกัน) ปัดเป็นหลักสิบ
-- perfScore = 100 × G3D Mark / 32,339 (RTX 5070 Ti = 100) ปัดครึ่งขึ้น
-- ที่มาและสูตรทั้งหมดอยู่ใน docs/CRITERIA.md (ค่าจาก PassMark วันที่ 16 ธ.ค. 2026)
-- tier คิดจาก perfScore: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100 (DevTest ตรวจให้)
-- lengthMM ใช้เทียบกับ maxGpuLengthMM ของเคส (ความยาวต่างกันตามยี่ห้อ รุ่นย่อยที่ใช้อยู่ใน docs/CRITERIA.md)
-- recommendedPsuWatt = ค่าที่ผู้ผลิตการ์ดแนะนำ (ใช้ใน CompatibilityRules)

local Types = require(script.Parent.Parent.Parent.Types)

local GPUs: { Types.GPU } = {
	-- tier 1
	{
		id = "gpu_arc_a380",
		name = "Intel Arc A380",
		category = "GPU",
		price = 6450, -- 189.99 USD
		watt = 75,
		perfScore = 20, -- G3D Mark 6,348
		tier = 1,
		vramGB = 6,
		lengthMM = 190,
		recommendedPsuWatt = 500,
	},
	-- tier 2
	{
		id = "gpu_rtx_3050_6gb",
		name = "NVIDIA GeForce RTX 3050 6GB",
		category = "GPU",
		price = 9470, -- 278.88 USD
		watt = 70,
		perfScore = 33, -- G3D Mark 10,739
		tier = 2,
		vramGB = 6,
		lengthMM = 189,
		recommendedPsuWatt = 300,
	},
	{
		id = "gpu_gtx_1660",
		name = "NVIDIA GeForce GTX 1660",
		category = "GPU",
		price = 6760, -- 199.00 USD
		watt = 120,
		perfScore = 36, -- G3D Mark 11,612
		tier = 2,
		vramGB = 6,
		lengthMM = 216,
		recommendedPsuWatt = 450,
	},
	-- tier 3
	{
		id = "gpu_rx_7600",
		name = "AMD Radeon RX 7600",
		category = "GPU",
		price = 15480, -- 455.68 USD
		watt = 165,
		perfScore = 51, -- G3D Mark 16,431
		tier = 3,
		vramGB = 8,
		lengthMM = 240,
		recommendedPsuWatt = 550,
	},
	{
		id = "gpu_rtx_3060",
		name = "NVIDIA GeForce RTX 3060 12GB",
		category = "GPU",
		price = 16340, -- 480.99 USD
		watt = 170,
		perfScore = 52, -- G3D Mark 16,692
		tier = 3,
		vramGB = 12,
		lengthMM = 235,
		recommendedPsuWatt = 550,
	},
	-- tier 4
	{
		id = "gpu_rx_9060xt",
		name = "AMD Radeon RX 9060 XT 16GB",
		category = "GPU",
		price = 27060, -- 796.57 USD
		watt = 160,
		perfScore = 62, -- G3D Mark 20,150
		tier = 4,
		vramGB = 16,
		lengthMM = 240,
		recommendedPsuWatt = 450,
	},
	{
		id = "gpu_rtx_5060",
		name = "NVIDIA GeForce RTX 5060",
		category = "GPU",
		price = 17550, -- 516.66 USD
		watt = 145,
		perfScore = 64, -- G3D Mark 20,569
		tier = 4,
		vramGB = 8,
		lengthMM = 197,
		recommendedPsuWatt = 550,
	},
	{
		id = "gpu_rx_9070",
		name = "AMD Radeon RX 9070",
		category = "GPU",
		price = 29240, -- 860.56 USD
		watt = 220,
		perfScore = 78, -- G3D Mark 25,382
		tier = 4,
		vramGB = 16,
		lengthMM = 280,
		recommendedPsuWatt = 650,
	},
	-- tier 5
	{
		id = "gpu_rx_9070xt",
		name = "AMD Radeon RX 9070 XT",
		category = "GPU",
		price = 36260, -- 1,067.24 USD
		watt = 304,
		perfScore = 83, -- G3D Mark 26,933
		tier = 5,
		vramGB = 16,
		lengthMM = 320,
		recommendedPsuWatt = 750,
	},
	{
		id = "gpu_rtx_5070ti",
		name = "NVIDIA GeForce RTX 5070 Ti",
		category = "GPU",
		price = 49740, -- 1,463.97 USD
		watt = 300,
		perfScore = 100, -- G3D Mark 32,339
		tier = 5,
		vramGB = 16,
		lengthMM = 303,
		recommendedPsuWatt = 750,
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, gpu in GPUs do
	table.freeze(gpu)
end

return table.freeze(GPUs)
