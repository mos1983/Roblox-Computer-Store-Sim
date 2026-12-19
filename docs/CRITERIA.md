# เกณฑ์อ้างอิงคะแนน (ฉบับที่ 5 ตรงกับโค้ดแล้ว)

> **ตัวเลขและสูตรในไฟล์นี้อยู่ในโค้ดแล้ว** (อนุมัติสูตร 2026-12-15) ถ้าแก้ค่าใดในโค้ดต้องแก้ไฟล์นี้ด้วย
> ฉบับที่ 5 (2026-12-16): เปลี่ยนรายการ CPU / GPU ใหม่ทั้งชุด GPU ที่ได้ 100 คะแนนเปลี่ยนเป็น RTX 5070 Ti
> คะแนน GPU ที่เกมต้องการจึงคำนวณใหม่ทั้งหมด และเพิ่มกติกาความเข้ากันได้ (ข้อ 2.9)
> คอลัมน์ "เดิม" คือค่าก่อนเปลี่ยน เก็บไว้เทียบเฉยๆ
> เข้าถึงแหล่งข้อมูล 2026-12-14 ถึง 2026-12-15 (PassMark ระบุว่าอัปเดต 14 ธ.ค. 2026 และตัวเลขขยับทุกวัน
> ในเล่มต้องยึดวันที่เข้าถึงวันเดียว)

สถานะของตัวเลขในไฟล์นี้:

| เครื่องหมาย | ความหมาย |
|---|---|
| ✅ | เปิดอ่านจากหน้าเว็บหรือเอกสารต้นทางโดยตรง |
| 🔎 | เห็นจากผลค้นหาเท่านั้น ต้องเปิดเอกสารจริงก่อนใส่ในเล่ม |
| 📐 | กติกาที่เราออกแบบเอง ไม่มีแหล่งภายนอก ต้องเขียนในเล่มว่าเป็นกติกาออกแบบ |
| ❌ | ยังไม่มีแหล่ง |

## 1. ข้อตกลง

- ข้อมูลทุกตัวและสูตรทุกสูตรต้องมีที่มา ห้ามอนุมานเอง
- ใช้ System Requirements ทางการตามจริง ไม่เลือก tier สูงขึ้นเพื่อให้ยาก
- ตัดโปรแกรมที่ผู้พัฒนาไม่ระบุรุ่น CPU / GPU หรือหาแหล่งทางการไม่ได้
- เปลี่ยนรุ่นชิ้นส่วนในเกมได้ตามความจำเป็น
- ไม่ใช้ UserBenchmark

## 2. สูตรและที่มาของสูตร

### 2.1 คะแนนชิ้นส่วน

`คะแนน = 100 × ผลวัดของรุ่นนั้น / ผลวัดของรุ่นที่สูงสุดในร้าน` (ปัดเป็นจำนวนเต็ม ปัดครึ่งขึ้น)

- ✅ หลักการหารด้วยเครื่องอ้างอิง: SPEC CPU 2017 ก็คิดคะแนนเป็นอัตราส่วนเทียบกับ reference machine ([SPEC](https://www.spec.org/cpu2017/Docs/overview.html))
- 📐 การเลือกให้ตัวสูงสุดในร้าน = 100 เป็นของเรา ถ้าเพิ่มรุ่นที่แรงกว่าต้องคำนวณใหม่ทั้งหมวด

| หมวด | ผลวัดที่ใช้ | 100 คะแนน = |
|---|---|---|
| CPU | PassMark CPU Mark | Ryzen 9 9950X 65,679 |
| GPU | PassMark G3D Mark | RTX 5070 Ti 32,339 |
| RAM | PassMark Memory Threaded (MB/s) | Corsair CMK64GX5M4B5600C36 71,399 |
| Storage | PassMark Disk Mark | Samsung 9100 PRO 2TB 83,682 |

### 2.2 แรม: แยกความจุกับความเร็วออกจากกัน

ร่างที่ 2 ให้ DDR4 กับ DDR5 ที่ความจุเท่ากันได้คะแนนเท่ากัน **ข้อนั้นไม่มีแหล่งรองรับและยกเลิกแล้ว**

1. **ความจุ (GB) = ผ่าน / ไม่ผ่าน** เทียบกับ Requirements ตรงๆ หน่วยเดียวกัน ไม่ต้องแปลงเป็นคะแนน
2. **ความเร็ว = คะแนนจากผลวัดจริง** DDR4 กับ DDR5 จึงต่างกันตามที่วัดได้

✅ ที่มา: [หมายเหตุของ PassMark](https://www.memorybenchmark.net/graph_notes.html) แยกปริมาณแรมออกจากความเร็ว
บอกว่าความเร็วมีความหมายเมื่อแรมพอแล้ว และให้ถือว่าแรมที่ต่างกันไม่ถึง 10% เร็วพอๆ กัน

เลือกค่า Threaded แทน Read Uncached เพราะ Read Uncached ของแรมรุ่นเดียวกันต่างกันเกือบ 2 เท่าระหว่างเครื่อง AMD กับ Intel
(Trident Z5: 37,141 กับ 20,208) ส่วน Threaded ต่างกันน้อยกว่า (65,252 กับ 77,972)

❌ ยังไม่เจอเอกสารของ PassMark ที่อธิบายวิธีวัด Memory Threaded

### 2.3 ไดรฟ์: ชนิดกับความจุเป็นเงื่อนไข ความเร็วเป็นคะแนน

1. **ความจุว่าง และ "SSD required" = ผ่าน / ไม่ผ่าน** ตาม Requirements
2. **ความเร็ว = Disk Mark** ซึ่งเฉลี่ยจากการอ่านต่อเนื่อง เขียนต่อเนื่อง และสุ่ม ✅ ([วิธีวัด](https://www.harddrivebenchmark.net/hdd_test_info.html))
3. 📐 **ตัดรุ่นที่ผลวัดเกินสเปกสูงสุดของผู้ผลิต** เพราะจานหมุนอ่านเร็วกว่าขีดจำกัดของตัวเองไม่ได้
   ค่าเฉลี่ยนั้นจึงน่าจะปนอย่างอื่น เช่น แคช (สาเหตุนี้เป็นข้อสันนิษฐานของเรา ยังไม่ได้พิสูจน์)

### 2.4 การสร้างโจทย์ลูกค้า

1. สุ่มเกม 1 เกม แล้วสุ่มระดับ **Minimum หรือ Recommended** (โอกาสเท่ากันทุกระดับความยาก)
   `targetSpec` คือสเปกทางการของระดับนั้นทั้งชุด ทุกหมวดใช้ระดับเดียวกัน
   - เลิกใช้ `target = min + (rec − min) × t` ที่ t เป็นทศนิยม เพราะค่ากลางๆ ไม่มีผู้พัฒนาคนไหนระบุ
2. 📐 ถ้าผู้พัฒนาระบุหลายรุ่น (Intel **หรือ** AMD) ใช้รุ่นที่คะแนนต่ำสุด เพราะผู้พัฒนาบอกว่ารุ่นไหนก็พอ
3. ชิ้นส่วนผ่านเมื่อ `คะแนน ≥ target` เพราะ Requirements คือค่าที่ต้องถึง ไม่ใช่ค่าที่ต้องใกล้
4. การ์ดจอออนบอร์ดใช้ผลวัดจริงของมัน เครื่องที่ซีพียูมีการ์ดจอในตัวจึงส่งได้โดยไม่ใส่การ์ดจอแยก
5. 📐 ความยากมาจากข้อมูลที่ลูกค้าบอกกับความกว้างของงบ ไม่ใช่จากตัวเลขสเปก

| ระดับ | ลูกค้าบอกอะไร | งบสูงสุด |
|---|---|---|
| Easy | ชื่อรุ่น CPU / GPU, ความจุแรมและไดรฟ์ | ชุดที่ถูกที่สุด × 1.30 |
| Normal | ชื่อเกม + ระดับ (minimum / recommended) | × 1.20 |
| Hard | คำใบ้ของเกม + ระดับ | × 1.10 |

งบต่ำสุด = ชุดที่ถูกที่สุด × 1.00 ทั้งสองค่าปัดขึ้นเป็นหลักร้อย งบจึงซื้อชุดที่ตอบได้ไหวเสมอ
"ชุดที่ถูกที่สุด" คือชุดที่ผ่านเงื่อนไขทุกข้อและประกอบเข้ากันได้จริง หาโดย `CatalogInspector.findReferenceBuild`

### 2.5 FitScore: เครื่องแรงพอไหม

`Fit = 100 / (0.85 / S_gpu + 0.15 / S_cpu)` โดย `S = min(1, คะแนนชิ้นส่วน / target)` (target = 0 ให้ S = 1)
แรมหรือไดรฟ์ไม่ผ่านเงื่อนไขข้อ 2.2 / 2.3 หรือเครื่องไม่มีภาพ = 0

- ✅ น้ำหนัก 0.85 / 0.15 และ weighted harmonic mean มาจาก [3DMark Time Spy ของ UL](https://support.benchmarks.ul.com/support/solutions/articles/44002136143-how-is-the-3dmark-time-spy-score-calculated)
  UL ให้เหตุผลว่าค่าเฉลี่ยแบบนี้สะท้อนเครื่องที่ติดคอขวดได้
- 📐 UL ใช้สูตรนี้กับคะแนน 3DMark ไม่ใช่ PassMark และไม่ได้ใช้กับอัตราส่วนเทียบ target
  การเอามาใช้แบบนี้เป็นการดัดแปลงของเรา ต้องเขียนในเล่มให้ชัด
- 📐 ตัด S ที่ 1: แรงเกินความต้องการไม่ได้คะแนนเพิ่ม
- 📐 แรมหรือไดรฟ์ไม่ผ่าน = 0 ทั้งก้อน เพราะผู้พัฒนาระบุเป็นค่าขั้นต่ำที่ต้องมี

ตัวอย่าง ARK Recommended (CPU 22, GPU 68, แรม 32 GB, SSD 180 GB):

| เครื่อง | Fit |
|---|---|
| i5-14400 + RX 9070 | 100 |
| i3-12100F + RX 7600 | 77.49 |
| Ryzen 9 9950X ใช้ออนบอร์ด | 8.54 |
| i5-14400 + RX 9070 แต่แรม 16 GB | 0 |

### 2.6 BudgetScore: อยู่ในงบไหม 📐

- ไม่เกิน `budgetMax` = 100 (ถูกกว่างบไม่ได้โบนัส งบที่เหลือคืนลูกค้า)
- เกินแล้วลดเป็นเส้นตรงจนเหลือ 0 ที่ `budgetMax × 1.10` เช่น เกิน 5% ได้ 50
- เกินเพดานนี้ก็ยังส่งได้ (2026-12-17 ยกเลิกแผนห้ามส่ง) ส่วนที่เกินเป็นต้นทุนของร้านเอง ดูข้อ 2.10

### 2.7 คะแนนรวม 📐

`รวม = Fit × 0.625 + Budget × 0.375` เช่น Fit 77.49 และอยู่ในงบ = 85.93

- ตัด BalanceScore (20%) ออก เพราะไม่มีแหล่งของเกณฑ์ "CPU กับ GPU สมดุลกัน" และ Fit แบบฮาร์มอนิกหักคะแนนคอขวดอยู่แล้ว
- ส่วนที่เหลือคงสัดส่วนเดิม 50 : 30 → 50/80 = 0.625 และ 30/80 = 0.375
- สัดส่วน 50 : 30 เองยังไม่มีแหล่ง (ข้อ 6)

### 2.8 เกรด 📐

ปัดคะแนนรวมเป็นจำนวนเต็มก่อนแล้วเทียบ: A ≥ 90 / B ≥ 80 / C ≥ 70 / D ≥ 60 / F ต่ำกว่า 60 (`ScoreConfig.GRADES`)

- เส้นตัดตั้งเอง ยังไม่มีแหล่งอ้างอิง
- ผลที่ตามมา: เครื่องที่อยู่ในงบแต่ Fit = 0 ได้ 37.5 = F เสมอ / เครื่องตรงโจทย์แต่เกินงบถึงเพดานได้ 62.5 = D

### 2.9 ความเข้ากันได้ (`src/shared/CompatibilityRules.luau`)

| กติกา | แบบ |
|---|---|
| ซ็อกเก็ต CPU = ซ็อกเก็ตเมนบอร์ด | ใส่ไม่ได้ |
| วัตต์ CPU ≤ ที่ผู้ผลิตบอร์ดระบุ (`maxCpuWatt`) | ใส่ไม่ได้ |
| ชนิดแรมตรงกับเมนบอร์ด / จำนวนแถว ≤ สล็อต / ความจุ ≤ ที่บอร์ดรับได้ | ใส่ไม่ได้ |
| ขนาดเมนบอร์ดอยู่ในขนาดที่เคสรองรับ | ใส่ไม่ได้ |
| ความยาวการ์ดจอ ≤ ที่เคสรับได้ | ใส่ไม่ได้ |
| ไดรฟ์ NVMe ต้องใช้บอร์ดที่มีช่อง M.2 | ใส่ไม่ได้ |
| วัตต์ PSU ≥ ค่ามากกว่าระหว่าง (กำลังไฟรวม × 1.2) กับ (PSU ที่ผู้ผลิตการ์ดจอแนะนำ) | ใส่ได้ แต่ส่งเครื่องไม่ได้ |

- 📐 การแบ่งว่า "ใส่ไม่ได้" กับ "ส่งไม่ได้" เป็นกติกาของเรา อิงจากของจริงที่ PSU เล็กเกินก็ยังเสียบได้
- กำลังไฟ CPU: Intel ใช้ Maximum Turbo Power, AMD ใช้ Default TDP ซึ่งนิยามไม่เหมือนกัน ต้องเขียนเป็นข้อจำกัดในเล่ม
- `maxCpuWatt` มีแค่ A620M-K = 120W ✅ ([ASUS](https://www.asus.com/motherboards-components/motherboards/prime/prime-a620m-k/techspec/)) จึงใส่ Ryzen 9 9950X (170W) ไม่ได้
  บอร์ดอื่นยังไม่พบเพดานที่ผู้ผลิตระบุ เว้นว่างไว้ = ไม่ตรวจ

### 2.10 เงินของร้าน (`src/shared/EconomyRules.luau`, ค่าอยู่ใน `EconomyConfig.luau`)

กำไรต่อเครื่อง = เงินที่ลูกค้าจ่าย − ต้นทุนชิ้นส่วน

| รายการ | สูตร | สถานะ |
|---|---|---|
| ต้นทุนชิ้นส่วน | ราคาในแคตตาล็อก × 0.90 ปัดเป็นจำนวนเต็ม | ✅ / 📐 อัตรากำไรขั้นต้นของ Advice 10.32% (6 เดือนแรก 2025, [SET](https://lssmedia.setlink.set.or.th/2025/6M/ADVICE-6M68-ListedCompanySnapshot-EN.html)) ปัดเป็น 10% และใช้เท่ากันทุกหมวด |
| ลูกค้าจ่าย เมื่อ Fit = 100 | `budgetMax` | 📐 |
| ลูกค้าจ่าย เมื่อ 0 < Fit < 100 | `budgetMax × Fit/100 × 0.75` (หัก 25%) | 📐 |
| Fit = 0 | ลูกค้าไม่รับเครื่อง ไม่จ่าย ชิ้นส่วนกลับเข้าคลังครบ ไม่นับเป็นความคืบหน้าของเควส | 📐 |
| ขายของคืนผู้จำหน่าย | ต้นทุน × 0.80 ปัดเป็นจำนวนเต็ม | 📐 |
| เริ่มเกม | เงิน 11,000 คลังว่าง | 📐 |
| ลูกค้าคนแรก | ระดับ Easy เสมอ (`RequestConfig.FIRST_CUSTOMER_DIFFICULTY`) คนต่อไปสุ่มตามปกติ | 📐 |

- ตัวอย่าง: งบสูงสุด 10,000 เครื่อง Fit 80 ลูกค้าจ่าย 10,000 × 0.80 × 0.75 = 6,000
- ทำไมหัก 25%: ถ้าหักน้อยกว่า 21% จะมีเครื่องต่ำกว่าสเปกที่ได้กำไรมากกว่าเครื่องที่ตรงโจทย์ (ตารางใน docs/STOCK_PLAN.md ข้อ 4)
  DevTest ข้อ 10 ตรวจให้ทุกครั้ง ตอนนี้เครื่องที่ตรงโจทย์ได้กำไรมากกว่าอย่างน้อย 1,567 บาท
- โจทย์ที่สุ่มให้ลูกค้าต้องทำไหว: ต้นทุนของที่ยังขาดของชุดที่ถูกที่สุด (หักของในคลังแล้ว) ไม่เกินเงินสด 📐
  ถ้าทำไม่ไหวสักโจทย์ ใช้โจทย์ที่ขาดเงินน้อยที่สุด
- เงิน 11,000 ทำไหวแค่ VALORANT (ต้นทุน 10,233) ลูกค้าคนแรกจึงเป็น VALORANT เสมอ และเหลือเงินเผื่อผิด 767

## 3. ฝั่งชิ้นส่วน

### CPU ✅ ([ตาราง Intel](https://www.cpubenchmark.net/cpu-list/) / [ตาราง AMD](https://www.cpubenchmark.net/cpu-list/amd))
| รุ่น | ซ็อกเก็ต | CPU Mark | คะแนน | USD | บาทในเกม | วัตต์ |
|---|---|---|---|---|---|---|
| Intel 300 | LGA1700 | 7,231 | 11 | 109.99 | 3,740 | 46 |
| Intel Core i3-12100F | LGA1700 | 13,948 | 21 | 145.99 | 4,960 | 89 🔎 |
| AMD Ryzen 5 5600 | AM4 | 21,490 | 33 | 123.56 | 4,200 | 65 |
| Intel Core i5-14400 | LGA1700 | 24,899 | 38 | 169.97 | 5,770 | 148 |
| AMD Ryzen 5 7500F | AM5 | 26,487 | 40 | 114.21 | 3,880 | 65 |
| AMD Ryzen 5 7600 | AM5 | 26,961 | 41 | 310.73 | 10,560 | 65 |
| AMD Ryzen 7 5800X3D | AM4 | 28,294 | 43 | 369.99 | 12,570 | 105 |
| AMD Ryzen 7 7800X3D | AM5 | 34,283 | 52 | 339.00 | 11,520 | 120 |
| Intel Core i5-14600KF | LGA1700 | 38,188 | 58 | 229.63 | 7,800 | 181 |
| Intel Core i7-14700F | LGA1700 | 41,239 | 63 | 304.99 | 10,360 | 219 |
| Intel Core i9-14900F | LGA1700 | 46,412 | 71 | 544.00 | 18,480 | 219 |
| AMD Ryzen 9 9950X | AM5 | 65,679 | 100 | 489.00 | 16,610 | 170 |

- ราคา: Pangoly (ร้านในสหรัฐฯ) วันที่ 3 ธ.ค. 2026 × 33.973 บาท ([อัตราอ้างอิง ธปท.](https://app.bot.or.th/BTWS_STAT/statistics/BOTWEBSTAT.aspx?reportID=123&language=eng) วันเดียวกัน 🔎) ปัดเป็นหลักสิบ
- i3-12100F 89W ยังไม่ได้เปิดหน้า Intel ยืนยัน
- [i7-14700F](https://www.intel.com/content/www/us/en/products/sku/236854/intel-core-i7-processor-14700f-33m-cache-up-to-5-40-ghz/specifications.html) / [i5-14400](https://www.intel.com/content/www/us/en/products/sku/236788/intel-core-i5-processor-14400-20m-cache-up-to-4-70-ghz/specifications.html) / [5800X3D](https://www.amd.com/en/products/processors/desktops/ryzen/5000-series/amd-ryzen-7-5800x3d.html) / [7800X3D](https://www.amd.com/en/products/processors/desktops/ryzen/7000-series/amd-ryzen-7-7800x3d.html) 🔎 ที่เหลือดู docs/parts-list.txt
CPU Mark เป็นค่าเฉลี่ยของการทดสอบ 8 แบบ ([วิธีวัด](https://www.cpubenchmark.net/cpu_test_info.html)) ไม่ได้วัดเกม
**ข้อจำกัดที่ต้องเขียนในเล่ม:** Ryzen 7 7800X3D และ 5800X3D เป็น CPU สำหรับเกม แต่ได้แค่ 52 และ 43

### GPU ✅ ([ตารางรวม](https://www.videocardbenchmark.net/gpu_list.php))
| รุ่น | G3D Mark | คะแนน | USD | บาทในเกม | วัตต์ | ยาว (มม.) | PSU ที่แนะนำ | สเปกอ้างอิงจาก 🔎 |
|---|---|---|---|---|---|---|---|---|
| Intel Arc A380 | 6,348 | 20 | 189.99 | 6,450 | 75 | 190 ❌ | 500 | [ASRock Challenger ITX](https://www.pccasegear.com/products/74315/asrock-intel-arc-a380-challenger-oc-gddr6-6gb) |
| GeForce RTX 3050 6GB | 10,739 | 33 | 278.88 | 9,470 | 70 | 189 | 300 | [MSI VENTUS 2X](https://www.msi.com/Graphics-Card/GeForce-RTX-3050-VENTUS-2X-6G-OC/Specification) |
| GeForce GTX 1660 | 11,612 | 36 | 199.00 | 6,760 | 120 | 216 | 450 | [ZOTAC Twin Fan](https://www.zotac.com/download/mediadrivers/External/GraphicsCard/1660/Brochure/ZT-T16600M-10M-brochure.pdf) |
| Radeon RX 7600 | 16,431 | 51 | 455.68 | 15,480 | 165 | 240 | 550 | [AMD](https://www.amd.com/en/products/graphics/desktops/radeon/7000-series/amd-radeon-rx-7600.html) / [Sapphire PULSE](https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-7600-8g-gddr6) |
| GeForce RTX 3060 12GB | 16,692 | 52 | 480.99 | 16,340 | 170 | 235 | 550 | [MSI VENTUS 2X](https://www.msi.com/Graphics-Card/GeForce-RTX-3060-VENTUS-2X-12G-OC/Specification) |
| Radeon RX 9060 XT 16GB | 20,150 | 62 | 796.57 | 27,060 | 160 | 240 | 450 | [AMD](https://www.amd.com/en/products/graphics/desktops/radeon/9000-series/amd-radeon-rx-9060xt.html) / [Sapphire PULSE](https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-9060-xt-16g-gddr6) |
| GeForce RTX 5060 | 20,569 | 64 | 516.66 | 17,550 | 145 | 197 | 550 | [NVIDIA](https://www.nvidia.com/en-us/geforce/graphics-cards/50-series/rtx-5060-family/) / [MSI VENTUS 2X](https://www.msi.com/Graphics-Card/GeForce-RTX-5060-8G-VENTUS-2X-OC/Specification) |
| Radeon RX 9070 | 25,382 | 78 | 860.56 | 29,240 | 220 | 280 | 650 | [Sapphire PULSE](https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-9070-16g-gddr6) |
| Radeon RX 9070 XT | 26,933 | 83 | 1,067.24 | 36,260 | 304 | 320 | 750 | [Sapphire PULSE](https://www.sapphiretech.com/en/consumer/pulse-radeon-rx-9070-xt-16g-gddr6) |
| GeForce RTX 5070 Ti | 32,339 | 100 | 1,463.97 | 49,740 | 300 | 303 | 750 | [MSI VENTUS 3X](https://www.msi.com/Graphics-Card/GeForce-RTX-5070-Ti-16G-VENTUS-3X-OC/Specification) |
| ออนบอร์ด Intel UHD 710 (Intel 300) | 1,044 | 3 | | | | | | |
| ออนบอร์ด Intel UHD 730 (i5-14400) | 1,545 | 5 | | | | | | |
| ออนบอร์ด Ryzen 5 7600 | 1,662 | 5 | | | | | | |
| ออนบอร์ด Ryzen 7 7800X3D | 1,758 | 5 | | | | | | |
| ออนบอร์ด Ryzen 9 9950X | 1,770 | 5 | | | | | | |

- ความยาวการ์ดต่างกันตามยี่ห้อ ค่านี้คือรุ่นย่อยที่อ้างอิงเท่านั้น (A380 ยาว 190 เป็นค่าเดิมในเกม ยังไม่มีแหล่ง)
- ราคาคิดแบบเดียวกับ CPU ราคาเป็นค่าเฉลี่ยทุกยี่ห้อ จึงไม่ใช่ราคาของรุ่นย่อยในคอลัมน์ขวา
### RAM ✅ ([DDR4](https://www.memorybenchmark.net/threaded_ddr4.html) / [DDR5](https://www.memorybenchmark.net/threaded_ddr5.html) PassMark วัดและแสดงผลรายรุ่นของโมดูล)
| ชุดในร้าน | รุ่นใน PassMark | Threaded MB/s | จำนวนผล | ใหม่ | เดิม |
|---|---|---|---|---|---|
| FURY Beast DDR4 8GB (2x4) 3200 | KF3200C16D4/4GX | 39,407 | **25** | 55 | 12 |
| FURY Beast DDR4 16GB (2x8) 3200 | KF3200C16D4/8GX | 39,824 | 11,256 | 56 | 19 |
| Ripjaws V DDR4 32GB (2x16) 3600 | F4-3600C18-16GVK | 43,593 | 2,744 | 61 | 42 |
| **เปลี่ยนรุ่น:** Kingston FURY Beast DDR5 16GB (2x8) 5600 | KF556C40-8 | 63,318 | 763 | 89 | 28 |
| Trident Z5 DDR5 32GB (2x16) 6000 | F5-6000J3636F16G | 68,647 | 13,512 | 96 | 62 |
| **เปลี่ยนรุ่น:** Corsair Vengeance DDR5 64GB (4x16) **5600** | CMK64GX5M4B5600C36 | 71,399 | **41** | 100 | 88 |

- Corsair DDR5 16GB (2x8) 5600 และ 64GB (4x16) 6000 ของเดิมหาผลวัดที่ตรงรุ่นไม่เจอ จึงเปลี่ยนรุ่น
- แรมคู่ที่ต่างกันไม่ถึง 10% ให้ถือว่าเร็วพอๆ กัน ตามหมายเหตุของ PassMark
- จำนวนผลที่เป็นตัวหนามีน้อย และตัวที่ได้ 100 คะแนนมีแค่ 41 ผล ต้องเขียนเป็นข้อจำกัด

### Storage (ผลวัด ✅ [ตารางรวม](https://www.harddrivebenchmark.net/hdd-mega-page.html))
| รุ่น | Disk Mark | จำนวนผล | อ่านจริง MB/s | สเปกผู้ผลิต MB/s | ใหม่ | เดิม |
|---|---|---|---|---|---|---|
| **เปลี่ยนรุ่น:** Seagate BarraCuda 2TB (ST2000DM006) | 1,351 | 262 | 201 | 210 ✅ | 2 | 12 |
| Crucial BX500 1TB | 2,911 | 2,741 | 477 | 540 🔎 | 3 | 43 |
| Kingston A400 480GB | 3,264 | 11,870 | 468 | 500 🔎 | 4 | 28 |
| WD Black SN770 1TB | 35,421 | 11,606 | 4,349 | 5,150 🔎 | 42 | 64 |
| Samsung 9100 PRO 2TB | 83,682 | 7,090 | 12,122 | 14,700 ✅ | 100 | 92 |
| **เอาออกแล้ว:** Toshiba P300 4TB (HDWD240) | 1,141 | **5** | 183 | ไม่เปิดเผย ✅ | – | 19 |

รุ่น HDD ที่ตรวจแล้วไม่เลือก:

| รุ่น | เหตุผล |
|---|---|
| Seagate 2TB ST2000DM008 (882 ผล) | อ่านได้ 364 แต่สเปกสูงสุด 220 |
| Seagate 4TB ST4000DM004 (186 ผล) | อ่านได้ 455 แต่สเปกสูงสุด 190 |
| Seagate 1TB ST1000DM010 (2,490 ผล) | อ่านได้ 214 เกินสเปก 210 อยู่ 2% ถ้าอยากมี HDD สองตัว ตัวนี้ใกล้เคียงที่สุด |
| Toshiba 2TB HDWD120 (77 ผล) | Toshiba ไม่เปิดเผยความเร็ว จึงตรวจด้วยกติกาข้อ 2.3 ไม่ได้ |

**ข้อมูลเดิมในโค้ดที่ผิดจากสเปกผู้ผลิต (แก้แล้ว)**
- Toshiba P300 4TB ในโค้ดเขียน 7200RPM แต่ [เอกสาร Toshiba](https://www.toshiba-storage.com/wp/wp-content/uploads/2025/05/TOSH_16421_P300_GB_15_04.pdf) ระบุ 5,400 rpm ✅
- Samsung 9100 PRO ในโค้ดใส่ 7,000 MB/s แต่ [datasheet](https://download.semiconductor.samsung.com/resources/data-sheet/Samsung_NVMe_SSD_9100_PRO_Datasheet_Rev.2.0.pdf) ระบุ 14,700 MB/s (รุ่น 2TB) ✅

### Case ✅ (ATX Mid Tower 5 รุ่น เข้าถึง 2026-12-19)
| รุ่น | ลึก×กว้าง×สูง (มม.) | การ์ดจอยาวสุด | PSU ยาวสุด | พัดลม 120 มม. สูงสุด | ราคาเฉลี่ย USD | บาทในเกม |
|---|---|---|---|---|---|---|
| [Montech AIR 903 BASE](https://www.montechpc.com/air-903-base) | 478×230×493 | 400 | 240 | 9 | [65](https://pangoly.com/en/price-history/montech-air-903-base) | 2,210 |
| [NZXT H5 Flow (2024)](https://support.nzxt.com/hc/en-us/articles/40225168535451-H5-Flow-2024-Specs) | 430×225×465 | 410 | 200 | 8 | [88](https://pangoly.com/en/price-history/nzxt-h5-flow-2024) | 2,990 |
| [Corsair 4000D Airflow](https://www.corsair.com/us/en/p/pc-cases/cc-9011200-ww/4000d-airflow-tempered-glass-mid-tower-atx-case-black-cc-9011200-ww) | 453×230×466 | 360 | 220 | 6 | [99](https://pangoly.com/en/price-history/corsair-4000d-airflow) | 3,360 |
| [Lian Li LANCOOL 216](https://lian-li.com/product/lancool-216/) | 481×235×492 | 392 | 220 | 10 | [114](https://pangoly.com/en/price-history/lian-li-lancool-216rw) | 3,870 |
| [Fractal Design North](https://www.fractal-design.com/products/cases/north-series/north/north-charcoal-black/) | 447×215×469 | 355 | 255 | 8 | [148](https://pangoly.com/en/price-history/fractal-design-north) | 5,030 |

- LANCOOL 216 ใช้ราคารุ่น 216RW (ขาว ARGB) ให้ตรงกับโมเดลสีขาวในเกม เพราะสีขาวไม่มีรุ่นไม่มีไฟ (เดิมอ้างรุ่นดำ 216X เฉลี่ย $102 = 3,470)
- 4000D รับ PSU 220 มม. เมื่อถอดกล่องไดรฟ์ออก ถ้ามีกล่องไดรฟ์รับได้ 180 มม. ([Newegg](https://www.newegg.com/p/N82E16811139157))
- ราคาใช้ค่าเฉลี่ยตลอดช่วงที่ Pangoly เก็บ × 33.973 (อัตราเดียวกับ CPU / GPU) ปัดเป็นหลักสิบ ไม่ใช้ราคารายวันเหมือน CPU / GPU เพราะราคาเคสแกว่งมาก
- เอา Tsunami Halo M1 ออกเพราะหาแหล่งอ้างอิงไม่พบ / เอา NR200P ออกเพราะ [Cooler Master](https://www.coolermaster.com/en-global/products/masterbox-nr200p.html) รองรับแค่ PSU แบบ SFX ส่วน PSU ในเกมเป็น ATX ทั้งหมด / เอา LANCOOL III ออกเพราะไม่มีราคาใหม่ตั้งแต่ ส.ค. 2025
- ผลที่ตามมา: บอร์ดทุกขนาดและการ์ดจอทุกใบ (ยาวสุด 320 มม.) ใส่ได้ทุกเคส กติกาเคสในข้อ 2.9 ยังทำงานแต่ไม่มีคู่ไหนในร้านที่ติด

## 4. ฝั่งโปรแกรม: 6 ตัว ✅

ตัวหนาคือคะแนนที่ใช้ ในวงเล็บคือรุ่นอื่นที่ผู้พัฒนาระบุ (คะแนนสูงกว่า จึงไม่ได้ใช้)

| ในเกม → ของจริง | tier | CPU | GPU | แรม | ไดรฟ์ |
|---|---|---|---|---|---|
| Elderly Ring → [ELDEN RING](https://store.steampowered.com/app/1245620/) | min | i5-8400 9,235 → **14** (R3 3300X) | RX 580 8,780 → **27** (GTX 1060 3GB) | 12 GB | 60 GB |
| | rec | i7-8700K 13,553 → **21** (R5 3600X) | RX Vega 56 12,908 → **40** (GTX 1070) | 16 GB | 60 GB |
| UnknownPlayer's Peacegrounds → [PUBG](https://store.steampowered.com/app/578080/) | min | FX-6300 4,236 → **6** (i5-4430) | R7 370 4,478 → **14** (GTX 960) | 8 GB | 40 GB |
| | rec | i5-6600K 6,311 → **10** (R5 1600) | RX 580 8,780 → **27** (GTX 1060 3GB) | 16 GB | 50 GB |
| Petty Theft Manual V → [GTA V Enhanced](https://store.steampowered.com/app/3240220/) | min | FX-9590 6,836 → **10** (i7-4770) | GTX 1630 4,966 → **15** (RX 6400) | 8 GB | SSD 105 GB |
| | rec | i5-9600K 10,654 → **16** (R5 3600) | RTX 3060 8GB 15,260 → **47** (RX 6600 XT) | 16 GB | SSD 105 GB |
| VALORANT → [VALORANT](https://support.riotgames.com/en-us/valorant/support-tools/minimum-recommended-pc-specs) | min | i3-540 1,566 → **2** (Athlon 200GE) | R5 220 149 → **0** (HD 4000) | 4 GB | ไม่ได้ใช้ |
| | rec | i3-4150 3,390 → **5** (R3 1200) | GT 730 819 → **3** (R7 240) | 4 GB | ไม่ได้ใช้ |
| BARK → [ARK: Survival Ascended](https://store.steampowered.com/app/2399830/) | min | i7-6800K 10,691 → **16** (R5 2600X) | RX 5600 XT 13,365 → **41** (GTX 1080) | 16 GB | SSD 180 GB |
| | rec | i5-10600K 14,236 → **22** (R5 3600X) | RX 6800 22,048 → **68** (RTX 3080) | 32 GB | SSD 180 GB |
| Steampunk 1877 → [Cyberpunk 2077](https://www.cyberpunk.net/en/news/48271/update-to-pc-system-requirements) | min | i7-6700 8,033 → **12** (R5 1600) | Arc A380 6,348 → **20** (RX 580, GTX 1060) | 12 GB | SSD 70 GB |
| | rec | i7-12700 29,724 → **45** (R7 7800X3D) | Arc A770 13,389 → **41** (RX 5700 XT, RTX 2060 SUPER) | 16 GB | SSD 70 GB |

หมายเหตุการเลือกแหล่ง:
- **Cyberpunk 2077 กลับเข้ามา** เพราะเจอตารางทางการที่ระบุรุ่นครบ
- **GTA V เปลี่ยนจาก Legacy เป็น Enhanced** ซึ่งเป็นตารางของรุ่นปัจจุบันและระบุ SSD ชัดเจน
- **VALORANT ใช้ชื่อ Min / Rec ตามที่ Riot เรียก** ไม่ใช้ tier 144 fps จึงเอา "(1080p 144fps)" ออกจากชื่อในเกมแล้ว
- **ชื่อในเกมเอาความละเอียดออกแล้ว:** Steampunk 1877 "(1440p Ultra)" และ Petty Theft Manual V "(1080p High)"
  เพราะค่าที่ใช้คือ Min / Rec ที่ไม่ได้ระบุความละเอียดนั้น

- **BARK เอาคำว่าม็อดออกจากชื่อ** เพราะสเปกทางการเป็นของเกมเปล่า ไม่รวมม็อด

### ชุดที่ถูกที่สุดของแต่ละโจทย์
คำนวณด้วยโค้ดจริงใน Studio จากราคาปัจจุบัน (ราคายังไม่มีแหล่ง ตัวเลขจะเปลี่ยนเมื่อจดราคาจริง)

| เกม | ระดับ | CPU | GPU | แรม | ราคา |
|---|---|---|---|---|---|
| VALORANT | min, rec | Intel 300 | ออนบอร์ด | 8 GB | 11,370 |
| PUBG | min | Intel 300 | Arc A380 | 8 GB | 17,820 |
| | rec | Intel 300 | GTX 1660 | 16 GB | 18,630 |
| GTA V | min | Intel 300 | Arc A380 | 8 GB | 17,820 |
| | rec | Ryzen 5 5600 | RX 7600 | 16 GB | 28,550 |
| ELDEN RING | min | Ryzen 5 5600 | GTX 1660 | 16 GB | 19,690 |
| | rec | Ryzen 5 5600 | RX 7600 | 16 GB | 28,550 |
| Cyberpunk 2077 | min | Ryzen 5 5600 | Arc A380 | 16 GB | 19,380 |
| | rec | i5-14600KF | RX 7600 | 16 GB | 31,550 |
| ARK | min | Ryzen 5 5600 | RX 7600 | 16 GB | 28,550 |
| | rec | Ryzen 5 5600 | RX 9070 | 32 GB | 44,210 |

- Ryzen 5 5600 เป็นคำตอบ 6 จาก 12 โจทย์ (50%) และ Intel 300 อีก 5 โจทย์
- **VALORANT Minimum กับ Recommended ได้ชุดเดียวกัน** เพราะชิ้นที่อ่อนที่สุดในร้านเกินทั้งสองระดับ
- CPU AM5 ทุกตัวไม่เคยเป็นคำตอบที่ถูกที่สุด เพราะบอร์ดและแรม DDR5 แพงกว่า ผู้เล่นยังใช้ได้ถ้างบถึง
นี่เป็นผลของการใช้ค่าตามจริง ไม่ใช่ข้อผิดพลาดของสูตร

## 5. โปรแกรมที่ตัดออก (16 ตัว)

| ในเกม | เหตุผล |
|---|---|
| Macrohard 365, Boom / Doodle Meet, ManualCAD 2025, Titanium Browser | หาแหล่งทางการไม่ได้ หรือไม่ระบุรุ่น |
| Roblox, Ourcraft, Gacha Bounce | ไม่ระบุรุ่น หรือมีรุ่นแต่ในเว็บบุคคลที่สาม |
| Counter-Strike 2 | มีแค่ค่าขั้นต่ำ และ GPU บอกแค่ VRAM |
| Base Myths (Apex Legends) | ค่าแนะนำฝั่ง CPU เขียนแค่ "Ryzen 5 CPU or Equivalent" |
| Adobo PhotoChop, Adobo Finale Noob, DaVinci Confuse, Mixer 3D | ระบุเป็นรุ่นเจน, VRAM หรือจำนวนคอร์ |
| CBS Studio 1080p60, สตรีม 1440p60 | [OBS](https://store.steampowered.com/app/1905180/) ระบุรุ่น CPU แต่ GPU บอกแค่ซีรีส์ |
| Flinch Studio | ของเดิมไม่ระบุสเปก |

เหลือแต่เกม โจทย์หมวด office / editing / streaming จึงไม่มีโปรแกรมให้ใช้
ถ้าอยากเก็บ streaming ไว้ [Animaze by FaceRig](https://store.steampowered.com/app/1364390/) ระบุรุ่นครบทั้งสอง tier
(min i5-4570 / GTX 760, rec i5-6600 / GTX 980) แต่ยังไม่มีแหล่งของน้ำหนัก CPU / GPU สำหรับงานสตรีม จึงยังไม่แนะนำ

## 6. บัญชีค่าคงที่ทั้งหมด

| ค่า | ในโค้ด | สถานะ | หมายเหตุ |
|---|---|---|---|
| น้ำหนัก CPU / GPU ของเกม | .15 / .85 | ✅ | ของ UL (ข้อ 2.5) เดิม .25 / .50 + RAM .15 + Storage .10 ไม่มีแหล่ง |
| PSU เผื่อกำลังไฟ | 1.2 | ✅ | [Seasonic](https://seasonic.com/insights/headroom-needed-for-ai-psu-and-gaming-pc-power-supply/) ระบุว่า 20–30% เป็นแนวทางที่ใช้กันทั่วไป |
| สัดส่วน Fit / Budget | .625 / .375 | 📐 | คงสัดส่วน 50 : 30 เดิม ควรให้ผู้เชี่ยวชาญเทียบแบบ AHP |
| งบต่ำสุด | × 1.00 | 📐 | ให้ซื้อชุดที่ตอบได้ไหวเสมอ |
| งบสูงสุด Easy / Normal / Hard | × 1.30 / 1.20 / 1.10 | 📐 | ปรับจากผลทดสอบกับผู้เล่น |
| เพดานเกินงบ | 10% | 📐 | ใช้คิด BudgetScore อย่างเดียว ไม่ห้ามส่งเครื่อง |
| ต้นทุนชิ้นส่วน | × 0.90 | ✅ / 📐 | ข้อ 2.10 |
| ส่วนหักเมื่อไม่ถึงสเปก | 25% | 📐 | ข้อ 2.10 ห้ามต่ำกว่า 21% |
| ขายคืนผู้จำหน่าย | × 0.80 ของต้นทุน | 📐 | ข้อ 2.10 |
| เงินและของเริ่มต้น | 11,000 คลังว่าง | 📐 | ข้อ 2.10 |
| เส้นตัดเกรด A / B / C / D | 90 / 80 / 70 / 60 | 📐 | ข้อ 2.8 ปรับจากผลทดสอบกับผู้เล่น |
| ราคา CPU / GPU | USD 3 ธ.ค. 2026 × 33.973 | ✅ / 🔎 | Pangoly ✅ อัตราแลกเปลี่ยน ธปท. 🔎 เป็นราคาสหรัฐฯ ไม่ใช่ราคาไทย |
| ราคาหมวดอื่น (ยกเว้น Case) | "ราคาตลาดไทยโดยประมาณ" | ❌ | จดราคาจากร้านจริงพร้อม URL และวันที่ (3 รุ่นที่เพิ่มใหม่มาจากหน้าร้าน JIB / BNN แต่คนละวันที่) |
| วัตต์ของบอร์ด AM4 สองรุ่น | 40 / 46 | ❌ | ประมาณเทียบบอร์ดรุ่นใกล้กัน |
| ขนาดเคส, ความยาวการ์ดจอ, ราคาเคส | ผู้ผลิต / Pangoly | ✅ | ข้อ 3 หัวข้อ Case |
| watt ของหมวดอื่น | ไม่มี URL | ❌ | เก็บจาก spec sheet ผู้ผลิตทุกรุ่น |
| perfScore ของ Mainboard / PSU / Case | ตั้งเอง | ❌ | ไม่ได้ใช้คิดคะแนน แต่หน้า Assemble ยังแสดงอยู่ |

AHP คือวิธีหาน้ำหนักของ Saaty ให้ผู้เชี่ยวชาญเทียบความสำคัญทีละคู่
และมีค่า consistency ratio (เกณฑ์ไม่เกิน 0.1) บอกว่าคำตอบขัดกันเองไหม 🔎 ยังต้องหาเอกสารต้นฉบับมาอ้างในเล่ม

## 7. เทียบกับ ranking อีกเจ้า

> ⚠️ ตารางนี้คิดจากรายการ CPU / GPU ชุดเก่า (ฉบับที่ 4) ต้องคำนวณใหม่กับรายการปัจจุบันก่อนใส่ในเล่ม

เทียบลำดับของ PassMark กับ 3DMark ของ UL ซึ่งใช้ค่ามัธยฐานจากผลที่ผู้ใช้ส่งเข้ามา ✅

| หมวด | ตาราง UL | จำนวนรุ่นที่เทียบได้ | Spearman |
|---|---|---|---|
| GPU | [Steel Nomad](https://benchmarks.ul.com/compare/best-gpus) | 9 จาก 9 | 0.93 |
| CPU | [CPU Profile, Max threads](https://benchmarks.ul.com/compare/best-cpus) | 8 จาก 10 (ไม่มี G6900, G7400) | 0.98 |

(1 = ลำดับตรงกันทุกตัว) ลำดับโดยรวมตรงกัน จุดที่ต่าง:
- GPU: UL ให้ RTX 5070 Ti สูงกว่า RTX 4080 SUPER และให้ Arc A380 สูงกว่า GTX 1650 กับ RX 6500 XT
- CPU: UL ให้ i5-14600KF สูงกว่า R7 9800X3D

จำนวนรุ่นน้อย ใช้บอกได้แค่ว่าลำดับไปทางเดียวกัน แรมกับไดรฟ์ยังไม่ได้เทียบกับเจ้าอื่น

## 8. แหล่งอ้างอิงเพิ่มเติม

แหล่งหลักมีลิงก์อยู่ในตารางแล้ว ส่วนนี้คือ spec sheet ของไดรฟ์
- Seagate BarraCuda ✅ https://www.seagate.com/www-content/datasheets/pdfs/3-5-barracudaDS1900-12-1908US-en_CA.pdf
- Toshiba P300 (ความเร็วระบุ "Non-Public") ✅ https://www.canvio.jp/en/support/download/hdd/ot_ihdd/pdf/P300_Data_Sheet.pdf
- WD Black SN770 🔎 https://static6.arrow.com/aropdfconversion/eaee437d9ffad714f2d0250f17ffe641b2f7589c/product-brief-wd-black-sn770-nvme-ssd.pdf
- Kingston A400 🔎 https://www.kingston.com/datasheets/SA400S37_us.pdf
- Crucial BX500 🔎 https://www.simms.co.uk/PDFS/Products/SSD/crucial_bx500_datasheet.pdf
