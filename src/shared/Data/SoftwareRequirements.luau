--!strict
--[[
	SoftwareRequirements.luau — ความต้องการสเปกของเกม ใช้เป็นวัตถุดิบของโจทย์ลูกค้า

	ตัวเลขทุกช่องมาจาก System Requirements ทางการของเกมจริงที่ชื่อในเกมล้อเลียน ห้ามปรับด้วยมือ
	- CPU / GPU : รุ่นที่ผู้พัฒนาระบุ (ถ้าระบุหลายรุ่นใช้รุ่นที่คะแนนต่ำสุด เพราะรุ่นไหนก็พอ)
	              แปลงด้วยสูตรเดียวกับชิ้นส่วน: 100 × CPU Mark / 65,678 และ 100 × G3D Mark / 34,219
	- ramGB / storageGB / needsSSD : ตามที่ประกาศ ไม่แปลงหน่วย
	ที่มาเต็มและรายชื่อโปรแกรมที่ตัดออกอยู่ใน docs/CRITERIA.md

	เพิ่มเกมใหม่: ต้องมีแหล่งทางการที่ระบุรุ่น CPU และ GPU ครบทั้งสองระดับ
	และเพิ่มคำใบ้ของเกมใน RequestDialogue.SoftwareClues ด้วย (ใช้กับโจทย์ระดับ Hard)
]]

local Types = require(script.Parent.Parent.Types)

local SoftwareRequirements: { Types.SoftwareRequirement } = {
	-- VALORANT: support.riotgames.com (Minimum / Recommended ไม่ระบุพื้นที่ว่าง)
	{
		id = "sw_valorant",
		name = "VALORANT",
		useCase = "gaming",
		-- i3-540 1,566 / Radeon R5 220 149
		minSpec = { CPU = 2, GPU = 0, ramGB = 4, storageGB = 0, needsSSD = false },
		-- i3-4150 3,390 / GT 730 819
		recommendedSpec = { CPU = 5, GPU = 2, ramGB = 4, storageGB = 0, needsSSD = false },
	},

	-- PUBG: store.steampowered.com/app/578080
	{
		id = "sw_peacegrounds",
		name = "UnknownPlayer's Peacegrounds",
		useCase = "gaming",
		-- FX-6300 4,236 / R7 370 4,478
		minSpec = { CPU = 6, GPU = 13, ramGB = 8, storageGB = 40, needsSSD = false },
		-- i5-6600K 6,311 / RX 580 8,780
		recommendedSpec = { CPU = 10, GPU = 26, ramGB = 16, storageGB = 50, needsSSD = false },
	},

	-- GTA V Enhanced: store.steampowered.com/app/3240220
	{
		id = "sw_ptm5",
		name = "Petty Theft Manual V",
		useCase = "gaming",
		-- FX-9590 6,836 / GTX 1630 4,966
		minSpec = { CPU = 10, GPU = 15, ramGB = 8, storageGB = 105, needsSSD = true },
		-- i5-9600K 10,654 / RTX 3060 8GB 15,260
		recommendedSpec = { CPU = 16, GPU = 45, ramGB = 16, storageGB = 105, needsSSD = true },
	},

	-- ELDEN RING: store.steampowered.com/app/1245620
	{
		id = "sw_elderly_ring",
		name = "Elderly Ring (Open World ปาจอยพัง)",
		useCase = "gaming",
		-- i5-8400 9,235 / RX 580 8,780
		minSpec = { CPU = 14, GPU = 26, ramGB = 12, storageGB = 60, needsSSD = false },
		-- i7-8700K 13,553 / RX Vega 56 12,908
		recommendedSpec = { CPU = 21, GPU = 38, ramGB = 16, storageGB = 60, needsSSD = false },
	},

	-- Cyberpunk 2077: cyberpunk.net/en/news/48271
	{
		id = "sw_steampunk",
		name = "Steampunk 1877",
		useCase = "gaming",
		-- i7-6700 8,033 / Arc A380 6,347
		minSpec = { CPU = 12, GPU = 19, ramGB = 12, storageGB = 70, needsSSD = true },
		-- i7-12700 29,724 / Arc A770 13,389
		recommendedSpec = { CPU = 45, GPU = 39, ramGB = 16, storageGB = 70, needsSSD = true },
	},

	-- ARK: Survival Ascended: store.steampowered.com/app/2399830
	{
		id = "sw_bark_extinction",
		name = "BARK: Extinction Devolved",
		useCase = "gaming",
		-- i7-6800K 10,691 / RX 5600 XT 13,365
		minSpec = { CPU = 16, GPU = 39, ramGB = 16, storageGB = 180, needsSSD = true },
		-- i5-10600K 14,236 / RX 6800 22,048
		recommendedSpec = { CPU = 22, GPU = 64, ramGB = 32, storageGB = 180, needsSSD = true },
	},
}

-- freeze รายรายการ (table.freeze เป็นแบบตื้น ต้องลงไปถึง spec ด้วย)
for _, software in SoftwareRequirements do
	table.freeze(software.minSpec)
	table.freeze(software.recommendedSpec)
	table.freeze(software)
end

return table.freeze(SoftwareRequirements)
