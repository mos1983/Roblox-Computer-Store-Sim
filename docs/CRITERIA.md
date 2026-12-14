# เกณฑ์อ้างอิงคะแนน (ร่างที่ 2 รอตรวจ)

> สถานะ: ทีมตรวจแล้วและตัดสินใจตามข้อ 1 **ยังไม่ได้เปลี่ยนตัวเลขในโค้ด** (2026-12-14, how2egypt)
> ตัวเลขทุกตัวในไฟล์นี้มีแหล่งและวันที่เข้าถึงกำกับ ตัวที่ยังต้องยืนยันทำเครื่องหมาย ⚠️

## 1. ข้อตกลง

ตกลงวันที่ 2026-12-14:
- ใช้สเกล 0–100 สี่ช่องเหมือนเดิม (CPU / GPU / RAM / Storage)
- **ฝั่งชิ้นส่วน:** ใช้ผลวัดจริงจากแหล่งเดียวกันทุกรุ่น แล้วแปลงด้วยสูตรในข้อ 2
- **ฝั่งโปรแกรม:** ใช้ System Requirements ทางการของของจริงที่ชื่อในเกมล้อเลียน
  - เอารุ่น CPU / GPU ที่ผู้พัฒนาระบุไปหาคะแนนจากแหล่งเดียวกับฝั่งชิ้นส่วน
- **ใช้ค่าตามจริง** ไม่เลือก tier ที่สูงขึ้นเพื่อให้โจทย์ยากขึ้น
- **ตัดโปรแกรมออก** ถ้าผู้พัฒนาไม่ระบุรุ่น CPU / GPU (ระบุแค่รุ่นเจน, VRAM หรือความเร็ว)
  หรือถ้าตอนนี้ยังหาแหล่งทางการไม่ได้
- สูตรสุ่มโจทย์ใน formula.pdf ใช้ต่อ: `target = min + (rec − min) × t`

ไม่ใช้ UserBenchmark

## 2. สูตรแปลง

| หมวด | แหล่ง | สูตร |
|---|---|---|
| CPU | PassMark CPU Mark | `100 × CPU Mark / 65,678` (Ryzen 9 9950X = 100) |
| GPU | PassMark G3D Mark | `100 × G3D Mark / 34,220` (RTX 4080 SUPER = 100) |
| RAM | ความจุจากชื่อรุ่น / Requirements | `100 × GB / 64` (ชุดใหญ่สุดในร้าน 64 GB = 100) |
| Storage | ความเร็วอ่านจาก spec sheet ผู้ผลิต | `100 × MB/s / ความเร็วของตัวเร็วสุดในร้าน` |

ทุกสูตรปัดเป็นจำนวนเต็ม (ปัดครึ่งขึ้น)

**กติกาฝั่งโปรแกรม**
- ถ้าระบุสองรุ่น (Intel **หรือ** AMD) ให้ใช้รุ่นที่คะแนนต่ำกว่า เพราะผู้พัฒนาบอกว่ารุ่นไหนก็พอ
- ถ้าระบุ "SSD Required" ให้ Storage = ความเร็วของ SATA SSD (550 MB/s) ถ้าไม่ระบุให้ Storage = 0
  - ความจุที่เกมต้องการ (≤180 GB) น้อยกว่าไดรฟ์ทุกตัวในร้าน จึงไม่ต้องคิด

**ใช้ PassMark G3D Mark แทน TechPowerUp ฝั่ง GPU** เพราะ TechPowerUp ไม่มีตารางรวมให้อ้าง
ส่วน G3D Mark เป็นของบริษัทเดียวกับ CPU Mark ใช้วิธีวัดเดียวกัน และมีครบทุกรุ่น

**ข้อจำกัดที่ต้องเขียนในเล่ม:** CPU Mark วัดงานหลายคอร์ ไม่ได้วัดเกม
ตัวอย่างคือ Ryzen 7 9800X3D ซึ่งแรงที่สุดในงานเกม แต่ได้คะแนนแค่ 61

## 3. ฝั่งชิ้นส่วน (ค่าใหม่ที่จะใส่ในโค้ด)

แหล่ง: PassMark ตารางรวม หน้า CPU ระบุว่า "Updated 14th of December 2026"

### CPU
| รุ่น | CPU Mark | ใหม่ | เดิม |
|---|---|---|---|
| Intel Celeron G6900 | 4,471 | 7 | 9 |
| Intel Pentium Gold G7400 | 6,700 | 10 | 14 |
| Intel Core i3-12100F | 13,948 | 21 | 21 |
| Intel Core i5-12400F | 19,510 | 30 | 32 |
| AMD Ryzen 5 7500F | 26,485 | 40 | 45 |
| AMD Ryzen 5 7600 | 26,961 | 41 | 52 |
| AMD Ryzen 7 9700X | 36,906 | 56 | 76 |
| Intel Core i5-14600KF | 38,188 | 58 | 72 |
| AMD Ryzen 7 9800X3D | 39,914 | 61 | 92 |
| AMD Ryzen 9 9950X | 65,678 | 100 | 97 |

### GPU
| รุ่น | G3D Mark | ใหม่ | เดิม |
|---|---|---|---|
| Intel Arc A380 | 6,348 | 19 | 20 |
| GeForce GTX 1650 | 7,860 | 23 | 13 |
| Radeon RX 6500 XT | 9,622 | 28 | 28 |
| Radeon RX 6600 | 15,027 | 44 | 38 |
| Intel Arc B580 | 16,097 | 47 | 48 |
| Radeon RX 7700 XT | 22,800 | 67 | 60 |
| GeForce RTX 5070 | 28,689 | 84 | 72 |
| GeForce RTX 5070 Ti | 32,338 | 95 | 80 |
| GeForce RTX 4080 SUPER | 34,220 | 100 | 96 |
| การ์ดจอออนบอร์ด Intel UHD 710 (Celeron G6900, Pentium G7400) | 1,044 | 3 | (ถือเป็น 0) |
| การ์ดจอออนบอร์ด AMD Radeon Graphics (Ryzen 7000/9000) | ⚠️ ยังไม่ได้หา | | |

### RAM
| ความจุ | ใหม่ | เดิม |
|---|---|---|
| 8 GB (DDR4) | 13 | 12 |
| 16 GB (DDR4 / DDR5) | 25 | 19 / 28 |
| 32 GB (DDR4 / DDR5) | 50 | 42 / 62 |
| 64 GB (DDR5) | 100 | 88 |

Requirements ไม่แยก DDR4 กับ DDR5 แรมความจุเท่ากันจึงได้คะแนนเท่ากัน
ความต่างระหว่าง DDR4 กับ DDR5 ไปอยู่ที่ Compatibility (ramType) แทน

### Storage
| รุ่น | MB/s | ใหม่ | เดิม |
|---|---|---|---|
| Seagate BarraCuda 2TB HDD | 150 | 1 | 12 |
| Toshiba P300 4TB HDD | 190 | 1 | 19 |
| Kingston A400 480GB SATA | 550 | 4 | 28 |
| Crucial BX500 1TB SATA | 560 | 4 | 43 |
| WD Black SN770 1TB NVMe Gen4 | 5,150 | 35 | 64 |
| Samsung 9100 PRO 2TB NVMe Gen5 | ⚠️ ในโค้ดใส่ 7,000 แต่ของจริงเป็น Gen5 ต้องเปิด spec sheet Samsung | 100 | 92 |

⚠️ ความเร็วในตารางนี้ต้องเปิด spec sheet ผู้ผลิตยืนยันทีละรุ่น

## 4. ฝั่งโปรแกรม: 5 ตัวที่เหลือ

| ในเกม → ของจริง | tier | CPU (รุ่นที่ต่ำกว่า → คะแนน) | GPU (รุ่นที่ต่ำกว่า → คะแนน) | RAM | Storage |
|---|---|---|---|---|---|
| Elderly Ring → ELDEN RING | min | i5-8400 9,235 → **14** (R3 3300X 12,577) | RX 580 8,780 → **26** (GTX 1060 3GB 9,858) | 12 GB → **19** | **0** |
| | rec | i7-8700K 13,553 → **21** (R5 3600X 18,108) | RX Vega 56 12,908 → **38** (GTX 1070 13,511) | 16 GB → **25** | **0** |
| UnknownPlayer's Peacegrounds → PUBG | min | FX-6300 4,236 → **6** (i5-4430 4,671) | R7 370 4,478 → **13** (GTX 960 6,152) | 8 GB → **13** | **0** |
| | rec | i5-6600K 6,311 → **10** (R5 1600 12,238) | RX 580 8,780 → **26** (GTX 1060 3GB 9,858) | 16 GB → **25** | **0** |
| Petty Theft Manual V → GTA V (Legacy) | min | Phenom 9850 1,723 → **3** (Q6600 1,850) | 9800 GT 438 → **1** (HD 4870 1,386) | 4 GB → **6** | **0** |
| | rec | i5-3470 4,654 → **7** (FX-8350 6,096) | GTX 660 4,042 → **12** (HD 7870 4,573) | 8 GB → **13** | **0** |
| VALORANT | min (30 fps) | i3-540 1,566 → **2** (Athlon 200GE 4,098) | R5 220 149 → **0** (HD 4000 ⚠️ หาไม่เจอ) | 4 GB → **6** | **0** |
| | rec (144 fps) | i5-9400F 9,462 → **14** (R5 2600X 13,855) | R7 370 4,478 → **13** (GTX 1050 Ti 6,368, Arc A310 5,462) | 4 GB → **6** | **0** |
| BARK → ARK: Survival Ascended | min | i7-6800K 10,691 → **16** (R5 2600X 13,855) | RX 5600 XT 13,365 → **39** (GTX 1080 15,610) | 16 GB → **25** | SSD → **4** |
| | rec | i5-10600K 14,236 → **22** (R5 3600X 18,108) | RX 6800 22,049 → **64** (RTX 3080 24,960) | 32 GB → **50** | SSD → **4** |

ในวงเล็บคือรุ่นอีกตัวที่ผู้พัฒนาระบุ (คะแนนสูงกว่า ไม่ได้ใช้)

หมายเหตุ:
- **VALORANT:** Riot แบ่ง 3 tier (30 / 60 / 144 fps) ร่างนี้ใช้ min = 30 fps กับ rec = 144 fps
  - เพราะ tier 60 fps ระบุ GPU เป็น GT 730 / R7 240 ซึ่งหาคะแนนใน PassMark ไม่เจอทั้งคู่
  - HD 4000 ก็หาไม่เจอ แต่ R5 220 ได้แค่ 0.4 คะแนน ถึง HD 4000 จะต่ำกว่าก็ยังปัดเป็น 0 เหมือนกัน
- **GTA V:** หน้า Steam เป็นรุ่น Legacy ยังหาความต้องการของรุ่น Enhanced ไม่เจอ
- **ARK:** Survival Evolved มีแค่ค่าขั้นต่ำ จึงเปลี่ยนไปอ้าง Survival Ascended (หน้า Steam ระบุว่าเป็น Early Access)
- **i7-6700 / i7-4790 / R3 3200G:** ไม่ได้ใช้แล้ว เพราะ Cyberpunk ถูกตัดออก

## 5. โปรแกรมที่ตัดออก (17 ตัว)

| ในเกม | เหตุผล |
|---|---|
| Macrohard 365, Boom / Doodle Meet, ManualCAD 2025, Titanium Browser | หาแหล่งทางการไม่ได้ หรือไม่ระบุรุ่น |
| Roblox, Ourcraft (Minecraft Bedrock), Gacha Bounce (Genshin) | ไม่ระบุรุ่น หรือรุ่น CPU / GPU มีแต่ในเว็บบุคคลที่สาม |
| Counter-Strike 2 | Steam มีแค่ค่าขั้นต่ำ และ GPU บอกแค่ "1 GB VRAM" |
| Steampunk 1877 (Cyberpunk 2077) | ตาราง Update 2.0 ฉบับเต็มยังหาไม่ได้ ตารางที่อ่านได้เป็นของ patch 1.63 |
| Base Myths (Apex Legends) | ค่าแนะนำฝั่ง CPU เขียนแค่ "Ryzen 5 CPU or Equivalent" |
| Adobo PhotoChop, Adobo Finale Noob, DaVinci Confuse, Mixer 3D | ระบุเป็นรุ่นเจน, VRAM หรือจำนวนคอร์ ไม่ระบุรุ่น |
| CBS Studio 1080p60, สตรีม 1440p60, Flinch Studio | OBS / VSeeFace ไม่ระบุสเปก |

ถ้าวันหลังหาแหล่งทางการที่ระบุรุ่นได้ ค่อยเพิ่มกลับเข้ามาด้วยกติกาเดียวกัน

## 6. แหล่งอ้างอิง (เข้าถึง 2026-12-14)

- PassMark CPU Mark: https://www.cpubenchmark.net/high_end_cpus.html , https://www.cpubenchmark.net/mid_range_cpus.html
  และหน้ารายรุ่น เช่น https://www.cpubenchmark.net/cpu.php?cpu=Intel+Core+i5-8400
- PassMark G3D Mark: https://www.videocardbenchmark.net/high_end_gpus.html ,
  https://www.videocardbenchmark.net/mid_range_gpus.html , https://www.videocardbenchmark.net/low_end_gpus.html
- ELDEN RING: https://store.steampowered.com/app/1245620/ELDEN_RING/
- PUBG: https://store.steampowered.com/app/578080/PUBG_BATTLEGROUNDS/
- GTA V (Legacy): https://store.steampowered.com/app/271590/Grand_Theft_Auto_V/
- VALORANT: https://support.riotgames.com/en-us/valorant/support-tools/minimum-recommended-pc-specs
- ARK: Survival Ascended: https://store.steampowered.com/app/2399830/ARK_Survival_Ascended/
- Spec sheet แรม / ไดรฟ์: ⚠️ ยังไม่ได้รวบรวม URL ผู้ผลิตทีละรุ่น
