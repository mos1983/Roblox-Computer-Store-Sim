--!strict
-- GPU.luau — แคตตาล็อกการ์ดจอ 9 รุ่น เรียงตามคะแนนจากน้อยไปมาก
-- ราคาเป็นบาท อ้างอิงราคาตลาดไทยโดยประมาณ (JIB/Advice) ไว้ปรับได้ที่นี่ที่เดียว
-- perfScore = 100 × G3D Mark / 34,219 (RTX 4080 SUPER = 100) ปัดครึ่งขึ้น
-- ที่มาและสูตรทั้งหมดอยู่ใน docs/CRITERIA.md (ค่าจาก PassMark อัปเดต 14 ธ.ค. 2026)
-- tier คิดจาก perfScore: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100 (DevTest ตรวจให้)
-- lengthMM ใช้เทียบกับ maxGpuLengthMM ของเคส
-- recommendedPsuWatt = watt ของการ์ด + 200 ปัดขึ้นเป็นขนาด PSU ที่มีขายจริง (ทีละ 50W)

local Types = require(script.Parent.Parent.Parent.Types)

local GPUs: { Types.GPU } = {
	-- tier 1
	{
		id = "gpu_arc_a380",
		name = "Intel Arc A380",
		category = "GPU",
		price = 4590,
		watt = 75,
		perfScore = 19, -- G3D Mark 6,347
		tier = 1,
		vramGB = 6,
		lengthMM = 190,
		recommendedPsuWatt = 300,
	},

	-- tier 2
	{
		id = "gpu_gtx_1650",
		name = "NVIDIA GeForce GTX 1650",
		category = "GPU",
		price = 3790,
		watt = 75,
		perfScore = 23, -- G3D Mark 7,860
		tier = 2,
		vramGB = 4,
		lengthMM = 176,
		recommendedPsuWatt = 300,
	},
	{
		id = "gpu_rx_6500xt",
		name = "AMD Radeon RX 6500 XT 8GB",
		category = "GPU",
		price = 5590,
		watt = 107,
		perfScore = 28, -- G3D Mark 9,621
		tier = 2,
		vramGB = 8,
		lengthMM = 200,
		recommendedPsuWatt = 350,
	},

	-- tier 3
	{
		id = "gpu_rx_6600",
		name = "AMD Radeon RX 6600",
		category = "GPU",
		price = 7290,
		watt = 132,
		perfScore = 44, -- G3D Mark 15,027
		tier = 3,
		vramGB = 8,
		lengthMM = 205,
		recommendedPsuWatt = 350,
	},
	{
		id = "gpu_arc_b580",
		name = "Intel Arc B580",
		category = "GPU",
		price = 10900,
		watt = 190,
		perfScore = 47, -- G3D Mark 16,097
		tier = 3,
		vramGB = 12,
		lengthMM = 272,
		recommendedPsuWatt = 400,
	},

	-- tier 4
	{
		id = "gpu_rx_7700xt",
		name = "AMD Radeon RX 7700 XT",
		category = "GPU",
		price = 14900,
		watt = 245,
		perfScore = 67, -- G3D Mark 22,800
		tier = 4,
		vramGB = 12,
		lengthMM = 276,
		recommendedPsuWatt = 450,
	},

	-- tier 5
	{
		id = "gpu_rtx_5070",
		name = "NVIDIA GeForce RTX 5070",
		category = "GPU",
		price = 19900,
		watt = 263,
		perfScore = 84, -- G3D Mark 28,688
		tier = 5,
		vramGB = 12,
		lengthMM = 287,
		recommendedPsuWatt = 500,
	},
	{
		id = "gpu_rtx_5070ti",
		name = "NVIDIA GeForce RTX 5070 Ti",
		category = "GPU",
		price = 28900,
		watt = 300,
		perfScore = 95, -- G3D Mark 32,338
		tier = 5,
		vramGB = 16,
		lengthMM = 300,
		recommendedPsuWatt = 500,
	},
	{
		id = "gpu_rtx_4080s",
		name = "NVIDIA GeForce RTX 4080 SUPER",
		category = "GPU",
		price = 42900,
		watt = 320,
		perfScore = 100, -- G3D Mark 34,219
		tier = 5,
		vramGB = 16,
		lengthMM = 330,
		recommendedPsuWatt = 550,
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, gpu in GPUs do
	table.freeze(gpu)
end

return table.freeze(GPUs)
