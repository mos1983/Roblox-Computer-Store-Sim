# PROGRESS — สถานะงานของทีม

> ร่างแรก สร้างจาก git log + docs/day4.md, docs/2026-09-23.txt, docs/2026-09-24.txt (2026-12-10)
> อัปเดตไฟล์นี้ทุกครั้งที่จบเซสชัน: ทำอะไร แก้ไฟล์ไหน ค้างอะไร

## ใครทำอะไร

| คน (git user.name) | ระบบที่รับผิดชอบ |
|---|---|
| BuildTools | โครงโปรเจกต์ Rojo, แคตตาล็อก CPU / SoftwareRequirements, RequestGenerator + RequestDialogue, กล้อง, UI ทั้งหมด (UIController, Animator, Loading, Dialogue, Balance, Quest, Upgrade), เสียง UI, NPC System, Shop System |
| SRCS | แคตตาล็อกชิ้นส่วน GPU / Case / Mainboard / PSU / RAM / Storage, ปรับ SoftwareRequirements + บทสนทนา, Day 4: CatalogInspector + DevTest + งบจากราคาจริง |

## ทำเสร็จแล้ว

| ระบบ | สถานะ | commit |
|---|---|---|
| แคตตาล็อกชิ้นส่วน 7 หมวด (51 ชิ้น) | เสร็จ | 5f32b9a, 9aa32bc, cd0b71c |
| Customer System: สุ่มโจทย์ + บทสนทนา + งบจาก CatalogInspector | เสร็จ (โจทย์แก้ได้ 100%) | 198ce67, cd0b71c |
| UI หลัก 3 หน้า + กล้อง + InteractionService | เสร็จ | 4e1d607 |
| NPC เดินตามเส้นทาง + Dialogue ทีละท่อน | เสร็จ (demo ข้ามการประกอบ PC) | 6e1ab5a |
| เสียง UI (UISound) | เสร็จ | 3ae4770 |
| Shop System: เงิน / อัปเกรด / Store Level / เควส | เสร็จ (อัปเกรดยังไม่มีผลกับเกม) | cbc6db5 |
| PC Building เวอร์ชันเทส: คลิกช่องบนโต๊ะ → เลือกรุ่น → วาง placeholder → Submit → ลูกค้าเดินออก | เสร็จ (ยังไม่ตรวจ Compatibility / ไม่คิดคะแนน) | (ยังไม่ commit) |
| UI หน้า Assemble จริง (GUI.AssembleDock: แท็บหมวด / การ์ดรุ่น + ViewportFrame / STATS / Submit) | เสร็จ (ยังไม่มี tag FITS/NO FIT, กล่อง PC Case กลางจอ) | (ยังไม่ commit) |

## กำลังทำ

แผนที่ how2egypt แจ้งไว้ 2026-12-22 (เริ่ม 2026-12-23)
- **SRCS คุม**: Warning box / ระบบ Upgrade / ระบบบันทึกคะแนน / ระบบ Save ด้วย DataStore (Auto 1 ช่อง + Manual 3 ช่อง)
- **how2egypt**: ออกแบบ Visual ที่เหลือเป็น PDF ส่งให้หลัง Features ของ SRCS เสร็จ
- **หลังทั้งสองส่วนเสร็จ**: เริ่มทำ Tutorial

## งานค้าง

### ต้องทำ / ดูแลระบบ
- ลบไฟล์เก่า: `git rm src/client/Systems/FirstPersonCamera.luau src/shared/Hello.luau` (ยังอยู่)
- ลบ LocalScript "OnClick" ใน Title.Buttons.Play ใน Studio ถ้ายังอยู่
- ติดตั้ง luau-lsp เพื่อ typecheck (ยังไม่เคยผ่านตัวตรวจ)
- RequestDialogue: Greetings / Intents มีประโยคซ้ำอย่างละ 1 ประโยค
- ลบ src/server/Systems/DevTest.luau ก่อนส่งงาน (พิมพ์ targetSpec)

### ระบบหลักที่ยังไม่ได้ทำ
- **PC Building ตัวจริง** — model จริง 7 หมวด, ตำแหน่งช่องจริง (ตอนนี้กริด 4x2 บนโต๊ะ), UI จริง (GUI.Assemble),
  ลำดับการประกอบ (เช่น ต้องมี Mainboard ก่อน CPU/RAM?) ยังไม่ได้ตัดสินใจ
- **Compatibility** — เสร็จ (CompatibilityRules)
- **Scoring** — คิดคะแนนตอนส่งเครื่อง + หน้าเกรด A-F แล้ว (หน้าคะแนนเป็น mockup สร้างด้วยโค้ด)
  เหลือ: UI จริงของหน้าคะแนน (เพดานเกินงบ 10% และค่าบริการตามคะแนน ยกเลิกแล้ว ใช้สูตรเงินของคลังสินค้าแทน)
- **คลังสินค้า + กำไรของร้าน** — แผนเต็มอยู่ใน **docs/STOCK_PLAN.md** ทำแล้วขั้นที่ 1-3 + กรองโจทย์ที่ทำไหว (2026-12-17)
  เหลือ: เงินกู้ / ปฏิเสธออเดอร์ / Game Over, Tutorial, ปรับราคาอัปเกรดและรางวัลเควส, UI จริงของ Desktop + Shop & Ship + แผงงบ
  (⚠️ ตอนนี้ถ้าใช้เงินจนประกอบเครื่องไม่ครบ เกมจะไปต่อไม่ได้ ต้องเข้าเกมใหม่)
- **Assemble System V2** — รอบแรกใช้ในเกมแล้ว (2026-12-21: กล้องหมุน/ซูม, เคสตั้ง ถอดฝา นอนเคส, ใส่ CPU และแรมทีละขั้น)
  เหลือ: มินิเกมจับจังหวะ, โหมด challenge + บทลงโทษ, เสียง, UI จริง ข้อตกลง คำถาม และรายการ asset อยู่ใน **docs/ASSEMBLE_V2.md**
- **ที่ดูสเปกเกมในเกม** (Guidebook) — Normal / Hard ไม่บอกสเปก ผู้เล่นยังไม่มีที่เปิดดู System Requirements
  (มีไอคอนจองที่ไว้บนหน้า Desktop แล้ว กดยังไม่ได้)
- **แหล่งข้อมูลที่ยังขาด** — ราคาครบทุกหมวดแล้ว (2026-12-21) เหลือตามรายการใน docs/Semester 2/references.txt ข้อ 12
- **ป้ายราคาโน้ตบุ๊ก 5 ป้ายในร้านยังเป็น ฿** — `Workspace.Store.Laptops.<ชื่อเครื่อง>.PriceTag.SurfaceGui.TextLabel` (อยู่ในไฟล์ place ต้องแก้ใน Studio)
- ผลของอัปเกรดต่อเกม (ตอนนี้นับแค่จำนวน)

### UI
- Loading Screen จริง (ScreenGui "Loading" ใน StarterGui)
- Main.Day, หน้า Setting, Dialogue.Nametag.Name / NPCPfp

### ยกไปทีหลัง
- difficulty ขึ้นกับจำนวนวัน (Day 60+)

## instance ในไฟล์ place ที่อีกคนต้องเพิ่มเอง

ไฟล์ place ไม่อยู่ใน git ถ้าเครื่องอีกคนยังไม่มีสิ่งเหล่านี้ เกมจะ warn แล้วข้ามระบบนั้น
(รายการเต็มดูหัวข้อ "โครงสร้าง UI" ใน CLAUDE.md)

| path | ชนิด | ใช้โดย |
|---|---|---|
| ReplicatedStorage.Remotes.GameStarted / DialogueShow / DialogueFinished | RemoteEvent | NPC System |
| ReplicatedStorage.Remotes.StateChanged / PurchaseUpgrade / UpgradeStore | RemoteEvent | Shop System |
| SoundService.TextSFX / Click1 / SwipeSFX | Sound | UISound |
| Workspace.CamPart / CamPart2 / CamPart3 | Part | CameraController |
| ReplicatedStorage.Remotes.SubmitBuild | RemoteEvent | PC Building (มีอยู่แล้วในไฟล์ place ของ BuildTools) |
| ReplicatedStorage.Model.Parts.<หมวด>.<แบบ> (7 Folder รวม 15 Model + Attachment จุด snap 22 จุด) ดู V.4 ด้านล่าง | Folder / Model | AssembleController |
| Workspace.Workshop.Furnitures.Assemble Table.Slots.Case (Part ล่องหน 2.4×0.05×2.8 + SurfaceGui "Label") เหลือช่องเดียวตั้งแต่ V.4 | Part | AssembleController |
| StarterGui.GUI.AssembleDock (Frame ทั้งก้อน ดูบันทึก 2026-12-10 "UI Side Dock" + "ผูก AssembleDock") | Frame | AssembleController, BalanceController (ไม่มี = หน้า Assemble ไม่มี UI) |
| StarterGui.GUI.WorkshopHUD (Frame โปร่งใส ขนาด/ตำแหน่งเท่า GUI.Workshop) มี Day + Require ที่ย้ายออกมาจาก GUI.Workshop | Frame | UIController (SCREENS.workshopHud) |
| StarterGui.GUI.WorkshopHUD.Require (แทน Workshop.Require ตัวเดิมทั้งก้อน ลูกเปลี่ยนชื่อหมด ดูบันทึก "UI Side Dock") | Frame | OrderController |
| **ReplicatedStorage.Remotes.BuyPart** (ใหม่ 2026-12-17) ไม่มี = สั่งของไม่ได้ | RemoteEvent | ShopShipController, StockService |
| **ReplicatedStorage.Remotes.SellPart** (ใหม่ 2026-12-17) ไม่มี = ขายคืนไม่ได้ | RemoteEvent | ShopShipController, StockService |
| ReplicatedStorage.Model.Parts.GPU.<รุ่น> (ใหม่ 2026-12-17/19) การ์ดจอรายรุ่น 11 Model ดูบันทึก "การ์ดจอ 3D รายรุ่น" | Model | PartPreview (ไม่มี = warn แล้วใช้ Short / Long แทน) |
| ReplicatedStorage.Model.Parts.RAM.<รุ่น> (ใหม่ 2026-12-19) FURY_Beast_DDR4, FURY_Beast_DDR5, Ripjaws_V, Trident_Z5, Vengeance_DDR5, Crucial_DDR4 (ใหม่ 2026-12-22) | Model | PartPreview (ไม่มี = warn แล้วใช้ DDR4 / DDR5 แทน) |
| ReplicatedStorage.Model.Parts.PSU.<รุ่น> (ใหม่ 2026-12-22) Smart_500W, MAG_A550BN, MAG_A650BN, MAG_A750GL, Power_Zone_2_850W | Model | PartPreview (ไม่มี = warn แล้วใช้ Standard / Modular แทน) |
| ReplicatedStorage.Model.Parts.Storage.<รุ่น> (ใหม่ 2026-12-22) BarraCuda_2TB, A400_480GB, BX500_1TB, SN770_1TB, PRO_9100_2TB | Model | PartPreview (ไม่มี = warn แล้วใช้ HDD / SATA_SSD / NVMe แทน) |
| ReplicatedStorage.Model.Parts.Mainboard.PRO_B760M_P (ใหม่ 2026-12-22) | Model | PartPreview (ไม่มี = warn แล้วใช้ mATX แทน) |
| ReplicatedStorage.Model.CPUBox (ใหม่ 2026-12-22) Box_Intel_300, Box_i3_12100F, Box_i5_14400, Box_i5_14600KF, Box_i7_14700F, Box_i9_14900F, Box_R5_5600, Box_R7_5800X3D, Box_R5_7500F, Box_R5_7600, Box_R7_7800X3D, Box_R9_9950X | Folder + Model 12 ตัว | ยังไม่มีโค้ดใช้ (ไม่มีก็ไม่ warn) |

## บันทึกเซสชัน

### 2026-12-10 — BuildTools
- กลับมาทำต่อหลังพัก ~2 เดือน (commit ล่าสุด 2026-09-30) เชื่อม Claude Code กับ Studio MCP
- สร้างไฟล์นี้
- พบงานที่ยังไม่ commit ค้างจากก่อนพัก: CLAUDE.md, RequestDialogue (ลบประโยค gaming ออกจากสาย editing),
  CPU.luau (สลับ 12400F ลง tier 2 / 7500F ขึ้น tier 3 + ปรับ perfScore)

### 2026-12-10 (ต่อ) — BuildTools: PC Building เวอร์ชันเทส
ไฟล์ใหม่
- src/shared/BuildRules.luau — BuildSelection (หมวด → id), countFilled, validate (ครบ 7 หมวด + id ตรงหมวดในแคตตาล็อก)
- src/client/UI/AssembleController.luau — ช่องบนโต๊ะ, กล่องเลือกรุ่น, วาง model, Submit, UI placeholder
  (ใช้ GUI.Assemble ตัวจริงอัตโนมัติถ้าวางไว้ใน Studio ดูชื่อที่ต้องมีในหัวไฟล์)
ไฟล์ที่แก้
- src/server/Systems/NPCService.luau — หลังคุยจบรอ Remotes.SubmitBuild ก่อนให้เงินและเดินออก
  (ส่งเครื่องก่อนคุยจบได้ เก็บไว้แล้วไปต่อทันทีหลังคุยจบ)
- src/client/UI/UIController.luau — SCREENS เพิ่ม assemble, หน้า Assemble เปิดคลิก 3D, ผูก AssembleController
แก้ใน Studio (ไฟล์ place อยู่นอก git): สร้าง Model.Parts + Slots ตามตารางด้านบน
ทดสอบ playtest แล้วทั้งสองทาง (ประกอบก่อนคุยจบ / คุยจบก่อนประกอบ) เงิน +100 ต่อคน เควส Talk นับ ไม่มี error ใหม่

ข้อสังเกตจากการเทส
- GUI.Workshop (Requirement, Balance, Day, "Click the table to start building") ยังแสดงในหน้า Assemble
  และบังช่อง RAM บางส่วน / ข้อความ hint บังช่อง Storage, PSU
- กล้องหน้า Assemble เอียงตามเคอร์เซอร์ 30° ทุกทิศ ทำให้ช่องเลื่อนหนีตอนเล็งเมาส์ไปขอบจอ
- Remotes ใน Studio มีตัวเก่าที่ไม่มีโค้ดใช้: ShowDialogue, HideDialogue, DialogueContinue, UIStateChanged

### 2026-12-10 (ต่อ) — UI Side Dock ของหน้า Assemble (แก้ใน Studio อย่างเดียว ไม่มีโค้ด)
สร้าง StarterGui.GUI.AssembleDock ผ่าน MCP ตามดีไซน์ "PC Builder – Assemble Table UI - C · Side Dock"
(ขนาด ×1.2 จาก 1600×900 → 1920×1080, ฟอนต์ Inconsolata ทั้งหมด, Visible = false)
- ไม่ตั้งชื่อ "Assemble" เพราะ AssembleController จะหยิบไปใช้ทันทีแล้วหา Bar/Picker ไม่เจอ → หน้า Assemble เทสพัง
- ส่วนกลางจอ (PC Case, slot, toast, chip ชิ้นส่วน, drag ghost) และแถบ DAY ยังไม่ได้ทำ
- แท็บใช้หมวดของเกม (Enums.CategoryList) ไม่ใช่ของดีไซน์: Case แทน Cooler
โครงสร้าง
  AssembleDock (Frame เต็มจอ โปร่งใส)
    Dock                              แผงซ้าย
      BalanceBox.Icon.Symbol / Header / Current / Spent
      Hardware.Label / Hardware.Tabs.Tab_<หมวด> (TextButton ×7 มี Label ข้างใน)
      Models.TypeTitle / Models.Hint
      Models.List                     ScrollingFrame (AutomaticCanvasSize Y) + UIGridLayout 2 คอลัมน์ + UIPadding
        Card1-4                       ตัวอย่าง (โค้ดควร clone Card1 เป็น template แล้วตั้ง LayoutOrder)
        CardN.Preview                 ViewportFrame + Camera (CurrentCamera ตั้งแล้ว) ว่างไว้รอ model 3D
        CardN.ModelName / Spec / Price / Tag
      Stats.StatTitle / StatName / Perf|Power|Heat (.Label .Value .Unit) / BuildDraw / CpuTemp (RichText)
      Guidebook (TextButton) / Settings (ImageButton)
    CloseTable                        TextButton ขวาล่าง (AnchorPoint 1,1)
ข้อความในการ์ด/แผงเป็นข้อมูลตัวอย่างจากดีไซน์ (หมวด RAM) โค้ดต้องเขียนทับเอง
สีใช้พาเลตเดียวกับ Main/Workshop/Upgrade (ไม่ใช่สีจากดีไซน์):
  แผง 12213a + UIShadow 182f4d / กล่องใน 09264a / เขียว 3fe07a + เงา 1d9c4c / เทา 636363
  ข้อความ ffffff, รอง 8d8d8d, บนปุ่มเขียวสีดำ / แดง e2483d (NO FIT)
  การ์ดที่เลือกอยู่ = UIStroke เขียว 2px / การ์ดล็อก = พื้น 12213a + ขอบขาวจาง ข้อความเทา
  BalanceBox ขอบเขียวด้วย UIShadow spread แบบ Main.Balance / Guidebook, CloseTable เขียว / Settings ขาว
  สีที่ยังไม่มีใน UI เดิมเก็บตามดีไซน์: POWER + Spent F5B544, HEAT 7DBBFF, tag LOW F5B544
ย้ายแผง Customer ไปแทน Workshop.Require:
  ลบ GUI.Workshop.Require ตัวเดิมทิ้ง (ไม่มีโค้ดอ้างถึง) แล้ววางแผง Customer ไว้ที่ GUI.Workshop.Require
  ขอบขวาและแนวกลางเท่าเดิม (AnchorPoint 1,0.5 / Position {0.991,0},{0.237,0} / 432×365)
  ลูก: Header / HideHint / Avatar.Initials / CustomerName / UseCase / Req1-4 (.Key .Value)
       / BudgetLabel / Budget / RewardLabel / Reward
  GUI.Workshop แสดงในหน้า Assemble ด้วย แผงนี้จึงเห็นทั้งหน้า Workshop และ Assemble
แยก HUD ที่ใช้ร่วมกันของห้อง Workshop:
  Studio: สร้าง GUI.WorkshopHUD แล้วย้าย Workshop.Day + Workshop.Require เข้าไป (ตำแหน่งบนจอเท่าเดิม)
  src/client/UI/UIController.luau: เพิ่ม workshopHud ใน ScreenState / SCREENS
    Workshop = workshop + workshopHud / Assemble = workshopHud + assemble (GUI.Workshop ซ่อนแล้ว)
    สลับ Workshop ↔ Assemble ตัว HUD อยู่นิ่ง ส่วน GUI.Workshop เลื่อนลงขอบล่าง
  ผลข้างเคียง: หน้า Assemble ไม่มี BackToShopButton แล้ว กลับได้ทาง Q / Bar.Back ของ AssembleController
  playtest ผ่าน: Store → Workshop (Workshop+HUD) → คลิกช่องบนโต๊ะ → Assemble (Workshop ซ่อน, HUD ค้าง,
    กล้อง CamPart3) → Q → Workshop → BackToShop → Store (HUD ซ่อน) ไม่มี error ใหม่
  วิธีเทสคลิก 3D ผ่าน MCP: กล้องเอียงตามเคอร์เซอร์ ต้อง moveTo ก่อน รอ ~1.5 วิ แล้วคำนวณ
    WorldToScreenPoint ของช่องใหม่ (หรือ raycast ที่จุดนั้น) ให้ตรงก่อนค่อยคลิกที่จุดเดิม
    (require UIController จาก execute_luau ได้โมดูลคนละชุดกับเกม ใช้ goTo ตรงๆ ไม่ได้)

### 2026-12-10 (ต่อ) — ผูก AssembleDock เข้ากับ AssembleController
ไฟล์ที่แก้
- src/client/UI/AssembleController.luau — เขียนชั้น UI ใหม่ ใช้ GUI.AssembleDock แทน placeholder (ลบโค้ด placeholder ทิ้ง)
  แท็บ Tab_<หมวด> = เปลี่ยนหมวด / การ์ด clone จาก Card1 ทุกรุ่นในหมวด (Components.getByCategory)
  คลิกการ์ด = วาง model บนโต๊ะ, คลิกการ์ดที่เลือกอยู่ซ้ำ = เอาออก / คลิกช่องบนโต๊ะ = สลับแท็บไปหมวดนั้น
  Preview = clone model ของหมวดจาก Model.Parts ใส่ ViewportFrame + ตั้งกล้องให้เห็นทั้งชิ้น
  STATS = รุ่นที่ชี้อยู่ / ไม่ชี้ = รุ่นที่เลือกของหมวดนั้น (PERFORMANCE, POWER (PSU = W output), TIER)
  BUILD DRAW = watt รวม (ไม่นับ PSU) เทียบ wattOutput ของ PSU เกิน = สีแดง / PARTS n/7 / Spent = ราคารวม
  Submit: ไม่มีลูกค้า "NO ORDER" / ไม่ครบ เทา กดไม่ได้ / ครบ 7 เขียว / CloseTable = กลับ Workshop
  tag บนการ์ด: เลือกอยู่ "PICKED" เขียว / อื่นๆ "TIER n" เทา (FITS / NO FIT รอระบบ Compatibility)
- src/client/UI/BalanceController.luau — เพิ่ม Workshop.Balance.Current (เดิมไม่มีใครอัปเดต ค้าง 10,000)
  + AssembleDock.Dock.BalanceBox.Current
- src/client/UI/UIController.luau — ส่ง Workshop / AssembleDock ให้ BalanceController, แก้คอมเมนต์
แก้ใน Studio (AssembleDock)
- เพิ่ม AssembleDock.Submit (TextButton + Label + UIShadow) ซ้ายของ CloseTable
- เพิ่ม Card1.Select (TextButton โปร่งใสทับเต็มการ์ด Attribute NoButtonEffect = true)
- กล่อง Stats.Heat เปลี่ยนข้อความเป็น TIER (ชื่อ instance ยังเป็น Heat) / CpuTemp แสดง PARTS n/7
- Card1.ModelName / Spec ตัดท้ายด้วย "…" (TextTruncate) / Hint เป็น "Click a card to place it"
playtest ผ่าน: Workshop → คลิกโต๊ะ → การ์ด CPU 10 ใบมีภาพ → เลือกครบ 7 หมวด (Spent / BUILD DRAW / PARTS อัปเดต)
  → Submit (7/7) → กลับหน้าร้าน โต๊ะเคลียร์ ไม่มี error ใหม่ (ยังไม่ได้เทสปุ่ม CloseTable)
ข้อสังเกต
- Spent เกินยอดเงินได้ (15,030 จาก 1,000) เพราะยังไม่มีกติกาว่าใครจ่ายค่าชิ้นส่วน
- ปุ่ม Guidebook / Settings ยังไม่ผูก
ค้าง: แผงซ้ายสูง 1022px fix เป็น offset เหมือน Main/Workshop จอเตี้ยกว่า 1080 จะล้นขอบล่าง

### 2026-12-14 — how2egypt: ล็อกลำดับการประกอบ + ลากวาง (Drag and Snap)
กติกา (ตัดสินใจแล้ว)
- ลำดับ: Case → Mainboard → หมวดที่เหลือ แท็บที่ยังล็อกตัวหนังสือเทา กด = ข้อความแดงใน Models.Hint
  ("Place a Case first") / ป้ายบนช่องโต๊ะแสดงเฉพาะหมวดที่ปลดล็อกแล้วและยังว่าง
- Case / Mainboard วางด้วยการคลิกการ์ด วางแล้วพาไปแท็บขั้นถัดไปเอง
- CPU / RAM / GPU / Storage / PSU: กดค้างที่การ์ดแล้วลากลงโต๊ะ ใกล้ช่องของหมวด (≤1.8 stud) ดูดเข้าช่อง ปล่อย = วาง
  ปล่อยนอกช่อง = ยกเลิก / กดค้างที่ชิ้นบนโต๊ะแล้วลากออก = เอาออก / คลิกการ์ดเฉยๆ = ขึ้นคำแนะนำให้ลาก
  คลิกการ์ดที่วางอยู่ซ้ำ = เอาออก (เหมือนเดิม) / ระหว่างลากปิดการเอียงกล้อง
- เปลี่ยนรุ่น Case / Mainboard ได้ตลอด ชิ้นอื่นอยู่ที่เดิม (Compatibility ตรวจทีหลัง)
- เอา Case / Mainboard ออกไม่ได้ถ้ายังมีชิ้นที่ต้องวางหลังมันอยู่ ("Remove 2 parts on it first")
- ตรวจลำดับฝั่ง client อย่างเดียว server ยังตรวจแค่ครบ 7 หมวดตอน Submit
ไฟล์ที่แก้
- src/client/UI/AssembleController.luau — REQUIRES / CLICK_CATEGORIES, คำแนะนำใน Dock.Models.Hint, ระบบลากวาง
- src/client/UI/UIController.luau — callback setCameraLook ให้ AssembleController
แก้ใน Studio (ไฟล์ place อยู่นอก git อีกคนต้องทำตาม)
- ย้าย Assemble Table.Slots ทั้ง 7 มากลางโต๊ะ เพราะแผง AssembleDock บังช่อง Case กับ GPU (คอลัมน์ซ้าย)
  ขนาดใหม่ 2.4×0.05×2.8 / Y เท่าเดิม (4.738) / ตำแหน่ง (X, Z):
  CPU (-82.5, 50) / Case (-85.1, 47) / Mainboard (-85.1, 50) / RAM (-85.1, 53)
  PSU (-87.7, 47) / GPU (-87.7, 50) / Storage (-87.7, 53)
playtest ผ่าน: แท็บล็อก → Case → Mainboard (เด้งไปแท็บ CPU เอง) → ลาก CPU เข้าช่อง → คลิกการ์ด GPU เฉยๆ (ขึ้นคำแนะนำ)
  → ปล่อย GPU นอกช่อง (ยกเลิก) → ถอด Case ไม่ได้ → ลาก CPU ออกจากโต๊ะ → ลากครบ 7 → Submit → โต๊ะเคลียร์ กลับไปแท็บ Case
  ไม่มี error ใหม่
ยังไม่ได้เทส: เปลี่ยนรุ่น Case / Mainboard ตอนมีชิ้นอื่นวางอยู่, จอสัมผัส
ข้อสังเกต
- model placeholder ของ Case (สูง 3 stud) อยู่ใกล้กล้องมาก ดูใหญ่และบังช่อง PSU บางส่วน ควรเตี้ยลงหรือวางแนวนอนตอนทำ model จริง
- git user.name ของเครื่องนี้เป็น how2egypt (ไม่ใช่ BuildTools / SRCS)

### 2026-12-14 — how2egypt: PC Building Prototype V.4 (ประกอบลงเคสจริง)
กติกา (ตัดสินใจแล้ว)
- เคสนอนเปิดฝาข้างบนช่อง Case ของโต๊ะ (กล้อง CamPart3 มองลงไปเห็นข้างใน) เมนบอร์ดลงในเคส
- CPU / RAM / GPU / NVMe ลากลงบนเมนบอร์ด / PSU / SATA SSD (ช่อง 2.5") / HDD (ช่อง 3.5") ลากลงช่องในเคส
  ระหว่างลาก จุดที่วางได้ขึ้นกรอบเขียว ใกล้จุด ≤1 stud (วัดจากกลางชิ้น) ดูดเข้าที่
- RAM วางหลายแท่งตาม sticks ถ้าเกินสล็อตของบอร์ด (เช่น 4 แท่งบนบอร์ด 2 สล็อต) วางเท่าที่ลง ให้ Compatibility เตือนทีหลัง
  บอร์ด 2 สล็อตซ่อน RamSlot3-4
- **เปลี่ยนรุ่นหรือเอา Case / Mainboard ออก ต้องเอาชิ้นที่อยู่บนมันออกให้หมดก่อน** (เปลี่ยนจากกติกาเดิมที่เปลี่ยนรุ่นได้ตลอด)
- การ์ด Storage ป้าย Tag แสดง NVMe SSD / SATA SSD / HDD แทน TIER (ใช้ storageKind เดิม ไม่ได้แก้ Types.luau)
- เลือก model จากสเปก (modelName ใน AssembleController):
  Case มี ATX = Tower ไม่มี = Compact / Mainboard ATX = ATX, mATX + Mini-ITX = mATX / CPU LGA1700 = Intel อื่น = AMD
  RAM ตาม ramType / GPU lengthMM ≥270 = Long / Storage ตาม storageKind / PSU ≥750W = Modular
ไฟล์ที่แก้
- src/client/UI/AssembleController.luau — modelName, snapTarget (Attachment), buildModel (RAM หลายแท่ง), กรอบเขียว,
  ล็อกการเปลี่ยนรุ่น, Tag ของ Storage, ชิ้นที่วางอยู่ใน Workspace.AssemblePlaced (สร้างฝั่ง client) คลิกได้ผ่าน InteractionService
แก้ใน Studio (ไฟล์ place อยู่นอก git อีกคนต้องได้ไปด้วย)
- ReplicatedStorage.Model.Parts: ลบ placeholder เดิม สร้างใหม่ 15 Model (Part ล้วน ย่อ 78%) pivot = จุดเสียบ
  Case: Tower, Compact (Attachment ใน Floor: Snap_Mainboard / Snap_PSU / Snap_SSD / Snap_HDD)
  Mainboard: ATX, mATX (Attachment: Snap_CPU / Snap_GPU / Snap_M2 ใน PCB, Snap_RAM1-4 ใน RamSlot1-4)
  CPU: Intel, AMD / RAM: DDR4, DDR5 / GPU: Short, Long / Storage: NVMe, SATA_SSD, HDD / PSU: Standard, Modular
  → **อีกคนต้อง import โฟลเดอร์นี้** (export เป็น .rbxm จากเครื่อง how2egypt แล้วแทนที่ Model.Parts ของตัวเอง)
- Assemble Table.Slots: ลบ 6 ช่อง เหลือ Case ย้ายไป (X -84.9, Z 49.5) Y เดิม 4.738 (กลางช่องว่างระหว่างแผงซ้ายกับ CUSTOMER NEEDS)
playtest ผ่าน: Tower + ATX + Intel + DDR5 (2 แท่ง) + GPU สั้น + HDD + PSU modular → เปลี่ยนเคสไม่ได้ ("Remove 6 parts on it first")
  → ลาก HDD ออก → ลาก NVMe ลง M.2 → Submit → โต๊ะเคลียร์ กลับแท็บ Case
  รอบ 2: Compact + mATX 2 สล็อต (ซ่อนสล็อต 3-4) + RAM 4 แท่ง (วาง 2) + GPU ยาว + SATA SSD + PSU standard ครบ 7/7 ไม่มี error ใหม่
ข้อสังเกต
- เวลาเทสผ่าน MCP: screen_capture ระหว่างกดลากค้างทำให้การลากจบเอง (หน้าต่างเสียโฟกัส) ไม่ใช่บั๊กของเกม
- ขณะอยู่หน้า Assemble ชี้โดนตัวโต๊ะยังขึ้น Highlight ของโต๊ะ (พฤติกรรมเดิมของ UIController)
- GPU ยาวในเคส Compact ปลายการ์ดชิดพัดลมหน้า / บอร์ด ATX ในเคส Compact ทับช่อง PSU — ไว้ให้ Compatibility เตือน
ค้าง: Compatibility (tag FITS / NO FIT), ส่ง Model.Parts .rbxm ให้อีกคน

### 2026-12-15 — how2egypt: เกณฑ์อ้างอิงจริง + สูตรสร้างโจทย์ / คิดคะแนนใหม่
ที่มาของทุกตัวเลขอยู่ใน docs/CRITERIA.md (ฉบับที่ 4) แก้ค่าในโค้ดแล้วต้องแก้ไฟล์นั้นด้วย

**⚠️ แก้ไฟล์จุดเชื่อม Types.luau** โค้ดที่ยังไม่ได้ push ของอีกคนที่ใช้ของเหล่านี้ต้องปรับตาม
- `SpecProfile` จาก CPU / GPU / RAM / Storage (0-100) เป็น CPU / GPU (0-100) + `ramGB` + `storageGB` + `needsSSD`
- `CPU.igpuScore` ใหม่ (คะแนนการ์ดจอในตัว, 0 = ไม่มี) / `CustomerRequest.tier` ใหม่ ("Minimum" | "Recommended")
- `CustomerRequest.weights` เหลือ CPU / GPU (`FitWeights`)
- `BuildRules.REQUIRED_COUNT` ถูกแทนด้วย `requiredCount(selection)` + `isComplete(selection)`
- `CatalogInspector` เหลือแค่ `findReferenceBuild` ตัวเทียบ ±20% ออกหมดแล้ว

เปลี่ยนอะไร
- perfScore ของ CPU / GPU / RAM / Storage มาจาก PassMark ทั้งหมด (tier ขยับตาม)
- เปลี่ยนรุ่น: RAM DDR5 16GB เป็น Kingston FURY Beast (id เดิม), DDR5 64GB เป็น 5600 (id ใหม่ `ram_ddr5_64gb_5600`),
  HDD 2TB เป็น Seagate ST2000DM006 (id เดิม) / เอา `sto_hdd_4tb` ออก
- SoftwareRequirements เหลือ 6 เกมที่มีสเปกทางการระบุรุ่น โจทย์ office / editing / streaming จึงไม่มีแล้ว
- โจทย์ใช้สเปก Minimum หรือ Recommended ตรงๆ / ชิ้นส่วนผ่านเมื่อคะแนน ≥ ที่ต้องการ / งบ 1.00 ถึง 1.30 / 1.20 / 1.10 เท่าของชุดที่ถูกที่สุด
- Normal บอกชื่อเกม + ระดับ, Hard บอกคำใบ้เกม + ระดับ
- ส่งเครื่องโดยไม่ใส่ GPU ได้ถ้าซีพียูมีการ์ดจอในตัว (ตัวนับในหน้า Assemble เป็น n/6)

ไฟล์ใหม่: src/shared/SpecRules.luau, src/shared/Config/ScoreConfig.luau, src/server/Systems/ScoringService.luau
ไฟล์ที่แก้: Types, BuildRules, RequestConfig, CatalogInspector, SoftwareRequirements, Components/CPU GPU RAM Storage,
RequestGenerator, RequestDialogue, NPCService (คอมเมนต์), DevTest, AssembleController
อัปเดต CLAUDE.md ให้ตรงกับสูตรใหม่ (Scoring, งบประมาณ, ส่งเครื่องโดยไม่ใส่ GPU)
ไม่ได้แก้ไฟล์ place / Remotes

ทดสอบ: DevTest ผ่าน 6 seed (เกม 6 × ระดับ 2 มีชุดที่ตอบได้และได้ 100 ทุกอัน) / playtest ประกอบ G6900 ไม่ใส่การ์ดจอแล้ว Submit 6/6 ผ่าน
และซีพียูรหัส F ที่ไม่มีการ์ดจอถูก server ปฏิเสธ ไม่มี error ใหม่ (เหลือ asset เสียง 4916510941 กับ 203785492 ที่โหลดไม่ได้อยู่เดิม)

### 2026-12-15 (ต่อ) — how2egypt: หน้าอธิบายและจำลองคะแนน
- docs/score-simulator.html (ไฟล์ใหม่) เปิดในเบราว์เซอร์ได้เลย: สร้างโจทย์ ประกอบเครื่อง ดู FitScore + BudgetScore ทีละขั้น,
  ตารางเดิม → ใหม่, โจทย์ทั้ง 12 แบบ, ปุ่มซ่อนเฉลยไว้ลองเล่นแบบผู้เล่น
- เทียบกับโค้ดจริงใน Studio แล้ว 3,600 เครื่อง คะแนนตรงกันทั้งหมด
- ข้อมูลในหน้านี้คัดจาก commit 9b8458b ไม่ได้ดึงจากเกมสดๆ แก้ราคา / คะแนน / สูตรในโค้ดแล้วต้องสร้างหน้านี้ใหม่
- ไฟล์นี้มีเฉลย (targetSpec) ใช้ในทีมเท่านั้น

### 2026-12-16 — SRCS: เกม loop รับลูกค้า → ประกอบ → ส่ง → ลูกค้าใหม่
- src/client/UI/OrderController.luau (ไฟล์ใหม่) คุมแผง CUSTOMER NEEDS (GUI.WorkshopHUD.Require)
  เดิมเป็นข้อมูลตัวอย่าง ("Nok", $1,200) ตอนนี้แสดงโจทย์ + งบของลูกค้าจริงจาก DialoguePayload และรางวัล CUSTOMER_REWARD
  ส่งเครื่องแล้ว = "NO ORDER" จนกว่าลูกค้าคนใหม่จะมา
- src/client/UI/UIController.luau — เริ่ม OrderController และเคลียร์แผงตอน Submit
- ไม่ได้แก้ไฟล์ place / Remotes / ไฟล์จุดเชื่อม (label "Needs" สร้างด้วยโค้ด, Req1-4 กับแถว Budget ถูกซ่อนตอนรัน)
playtest ผ่าน: ลูกค้า 2 คนติดกัน (คุย → ประกอบ 7/7 → Submit → +100 → คนถัดไปมาเอง) คนที่ 3 มาถึงพร้อมโจทย์ใหม่
  ปุ่ม CloseTable ใช้ได้ ไม่มี error ใหม่ (เหลือ asset ที่โหลดไม่ได้อยู่เดิม)
เว้นไว้ก่อน
- เครื่องแบบไหนก็ได้เงิน 100 เท่ากัน (ยังไม่เรียก ScoringService / ไม่ตรวจ Compatibility / ไม่มีหน้าผลคะแนน)
- ช่อง CPU / GPU / RAM / SSD แยกกล่องในแผง ต้องเพิ่ม field ใน NPCTypes.DialoguePayload (ไฟล์จุดเชื่อม) ก่อน
- ราคาชิ้นส่วนยังไม่หักเงินผู้เล่น

### 2026-12-16 (ต่อ) — SRCS: บทสนทนาส่งมอบเครื่อง (mockup)
ลำดับใหม่: Submit → กลับหน้าร้าน → คุยส่งมอบ 4 ท่อน (เรา ↔ ลูกค้า) → กด Continue จบ → ได้เงิน + นับเควส → ลูกค้าเดินออก
- src/server/Systems/HandoverDialogue.luau (ไฟล์ใหม่) บทตายตัว 3 ชุด สุ่ม 1 ชุด **ยังไม่ขึ้นกับคุณภาพเครื่อง**
- src/server/Systems/NPCService.luau — ส่งบทผ่าน DialogueShow เดิม (npcId เดิม) แล้วรอ DialogueFinished รอบสอง
- src/shared/Config/NPCConfig.luau — HANDOVER_DELAY, PLAYER_LINE_PREFIX (ท่อนที่ขึ้นต้น "YOU: " = ผู้เล่นพูด)
- src/client/UI/DialogueController.luau — สลับ Nametag.Name / NpcType เป็น "You" / "SHOP OWNER" ตอนผู้เล่นพูด
- src/client/UI/OrderController.luau, AssembleController.luau — DialogueShow ของ npcId เดิม = บทส่งมอบ ไม่นับเป็นออเดอร์ใหม่
- ไม่ได้เพิ่ม Remote / ไม่ได้แก้ NPCTypes / ไม่ได้แก้ไฟล์ place
playtest ผ่าน: ส่งปกติผ่านหน้า Assemble และส่งเครื่องก่อนคุยจบ (จำลองยิง SubmitBuild) ลูกค้าคนถัดไปมาต่อ ไม่มี error ใหม่
ค้าง: รูป NPCPfp ยังเป็นรูปเดิมตอนเราพูด, ชื่อลูกค้ายังเป็น "NPC Name"

### 2026-12-16 (ต่อ) — SRCS: หน้าคะแนนเกรด A-F (mockup)
คุยส่งมอบจบ → หน้า Result (เกรด / คะแนนรวม / PERFORMANCE / BUDGET / REWARD) → Continue → หน้าร้าน
- src/client/UI/ResultController.luau (ไฟล์ใหม่) สร้าง Frame "Result" ด้วยโค้ด คะแนนเป็นของจริงจาก ScoringService
  **ทำ UI จริงเสร็จแล้ววาง Frame ชื่อ `Result` ไว้ใน StarterGui.GUI โค้ดจะใช้ตัวนั้นแทนเอง** ชื่อลูกที่ต้องมีอยู่หัวไฟล์
- src/client/UI/UIController.luau — หน้า "Result" ในตาราง SCREENS / DialogueController.init รับ callback ตอนคุยจบ
- src/server/Systems/NPCService.luau — เรียก ScoringService.evaluate ตอนรับเครื่อง แล้วติดผลเป็น Attribute บน model ลูกค้า
  (ScoreGrade, ScoreTotal, ScoreFit, ScoreBudget, ScorePrice) ไม่มี targetSpec จึงไม่ต้องเพิ่ม Remote
- src/shared/Config/ScoreConfig.luau — GRADES (90/80/70/60), ATTRIBUTES / ScoringService.gradeOf + ช่อง grade ในผลลัพธ์
- DevTest เพิ่มเทสเส้นตัดเกรด ผ่านทั้งชุด / docs/CRITERIA.md ข้อ 2.8
- ไม่ได้แก้ไฟล์ place / Remote / ไฟล์จุดเชื่อม
playtest: เห็นเกรด A (100), C (79), F (8) โดยยิง SubmitBuild จำลอง ลูกค้าคนถัดไปรอหลังหน้าคะแนนได้ ไม่มี error ใหม่
ค้าง: เงินยังได้ 100 ทุกเกรด, บทส่งมอบยังไม่เปลี่ยนตามเกรด, ไม่ตรวจ Compatibility

### 2026-12-16 (ต่อ) — SRCS: งบลูกค้าเป็นเงินของออเดอร์ (BUDGET LEFT)
- src/client/UI/BudgetController.luau (ไฟล์ใหม่) คงเหลือ = งบสูงสุด − ราคาชิ้นส่วนบนโต๊ะ เกินงบ = ติดลบสีแดง
  แผงใต้ CUSTOMER NEEDS สร้างด้วยโค้ด เห็นทั้งหน้า Workshop และ Assemble
  **ทำ UI จริงเสร็จแล้ววาง Frame ชื่อ `OrderBudget` ไว้ใน GUI.WorkshopHUD** ชื่อลูกที่ต้องมีอยู่หัวไฟล์
- src/server/Systems/NPCService.luau — ติด Attribute `OrderBudgetMax` บน model ลูกค้าก่อนส่ง DialogueShow (ชื่ออยู่ใน ScoreConfig.ATTRIBUTES)
- src/client/UI/AssembleController.luau — callback onSpentChanged / ซ่อน Dock.BalanceBox.Spent (อยู่ในกล่องเงินร้าน ชวนเข้าใจผิด)
- src/client/UI/UIController.luau — ต่อ BudgetController
- client คิดยอดเพื่อแสดงผลอย่างเดียว server คิดราคารวมเองตอนให้คะแนน / ไม่ได้แก้ไฟล์ place, Remote, ไฟล์จุดเชื่อม
playtest (ลากประกอบจริง 7/7 + กด Submit): หัก / คืน / เปลี่ยนการ์ดจอ / ติดลบ ถูกต้อง ยอดตรงกับที่ server คิดในหน้าคะแนน
ลูกค้าคนที่ 2 ได้งบก้อนใหม่ เงินร้านไม่ถูกหัก ไม่มี error ใหม่
- ภาพ 3D บนการ์ดหน้า Assemble หมุนรอบตัวช้าๆ (AssembleController, PREVIEW_SPIN_TIME = 12 วินาทีต่อรอบ) หยุดเมื่อออกจากหน้านี้
หมายเหตุ: Rojo เคยส่งไฟล์เข้า Studio ไม่ครบตอนแก้รัวๆ ถ้าโค้ดใน Studio ไม่ตรงกับดิสก์ ให้แก้ไฟล์นั้นแล้วเซฟอีกรอบ

### 2026-12-16 (ต่อ) — SRCS: รายการชิ้นส่วนใหม่ + ระบบความเข้ากันได้
แคตตาล็อก (ที่มาอยู่ใน docs/parts-list.txt และ docs/CRITERIA.md ฉบับที่ 5)
- CPU 12 รุ่น, GPU 10 รุ่น เปลี่ยนใหม่ทั้งชุด / เมนบอร์ด AM4 เพิ่ม 2 รุ่น (`mb_b550m_ddr4`, `mb_b550_atx`)
  / `psu_450w_std` → `psu_500w_std` (Elite 500) **id เก่าที่ถูกเอาออกใช้ไม่ได้แล้ว**
- ราคายังเป็นบาททั้งเกม: CPU / GPU = USD 3 ธ.ค. 2026 × 33.973 หมวดอื่นเป็นราคาบาทเดิม
- GPU ที่ได้ 100 คะแนนเป็น RTX 5070 Ti คะแนน GPU ใน SoftwareRequirements จึงคำนวณใหม่ทั้งหมด งบลูกค้าสูงขึ้นตามราคา

ความเข้ากันได้
- src/shared/CompatibilityRules.luau (ไฟล์ใหม่) กติกาเดียวใช้ทั้งหน้า Assemble, server และ CatalogInspector
- ใส่ไม่ลง (ซ็อกเก็ต / แรม / ขนาดบอร์ด / ความยาวการ์ดจอ / M.2) = ป้าย NO FIT วางไม่ได้ บอกเหตุผลใน Models.Hint
- ไฟไม่พอ = ป้าย LOW PSU วางได้ แต่ปุ่ม Submit เป็น "CHECK PSU" กดไม่ได้จนกว่าจะแก้
- server ตรวจซ้ำใน BuildRules.validate (เพิ่ม toBuild / issues) ไม่ผ่าน = warn แล้วไม่รับเครื่อง
- ไฟล์ที่แก้: BuildRules, CatalogInspector, AssembleController, NPCService + ScoringService (คอมเมนต์), DevTest (เทสข้อ 9)
- **⚠️ แก้ไฟล์จุดเชื่อม Types.luau:** เพิ่ม `Mainboard.maxCpuWatt: number?` (ไม่ใส่ก็ได้ = ไม่ตรวจ โค้ดเดิมของอีกคนไม่พัง)
  ใช้กัน 9950X (170W) ออกจาก A620M-K (รับ 120W)
- ไม่ได้แก้ไฟล์ place / Remote

ทดสอบ: DevTest ผ่าน 3 seed / playtest: ป้าย NO FIT, ลาก CPU ผิดซ็อกเก็ตไม่ขึ้น, RX 7600 กับ PSU 500W = CHECK PSU,
เอาการ์ดจอออกแล้ว Submit 6/6 ได้เกรด A, ยิง SubmitBuild เครื่องที่เข้ากันไม่ได้ server ไม่รับ ไม่มี error ใหม่
ค้าง: docs/score-simulator.html ยังเป็นข้อมูลชุดเก่า / CRITERIA ข้อ 7 ต้องคำนวณใหม่

### 2026-12-16 (ต่อ) — how2egypt: แผนระบบคลังสินค้าและกำไรของร้าน (เอกสารอย่างเดียว)
- docs/STOCK_PLAN.md (ไฟล์ใหม่) สูตรเงิน, การันตีกำไรทุกโจทย์, เงินไม่พอ / ล้มละลาย, ของเริ่มต้น + Tutorial, Store Manager,
  ไฟล์ที่ต้องแก้, Remote ที่ต้องเพิ่ม, ลำดับการทำ, เรื่องที่ยังไม่ได้ตัดสินใจ
- คำนวณใหม่ทั้งหมดกับแคตตาล็อกชุดใหม่ของ SRCS: ส่วนหักเมื่อ Fit ไม่ถึง 100 ต้องเพิ่มจาก 15% เป็นอย่างน้อย 21% (เสนอ 25%)
- ไม่ได้แก้โค้ด / ไฟล์ place / Remote
ค้าง: รอ SRCS ตกลงเรื่องงบลูกค้า (STOCK_PLAN ข้อ 9) และตัดสินใจข้อ 12 ก่อนเริ่มโค้ด

### 2026-12-17 — SRCS: ระบบคลังสินค้า + หน้า Desktop / Shop & Ship (mockup)
ทำตาม docs/STOCK_PLAN.md ขั้นที่ 1-3 และการกรองโจทย์ของขั้นที่ 4 (SRCS ตกลงข้อ 9 และส่วนหัก 25% แล้ว)

เงิน (สูตรอยู่ใน CRITERIA ข้อ 2.10)
- เงินร้านจ่ายค่าชิ้นส่วนตอนสั่งของ ลูกค้าจ่ายตามงบและ Fit กำไร = เงินที่จ่าย − ต้นทุน
- เอา EconomyConfig.CUSTOMER_REWARD ออก เริ่มเกมมี 10,000 คลังว่าง ลูกค้าคนแรกเป็น Easy เสมอ (ได้ VALORANT เพราะเงินพอแค่นั้น)
  (รอบแรกของวันใช้ 5,000 + ของ 9 รุ่น ผลทดสอบด้านล่างที่ประกอบจากคลังมาจากค่าชุดนั้น)
- **⚠️ เงินเผื่อผิดตอนเริ่มมีแค่ 685** ซื้อผิดชิ้นเดียวแล้วขายคืน (เสีย 20%) จะเงินไม่พอทำเครื่องแรก ถ้าเป็น 1 ใน 18 รุ่นที่แพงพอ เช่น i3-12100F, Arc A380
  ไม่มีของเริ่มต้นแล้ว ถ้าไม่มี Remote BuyPart เกมเล่นไม่ได้เลย
- Fit 0 = ลูกค้าไม่รับเครื่อง ไม่ได้เงิน ไม่นับเควส ของกลับเข้าคลัง มีบทสนทนาแยก
- งบลูกค้าไม่ใช่เงินให้ใช้แล้ว แผงเดิมเปลี่ยนเป็น UNDER / OVER BUDGET BY (ราคาเครื่องเทียบกับงบ)

UI
- คลิกคอมที่เคาน์เตอร์ → หน้า Desktop (ตามรูปวาดของ how2egypt) มีแอป Shop & Ship, Upgrade และไอคอนค้นสเปกเกม (กดไม่ได้)
- ปิดหน้า Upgrade แล้วกลับมาที่ Desktop ไม่ใช่หน้าร้าน
- Shop & Ship: ORDER PARTS / MY STOCK กรองตามหมวด การ์ดมีภาพหมุน 360 องศา กด ADD TO CART แล้วปรับจำนวนในตะกร้าด้านขวา
  ยืนยันทีเดียวด้วย CHECK OUT / SELL (ไม่เกิน 10 ชิ้นต่อรุ่นต่อครั้ง) เงินไม่พอขึ้น CAN'T AFFORD ของที่วางบนโต๊ะอยู่ขายไม่ได้
- หน้า Assemble: การ์ดแสดงจำนวนที่เหลือ หมดแล้วการ์ดเป็นสีเทา "OUT OF STOCK" ตัวใหญ่ วางไม่ได้
- คุยกับลูกค้า: กดตรงไหนของจอก็ได้เพื่อไปต่อ (ระหว่างคุยกดปุ่มอื่นหรือคลิกคอมไม่ได้จนกว่าจะคุยจบ)
  ปุ่ม ContinueButton ถูกโค้ดซ่อนไว้ (ลบออกจาก Studio ได้) ข้อความ clickToCon โค้ดตั้งเป็น "Click anywhere to continue"
- หน้าคะแนน: PAID / PARTS COST / PROFIT
- GUI.Desktop และ GUI.ShopShip สร้างด้วยโค้ด ถ้าวาง Frame ชื่อเดียวกันใน StarterGui.GUI จะใช้ตัวนั้นแทน

ไฟล์ใหม่: shared/EconomyRules, server/Systems/StockService, client/UI/DesktopController, ShopShipController, UIKit, client/Util/PartText
และ client/UI/PartPreview (เลือก model ของชิ้นส่วน + ภาพหมุน ย้ายออกมาจาก AssembleController ให้สองหน้าใช้ร่วมกัน)
ไฟล์ที่แก้: EconomyConfig, RequestConfig, ScoreConfig, QuestConfig (คอมเมนต์), server ShopState, CurrencyService (คอมเมนต์), NPCService, RequestGenerator,
ScoringService (เอา withinCap ออก), HandoverDialogue, DevTest (ข้อ 10), init.server, client ShopState, AssembleController,
BudgetController, BalanceController, OrderController, ResultController, UIController, DialogueController
- **⚠️ แก้ไฟล์จุดเชื่อม ShopTypes.luau:** Snapshot เพิ่ม `stock: { [string]: number }` (partId → จำนวน)
- **⚠️ ต้องเพิ่ม Remote 2 ตัวในไฟล์ place ของทั้งสองคน:** `ReplicatedStorage.Remotes.BuyPart` และ `SellPart` (RemoteEvent)
  เครื่อง SRCS: สร้างแล้ว (2026-12-17) **เครื่อง how2egypt ต้องสร้างเอง** ถ้าไม่มีจะซื้อของไม่ได้และเล่นต่อไม่ได้เลย

ทดสอบ: DevTest ผ่าน 3 seed / playtest (สร้าง Remote ชั่วคราวตอนรัน): ซื้อ ขาย เปิดปิดทุกแอป วางของที่หมดไม่ได้
ประกอบจากคลังได้เกรด A กำไร 5,080 ของถูกตัดครบ / แรมไม่ถึงขั้นต่ำถูกปฏิเสธ ของกลับครบ / คำขอซื้อขายปลอมและเครื่องที่ใช้ของที่ไม่มี server ไม่รับ
หลังเปลี่ยนเป็น 10,000 คลังว่าง (Remote จริงในไฟล์ place): ซื้อ 6 ชิ้นเหลือ 685 → ส่ง VALORANT ได้เกรด A → เงิน 14,185 ตรงกับกำไร 4,185
หลังเปลี่ยนเป็นตะกร้า: เพิ่ม/ลดจำนวน ซื้อและขายทั้งตะกร้า เพดาน 10 ชิ้น CAN'T AFFORD และ ON TABLE ถูกต้อง
กดนอกกล่องข้อความเพื่อคุยต่อได้ทั้งตอนรับออเดอร์และตอนส่งมอบ เล่นจบ 1 ออเดอร์ซ้ำได้ 14,185 เท่าเดิม
ไม่มี error ใหม่ (เดิมมี asset 4916510941 และ 203785492 โหลดไม่ได้ และสคริปต์ anim ใน Title ยังอยู่)

### 2026-12-17 ถึง 2026-12-19 — how2egypt: การ์ดจอ 3D รายรุ่น (Blender → Studio ไม่แก้โค้ด)
ปั้นการ์ดจอด้วยสคริปต์ Blender ครบทุกรุ่นในแคตตาล็อก (10 รุ่น) + GTX 1050 Ti (ไม่อยู่ในแคตตาล็อก)
- ขนาดจริงจากหน้าสเปกของรุ่นย่อยเดียวกับ docs/CRITERIA.md (ลิงก์อยู่บนสุดของ build.py แต่ละใบ) ดีไซน์และสีเป็นของเราเอง ไม่มีโลโก้แบรนด์
- `models/GPU/gpu_common.py` เครื่องมือร่วม / `models/GPU/<รุ่น>/build.py` สคริปต์รายใบ ได้ .blend .fbx และภาพเรนเดอร์ 4 มุม
  รัน: `blender --background --python build.py` (`-- none` = ไม่เรนเดอร์) / 1 stud = 89.74 มม. pivot = ปากช่อง PCIe เหมือน GPU.Short เดิม
- ใบพัดเป็นชิ้นแยก (Fan1-3 / FanCap1-3) จุดหมุนอยู่กลางแกน ไว้ทำพัดลมหมุนทีหลัง
- ขาเหล็กแผ่นพับด้านบนทำสั้นกว่าของจริง ไม่งั้นโผล่ทะลุผนังหลังเคส

แก้ใน Studio (ไฟล์ place อยู่นอก git): **ReplicatedStorage.Model.Parts.GPU เพิ่ม 11 Model** (Short / Long เดิมไม่ได้แตะ)
Arc_A380, RTX_3050_6GB, GTX_1660, RX_7600, RTX_3060_12GB, RX_9060_XT, RTX_5060, RX_9070, RX_9070_XT, RTX_5070_Ti, GTX_1050_Ti
- อัปโหลดเป็น asset ในบัญชี how2egypt (Open Cloud) แล้วแก้หลังนำเข้า: ย่อ 100 เท่า, ใส่สีและวัสดุ, หมุนกลับ 180°, Anchored, CanCollide ปิด
  (RTX_5070_Ti ชิ้น Glow ใช้ Neon) → **ห้ามกด Update package** ไม่งั้นที่แก้ไว้หายหมด
- **อีกคนต้อง import การ์ดชุดนี้** (export โฟลเดอร์ GPU เป็น .rbxm จากเครื่อง how2egypt) ถ้าไม่มี เกมยังเล่นได้ปกติเพราะยังไม่มีโค้ดใช้

ตรวจใน Studio (ไม่ได้ playtest): ทุกใบใส่เคส Tower ได้
- ~~เคส Compact ใส่การ์ดยาวไม่ได้~~ **ข้อสรุปเดิมผิด** เพราะการ์ดปั้นผิดสเกล (ใหญ่เกิน 28%) แก้แล้ว ดูบันทึก "แก้สเกลการ์ดจอ + แรม 3D รายรุ่น"
ค้าง: พัดลมหมุน, docs/CRITERIA.md ยังเขียนว่าความยาว A380 190 มม. ไม่มีที่มา
  (มีแล้ว: ASRock Arc A380 Challenger ITX 190 x 124 x 39 มม.)

### 2026-12-19 (ต่อ) — how2egypt: ใช้การ์ดจอรายรุ่นในเกม
- `src/client/UI/PartPreview.luau`: ตาราง `GPU_MODELS` (เปลี่ยนชื่อเป็น `OWN_MODELS` ในบันทึกถัดไป) (id ในแคตตาล็อก → ชื่อ model ใน Model.Parts.GPU) ใช้ทั้งการ์ดหน้า Assemble,
  model บนโต๊ะ / ในเคส และภาพหมุนใน Shop & Ship (ทุกที่เรียก `PartPreview.template`)
- ไฟล์ place ที่ยังไม่มีการ์ดรายรุ่น (เช่นเครื่อง SRCS ก่อน import) → warn ครั้งเดียวแล้วใช้ Short / Long ตามความยาวเหมือนเดิม เกมไม่พัง
- เพิ่มการ์ดจอรุ่นใหม่ในแคตตาล็อก ต้องเพิ่มชื่อใน `GPU_MODELS` ด้วย ไม่งั้นได้ Short / Long
ทดสอบ playtest: 10 รุ่นได้ model ของตัวเองครบ (จำนวน part ตรงกับที่นำเข้า) / id ที่ไม่มีในตาราง ได้ Long + warn ตามที่ออกแบบ
ไม่มี error ใหม่ (asset 4916510941, 203785492 และสคริปต์ anim ใน Title เป็นของเดิม)

### 2026-12-19 (ต่อ) — how2egypt: แก้สเกลการ์ดจอ + แรม 3D รายรุ่น
**สเกลของโมเดลชิ้นส่วนทุกหมวดคือ 89.74 มม. ต่อ stud** (1:70 แล้วย่อ 78%) ใช้ค่านี้กับหมวดต่อไปด้วย
- การ์ดจอ 11 ใบปั้นไว้ที่ 70 มม. ต่อ stud จึงใหญ่เกิน 28% ย่อใน Studio เหลือ 78% แล้ว แก้ `models/GPU/gpu_common.py` และส่งออก .fbx / .blend ใหม่ทุกใบ
  asset ที่อัปโหลดไว้ยังเป็นสเกลเดิม ถ้านำเข้าใหม่จาก asset ID ต้องย่อ 0.0078 (ปกติ 0.01)
- ผลที่สเกลถูก: การ์ดทุกใบใส่ได้ทั้งเคส Tower และ Compact (RX 9070 XT ใน Compact ห่างพัดลมหน้า 0.47 stud) ช่องต่อจอไม่โผล่พ้นผนังหลังแล้ว
- ตัดสินใจ: ยังไม่แก้โมเดลเคส รอปั้นเคสรายรุ่น และให้มีบางเคสเล็กจนใส่การ์ดบางใบไม่ได้ ตาม maxGpuLengthMM (เช่น NR200P 285 มม.)

แรม 5 แบบ ครบทั้ง 6 รุ่นในแคตตาล็อก (FURY Beast DDR4 8GB กับ 16GB ใช้ตัวเดียวกัน) `models/RAM/ram_common.py` + `models/RAM/<รุ่น>/`
- ขนาดมีลิงก์แหล่งใน build.py แต่ละตัว ยกเว้นความหนา 8 มม. ของ Ripjaws V และ Trident Z5 เป็นค่าประมาณ ดีไซน์และสีเป็นของเราเอง
- รอยบาก DDR4 กับ DDR5 อยู่คนละตำแหน่งตามแบบของ Kingston / ราคาและ watt ของแรมยังไม่มีแหล่งอ้างอิง

แก้ใน Studio: **ReplicatedStorage.Model.Parts.RAM เพิ่ม 5 Model** (DDR4 / DDR5 เดิมไม่ได้แตะ) ห้ามกด Update package เหมือนการ์ดจอ
- **อีกคนต้อง import โฟลเดอร์ GPU และ RAM** (export เป็น .rbxm จากเครื่อง how2egypt) ถ้ายังไม่มี เกมใช้แบบรวมแทน
โค้ด: `PartPreview.luau` เปลี่ยน `GPU_MODELS` เป็น `OWN_MODELS` ใช้ได้หลายหมวด (หมวดที่ปั้นแล้วอยู่ใน `OWN_CATEGORIES`)
ทดสอบ playtest: GPU 10 รุ่น + RAM 6 รุ่นได้ model ของตัวเองครบ id ที่ไม่รู้จักได้แบบรวม / ซื้อแล้วประกอบ Compact + H610M + FURY DDR4 2 แท่ง + Arc A380
  ลากลงช่องแล้วตรงจุด snap ไม่มี error ใหม่ (มีแต่ asset 4916510941, 203785492 และสคริปต์ anim ของเดิม)
ค้าง: ภาพแรมสีเข้มบนการ์ดหน้า Assemble เล็กและกลืนกับพื้นหลัง

### 2026-12-19 (ต่อ) — how2egypt: เมนบอร์ด 3D รายรุ่น (Blender → Studio → ใช้ในเกมแล้ว)
ครบ 8 รุ่นตามแคตตาล็อก: `models/Mainboard/mb_common.py` + `models/Mainboard/<รุ่น>/` (build.py, .blend, .fbx, studio.json, ภาพเรนเดอร์) รวม Mini-ITX ของจริงแล้ว
- `studio.json` ช่อง snaps = ตำแหน่งจุดเสียบ (stud) ใช้สร้าง Attachment ชื่อ Snap_CPU / Snap_RAM1-4 / Snap_GPU / Snap_M2 ตอนนำเข้า Studio ต้องหมุนตาม rotY ด้วย (CPU Intel 90 องศา, M.2 180 องศา)
- ขนาดบอร์ดจากหน้าสเปกผู้ผลิต ยกเว้น B550 TOMAHAWK ผู้ผลิตระบุแค่ ATX ใช้ขนาดมาตรฐาน / รูยึดกับระยะสล็อตจากเอกสาร ATX 2.2 / ตำแหน่งชิ้นอื่นดูจากภาพ คลาดเคลื่อนได้ไม่กี่มม.
- ตรวจจาก .fbx: แรมทุกแบบ การ์ดจอทุกรุ่นในแคตตาล็อก CPU และ SSD M.2 เสียบได้ทุกบอร์ดโดยไม่ชน
- ต่างจากบอร์ดเดิมในเกม: สล็อตการ์ดจออยู่ตามตำแหน่งจริง (ช่อง 1 หรือ 2 แล้วแต่รุ่น) / แรม 2 แท่งบนบอร์ด 4 สล็อตลงช่องที่ 2 กับ 4 ตามคู่มือบอร์ดจริง
- ต่างจากของจริงโดยตั้งใจ: M.2 ช่องแรกไม่มีเกราะ ผู้เล่นจะได้เห็น SSD (ตำแหน่งสล็อต PCIe เคยใกล้ขอบหลังเกินไป แก้แล้ว ดูหัวข้อ "พอร์ตเมนบอร์ดชิดช่องหลังเคส")
- ชิ้นที่ขยับได้แยกเป็น MeshPart ของตัวเองแล้ว (ในไฟล์อยู่ในท่าปิดล็อก): SocketLever, SocketPlate (AM4 ไม่มี), RamLatch<สล็อต>A/B, PcieLatch
  จุดหมุน แกน และองศาตอนเปิดอยู่ใน `studio.json` ช่อง moving / ทิศตามคู่มือ ASUS: LGA1700 ฝาเปิดลงล่าง AM5 ฝาเปิดขึ้นบน https://www.asus.com/support/faq/1047659/
  ตรวจแล้วเปิดสุดได้โดยไม่ชนบอร์ด แรม หรือการ์ดจอที่เสียบอยู่ / **ยังไม่มีโค้ดขยับ รอทีมตกลง** (ข้อเสนอ: CPU ผู้เล่นคลิกเปิด-ปิดเอง, RAM และ GPU ล็อกอัตโนมัติ)
- **ย้ายโฟลเดอร์โมเดล** เป็น `models/GPU/`, `models/Mainboard/`, `models/RAM/` ไฟล์ *_common.py อยู่ในหมวดของตัวเอง (RAM กับ Mainboard เรียก GPU/gpu_common.py)

แก้ใน Studio (ไฟล์ place อยู่นอก git): **ReplicatedStorage.Model.Parts.Mainboard เพิ่ม 8 Model** (ATX / mATX เดิมไม่ได้แตะ)
H610M_K_D4, A620M_K, B550M_PRO_VDH, PRO_B760M_A, B550_TOMAHAWK, B650_EAGLE_AX, B650I_LIGHTNING, Z790_TOMAHAWK
- แต่ละตัวมี Attachment Snap_CPU / Snap_M2 / Snap_GPU (ใน PCB) และ Snap_RAM1-4 (ใน RamSlotN) ชื่อเดียวกับบอร์ดเดิม
- ชิ้นที่ขยับได้มี Attribute `HingeAxis` (Vector3) กับ `OpenAngle` (องศา) และ pivot อยู่ที่จุดหมุน
  เปิดด้วย `part:PivotTo(part:GetPivot() * CFrame.fromAxisAngle(HingeAxis, math.rad(OpenAngle)))`
- ห้ามกด Update package เหมือนการ์ดจอและแรม ไม่งั้นสี จุดเสียบ และจุดหมุนหาย
- **อีกคนต้อง import โฟลเดอร์ Mainboard ด้วย** (export เป็น .rbxm พร้อม GPU กับ RAM) ถ้ายังไม่มี เกม warn ครั้งเดียวแล้วใช้ ATX / mATX แบบเดิม
- ผิวเป็น SmoothPlastic ทุกชิ้น เพราะ Metal สะท้อนไฟโต๊ะจนขาวจ้า อ่านชื่อบอร์ดไม่ออก
ตรวจใน Studio ก่อน playtest: CPU แรม 2 แท่ง SSD M.2 ลงจุดเสียบถูกทั้ง 8 บอร์ด การ์ดจอลองกับ Z790 ใบเดียว / คานและฝาเปิดถูกทิศ
โค้ด: `PartPreview.luau` เพิ่มเมนบอร์ด 8 รุ่นใน `OWN_MODELS` และ `Mainboard` ใน `OWN_CATEGORIES` (เพิ่มบอร์ดใหม่ในแคตตาล็อกต้องเพิ่มที่นี่ด้วย)
ทดสอบ playtest: ทั้ง 8 รุ่นขึ้นบนการ์ดและลงจุดในเคส Tower พอดี / Z790 ลาก CPU แรม 2 แท่ง SSD M.2 PSU RTX 5070 Ti ลงครบ 7/7
  เล่นจริง 1 ออเดอร์: ซื้อชุด 9,315 → Compact + H610M + Intel 300 → ส่งได้เกรด A กำไร 4,185 เท่าเดิม / ไม่มี error ใหม่ (มีแต่ asset 4916510941, 203785492 และสคริปต์ anim ของเดิม)
  ไม่ได้ลองลากชิ้นส่วนลงบอร์ด AMD และเคส Mini-ITX ในเกม
ค้าง: ระบบเปิดล็อก CPU (รอทีมตกลง) / ~~ป้าย "NVMe" บน SSD กลับหัว~~ (แก้แล้วตอนปั้น Storage รายรุ่น 2026-12-22)

### 2026-12-19 (ต่อ) — how2egypt: เปลี่ยนเคสทั้งหมวดเป็น ATX 5 รุ่น + ปั้น NZXT H5 Flow
**แคตตาล็อกเคสใหม่** (สเปกจากผู้ผลิต ราคาจาก Pangoly อยู่ใน docs/CRITERIA.md ข้อ 3)
- `case_air_903_base`, `case_h5_flow`, `case_4000d_airflow`, `case_lancool_216`, `case_north` แทน id เดิมทั้ง 4 (`case_matx_budget`, `case_atx_mid`, `case_itx_sff`, `case_atx_full` ไม่มีแล้ว)
- เงินเริ่มต้น 10,000 → **11,000** เพราะชุดที่ถูกที่สุดขึ้นจาก 9,315 เป็น 10,233 (ลูกค้าคนแรกยังเป็น VALORANT เสมอ)
- ทุกเคสใส่ได้ทุกบอร์ดและทุกการ์ดจอ ตอนนี้จึงไม่มีบทเรียนเรื่อง "เคสเล็กเกินไป" ถ้าจะเพิ่มเคสเล็กทีหลัง เสนอ SilverStone SG13 (Mini-ITX ใช้ PSU แบบ ATX รับการ์ดราว 269 มม.)
- ไฟล์: `Case.luau`, `EconomyConfig.luau`, `DevTest.luau` (กติกาเคสเทสด้วยเคสจำลอง) / DevTest ผ่านทั้งชุดใน playtest ไม่มี error ใหม่

**โมเดล** `models/Case/case_common.py` + `models/Case/nzxt_h5_flow/` (build.py, .blend, .fbx, studio.json, ภาพเรนเดอร์) เข้า Studio และใช้ในเกมแล้ว อีก 4 รุ่นยังใช้ model Tower เดิม
- ขนาดจริง 430×225×465 มม. ตำแหน่งช่องหลังเครื่อง ถาด พัดลม และช่องไดรฟ์วัดจากภาพทางการ คลาดเคลื่อนได้ไม่กี่มม. / สีขาว ไม่มีโลโก้
- แกนและจุดหมุนเหมือนเคสเดิม (กลางพื้น บนของเคส = +X ฝากระจก = +Y หน้าเครื่อง = +Z) จุดวาง Snap_Mainboard / Snap_PSU / Snap_HDD / Snap_SSD อยู่ใน studio.json
- ชิ้นที่ขึ้นต้นด้วย `Lid` (กระจก กรอบ ตะแกรงข้าง แผ่นเอียงใต้เคส) คือฝาปิด ตอนนำเข้าต้องซ่อนไว้ ไม่งั้นบังตอนประกอบ ใช้ทำท่าปิดฝาตอนส่งเครื่องได้ทีหลัง
- แยกชิ้นไว้ให้ขยับได้: ฝาช่องการ์ดเสริม `SlotCover1-7`, ใบพัด `FanFront` / `FanRear` (จุดหมุนกลางแกน)
- ต่างจากของจริงโดยตั้งใจ: ไดรฟ์วางนอนให้เห็นทั้งชิ้น (ของจริงเสียบตั้งจากหลังถาด) / รูตะแกรงเป็นแผ่นสีเข้ม ไม่ได้เจาะทะลุ
- ตรวจใน Blender: บอร์ดครบ 8 รุ่น การ์ดจอในแคตตาล็อกครบ 10 รุ่น และกล่องแทน PSU กับ HDD ขนาดเท่า model ในเกม ไม่ชนเคส

แก้ใน Studio (ไฟล์ place อยู่นอก git): **ReplicatedStorage.Model.Parts.Case เพิ่ม Model `NZXT_H5_Flow`** (Tower / Compact เดิมไม่ได้แตะ) asset 135666353423923
- Attachment Snap_Mainboard / Snap_PSU / Snap_HDD / Snap_SSD อยู่ใน `Panel` ชื่อเดียวกับเคสเดิม
- ชิ้น `Lid*` 5 ชิ้นตั้ง Transparency 1, CanQuery ปิด, CastShadow ปิดไว้ ถ้าทำท่าปิดฝาให้เปลี่ยน Transparency กลับ (กระจก `LidGlass` ให้ใส ส่วนชิ้นอื่นทึบ)
- ห้ามกด Update package ไม่งั้นสี จุดวาง และทิศหาย / นำเข้าเคสรุ่นต่อไป: pivot ของ mesh มีการหมุนแฝง 90 องศา ต้องตรวจทิศจากตำแหน่งชิ้นจริง (SlotCover อยู่ -Z, Lid อยู่ +Y)
- **อีกคนต้อง import `Case.NZXT_H5_Flow` ด้วย** (export เป็น .rbxm พร้อม GPU / RAM / Mainboard) ถ้ายังไม่มี เกม warn ครั้งเดียวแล้วใช้ Tower
โค้ด: `PartPreview.luau` เพิ่ม `case_h5_flow` ใน `OWN_MODELS` และให้หมวดที่ยังปั้นไม่ครบใช้ model รายรุ่นได้เฉพาะรุ่นที่มี (ไม่ warn รุ่นที่ยังไม่ปั้น)
ทดสอบ playtest กับ H5 Flow: Z790 + i5-14400 + DDR5 2 แท่ง + PSU 750W + HDD + RX 9070 XT ลากลงครบ 7/7 ตรงจุดทุกชิ้น
  ออเดอร์จริง: ซื้อชุด 10,935 (เหลือ 65) H610M + Intel 300 + DDR4 + SATA SSD + PSU 500W ลงครบ 6/6 กด Submit แล้วเข้าบทสนทนาส่งเครื่อง
  **ยังไม่เห็นหน้าคะแนนและเงินที่ได้** เพราะ playtest ถูกหยุดก่อน / ไม่มี error ใหม่ (มีแต่ asset 4916510941, 203785492 และสคริปต์ anim ของเดิม)
ค้าง: ปั้นอีก 4 รุ่น / เคสสูงกว่าเดิม ขอบบนจึงอยู่หลังแถบ DAY บางส่วน

### 2026-12-19 (ต่อ) — how2egypt: ร่าง Assemble System V2 + เอาปุ่ม Q ออก
- เพิ่ม `docs/ASSEMBLE_V2.md`: สิ่งที่ how2egypt เลือกแล้ว คำถามที่รอ **SRCS ตัดสินใจ** และโมเดลที่ต้องเตรียม ยังไม่มีโค้ดของ V2
- `UIController.luau`: เอาปุ่ม Q ที่ใช้ออกจากหน้า Assemble ออก เหลือปุ่ม Close table อย่างเดียว
  ทดสอบ playtest: กด Q แล้วอยู่หน้าเดิม / กด Close table กลับ Workshop ได้ / ไม่มี error ใหม่ (มีแต่ asset 4916510941, 203785492 และสคริปต์ anim ของเดิม)
- CLAUDE.md ยังเขียนว่ากด Q กลับ Workshop ได้ (2 จุด) ต้องให้คนในทีมแก้
ต่อไป: ปั้นเคสอีก 4 รุ่น → CPU + ฝาพลาสติกซ็อกเก็ต → พัดลมซีพียู → PSU → Storage

### 2026-12-19 (ต่อ) — how2egypt: ปั้นเคส Montech AIR 903 BASE (Blender อย่างเดียว ยังไม่เข้า Studio)
- `models/Case/montech_air_903_base/` (build.py, .blend, .fbx, studio.json, ภาพเรนเดอร์) ขนาดจริง 478×230×493 มม. สีดำ ไม่มีโลโก้
- สเปกและตำแหน่งชิ้นวัดจากภาพทางการ https://www.montechpc.com/air-903-base คลาดเคลื่อนได้ไม่กี่มม. พัดลม 140 มม. 3 ตัวหมุนได้ (`FanRear`, `FanFrontTop`, `FanFrontBottom`)
- ชิ้นที่ต้องซ่อนตอนประกอบ: `LidFrame`, `LidGlass`, `LidShroud` (LidShroud ของจริงถอดไม่ได้ แต่บัง PSU กับไดรฟ์)
- ต่างจากของจริงโดยตั้งใจ: ถาดในสีเทาอ่อนกว่าจริงให้เห็นบอร์ดสีดำ / ไดรฟ์วางนอนให้เห็นทั้งชิ้น / รูตะแกรงเป็นแผ่นสีเข้ม ไม่ได้เจาะทะลุ
- ตรวจใน Blender: บอร์ดครบ 8 รุ่น การ์ดจอในแคตตาล็อกครบ 10 รุ่น และกล่องแทน PSU กับ HDD ไม่ชนเคส
- `docs/ASSEMBLE_V2.md`: พัดลมซีพียู + ซิลิโคนเป็นคำถามข้อ 8 (จบ campaign 1 รอบ เลื่อนเป็นข้อ 9)

### 2026-12-19 (ต่อ) — how2egypt: ปั้นเคส Corsair 4000D Airflow (Blender อย่างเดียว ยังไม่เข้า Studio)
- `models/Case/corsair_4000d_airflow/` ขนาดจริง 453×230×466 มม. สีดำแต้มเหลือง ไม่มีโลโก้ ตะแกรงลายสามเหลี่ยม พัดลม 120 มม. 2 ตัวหมุนได้ (`FanRear`, `FanFront`)
- วัดจากภาพทางการของ Corsair (หน้า/ข้าง) และภาพรีวิว TechPowerUp (หลัง/หลังคา) ลิงก์อยู่ใน build.py คลาดเคลื่อนได้ไม่กี่มม.
- **ไดรฟ์เสียบตั้งในกล่อง 2 ถาดเหมือนของจริง** (HDD ถาดล่าง SSD ถาดบน) เพราะช่องล่างสูงแค่ 94 มม. วาง HDD แบบนอนไม่ได้
  จุด Snap_HDD / Snap_SSD ใน studio.json จึงเป็น `axes` แทน `rotY` ตอนสร้าง Attachment ใช้ `CFrame.fromMatrix(pos, x, y, z)`
  โค้ดวางชิ้นหมุนตามจุดวางอยู่แล้ว แต่ตอนลากยังไม่เข้าที่ ไดรฟ์อาจจมโต๊ะเล็กน้อย **ต้องเช็คใน playtest**
- ชิ้นที่ต้องซ่อนตอนประกอบ: `LidFrame`, `LidGlass`, `LidShroud`
- ต่างจากของจริงโดยตั้งใจ: ถาดในสีเทาอ่อนกว่าจริง / SSD 2.5" อยู่กล่องเดียวกับ HDD (ของจริงยึดหลังถาด มองไม่เห็น)
- ตรวจใน Blender: บอร์ดครบ 8 รุ่น การ์ดจอในแคตตาล็อกครบ 10 รุ่น และกล่องแทน PSU, HDD, SSD ไม่ชนเคส
- `case_common.py`: เพิ่ม `triangles()` (ลายตะแกรงสามเหลี่ยม) และ `DRIVE_UPRIGHT`

### 2026-12-19 (ต่อ) — how2egypt: ปั้นเคส Lian Li LANCOOL 216 สีขาว (Blender อย่างเดียว ยังไม่เข้า Studio)
- `models/Case/lian_li_lancool_216/` ขนาดจริง 480.9×235×491.7 มม. ไม่มีโลโก้ พัดลมหมุนได้ 3 ตัว (`FanRear` 140 มม., `FanFrontTop` / `FanFrontBottom` 160 มม.)
- วัดจากภาพทางการ Lian Li (ตัวขาว) และภาพรีวิว TechPowerUp (ตัวดำ: หลัง หลังคา ใต้เครื่อง) คลาดเคลื่อนได้ไม่กี่มม.
- ไดรฟ์เสียบตั้ง 2 ถาดแบบเดียวกับ 4000D (`axes` ใน studio.json)
- ชิ้นที่ต้องซ่อนตอนประกอบ: `LidFrame`, `LidGlass`, `LidMesh`, `LidHole`
- แสงพัดลมหน้าเป็นสีของรูตะแกรง (`Glow`, `GlowFan`) ตอนเข้า Studio ลองตั้ง Material = Neon ได้
- ต่างจากของจริงโดยตั้งใจ: กล่องไดรฟ์ขยับมาทางหลังราว 35 มม. ให้เห็นไดรฟ์เต็มชิ้น
- ตรวจใน Blender: บอร์ดครบ 8 รุ่น การ์ดจอในแคตตาล็อกครบ 10 รุ่น และกล่องแทน PSU, HDD, SSD ไม่ชนเคส
- `case_common.py`: เพิ่ม `slab()` (ย้ายมาจาก build.py ของ AIR 903 ผลลัพธ์เท่าเดิม) และ `patches()`
- แก้ราคา LANCOOL 216 ใน `Case.luau` 3,470 → 3,870 ให้ตรงกับรุ่นสีขาว (216RW) แหล่งอ้างอิงอยู่ใน CRITERIA ข้อ 3 (งบลูกค้าไม่เปลี่ยน เพราะชุดอ้างอิงเลือกเคสถูกสุด)

### 2026-12-19 (ต่อ) — how2egypt: ปั้นเคส Fractal Design North (Blender อย่างเดียว ยังไม่เข้า Studio) = ครบ 5 เคสในแคตตาล็อก
- `models/Case/fractal_north/` ขนาดจริง 447×215×469 มม. สีดำ หน้าซี่ไม้วอลนัท ฝากระจก ขาและปุ่มทองเหลือง ไม่มีโลโก้ พัดลมหน้า 140 มม. 2 ตัวหมุนได้ (`FanFrontTop`, `FanFrontBottom`) ด้านหลังไม่มีพัดลมเหมือนของจริง
- วัดจากภาพทางการของ Fractal และดูด้านในจากภาพรีวิว TechPowerUp คลาดเคลื่อนได้ไม่กี่มม.
- ชิ้นที่ต้องซ่อนตอนประกอบ: `LidFrame`, `LidGlass`, `LidShroud` / ซี่ไม้ชื่อ `Wood`, `WoodDark` ตอนเข้า Studio ตั้ง Material = Wood ได้
- ไดรฟ์เสียบตั้งซ้อน 2 ชั้นแบบเดียวกับ 4000D (ของจริงเป็นถาดเรียงกันบนพื้นเคส)
- กล่องหน้าทึบยาว 102 มม. บังพัดลมหน้าตอนมองจากด้านบน (เป็นแบบนี้จริง)
- ตรวจใน Blender: บอร์ดครบ 8 รุ่น การ์ดจอในแคตตาล็อกครบ 10 รุ่น และกล่องแทน PSU, HDD, SSD ไม่ชนเคส

### 2026-12-19 (ต่อ) — how2egypt: นำเคส 4 รุ่นเข้า Studio และใช้ในเกมแล้ว (เคสใช้ model รายรุ่นครบ 5 รุ่น)
แก้ใน Studio (ไฟล์ place อยู่นอก git): **ReplicatedStorage.Model.Parts.Case เพิ่ม Model 4 ตัว** (Tower / Compact / NZXT_H5_Flow ไม่ได้แตะ)

| Model | asset | id ในแคตตาล็อก |
|---|---|---|
| `AIR_903_BASE` | 88300810347948 | case_air_903_base |
| `C4000D_AIRFLOW` | 94693179122341 | case_4000d_airflow |
| `LANCOOL_216` | 73856218981241 | case_lancool_216 |
| `FRACTAL_NORTH` | 94471269586653 | case_north |

- **อีกคนต้อง import model ทั้ง 4 ด้วย** (export เป็น .rbxm จากไฟล์ place นี้ อย่าดึงจาก asset ตรงๆ เพราะสี ขนาด และจุดวางแก้ใน Studio) ถ้ายังไม่มี เกม warn ครั้งเดียวแล้วใช้ Tower
- ชิ้น `Lid*` ซ่อนไว้ (Transparency 1, ปิด CanQuery / CastShadow) จุดวาง Snap_* อยู่ใน `Panel` / ห้ามกด Update package
- `Glow` ของ LANCOOL เป็น Neon / `Wood`, `WoodDark` ของ North เป็น Material Wood
โค้ด:
- `PartPreview.luau`: เพิ่มเคส 4 รุ่นใน `OWN_MODELS` และ `Case` ใน `OWN_CATEGORIES` (เพิ่มเคสใหม่ในแคตตาล็อกต้องเพิ่มที่นี่ด้วย)
- `AssembleController.luau`: รองรับไดรฟ์ที่เสียบตั้ง กรอบเขียวนอนราบเสมอ และภาพเงาตอนลากไม่จมโต๊ะ (ชิ้นที่วางราบได้ผลเท่าเดิม)
ทดสอบ playtest (ใส่สต็อกจำลอง ไม่ได้ซื้อจริง): ทุกชิ้นลงตรงจุด ระยะคลาดเคลื่อน 0
- North: Z790 + i5-14400 + DDR5 + PSU 750W + HDD + RX 9070 XT ครบ 7/7
- LANCOOL 216: Z790 + SATA SSD + PSU 750W + RX 9070 XT / 4000D: ชุดเดียวกันแต่ใช้ HDD / AIR 903: H610M + SATA SSD + PSU 500W
- ไม่มี error ใหม่ (มีแต่ asset 4916510941, 203785492, สคริปต์ anim และ StarterPlayerScripts.LocalScript รอ Title นาน ของเดิม) / ไม่ได้กด Submit
ค้าง: ภาพเคสสีดำบนการ์ดหน้า Assemble กลืนกับพื้นหลัง (เรื่องเดียวกับภาพแรมสีเข้ม) / ขอบบนของเคสอยู่หลังแถบ DAY บางส่วน
ต่อไป: CPU 3 ทรง + ฝาพลาสติกซ็อกเก็ต

### 2026-12-19 (ต่อ) — how2egypt: พอร์ตเมนบอร์ดชิดช่องหลังเคส
เดิมผนังหลังเคสห่างขอบบอร์ด 23.7 มม. พอร์ตจึงไม่ถึงช่อง I/O เพราะวางผนังตามขาเหล็กการ์ดจอของโมเดลชุดแรก
ตามสเปก ATX 2.2 (รูปที่ 4) ระยะนี้ต้องเป็น 2.1 ± 0.25 มม. https://xdevs.com/doc/_PC_HW/Form_factors/atx2_2.pdf ตอนนี้ใช้ 2.35 มม. (ขาเหล็กการ์ดจอจะได้ไม่ทับขอบบอร์ด)
- เมนบอร์ด 8 รุ่น: สล็อต PCIe ทุกช่องและ `Snap_GPU` เลื่อนเข้าด้านใน 21.35 มม. (`BRACKET` ใน `mb_common.py`) ชิ้นเล็กที่ขวางแนวสล็อตขยับให้พ้นใน B550M, B650, B650I, B760M, Z790
- เคส 5 รุ่น: จุดวางบอร์ดและเสารองเลื่อนไปทางผนังหลัง 21.35 มม. (`BOARD_O`) การ์ดจออยู่ที่เดิมเทียบกับเคส ไม่ได้แก้โมเดลการ์ดจอ

แก้ใน Studio (ไฟล์ place อยู่นอก git):
- **ReplicatedStorage.Model.Parts.Mainboard แทนที่ 8 Model ด้วย asset ชุดใหม่** ชื่อเดิม จุดเสียบและ Attribute เหมือนเดิม (ATX / mATX เดิมไม่ได้แตะ)

| Model | asset ใหม่ |
|---|---|
| `H610M_K_D4` | 82045532417318 |
| `A620M_K` | 76616634738293 |
| `B550M_PRO_VDH` | 136968080832896 |
| `PRO_B760M_A` | 120755209469715 |
| `B550_TOMAHAWK` | 105276018824353 |
| `B650_EAGLE_AX` | 85190588568988 |
| `B650I_LIGHTNING` | 121532703124403 |
| `Z790_TOMAHAWK` | 134066500565215 |

- **ReplicatedStorage.Model.Parts.Case 5 รุ่นใหม่:** เลื่อน `Standoff` กับ `Panel.Snap_Mainboard` แกน Z ไป -0.2379 stud ไม่ได้อัปโหลดใหม่ รอยรูสำรองบนถาด (ชิ้น `Hole`) จึงเยื้องจากไฟล์ใน models/ 21 มม.
- **อีกคนต้อง import โฟลเดอร์ Mainboard และ Case ใหม่พร้อมกัน** (.rbxm จากไฟล์ place นี้) ถ้าเปลี่ยนแค่อย่างเดียว การ์ดจอจะเลื่อนผิดที่
ตรวจ: Blender เคส 5 × บอร์ด 8 × การ์ดจอในแคตตาล็อก 10 ไม่ชนกัน และการ์ดจอไม่ชนบอร์ดหรือแรมทุกแบบ
  playtest (สต็อกจำลอง): AIR 903 + H610M + Intel 300 + DDR4 + NVMe + PSU 750W + RX 9070 XT ครบ 7/7 คลาดเคลื่อน 0 ไม่มี error ใหม่ / ไม่ได้ลองบอร์ดและเคสรุ่นอื่นในเกม (เช็คตำแหน่งจุดเสียบแล้ว)

### 2026-12-19 (ต่อ) — how2egypt: ปั้น CPU 3 ทรง + ฝาพลาสติกซ็อกเก็ต 2 แบบ
ไฟล์อยู่ใน `models/CPU/` เครื่องมือร่วม `cpu_common.py` (มีลิงก์แหล่งอ้างอิงครบ)

| โฟลเดอร์ | ขนาด (มม.) | ด้านล่าง | สามเหลี่ยม |
|---|---|---|---|
| `lga1700` | 45 x 37.5 | 1700 จุดสัมผัส | 6,296 |
| `am5` | 40 x 40 | 1718 จุดสัมผัส | 7,356 |
| `am4` | 40 x 40 | 1331 ขา | 10,201 |
| `cover_lga1700`, `cover_am5` | 45.8 x 59.8 และ 41 x 52.4 | | 3,060 |

- จุดหมุนเดิม (กลางใต้แผ่นฐาน) วางที่ `Snap_CPU` ได้เลย ตัวหนังสือตั้งตรงตามบอร์ดทั้งสามแบบ
- ชื่อรุ่นไม่ได้อยู่ในเมช (ชื่อในภาพ render เป็นตัวอย่าง) ในเกมอยู่บนแผ่นใส `Nameplate` เหนือฝาโลหะ โค้ดเขียนชื่อให้
- ขนาดฐานและจำนวนขามีแหล่งระบุ / รูปฝาโลหะวัดจากภาพถ่าย / **ค่าประมาณ ไม่มีแหล่ง:** ความสูงรวม AM4 กับ AM5 (5.4) และความยาวขา AM4 (2.0)
- ต่างจากของจริง: ฝาโลหะ LGA1700 สั้นลง 1 มม. ให้ลอดช่องแผ่นล็อกของบอร์ดเรา / ฝาพลาสติก AM5 หันลิ้นและตัวหนังสือให้ผู้เล่นอ่านออก
ตรวจกับบอร์ดทั้ง 8 รุ่นใน Blender: วาง CPU ลงตรงๆ ปิดแผ่นล็อกทับ และเปิดแผ่นล็อกพร้อมฝาพลาสติก ไม่มีชิ้นไหนชน (ส่วนที่จมในซ็อกเก็ตมีแค่ขา AM4 กับตัวเก็บประจุใต้ LGA1700 มองไม่เห็นตอนใส่แล้ว)

แก้ใน Studio (ไฟล์ place อยู่นอก git):

| Instance ใหม่ | ชนิด | asset |
|---|---|---|
| `ReplicatedStorage.Model.Parts.CPU.LGA1700` | Model | 81611279312661 |
| `ReplicatedStorage.Model.Parts.CPU.AM5` | Model | 80812027514172 |
| `ReplicatedStorage.Model.Parts.CPU.AM4` | Model | 99666149949781 |
| `ReplicatedStorage.Model.Parts.SocketCover` | Folder | |
| `ReplicatedStorage.Model.Parts.SocketCover.LGA1700` | Model | 107956627065072 |
| `ReplicatedStorage.Model.Parts.SocketCover.AM5` | Model | 138702313657691 |

- **อีกคนต้อง import โฟลเดอร์ CPU และ SocketCover ด้วย** (export เป็น .rbxm จากไฟล์ place นี้ อย่าดึงจาก asset ตรงๆ เพราะสี ขนาด ป้ายชื่อ และ `Snap_Cooler` ทำใน Studio) ถ้ายังไม่มี เกม warn ครั้งเดียวแล้วใช้ Intel / AMD เดิม
- CPU มี Attachment `Snap_Cooler` ใน `IHS` (จุดวางพัดลม ยังไม่มีโค้ดใช้) / `SocketCover` เตรียมไว้ให้ Assemble V2 ยังไม่มีโค้ดใช้ / ห้ามกด Update package
- ไม่ได้แตะ Intel / AMD เดิม (ใช้เป็นตัวสำรอง)
โค้ด: `PartPreview.luau` เลือก model ซีพียูตามซ็อกเก็ต และเขียนชื่อรุ่นลงป้าย เพิ่มซีพียูใหม่ในแคตตาล็อกไม่ต้องแก้ไฟล์นี้ ถ้าใช้ซ็อกเก็ตเดิม
ทดสอบ playtest (สต็อกจำลอง เคส H5 Flow): Z790 + i5-14600KF / B650 + 7800X3D / B550 TOMAHAWK + 5800X3D ลงตรงจุด ตำแหน่งและทิศคลาดเคลื่อน 0 ชื่อถูกและพอดีป้ายทั้ง 12 รุ่น
  ไม่มี error ใหม่ (มีแต่ asset 4916510941, 203785492 และสคริปต์ anim ของเดิม) / ไม่ได้ลองบอร์ดอีก 5 รุ่นในเกม และไม่ได้กด Submit
ข้อจำกัด: ภาพเล็กบนการ์ดไม่มีชื่อบนฝา เพราะ ViewportFrame ไม่แสดง SurfaceGui
ต่อไป: พัดลมซีพียู (รอสรุปข้อ 8 ใน ASSEMBLE_V2.md กับ SRCS) ระหว่างรอทำ PSU และ Storage ได้

### 2026-12-21 — SRCS: ตัดสินใจเรื่องพัดลมซีพียู (เอกสารอย่างเดียว)
- **พัดลมซีพียูแถมมากับ CPU** ไม่เป็นหมวดใหม่ ไม่ต้องซื้อแยก → how2egypt เริ่มปั้นพัดลมได้เลย
- ยังไม่ได้ตัดสินใจ: ซิลิโคน และคำถามข้ออื่นใน docs/ASSEMBLE_V2.md

### 2026-12-21 (ต่อ) — SRCS: Assemble System V2 รอบแรก
SRCS เลือก: ใส่ CPU แบบคลิกทีละขั้น / ชิ้นอื่นคลิกการ์ดแล้วติดตั้งเลย / แรมกดค้างลากลงทีละแท่งจนล็อก / แผงอยู่ซ้ายเหมือนเดิม (ดู docs/ASSEMBLE_V2.md)

- **กล้อง**: คลิกขวาค้างลาก = หมุนรอบเคส ลูกกลิ้ง = ซูม ติดตั้งชิ้นไหนกล้องซูมไปที่ช่องนั้นแล้วถอยกลับเอง
- **เคส**: วางแล้วตั้งอยู่และปิดฝา ถอดฝาโดยคลิกที่ฝาหรือปุ่ม REMOVE LID กด LAY CASE DOWN ให้นอน ต้องครบทั้งคู่ก่อนวางชิ้นอื่น
- **CPU**: LGA1700 / AM5 มี 5 ขั้น (คาน → ฝาโลหะ → วาง → ปิดฝา ฝาพลาสติกเด้งออก → กดคาน) AM4 มี 3 ขั้น
- **แรม**: กดค้างแล้วลากลงทีละแท่งจนล็อก ช่วงท้ายฝืดและสลักค่อยๆ หุบ ปล่อยก่อนล็อก = ลอยกลับ กล้องเฉียงให้เห็นหน้ากว้างของแท่ง
- **มุมกล้อง**: มองจากด้านบนเฉพาะตอนเคสนอน เข้าโต๊ะและเลือกเคสใช้มุมด้านหน้าเดิม
- การ์ดจอ SSD PSU เมนบอร์ด เลื่อนลงเสียบเอง
- กด CANCEL หรือ Close table กลางขั้นตอน = คาน ฝา และของในคลังกลับเหมือนเดิม
- เลิกลากวาง: เอาชิ้นออกโดยคลิกการ์ด PICKED ซ้ำ (ลากออกจากโต๊ะไม่ได้แล้ว)
- Submit แล้วเคสปิดฝาและตั้งขึ้นเองก่อนส่ง
- ปุ่ม HIDE PARTS / REMOVE LID / LAY CASE DOWN และแถบบอกขั้นตอน สร้างด้วยโค้ด (mockup)

ไฟล์ใหม่: `Assemble/Workbench`, `Assemble/Installer`, `Camera/OrbitCamera`
ไฟล์ที่แก้: `UI/AssembleController` (ย้ายส่วน model ออก ตัดลากวาง), `Camera/CameraController`, `UI/UIAnimator` (เพิ่ม animate และขอบ Left), `UI/UIController`, `Interaction/InteractionService` (เพิ่ม drag)
**ไม่มี Remote ใหม่ ไม่แก้จุดเชื่อม ไม่แก้ไฟล์ place** (Workspace.CamPart3 เป็น part ทึบบังกล้องที่หมุน โค้ดซ่อน CamPart ทุกตัวตอนรันเกมแล้ว)

ทดสอบใน Studio: ออเดอร์เต็มรอบ LGA1700 ได้เกรด A 100 คะแนน กำไร 4,567 / AM4 + ยกเลิกกลางทาง / AM5 ครบ 5 ขั้น / แรมบอร์ด 2 และ 4 ช่อง
/ การ์ดจอ Arc A380 / ตั้งเคสพร้อมชิ้นข้างใน / ออกจากโต๊ะกลางทาง / ทั้ง 5 เคสตั้งและปิดฝาถูกต้อง ไม่มี error ใหม่ (warn เดิม: asset 4916510941, 203785492, 81504106 และสคริปต์ Title anim)

ยังไม่ได้ทดสอบ
- **หมุนกล้องด้วยเมาส์จริง** เมาส์จำลองของ MCP หมุนไม่ได้ ซูมเทสแล้ว
- แรม 4 แท่ง / NVMe, HDD / การ์ดจอยาว / จอเล็กกว่า 1920×1080

ยังค้าง: มินิเกมจับจังหวะ, challenge + บทลงโทษ, พัดลมซีพียู, ซิลิโคน, เสียง (คาน ฝา สลัก), UI จริง
CLAUDE.md อัปเดตแล้ว (SRCS อนุญาต): หน้าประกอบ V2, คลังสินค้า, Desktop, หน้าคะแนน และระบบส่งเครื่อง กฎการทำงานไม่เปลี่ยน

### 2026-12-21 (ต่อ) — SRCS: ทั้งเกมเป็นดอลลาร์สหรัฐ + ราคาจริงครบทุกหมวด
- ราคาทุกชิ้นเป็น USD ของวันที่ 3 ธ.ค. 2026 จาก Pangoly ปัดเป็นดอลลาร์เต็ม (เคสใช้ราคาเฉลี่ยของ how2egypt เหมือนเดิม) ลิงก์รายรุ่นอยู่ใน docs/Semester 2/references.txt ข้อ 2
- **เปลี่ยน 7 รุ่น** เพราะรุ่นเดิมไม่มีราคา:

| id | เดิม | ใหม่ |
|---|---|---|
| `mb_b760m_ddr5` | MSI PRO B760M-A WIFI | MSI PRO B760M-P |
| `ram_ddr4_8gb_3200` | Kingston FURY Beast 8GB | Crucial DDR4 8GB (2x4GB) |
| `ram_ddr5_64gb_5600` → **`ram_ddr5_64gb_6600`** | Corsair Vengeance 64GB 5600 | Corsair Vengeance 64GB 6600 |
| `psu_500w_std` | Cooler Master Elite 500 | Thermaltake Smart 500W |
| `psu_550w_bronze` | Antec CSK550 | MSI MAG A550BN |
| `psu_650w_bronze` | Corsair CV650 | MSI MAG A650BN |
| `psu_850w_platinum` | Seasonic PRIME PX-850 | be quiet! Power Zone 2 850W |

- เงินใหม่: เริ่มเกม $500 / อัปเกรด $10-20-30 / รางวัลเควส $25-40-50-60-75 / งบลูกค้าปัดเป็นหลัก $10 สูตรเงินไม่เปลี่ยน
- ข้อความทุกหน้าเป็น `$` ผ่าน `Format.money` (ใหม่) บทพูดลูกค้าไม่มีคำว่า baht แล้ว
- คะแนนแรมคิดใหม่ (Corsair 6600 = 100)
ไฟล์: `Data/Components/*` ทั้ง 7, `EconomyConfig`, `UpgradeConfig`, `QuestConfig`, `RequestGenerator`, `RequestDialogue`, `DevTest`, `Format`, controller ที่แสดงเงินทั้ง 8 ตัว, `PartPreview`
`Types.luau` และ `EconomyRules.luau` แก้แค่คอมเมนต์ / ไม่มี Remote ใหม่ ไม่แก้ไฟล์ place

ทดสอบใน Studio: DevTest ผ่านทั้งชุด / เล่น 1 ออเดอร์ได้เกรด A ลูกค้าจ่าย $640 ต้นทุน $441 กำไร $199 เงิน 59 → 699 / Shop & Ship, Upgrade, Assemble, เควส, หน้าคะแนนแสดง `$` ถูกต้อง ไม่มี error ใหม่
  (ออเดอร์นี้ประกอบถึงขั้นแรมแล้วส่งด้วยคำสั่ง ไม่ได้กดประกอบจนครบ)

**ฝาก how2egypt**
- แรม Crucial ใช้ model `DDR4` แบบทั่วไป และ B760M-P ใช้ model `PRO_B760M_A` เดิมไปก่อน ถ้าปั้นรุ่นใหม่ให้แก้ใน `PartPreview`
- PSU 4 รุ่นเปลี่ยนยี่ห้อ ก่อนปั้น PSU ให้ดูตารางข้างบน

**เรื่องสมดุลที่ควรรู้:** Ryzen 5 5600 เป็นคำตอบที่ถูกที่สุด 9 จาก 12 โจทย์ (เดิม 6) เพราะ B550M ถูกกว่า H610M ในวันอ้างอิง

### 2026-12-21 (ต่อ) — SRCS: พัดลมซีพียู (โมเดลชั่วคราว) + ขั้นวางพัดลม
- ใส่ CPU เสร็จแล้วพัดลมลอยขึ้นมาเหนือ CPU คลิกแล้วเลื่อนลงวางบนฝาโลหะ หมุด/น็อต 4 มุมกดลงเอง → LGA1700 / AM5 เป็น 6 ขั้น, AM4 เป็น 4 ขั้น
- แถมมากับ CPU ตามที่ตกลง: ไม่มีราคา ไม่นับในคลัง ไม่มีหมวดใหม่ เอา CPU ออกหรือ CANCEL แล้วพัดลมหายไปด้วย
- Intel ขอบฟ้าแกนทองแดง ยึดด้วยหมุด / AMD ขอบส้มแกนอลูมิเนียม ยึดด้วยน็อต ไม่มีโลโก้ **ขนาดเป็นค่าประมาณ ไม่ได้มาจากสเปกผู้ผลิต**
ไฟล์: `Assemble/Installer` (installCooler), `Assemble/Workbench` (coolerTemplate, coolerTarget), `models/Cooler/build_placeholder.luau` (ใหม่) ไม่มี Remote ใหม่ ไม่แก้จุดเชื่อม

**ต้องเพิ่ม instance นี้ในไฟล์ place ของอีกคนด้วย**

| path | ชนิด |
|---|---|
| `ReplicatedStorage.Model.Parts.Cooler` | Folder |
| `ReplicatedStorage.Model.Parts.Cooler.LGA1700` | Model |
| `ReplicatedStorage.Model.Parts.Cooler.AM5` | Model |
| `ReplicatedStorage.Model.Parts.Cooler.AM4` | Model |

วิธีเพิ่ม: เปิดไฟล์ place โหมด Edit แล้ววางเนื้อหา `models/Cooler/build_placeholder.luau` ลงใน Command Bar แล้ว Save ถ้ายังไม่มี เกม warn ครั้งเดียวแล้วข้ามขั้นนี้

**ฝาก how2egypt:** ตัวจริงให้แทนที่ด้วยชื่อเดิม ข้อตกลงของ model อยู่หัวไฟล์ build_placeholder (จุดหมุน และชื่อ `Fastener*`)

ทดสอบใน Studio (เคส AIR 903): LGA1700, AM5, AM4 วางได้ครบขั้น / ลากแรมข้างพัดลมได้ / ตั้งเคสและปิดฝาไม่ทะลุ / CANCEL ที่ขั้นพัดลมและเอา CPU ออกแล้วกลับเหมือนเดิม / ไม่มีโมเดลแล้วข้ามขั้น ไม่มี error ใหม่
ดูด้วยตาบนบอร์ดทั้ง 8 รุ่นพร้อมแรมเต็มช่องแล้วไม่เห็นชนกัน (B650I ชิดแรมที่สุด) ยังไม่ได้ลองกับเคสอีก 4 รุ่น

### 2026-12-22 — SRCS: ตอบคำถามที่ค้างของ Assemble V2 (เอกสารอย่างเดียว)
- ยืนยันแบบที่เกมทำอยู่ ไม่ต้องแก้โค้ด: ถอดฝา/นอนเคสลำดับไหนก็ได้ / กล้องซูมตอนคลิกการ์ดรุ่น / Submit แล้วเกมปิดฝาและตั้งเคสให้ / แผงขวาซ่อนไม่ได้
- ร่างของ how2egypt หน้า 5-6: กล่อง "CPU" คือเคส และ "shipped" คือ skipped
- **มีขั้นทาซิลิโคน** คลิกทา 1 ขั้นก่อนวางพัดลม (ยังไม่ทำ) → how2egypt ต้องปั้นหลอดซิลิโคนกับคราบบนฝาโลหะ CPU
- ยังเปิดอยู่: ข้อ 9 "เล่น campaign จบ 1 รอบ" นับจากอะไร
รายละเอียดอยู่ใน docs/ASSEMBLE_V2.md หัวข้อ "SRCS ตัดสินใจแล้ว" ข้อ 7-12

### 2026-12-22 (ต่อ) — how2egypt: จดการตัดสินใจของ SRCS เรื่องพัดลม (เอกสารอย่างเดียว)
- ข้อ 13: ผู้เล่นยึดพัดลมซีพียูเองทีละมุมตามลำดับทแยง Intel กดหมุด / AMD ขันน็อต (ตอนนี้กดลงเองทั้ง 4 มุม)
- ข้อ 14: พัดลมเคสแถมมากับเคส ผู้เล่นยึดน็อตเอง ไม่มีขั้นเสียบสาย ใส่ไม่ครบส่งไม่ได้
- ข้อ 15: ยึดผิดลำดับทแยง = มุมนั้นไม่ขยับ มี Hint ไม่มีบทลงโทษใน campaign
- ข้อ 16: พัดลมเคสใส่เป็นอย่างสุดท้ายหลังชิ้นอื่นครบ / ข้อ 17: ขันน็อตพัดลมเคสทุกตัว ลำดับไหนก็ได้
- ข้อ 18: บังคับลำดับเฉพาะชิ้นที่ต่อกัน (เคส → เมนบอร์ด → แรม, CPU / CPU → ซิลิโคน → พัดลมซีพียู) PSU, Storage, การ์ดจอ ใส่ตอนไหนก็ได้
- งานโมเดล how2egypt: พัดลมซีพียูตัวจริงต้องแยกหมุด/น็อตชิ้นละมุม, แยกพัดลมออกจากเคสทั้ง 5 รุ่น
ไม่ได้แก้โค้ด / ไฟล์ place / Remote

### 2026-12-22 (ต่อ) — how2egypt: ปั้นหลอดซิลิโคน + หยด + คราบ แล้วนำเข้า Studio (ยังไม่มีโค้ดใช้)
- `models/ThermalPaste/` (build.py, .blend, .fbx, render_*.png, studio.json) ใช้ helper ของ models/CPU/cpu_common.py
- หลอดยาว 84 หนา 10 มม. ไม่มียี่ห้อ (ขนาดประมาณ หาขนาดตัวหลอดจริงไม่เจอ) / หยดเท่าเม็ดถั่ว 5 มม. ตรงกลางฝาโลหะ ทุกซ็อกเก็ต / คราบแผ่ราว 19 มม. หนา 0.1
  สีซิลิโคนเข้มกว่าฝาโลหะให้มองเห็น / 1,908 tris รวม / ภาพบน CPU ทั้ง 3 ซ็อกเก็ต: render_on_cpu.png
- ตัดสินใจ: ทาเองไม่มีข้อความอธิบาย (เรื่องพัดลมแถมทาซิลิโคนมาแล้ว how2egypt ใส่เป็น facts ทีหลัง)

แก้ใน Studio (ไฟล์ place อยู่นอก git) asset Thermal Paste `94185369697946` (asset เดียว แยกเป็น 3 model ใน Studio):

| Instance ใหม่ | ชนิด | จุดหมุน |
|---|---|---|
| `ReplicatedStorage.Model.Parts.ThermalPaste` | Folder | |
| `ReplicatedStorage.Model.Parts.ThermalPaste.Syringe` | Model (Nozzle, Barrel, Label, Flange, Plunger) | ปลายหัวฉีด ด้านบน = +Y |
| `ReplicatedStorage.Model.Parts.ThermalPaste.Dot` | Model (PasteDot) | กลางฐานหยด → วางที่ `Snap_Cooler` |
| `ReplicatedStorage.Model.Parts.ThermalPaste.Spread` | Model (PasteSpread) | กลางฐาน → วางที่ `Snap_Cooler` แทน Dot ตอนพัดลมกดลง |

- **อีกคนต้อง import โฟลเดอร์ ThermalPaste ด้วย** (export .rbxm จากไฟล์ place นี้ อย่าดึงจาก asset ตรงๆ เพราะตอนนำเข้าต้องย่อ 0.01 แยก model ตั้งสีและจุดหมุนใน Studio)
- ทุกชิ้น SmoothPlastic, Anchored, ปิด CanCollide / CanTouch / CanQuery ไม่มี PackageLink
- เช็คใน Studio: ขนาดตรงกับ Blender, วางที่ `Snap_Cooler` ของ LGA1700 / AM5 / AM4 แล้วอยู่บนผิวฝาโลหะพอดีและตรงกลาง
ค้าง: ขั้นทาซิลิโคนใน Installer (ทำแล้ว ดูหัวข้อถัดไป)

### 2026-12-22 (ต่อ) — how2egypt: ขั้นทาซิลิโคนในหน้า Assemble
- `src/client/Assemble/Workbench.luau`: `pasteTemplates()` หา `Model.Parts.ThermalPaste.Syringe / Dot / Spread` (ไม่ครบ = warn ครั้งเดียว แล้วข้ามขั้นทา)
- `src/client/Assemble/Installer.luau`: `applyPaste` ก่อนวางพัดลม (คลิกหลอดที่ลอยอยู่ → หลอดลงมา หยดโตจากฐาน ก้านกดเลื่อนลง → หลอดยกขึ้นจางหายไป)
  `installCooler` รับหยดมา พัดลมแตะฝาแล้วสลับหยดเป็นคราบที่ถูกกดแผ่ / หยด คราบ หลอด เป็นลูกของ model CPU เอา CPU ออกหรือ CANCEL แล้วหายไปด้วย
  ค่าระยะและเวลาอยู่บนสุดของ Installer (SYRINGE_HOVER, SQUEEZE_TIME, PLUNGER_TRAVEL ...)
- ขั้น CPU: LGA1700 / AM5 6 → 7 ขั้น, AM4 4 → 5 ขั้น (ข้อความ "Apply thermal paste to the CPU")
- Playtest: LGA1700 (Z790 + i5-14600KF) 7/7, AM5 (B650 + 7800X3D) ถึงขั้น 6/7 แล้ว CANCEL = หลอดหายไม่มีชิ้นค้าง, AM4 (B550 + Ryzen 5 5600) 5/5
  หยดและคราบอยู่ตรง `Snap_Cooler` พอดี (ระยะคลาด 0) / เอา CPU ออก = ซิลิโคนหายหมด / console ไม่มี warn/error ใหม่
- (แก้ CLAUDE.md แล้ว 2026-12-22) CLAUDE.md ยังเขียนว่า "LGA1700 / AM5 6 ขั้น, AM4 4 ขั้น" ต้องแก้เป็น 7 / 5 (รอ how2egypt แก้เอง)

### 2026-12-22 (ต่อ) — how2egypt: พัดลมซีพียูตัวจริง + ขายึดบอร์ด AMD หายตอนวางพัดลม
ตัดสินใจ (how2egypt): Intel = Laminar RM1, AMD = Wraith Stealth ตัวเดียวทั้ง AM5 / AM4, ขายึดพลาสติกของบอร์ด AMD หายเองตอนวางพัดลม (ไม่มีขั้นถอด),
บอร์ด Intel ไม่มีรูยึดให้เห็นก็ปล่อยไว้, ในเกม CPU ทุกรุ่นแถมพัดลม (ของจริงรุ่น K / KF, 7800X3D, 9950X ไม่แถม)
- `models/Cooler/cooler_common.py` + `laminar_rm1/` + `wraith_stealth/` (build.py, .blend, .fbx, render_*.png, studio.json) แหล่งอ้างอิงอยู่หัว build.py
  RM1 สูง 47 กว้าง 95 มม. หมุดกด 4 มุม (7,720 tris) / Wraith Stealth สูง 54 มม. น็อตสปริง 4 มุม (9,696 tris) ขนาดย่อยเป็นค่าประมาณ
- `models/Mainboard/mb_common.py`: ขายึด AMD แยกกลุ่มเป็น `Bracket` / `BracketScrew` แล้ว build บอร์ด AMD 5 รุ่นใหม่ (A620M-K, B550M PRO-VDH, B550 TOMAHAWK, B650 EAGLE AX, B650I LIGHTNING)
- `models/Cooler/build_placeholder.luau`: ใส่คำเตือนว่าเลิกใช้แล้ว (รันแล้วตัวจริงจะถูกแทน)
- `src/client/Assemble/Workbench.luau`: `fadeBracket(amount)` / `remove("CPU")` คืนขายึด
- `src/client/Assemble/Installer.luau`: ขายึดจางหายระหว่างพัดลมลอยลงมา

แก้ในไฟล์ place (อยู่นอก git):
| path | ชนิด | หมายเหตุ |
|---|---|---|
| `ReplicatedStorage.Model.Parts.Cooler.LGA1700 / AM5 / AM4` | Model | แทนตัวชั่วคราว ชื่อเดิม ชิ้น: Core, Fins, Shroud, Fan, FanCap, Fastener1-4 + PinFoot (Intel) / Spring (AMD) |
| `ReplicatedStorage.Model.Parts.Mainboard.<บอร์ด AMD 5 รุ่น>.<ชื่อเดียวกัน>` | MeshPart | Plastic / Metal เปลี่ยนเป็นตัวที่ไม่มีขายึด + เพิ่ม `Bracket`, `BracketScrew` (ชิ้นอื่น จุดเสียบ ชิ้นที่ขยับได้ เหมือนเดิม) |
- asset: Intel 118457370889198, AMD 99993159109556, บอร์ด A620M-K 73293994915423, B550M PRO-VDH 77559169173994, B550 TOMAHAWK 128692989550589,
  B650 EAGLE AX 111343074416089, B650I LIGHTNING 140006345220777 (นำเข้าต้องย่อ 0.01 / บอร์ดจัดตำแหน่งด้วย PCB เดิม คลาดไม่เกิน 0.00002 stud)
- **อีกคนต้อง import โฟลเดอร์ Cooler และบอร์ด AMD 5 รุ่นใหม่ด้วย** (export .rbxm จากไฟล์ place นี้) ถ้ายังใช้บอร์ดเก่า เกมไม่พัง แค่ขายึดไม่หาย
- Playtest: B650 + Ryzen 5 7600 ครบ 7/7 ขายึดหายตอนพัดลมลงมา เอา CPU ออก = ขายึดกลับมา / Z790 + i5-14400 ครบ 7/7 พัดลมตรง `Snap_Cooler` (คลาด 0) ทั้งสองแบบ
  console ไม่มี warn/error ใหม่
- เช็คระยะกับแรม: H610M-K ชิดแรมรุ่นสูงพอดี 0 มม. / บอร์ดอื่นห่าง 8-19 มม. / B650I LIGHTNING เคยทับ แก้แล้ว (ดูหัวข้อถัดไป)
- (แก้ CLAUDE.md แล้ว 2026-12-22) CLAUDE.md ยังเขียนว่าพัดลมใน `Model.Parts.Cooler` เป็น "ชั่วคราว สร้างจาก models/Cooler/build_placeholder.luau" (รอ how2egypt แก้เอง)
ค้าง: ยึดหมุด/น็อตทีละมุมตามลำดับทแยง (ข้อ 13, 15)

### 2026-12-22 (ต่อ) — how2egypt: B650I LIGHTNING ย้ายซ็อกเก็ตและสล็อตแรมตามบอร์ดจริง
- โมเดลเดิมวางสล็อตแรมห่างกลางซ็อกเก็ตแค่ 42.5 มม. ขอบพัดลม Wraith Stealth เลยทับแรม 7-8 มม.
- วัดจากภาพมุมบนของ LDLC เทียบรูยึด ITX 4 รู: กลางซ็อกเก็ต (86.4, 69.6) มม. สล็อตแรม 142.4 / 151.7 มม. (ห่าง 56 มม.) ค่าคลาดราว ±1 มม.
- `models/Mainboard/b650i_lightning/build.py`: am5(86.5, 69.5), ram 142.4 / 151.7 (d 76), 24 พิน / SATA / header ริมขวาเลื่อนไปขวา 2-6 มม. แล้ว build ใหม่ (.blend .fbx studio.json render_top.png)
- asset ใหม่ 92723045702782 (แทน 140006345220777)

แก้ในไฟล์ place (อยู่นอก git):
| path | ชนิด | หมายเหตุ |
|---|---|---|
| `ReplicatedStorage.Model.Parts.Mainboard.B650I_LIGHTNING.B650I_LIGHTNING` | Model | แทนทั้งตัว (27 MeshPart) สี/วัสดุ/Attribute คัดจากของเดิม จุดหมุนชิ้นที่ขยับได้และ Snap_* ตาม studio.json ใหม่ ชิ้นที่ไม่ได้ย้ายคลาดเดิมไม่เกิน 0.00001 stud |
- **อีกคนต้อง import บอร์ด B650I_LIGHTNING ตัวนี้ด้วย** (export .rbxm) ถ้าใช้ตัวเก่า พัดลมจะทับแรม
- Playtest: H5 Flow + B650I + Ryzen 5 7600 ครบ 7/7 + แรม DDR5 2 แท่ง ขอบพัดลมห่างแรม 4.9 มม. (วัดในเกม) console ไม่มี warn/error ใหม่

### 2026-12-22 (ต่อ) — how2egypt: ยึดพัดลมซีพียูทีละมุมตามลำดับทแยง (ASSEMBLE_V2 ข้อ 13, 15)
- `src/client/Assemble/Installer.luau`: พัดลมลงบน CPU แล้ว 4 มุมเรืองเขียวพร้อมกัน มุมแรกเลือกได้ มุมถัดไปต้องเป็นมุมทแยง (1 ↔ 3, 2 ↔ 4)
  คลิกผิด = มุมไม่ขยับ + onWarn / Intel กดหมุดลง, AMD หมุนน็อต 3 รอบลง / นับเป็นขั้นเดียวกับวางพัดลม (แบบ ก) จำนวนขั้นยัง 7 / 5
  จุดเขียวเปลี่ยนเป็นมีพร้อมกันหลายจุดได้ (addHotspot) / Callbacks เพิ่ม onWarn
- `src/client/UI/AssembleController.luau`: onWarn = ข้อความเตือนสีแดงในแถบขั้นตอน 2 วินาที (แผงซ้ายที่มี Hint ซ่อนอยู่ระหว่างทำทีละขั้น)
- Playtest: B650 + Ryzen 5 7600 (1 → 2 ผิด = เตือน มุม 2 ไม่ขยับ → 3 → 4 → 2 ครบ) / Z790 + i5-14400 (2 → 4 → 1 → 3 ครบ)
  / B550 + Ryzen 5 5600 ขัน 2 มุมแล้ว CANCEL = CPU พัดลม จุดเขียวหาย ขายึดกลับมา / หมุด/น็อตจบที่ตำแหน่งเดิมของ model พอดี / console ไม่มี warn/error ใหม่
- หมายเหตุการเทส: user_mouse_input ของ MCP ใช้พิกัดที่ไม่รวมแถบ topbar (58 px) ต้องคลิกที่ y ของ WorldToViewportPoint ลบ 58
  อาการ "Close the metal plate คลิกไม่ติด" ที่เคยจดไว้มาจากเรื่องนี้ ไม่ใช่บั๊กของเกม
- (แก้ CLAUDE.md แล้ว 2026-12-22) CLAUDE.md หัวข้อ Assemble V2 ยังเขียนว่าขั้นสุดท้ายคือ "วางพัดลมซีพียู" ควรเพิ่มว่ายึดทีละมุมตามลำดับทแยง (รอ how2egypt แก้เอง)

### 2026-12-22 (ต่อ) — how2egypt: พัดลมเคสติดตั้งเอง + หน้ากากเลื่อนออก (ASSEMBLE_V2 ข้อ 14, 16, 17)
ตัดสินใจ (how2egypt): พัดลมแยกชิ้นอยู่ในโมเดลเคสเดิม (ไม่ทำโมเดลพัดลมแยกตามขนาด), น็อตอยู่ด้านนอกเคสตามจริง,
หน้ากากเลื่อนออกเองตอนติดพัดลมหน้า, ปุ่ม INSTALL FANS ใน BenchBar, กัน Submit ฝั่ง client อย่างเดียว
- ได้สิทธิ์แก้ CLAUDE.md เองแล้ว (2026-12-22) แก้บรรทัด Cooler / ThermalPaste / Bracket / Workbench / Installer / ขั้น CPU และเรื่องพัดลมเคส
- `models/Case/case_common.py`: `fan()` แยกต่อพัดลม เป็นกรอบ `<ชื่อ>Frame`, ใบพัด `<ชื่อ>` และน็อต `<ชื่อ>Screw1-4` (หัวแฉก รัศมี 3.6 หนา 2.2 ก้าน 10 มม. ค่าประมาณ)
  `front_panel(panel_from)` แยกหน้ากากเป็น `FrontPanel<กลุ่มเดิม>` (ชิ้นที่อยู่หน้าจุดที่กำหนดทั้งชิ้นและยื่นเลยหัวน็อตพัดลมหน้า)
- `models/Case/<5 รุ่น>/build.py`: ส่งตำแหน่งผิวที่น็อตขันผ่าน + เรียก `front_panel` / LANCOOL: วงไฟแยกเป็น `<ชื่อ>Glow` ต่อพัดลม ลบจุดสกรูประดับหลังเคส 4 จุดที่ซ้ำกับน็อตจริง
  build ใหม่ครบ 5 รุ่น (.blend .fbx studio.json render_open / render_rear)
- `src/client/Assemble/Workbench.luau`: จดพัดลมตอนวางเคสแล้วซ่อน (`caseFans`, `fansInstalled`, `setFanInstalled`, `fanHome`, `showFanPart`) และหน้ากาก (`hasFrontPanel`, `applyFrontPanel`)
- `src/client/Assemble/Installer.luau`: `startFans` ติดทีละตัว หลังก่อน แล้วหน้าบนลงล่าง กล้องหันไปด้านนอกฝั่งน็อต คลิกพัดลม → ลงช่อง → น็อต 4 ตัวโผล่ ขันลำดับไหนก็ได้ (หมุน 3 รอบ)
  พัดลมหน้า: หน้ากากเลื่อนออก 1.6 stud แล้วจาง กลับเข้าที่หลังพัดลมหน้าตัวสุดท้าย / CANCEL = พัดลมรอบนั้นกลับเป็นยังไม่ติด หน้ากากกลับ / ค่าอยู่บนสุด (FAN_*)
- `src/client/UI/AssembleController.luau`: ปุ่มที่ 4 ใน BenchBar (INSTALL FANS / FANS INSTALLED ปุ่มเล็กลงเป็น 194 px) เขียวเมื่อใส่ชิ้นอื่นครบและเคสนอนเปิดฝา
  Submit ขึ้น "INSTALL FANS" จนติดครบ / Hint "Press INSTALL FANS to fit the case fans" / onStep, onWarn แยกเป็นฟังก์ชันใช้ร่วมกัน

แก้ในไฟล์ place (อยู่นอก git):
| path | ชนิด | หมายเหตุ |
|---|---|---|
| `ReplicatedStorage.Model.Parts.Case.NZXT_H5_Flow / C4000D_AIRFLOW / AIR_903_BASE / LANCOOL_216 / FRACTAL_NORTH` | Model (package) | แทนทั้งตัว ชื่อเดิม สี/วัสดุคัดจากชิ้นชื่อเดิม (ชิ้นใหม่คัดจากกลุ่มต้นทาง เช่น FrontPanelPanel ← Panel, Fan*Screw ← Screw) Snap_* คัดจากของเดิมที่ตำแหน่งเดิม จุดหมุนใบพัดเดิม (ตรงกลางกรอบพอดี) จุดหมุนของ model ตัวนอก = จุดกำเนิดเหมือนเดิม |
- asset: H5 Flow 96233768713317, 4000D 83495690930657, AIR 903 75801609182597, LANCOOL 216 80812107998193, North 97525352872608
- **อีกคนต้อง import เคส 5 รุ่นนี้ด้วย** (export .rbxm) ถ้าใช้เคสเก่า: ไม่มีพัดลมให้ติด ถือว่าครบ ส่งเครื่องได้ตามเดิม
- Playtest: AIR 903 + B550 TOMAHAWK + Ryzen 5 5600 + DDR4 2 แท่ง + Arc A380 + SATA 480GB + 850W ครบ 7/7 → INSTALL FANS เขียว Submit "INSTALL FANS"
  → หลัง (ขัน 2-4-1-3) → หน้าบน (หน้ากากเลื่อนออก) ขัน 2 ตัวแล้ว CANCEL = พัดลม 18 ชิ้นซ่อนหมด หน้ากากกลับ ไม่มีจุดเขียวค้าง
  → ติดใหม่ครบ 3 ตัว: ทุกชิ้นตรงตำแหน่งใน model (คลาด 0.00001) Submit เขียว (7/7) ปุ่มเป็น FANS INSTALLED → ถอด PSU แล้วพัดลมยังอยู่
  เคสอีก 4 รุ่นเช็คด้วย raycast จากมุมกล้องตอนขัน: น็อตทุกตัวคลิกได้ (H5 4/4+4/4, 4000D 4/4+4/4, LANCOOL 3 ตัวครบ, North 2 ตัวครบ) ยังไม่ได้เล่นครบทุกเคส
  console ไม่มี warn/error ใหม่ (มีแค่ asset เสียง 4916510941 / 203785492 กับสคริปต์ Title.anim ที่มีอยู่เดิม)
- เจอระหว่างทำ: เคส package ที่ insert มาจุดหมุนของ model ตัวนอกไม่อยู่ที่จุดกำเนิด → เคสไปโผล่ผิดที่บนโต๊ะ แก้แล้ว (ตั้ง WorldPivot ตัวนอก = ตัวใน)

### 2026-12-22 (ต่อ) — how2egypt: ปรับไฮไลต์ + เทสพัดลมเคสครบ 5 รุ่น
- `src/client/Assemble/Installer.luau`:
  - ไฮไลต์ทุกตัวในหน้า Assemble (ชิ้นที่ต้องคลิก: คาน ฝา หลอดซิลิโคน หมุด/น็อต แรม พัดลม + สล็อตแรม) เปลี่ยนตามที่ how2egypt กำหนด:
    สีขาว 255,255,255 ทั้ง Fill และ Outline / FillTransparency กะพริบ 1 ↔ 0.75 (รอบแรก 0.25 ↔ 0 ทึบเกิน) / OutlineTransparency 0
    กะพริบช้าลง ครึ่งรอบ 0.6 → 1.2 วินาที (HOTSPOT_PULSE) / สล็อตแรมกะพริบด้วย (เดิมนิ่ง) / แรมทั้งแท่งไม่ย้อมบางกว่าแล้ว
    ค่าอยู่บนสุดของไฟล์ (GLOW_COLOR, GLOW_FILL_FROM/TO, GLOW_OUTLINE) / กล่องเขียว (ช่องว่างที่ไม่มีชิ้นให้เรือง) ยังเป็นสีเขียวเหมือนเดิม
    เช็คใน playtest: แท่งแรม สล็อตแรม คานซ็อกเก็ต เป็นสีขาว ค่า Fill วนระหว่าง 0.25 ↔ 0 รอบละ 2.4 วินาที (ก่อนเปลี่ยนเป็น 1 ↔ 0.75)
  - addHotspot รับชิ้นที่เรืองเป็นรายการได้ (type Glow) พัดลมเคสเรืองทั้งกรอบ ใบพัด และวงไฟ (เดิมแค่กรอบ)
  - พัดลมเคสลอยรอพ้นขอบบนของเคส (fanLift, FAN_CLEARANCE) เดิมลอย 1 stud พัดลมหน้าของ 4000D ยังอยู่หลังผนังหน้า
    ไฮไลต์แสดงทับให้เห็นแต่ raycast โดนผนังก่อน คลิกไม่ได้
  - กล้องถอยตามความสูงที่ลอย + ขนาดพัดลม (FAN_VIEW_FIT) พัดลม 160 มม. ของ LANCOOL ขอบบนเคยหลุดจอ
- Playtest (Intel 300 + B760M + DDR5 2 แท่ง + SATA 480GB + 650W ใช้การ์ดจอในตัว = ครบ 6/6):
  H5 Flow 2 ตัว, 4000D 2 ตัว, LANCOOL 216 3 ตัว, North 2 ตัว (ขัน 2 ตัวแล้ว CANCEL = พัดลมซ่อนหมด หน้ากากกลับ แล้วติดใหม่ครบ)
  ทุกเคส: ทุกชิ้นตรงตำแหน่งใน model (คลาดไม่เกิน 0.00002) ปุ่ม FANS INSTALLED, Submit เขียว (6/6) / เปลี่ยนเคส = พัดลมกลับเป็นยังไม่ติด
  มุมกล้องตอนพัดลมลอยของ LANCOOL / 4000D / North เช็คด้วยภาพจาก Edit (เห็นทั้งพัดลมและน็อต) / console ไม่มี warn/error ใหม่

### 2026-12-22 (ต่อ) — how2egypt: แรม Crucial DDR4 8GB มีโมเดลของตัวเองแล้ว
- `ram_ddr4_8gb_3200` (SRCS เปลี่ยนเป็น Crucial CT2K4G4DFS632A เมื่อ 21 ธ.ค.) เดิมใช้แท่งแบบรวม `DDR4` ตอนนี้ใช้ `Crucial_DDR4`
- แรมเปลือยไม่มีเกราะ: แผ่นวงจรเขียว ชิป x16 สี่ตัวด้านหน้า สติกเกอร์ขาว "4GB DDR4 3200" ด้านหลัง ไม่มีโลโก้แบรนด์ (`models/RAM/crucial_ddr4/`)
  ขนาด 133.35 x 31.25 x 2.6 มม. ตามแบบ Micron MTA4ATF51264AZ (1Rx16 แบบเดียวกัน) ลิงก์อยู่ใน build.py / ตำแหน่งชิปกับสติกเกอร์ดูจากภาพ เป็นค่าประมาณ
- asset 107284362524688 นำเข้าแล้วย่อ 0.01 หมุน 180 องศารอบแกน Y ให้ทิศตรงกับแรมรุ่นอื่น (รอยบากอยู่ฝั่ง +X) ใส่สีตามวัสดุ ขาทอง Metal ที่เหลือ SmoothPlastic
- แก้ใน Studio: **เพิ่ม ReplicatedStorage.Model.Parts.RAM.Crucial_DDR4** (Model) / โค้ด: `PartPreview.luau` OWN_MODELS บรรทัดเดียว
- ทดสอบ playtest: H5 Flow + H610M-K + Crucial 2 แท่ง ลากลงช่องจนล็อกทั้งสองแท่ง ตรงจุด Snap_RAM1/2 พอดี (ห่าง 0) ภาพในการ์ดเป็นรุ่นใหม่ ไม่มี warn/error ใหม่
- **อีกคนต้อง import Crucial_DDR4** (export .rbxm จากเครื่อง how2egypt) ถ้าไม่มี การ์ด Crucial จะ warn แล้วใช้แท่ง DDR4 แบบรวม
- ยังค้างจากรอบเดียวกัน: ~~`mb_b760m_ddr5` ยังใช้โมเดล PRO B760M-A WIFI~~ (ทำแล้ว ดูหัวข้อ B760M-P) / `ram_ddr5_64gb_6600` ใช้ Vengeance DDR5 ตัวเดิม (หน้าตาน่าจะใกล้กัน ยังไม่ได้ตรวจ)

### 2026-12-22 (ต่อ) — how2egypt: PSU 3D รายรุ่นครบ 5 รุ่น (Blender → Studio → ใช้ในเกมแล้ว)
- `models/PSU/psu_common.py` + `models/PSU/<รุ่น>/` (build.py, .blend, .fbx, studio.json สี, ภาพเรนเดอร์) A550BN กับ A650BN ใช้แบบร่วม `mag_bn_common.py` ต่างแค่ป้ายวัตต์
  ช่องเสียบโมดูลาร์ใช้ร่วมกันใน `modular_common.py`

| id | model | ขนาด (มม.) | พัดลม | สาย | asset |
|---|---|---|---|---|---|
| `psu_500w_std` | Smart_500W | 150x86x140 | 120 | ต่อตายตัว | 87265837634617 |
| `psu_550w_bronze` | MAG_A550BN | 150x86x140 | 120 | ต่อตายตัว | 127543570782197 |
| `psu_650w_bronze` | MAG_A650BN | 150x86x140 | 120 | ต่อตายตัว | 128108805441851 |
| `psu_750w_gold` | MAG_A750GL | 150x86x140 | 120 | โมดูลาร์ | 126005606446559 |
| `psu_850w_platinum` | Power_Zone_2_850W | 150x86x160 | 140 | โมดูลาร์ | 71688370435932 |

- ขนาดจากหน้าผู้ผลิต / ร้านค้า (ลิงก์ใน build.py) / ลายตะแกรง ตำแหน่งปลั๊ก ช่องเสียบ และความยาวสายที่โผล่ (ตัดจบ 22-34 มม.) เป็นค่าประมาณจากภาพ
  Power Zone 2 ลึก 160: ร้านค้าเรียงตัวเลขต่างกัน ยังไม่ได้ยืนยันจากหน้าผู้ผลิต
- ไม่มีโลโก้แบรนด์ ป้ายข้างบอกวัตต์ + ระดับ 80+ **สีป้ายตามระดับ** (ขาว 80+ / บรอนซ์ / ทอง / แพลทินัม) ผู้เล่นแยกรุ่นจากสีได้
- จุดหมุนและทิศเหมือนแบบรวมเดิม (Snap_PSU ไม่ต้องแก้): กลางความสูงของหน้าหลัง ขอบฝั่ง -Y / พัดลม -X (คว่ำลงพื้น) / ป้าย +Y (หาฝากระจก) / สาย +Z
- ตรวจจากไฟล์เคส: กล่อง 86x150 ลึก 160 วางที่ Snap_PSU ไม่ชนเคสทั้ง 5 รุ่น ช่องว่างหน้า PSU น้อยสุด 203.7 มม. (North) รุ่นยาวสุดรวมสาย 175
- นำเข้า: ย่อ 0.01 แล้ว**หมุน 180 องศารอบ Y** (นำเข้ามากลับด้านเหมือนแรม Crucial) ตั้ง pivot ใหม่เป็น identity ใส่สีตาม studio.json ทุกชิ้น SmoothPlastic
- แก้ใน Studio: **เพิ่ม 5 Model ใน ReplicatedStorage.Model.Parts.PSU** (Standard / Modular เดิมไม่ได้แตะ) / โค้ด: `PartPreview.luau` OWN_MODELS + `PSU = true` ใน OWN_CATEGORIES
- ทดสอบ playtest (Fractal North ซึ่งที่หน้า PSU แคบสุด + B760M): วางครบ 5 รุ่น pivot ตรง Snap_PSU (ห่าง 0 / หลังตั้งเคส 0.00004) ภาพการ์ดเป็นรุ่นของตัวเองทุกใบ
  ป้ายอ่านได้ทั้งตอนนอนและตั้งเคส สายของ 500W ไม่ชนกล่องไดรฟ์ ใส่ SATA SSD ร่วมได้ / ไม่มี warn/error ใหม่
- **อีกคนต้อง import 5 Model นี้** (export .rbxm จากเครื่อง how2egypt) ถ้าไม่มี จะ warn แล้วใช้ Standard / Modular
- ถัดไปตามลำดับ: Storage (แก้ป้าย NVMe กลับหัวไปด้วย) → กล่อง CPU

### 2026-12-22 (ต่อ) — how2egypt: บอร์ด MSI PRO B760M-P มีโมเดลของตัวเองแล้ว
- `mb_b760m_ddr5` (MSI PRO B760M-P) เดิมใช้โมเดล PRO B760M-A WIFI ตอนนี้ใช้ `PRO_B760M_P` (`models/Mainboard/b760m_p/`)
- อ้างอิง: datasheet https://storage-asset.msi.com/datasheet/mb/tr/PRO-B760M-P.pdf / ภาพวางชิ้นส่วน
  https://storage-asset.msi.com/global/picture/image/feature/mb/Pro_B760M/PRO_B760M-P/pro_b760m-p-overview.png
  หน้าสเปกและคู่มือบนเว็บตอบ 403 ตำแหน่ง M2_2 / SATA / ชิปเซ็ตจึงกะจากภาพ
- ต่างจาก B760M-A: x16 ช่องเดียว (มีเกราะเหล็ก) + x1 ช่อง 3 และ 4 / M.2 ช่องสองข้างชิปเซ็ต / VRM ไม่มีฮีตซิงก์ / ชิปเซ็ตฮีตซิงก์ครีบดำ
  SATA นอนหันออกขอบล่าง / พอร์ตหลัง VGA, DP, HDMI, PS/2, USB 2.0, LAN + USB 3.2, Type-C, เสียง 3 ช่อง ไม่มี Wi-Fi
- ต่างจากของจริงโดยตั้งใจ: M.2 ช่องแรกไม่มีฮีตซิงก์ (ให้เห็น SSD เหมือนบอร์ดอื่น)
- ซ็อกเก็ต สล็อตแรม สล็อตการ์ดจอ M.2 ช่องแรก และชิ้นที่ขยับได้ อยู่ตำแหน่งเดียวกับ B760M-A ทุกจุด (studio.json ตรงกัน)
- asset 71104560719773 นำเข้าแล้วย่อ 0.01 **หมุน 180 องศารอบ Y** (นำเข้ามากลับด้านเหมือนแรมและ PSU) pivot เป็น identity
  คัดลอก Snap_* / Attribute HingeAxis, OpenAngle / วัสดุ / สีจาก PRO_B760M_A (ชิปเซ็ตกับเส้นลายใช้สีของบอร์ดนี้) ชิ้นหลักตรงกับบอร์ดเดิม คลาด 0
- แก้ใน Studio: **เพิ่ม ReplicatedStorage.Model.Parts.Mainboard.PRO_B760M_P** (Model) ไม่ได้ลบ PRO_B760M_A / โค้ด: `PartPreview.luau` บรรทัดเดียว
- ทดสอบ playtest: H5 Flow + B760M-P + RTX 5070 Ti + NVMe 1TB: บอร์ด การ์ดจอ SSD ตรง Snap พอดี (ห่าง 0) ภาพในการ์ดเป็นรุ่นใหม่
  การ์ดจอสูงกว่าฮีตซิงก์ชิปเซ็ต 3.2 มม. ไม่ชนชิ้นอื่นนอกจากขาเสียบในสล็อต x16 (เหมือนบอร์ดเดิม) / ไม่ได้ลองลากแรมและ CPU (จุด Snap ตรงกับ B760M-A ที่เคยเทสแล้ว) / ไม่มี warn/error ใหม่
- **อีกคนต้อง import PRO_B760M_P** (export .rbxm จากเครื่อง how2egypt) ถ้าไม่มี การ์ด B760M-P จะ warn แล้วใช้ mATX แบบเดิม

### 2026-12-22 (ต่อ) — how2egypt: Storage 3D รายรุ่นครบ 5 รุ่น (Blender → Studio → ใช้ในเกมแล้ว)
- `models/Storage/storage_common.py` (ต่อจาก psu_common) + `models/Storage/<รุ่น>/` (build.py, .blend, .fbx, studio.json สี, ภาพเรนเดอร์)

| id | model | ขนาด (มม.) กว้าง x หนา x ยาว | asset |
|---|---|---|---|
| `sto_hdd_2tb` | BarraCuda_2TB | 101.85 x 26.11 x 146.99 | 108661615892150 |
| `sto_sata_480gb` | A400_480GB | 69.9 x 7 x 100 | 97667079894754 |
| `sto_sata_1tb` | BX500_1TB | 69.85 x 7 x 100 | 130105132893024 |
| `sto_nvme_1tb_gen4` | SN770_1TB | 22 x 2.38 x 80 | 95571708741116 |
| `sto_nvme_2tb_gen5` | PRO_9100_2TB | 22 x 2.38 x 80 | 72382634799136 |

- ขนาด: HDD จาก datasheet Seagate DS1900.12 (แถว ST2000DM006) / A400 จาก datasheet Kingston / SN770 จาก datasheet WD (ลิงก์ใน build.py)
  BX500 มีแค่ความหนา 7 มม. จากร้านค้า กว้าง-ยาวใช้มาตรฐาน 2.5" / 9100 PRO ใช้มาตรฐาน M.2 2280 ความหนาเท่า SN770 (ยังไม่ได้ยืนยันจากผู้ผลิต)
  รูน็อตตามมาตรฐาน SFF 3.5" / 2.5" ตำแหน่งชิป หัวเสียบ SATA และป้ายเป็นค่าประมาณจากภาพ
- ไม่มีโลโก้แบรนด์ ป้ายบอกความจุ + ชนิด สีป้ายต่างกันทุกรุ่น (9100 PRO มีแผ่นสีทองแดงครึ่งป้าย แยกจาก SN770)
- **ป้ายกลับหัวแก้แล้ว**: ตัวหนังสืออ่านได้ตอนเคสนอนในหน้า Assemble (HDD / SATA อ่านตาม +Z, NVMe อ่านตาม -Z เพราะ Snap_M2 หมุน 180)
- จุดหมุนและทิศเหมือนแบบรวมเดิม (ไม่ต้องแก้ Snap): HDD / SATA กลางก้นไดรฟ์ หัวเสียบ SATA ฝั่ง -Z / NVMe ขอบขาทอง ตัวการ์ดยื่นไป +Z
- ตรวจจากไฟล์เคส (BVH ใน Blender): HDD และ SATA SSD ทั้งแบบใหม่และแบบเดิม วางที่ Snap_HDD / Snap_SSD ของทั้ง 5 เคสไม่ชนตัวเคส
  (ทดสอบวิธีด้วย HDD กว้าง 107.7 มม. ใน 4000D = ชน ถือว่าตรวจเจอจริง)
- นำเข้า: ย่อ 0.01 **หมุน 180 องศารอบ Y** (เหมือนแรมและ PSU) pivot identity สีตาม studio.json ขาทอง Metal ที่เหลือ SmoothPlastic
- แก้ใน Studio: **เพิ่ม 5 Model ใน ReplicatedStorage.Model.Parts.Storage** (NVMe / SATA_SSD / HDD เดิมไม่ได้แตะ)
  โค้ด: `PartPreview.luau` OWN_MODELS 5 บรรทัด + `Storage = true` ใน OWN_CATEGORIES
- ทดสอบ playtest:
  H5 Flow (ช่องนอน) + B760M-P: HDD, A400, BX500, SN770, 9100 PRO ตรง Snap พอดี (ห่าง 0 ทิศตรง) ป้าย HDD และ NVMe อ่านได้ถูกทาง
  Fractal North (ช่องตั้ง): HDD ที่ Snap_HDD และ A400 ที่ Snap_SSD ตรงพอดี / ภาพในการ์ดเป็นรุ่นของตัวเองครบ 5 ใบ / ไม่มี warn/error ใหม่
  ป้าย BX500 ในจอเกมมืดจนแทบไม่เห็นตัวหนังสือตอนกล้องอยู่ไกล **สาเหตุจริง (พบตอนทำกล่อง CPU): ป้ายบางไปจนถูกฝากล่องบัง ไม่ใช่สีเข้ม A400 ก็เป็น (ป้ายขาวหาย) แก้ใน Studio แล้ว** ดูหัวข้อกล่อง CPU
- **อีกคนต้อง import 5 Model นี้ + PRO_B760M_P** (export .rbxm จากเครื่อง how2egypt) ถ้าไม่มี จะ warn แล้วใช้แบบรวมเดิม
- ถัดไปตามลำดับ: กล่อง CPU (เสร็จแล้ว ดูด้านล่าง)

### 2026-12-22 (ต่อ) — how2egypt: กล่อง CPU 12 รุ่น (Blender → Studio) ยังไม่มีโค้ดใช้
- `models/CPUBox/cpubox_common.py` (ต่อจาก psu_common) + `build.py` ไฟล์เดียวปั้นทุกรุ่น (`-- <โฟลเดอร์>`) + `models/CPUBox/<รุ่น>/` (.blend, .fbx, studio.json สี, ภาพเรนเดอร์)

| id | model | กว้าง x สูง x ลึก (มม.) | asset |
|---|---|---|---|
| `cpu_intel_300` | Box_Intel_300 | 114 x 125 x 83 | 84983154586559 |
| `cpu_i3_12100f` | Box_i3_12100F | 114 x 125 x 83 | 126712009333937 |
| `cpu_i5_14400` | Box_i5_14400 | 114 x 125 x 83 | 102609117946954 |
| `cpu_i5_14600kf` | Box_i5_14600KF | 106 x 119 x 43 | 77477019307918 |
| `cpu_i7_14700f` | Box_i7_14700F | 114 x 125 x 83 | 102161409016230 |
| `cpu_i9_14900f` | Box_i9_14900F | 145 x 150 x 127 | 102926457583476 |
| `cpu_r5_5600` | Box_R5_5600 | 135 x 139 x 83 | 83129462870242 |
| `cpu_r7_5800x3d` | Box_R7_5800X3D | 147 x 147 x 76 | 126915462122318 |
| `cpu_r5_7500f` | Box_R5_7500F | 131 x 132 x 90 | 74588107916749 |
| `cpu_r5_7600` | Box_R5_7600 | 131 x 132 x 90 | 132984987998938 |
| `cpu_r7_7800x3d` | Box_R7_7800X3D | 131 x 132 x 90 | 129402062905246 |
| `cpu_r9_9950x` | Box_R9_9950X | 130 x 132 x 46 | 96144834895233 |

- ขนาดเป็นค่าประมาณจากร้านค้า (ผู้ผลิตไม่ได้ประกาศ) บางรุ่นใช้ขนาดร่วมกัน ที่มาอยู่หัวไฟล์ cpubox_common.py
- ไม่มีโลโก้ บาร์โค้ดเป็นลายสุ่ม / ด้านหลังเป็นตารางสเปกที่อ่านจาก `CPU.luau` ตอนปั้น **แก้ตัวเลขในแคตตาล็อกแล้วต้องปั้นและอัปโหลดกล่องรุ่นนั้นใหม่**
- จุดหมุน = กลางก้นกล่อง หน้ากล่องหัน -Z วางบนพื้นหรือชั้นได้เลย / กล่องปิดทึบ เปิดฝาไม่ได้
- นำเข้า: ย่อ 0.01 หมุน 180 องศารอบ Y pivot identity สีตาม studio.json SmoothPlastic / ขนาดใน Studio ตรงกับไฟล์ปั้นทุกกล่อง
- **ปัญหาที่เจอ:** ผิวที่ซ้อนกันห่างแค่ 0.35 มม. (0.004 stud) ใน Studio ผิวล่างทะลุขึ้นมาบังเป็นจุดๆ ตัวหนังสือแหว่ง (Blender ไม่เห็นอาการนี้)
  แก้ใน Studio โดยยกตัวหนังสือออกอีก 0.006 stud: ขยาย Size ของ Text 0.012, เลื่อน BadgeText / Print / Bars 0.006 (Attribute `TextLift` บน Model บอกว่าทำแล้ว)
  import ใหม่จาก asset ต้องทำซ้ำ / โมเดลหน้าควรเผื่อชั้นสีห่างกันอย่างน้อย 0.01 stud (0.9 มม.)
- ป้ายของ A400_480GB และ BX500_1TB (Storage) เป็นอาการเดียวกัน **แก้ใน Studio แล้ว**: ยก Label กับ Accent 0.005 และ Text 0.010 stud (Attribute `LabelLift`)
  ถ่ายภาพใน Edit ที่ 3 และ 11 stud ป้ายขึ้นครบ ยังไม่ได้ playtest / import ใหม่จาก asset ต้องทำซ้ำ / **อีกคนต้องใช้ .rbxm ที่ export หลังจากแก้นี้** / PSU 5 รุ่นตรวจแล้วปกติ
- แก้ใน Studio: **เพิ่ม Folder ReplicatedStorage.Model.CPUBox** (Model 12 ตัว) และขยับป้ายใน Model.Parts.Storage สองรุ่นข้างบน / ไม่มีการแก้โค้ดเกม จึงไม่ได้ playtest
- ยังไม่ตัดสินใจ: เอากล่องไปใช้ตรงไหน (การ์ดใน Shop & Ship / ตั้งโชว์ในร้าน / อื่นๆ)
- **อีกคนต้อง import โฟลเดอร์ CPUBox** (export .rbxm จากเครื่อง how2egypt) ถ้าจะใช้
- ครบตามลำดับโมเดลที่ตกลงไว้แล้ว (ซิลิโคน → พัดลมเคส → พัดลมซีพียู → PSU → Storage → กล่อง CPU)
