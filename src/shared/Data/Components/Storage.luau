--!strict
-- Storage.luau — แคตตาล็อกที่เก็บข้อมูล 5 รุ่น ครบทั้ง HDD / SATA_SSD / NVMe
-- แกนหลักที่ผู้เล่นต้องเรียนรู้: HDD จุเยอะแต่ช้ามาก, NVMe เร็วสุดแต่แพงต่อ GB
-- readSpeedMBps = ความเร็วอ่านต่อเนื่องสูงสุดตามสเปกผู้ผลิต
-- ราคาเป็นดอลลาร์สหรัฐ ณ วันที่ 3 ธ.ค. 2026 (Pangoly) ปัดเป็นดอลลาร์เต็ม ค่าก่อนปัดอยู่ท้ายบรรทัด
-- perfScore คือ "ความเร็ว" = 100 × Disk Mark / 83,682 (Samsung 9100 PRO = 100) ปัดครึ่งขึ้น
-- ความจุและ "ต้องเป็น SSD" ไม่รวมในคะแนน โจทย์ลูกค้าตรวจจาก sizeGB / storageKind ตรงๆ (ดู SpecRules.luau)
-- ที่มาและสูตรทั้งหมดอยู่ใน docs/CRITERIA.md (ค่าจาก PassMark อัปเดต 14 ธ.ค. 2026)
-- tier คิดจาก perfScore: t1=0-20, t2=21-40, t3=41-60, t4=61-80, t5=81-100 (DevTest ตรวจให้)

local Types = require(script.Parent.Parent.Parent.Types)

local Storages: { Types.Storage } = {
	-- จานหมุน — อ้างอิงรุ่น ST2000DM006 (รุ่นใหม่กว่ามีผลวัดเกินสเปกผู้ผลิต จึงไม่ใช้)
	{
		id = "sto_hdd_2tb",
		name = "Seagate BarraCuda 2TB 7200RPM",
		category = "Storage",
		price = 160, -- 160.00 USD
		watt = 6, -- มอเตอร์จานหมุนกินไฟมากกว่า SSD
		perfScore = 2, -- Disk Mark 1,351
		tier = 1,
		storageKind = "HDD",
		sizeGB = 2000,
		readSpeedMBps = 210,
	},

	-- SATA SSD — ชนเพดานความเร็วของ SATA III คะแนนรวมจึงใกล้ HDD เมื่อเทียบกับ NVMe
	{
		id = "sto_sata_480gb",
		name = "Kingston A400 480GB SATA SSD",
		category = "Storage",
		price = 96, -- 95.99 USD
		watt = 3,
		perfScore = 4, -- Disk Mark 3,264
		tier = 1,
		storageKind = "SATA_SSD",
		sizeGB = 480,
		readSpeedMBps = 500,
	},
	{
		id = "sto_sata_1tb",
		name = "Crucial BX500 1TB SATA SSD",
		category = "Storage",
		price = 191, -- 190.50 USD
		watt = 4,
		perfScore = 3, -- Disk Mark 2,911
		tier = 1,
		storageKind = "SATA_SSD",
		sizeGB = 1000,
		readSpeedMBps = 540,
	},

	-- NVMe
	{
		id = "sto_nvme_1tb_gen4",
		name = "WD Black SN770 1TB NVMe Gen4",
		category = "Storage",
		price = 100, -- 99.99 USD
		watt = 6,
		perfScore = 42, -- Disk Mark 35,421
		tier = 3,
		storageKind = "NVMe",
		sizeGB = 1000,
		readSpeedMBps = 5150,
	},
	{
		id = "sto_nvme_2tb_gen5",
		name = "Samsung 9100 PRO 2TB NVMe Gen5",
		category = "Storage",
		price = 380, -- 379.99 USD
		watt = 9,
		perfScore = 100, -- Disk Mark 83,682
		tier = 5,
		storageKind = "NVMe",
		sizeGB = 2000,
		readSpeedMBps = 14700,
	},
}

-- freeze รายชิ้นด้วย กันโค้ดฝั่งอื่นเผลอแก้ข้อมูลกลาง (table.freeze เป็นแบบตื้น)
for _, storage in Storages do
	table.freeze(storage)
end

return table.freeze(Storages)
