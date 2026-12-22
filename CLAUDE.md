# PC Shop Simulator

โปรเจคจบ: เกมจำลองร้านคอมพิวเตอร์บน Roblox (Luau) ที่สอนความรู้
เรื่องการเลือกและประกอบชิ้นส่วนคอมพิวเตอร์

## Stack
- Roblox Studio + Rojo (sync ทางเดียวจาก src/ เข้า Studio)
- Roblox Studio MCP server (Claude Code อ่านและทดสอบ Studio ที่เปิดอยู่)
- ภาษา Luau (ไม่ใช่ Lua ธรรมดา — ใช้ type annotation ได้)

## โครงสร้าง
- src/server → ServerScriptService
- src/client → StarterPlayerScripts
- src/shared → ReplicatedStorage.Shared (Data, Config, Util, Types, NPCTypes, ShopTypes, ShopRules, SpecRules, BuildRules, CompatibilityRules, EconomyRules)
- docs/PROGRESS.md → สถานะงานของทีม (ดูหัวข้อ "การทำงานเป็นทีม")
- docs/CRITERIA.md → ที่มาของคะแนน / สูตร, docs/STOCK_PLAN.md → แผนคลังและกำไร, docs/ASSEMBLE_V2.md → หน้าประกอบ V2
- docs/Semester 2/ → บันทึกรายวันของเทอม 2 และ references.txt (แหล่งอ้างอิงของข้อมูล)

## กฎการเขียนโค้ด
- ใช้ Luau type annotation ทุกฟังก์ชัน
- ไฟล์ ModuleScript ตั้งชื่อ PascalCase
- คอมเมนต์อธิบายเป็นภาษาไทยได้ แต่ชื่อตัวแปรเป็นอังกฤษ
- ห้ามใช้ deprecated API (wait, spawn) → ใช้ task.wait, task.spawn

## ระบบหลัก
1. Customer System — สุ่มลูกค้า + โจทย์ 3 ระดับ (Easy/Normal/Hard)
2. PC Building (Assemble V2) — ประกอบ 7 หมวดลงเคสจริงทีละขั้น จากของในคลัง (ไม่ใส่ GPU ได้ถ้าซีพียูมีการ์ดจอในตัว)
   พัดลมซีพียูแถมมากับ CPU ไม่ใช่หมวด
3. Compatibility — ซ็อกเก็ต, กำลังไฟซีพียู, ชนิด/จำนวน/ความจุแรม, ขนาดบอร์ดกับเคส, ไฟของ PSU (CompatibilityRules)
4. Scoring — FitScore 62.5% + BudgetScore 37.5% คิดตอนส่งเครื่อง แสดงเป็นเกรด A-F ในหน้า Result
5. NPC System — ลูกค้าเดินตามเส้นทางคงที่ + dialogue ทีละท่อน (เกม singleplayer server จำกัด 1 คน)
6. Shop System — เงิน + คลังชิ้นส่วน (สั่ง / ขายคืน) + อัปเกรด 3 หมวด / Store Level + เควสตามลำดับ

## กฎสำคัญ
- targetSpec (เฉลย) ห้ามส่งไปฝั่ง client เด็ดขาด ส่งได้เฉพาะ CustomerRequestPublic
  และ DialoguePayload (NPCTypes) ซึ่งมีแค่ท่อนข้อความจาก RequestDialogue / HandoverDialogue
  และ Attribute บน model ลูกค้าตาม ScoreConfig.ATTRIBUTES (งบสูงสุด คะแนน เงินที่ได้ ต้นทุน)
- ระบบสุ่มทุกตัวต้องใช้ Random.new(seed) ห้ามใช้ math.random
- งบประมาณคิดจากราคาจริงในแคตตาล็อกแล้ว: CatalogInspector.findReferenceBuild หาชุดที่ถูกที่สุด
  ที่ตอบ targetSpec ได้และประกอบเข้ากันได้จริง (ใช้การ์ดจอในตัวซีพียูแทน GPU ได้) แล้วคูณช่วงตาม RequestConfig.BudgetRange
- ที่มาของคะแนนชิ้นส่วน สเปกเกม และสูตรทั้งหมดอยู่ใน docs/CRITERIA.md แก้ค่าในโค้ดแล้วต้องแก้ไฟล์นั้นด้วย
- TODO: difficulty จะขึ้นกับจำนวนวันที่ผ่านไป (Day 60+ เจอ Hard บ่อยขึ้น) ยังไม่ทำในเทอมนี้

## Roblox Studio MCP
เชื่อมกับ Studio ที่เปิดอยู่ผ่าน MCP server "Roblox_Studio"
ข้อมูล GUI / Workspace / Remotes อยู่ในไฟล์ place ไม่ได้อยู่ใน src/ จึงต้องอ่านผ่าน MCP

- ก่อนเขียนโค้ดที่อ้างถึง instance ให้ตรวจ path จริงผ่าน MCP ก่อน ห้ามเดา
  ถ้า path ในไฟล์นี้ไม่ตรงกับ Studio ให้เชื่อ Studio แล้วรายงานผม ห้ามแก้ CLAUDE.md เอง
- ถ้า MCP ไม่เชื่อม (Studio ปิดอยู่ หรือยังไม่เปิด "Enable Studio as MCP server")
  ให้บอกผม ห้ามเดา path แทน

แบ่งหน้าที่ Rojo กับ MCP:
- โค้ด .luau ทุกตัวแก้ผ่านไฟล์ใน src/ เท่านั้น (Rojo sync ทางเดียวจากดิสก์เข้า Studio)
- ห้ามสร้างหรือแก้ Script / LocalScript / ModuleScript ใน Studio ผ่าน MCP
  เพราะ Rojo จะเขียนทับ และงานจะไม่เข้า git
- ห้ามวางหรือสร้าง instance ที่ไม่ใช่สคริปต์ไว้ใต้ Shared / Server / Client ที่ Rojo map ไว้
  เพราะอาจถูกลบตอน sync (Remotes อยู่นอก Shared จึงปลอดภัย)
- MCP ใช้สำหรับ: อ่านโครงสร้าง, ตรวจ Properties, playtest + console_output,
  execute_luau เพื่อทดสอบ snippet (ระบุโหมด Edit / Client / Server ให้ถูก)
- การแก้ GUI / Workspace / Remotes ผ่าน MCP ต้องบอกผมก่อนว่าจะแก้อะไร
  เพราะสิ่งเหล่านี้อยู่นอก git (ดูหัวข้อ "ไฟล์ place")
- หลัง playtest ให้สรุป warn/error จาก console_output ทุกครั้ง และหยุด playtest เมื่อเทสเสร็จ
- ตอนรัน: ถ้าหา instance ไม่เจอให้ warn path เต็มแล้วข้าม ห้ามปล่อย error ลามจนระบบอื่นพัง

## ไฟล์ place (อยู่นอก git)
สิ่งต่อไปนี้อยู่ในไฟล์ place ไม่ได้ sync เข้า src/ และ .gitignore ignore *.rbxl / *.rbxlx ไว้:
GUI (StarterGui), Workspace (CamPart*, Store, Workshop, NPCs),
ReplicatedStorage.Model, ReplicatedStorage.Remotes, SoundService
- ก่อนแก้สิ่งเหล่านี้ผ่าน MCP ให้เตือนผมให้ Save และสำรองไฟล์ place ก่อน
- Remote ใหม่หรือ instance ใหม่ที่โค้ดต้องอ้างถึง อีกคนในทีมจะไม่เห็นผ่าน git
  ให้จดลง docs/PROGRESS.md ว่า "ต้องเพิ่ม instance นี้ในไฟล์ place ของอีกคนด้วย"
  พร้อม path เต็มและชนิดของมัน
- เพิ่มหรือเปลี่ยนชื่อ Remote ต้องแจ้งผมก่อนเสมอ

## การทำงานเป็นทีม
นักพัฒนา 2 คนทำงานใน repo เดียวกัน ประวัติการคุยกับ Claude Code ไม่ข้ามเครื่องหรือข้ามคน
สิ่งที่ส่งต่อกันได้จริงมีแค่ไฟล์ใน repo (โค้ด, ไฟล์นี้, docs/PROGRESS.md, git log)

ต้นเซสชัน:
- git pull แล้วอ่าน git log 15 รายการล่าสุดกับ docs/PROGRESS.md
- ดูว่าใครกำลังทำงานจาก git config user.name ถ้าไม่ชัดให้ถาม
- สรุปให้ผมฟังว่าตั้งแต่ผมทำงานครั้งล่าสุด อีกคนเปลี่ยนอะไรบ้าง ก่อนเริ่มงาน
- ถ้ายังไม่มี docs/PROGRESS.md ให้สร้างร่างแรกจาก git log แล้วให้ผมตรวจ

ระหว่างทำงาน:
- ห้ามสร้างระบบที่ PROGRESS.md ระบุว่าอีกคนกำลังทำหรือทำเสร็จแล้ว
- ห้ามแก้ไฟล์ "จุดเชื่อม" ต่อไปนี้โดยไม่ถามผมก่อน ให้เสนอการแก้มาแทน:
  Types.luau, Enums.luau, NPCTypes, ShopTypes, ShopRules และ Remotes ทุกตัว
  (จุดเชื่อมคือสิ่งที่ทั้งสองคนเขียนโค้ดอ้างถึง เปลี่ยนแล้วอีกคนพัง)
- แก้เฉพาะไฟล์ที่เกี่ยวกับงานที่ผมสั่ง ไม่รีแฟกเตอร์ไฟล์อื่นถือโอกาสเอง

จบเซสชัน:
- อัปเดต docs/PROGRESS.md (ทำอะไร แก้ไฟล์ไหน ค้างอะไร) แล้ว commit
- ถ้าแก้ GUI / Workspace / Remotes ใน Studio ให้ระบุใน PROGRESS.md ด้วย
  เพราะอีกคนจะไม่เห็นการเปลี่ยนแปลงนี้จาก git

## Git
- ห้าม git push --force, git reset --hard, git clean -fd โดยไม่ได้รับอนุญาตจากผม
- ห้าม git push ขึ้น remote เอง ไม่ว่ากรณีใด (รวมถึง push ปกติ) ให้ผม push เอง
  ถ้าคิดว่าควร push แล้ว ให้บอกผมแทน
- ก่อน commit ให้แสดง git status แล้วรอผมยืนยัน
- commit เล็กๆ บ่อยๆ ข้อความอ่านรู้เรื่องว่าเปลี่ยนอะไร
- ถ้าอีกคนมีงานค้างบน branch อื่น ห้าม merge เข้า branch หลักเอง ให้ถามผมก่อน

## โครงสร้าง UI (ยืนยันแล้ว)
PlayerGui.Title            ScreenGui  ใช้ .Enabled
  Title.Buttons.Play       TextButton (ปุ่ม Credit / Setting ข้างกันยังไม่ผูก)
  Title.Background.Title.anim  สคริปต์ที่ฝังอยู่ใน GUI โค้ด warn ทุกครั้งที่เริ่มเกม ให้แจ้งผมก่อนลบ
PlayerGui.GUI              ScreenGui  ใช้ .Enabled (เปิดค้างไว้ตลอด)
  GUI.Main                 Frame      ใช้ .Visible
    Main.Balance.Current   TextLabel  ยอดเงิน เช่น "1,500" (ไม่มีสัญลักษณ์เงิน) BalanceController คุม
    Main.Day                          ยังไม่ใช้
    Main.QuestBox                     QuestController คุม
      QuestBox.Body.Quest1-3      TextLabel  ข้อความ task + ความคืบหน้า (ยังไม่เสร็จ ขาว / เสร็จ 141,141,141)
      QuestBox.Body.StatusBox1-3  Frame      ยังไม่เสร็จ 99,99,99 / เสร็จ 63,224,122
        StatusBoxN.Symbol         TextLabel  เครื่องหมายถูก ซ่อนจน task เสร็จ (หมุน+ขยายขึ้นมา)
      QuestBox.Body.Line1-3       Frame      เส้นขีดทับ BackgroundTransparency 1 / เสร็จ 0.5
      QuestBox.Reward             TextLabel  เงินรางวัลของเควส
      (ชื่อ Quest1-3 คือ task 1-3 ของเควสเดียว ไม่ใช่เควส 3 อัน task ไม่ครบแถวที่เหลือซ่อน)
    Main.SettingButton
    Main.WorkshopButton                 (SettingButton ยังไม่ผูก)
    Main.Dialogue          Frame      DialogueController คุม (ซ่อนจนลูกค้ามาถึงเคาน์เตอร์)
      Dialogue.Info        TextLabel  ข้อความทีละท่อน พิมพ์ทีละตัวแบบ Undertale (คุมด้วย MaxVisibleGraphemes)
      Dialogue.NpcType, Dialogue.Nametag.Name  TextLabel  ชื่อคนพูด สลับลูกค้า / ผู้เล่น (บทส่งมอบเครื่อง)
      Dialogue.clickToCon  TextLabel  "Click anywhere to continue"
                           กดตรงไหนของจอก็ได้: กำลังพิมพ์ = แสดงเต็มทันที / ไปท่อนถัดไป / ท่อนสุดท้าย = จบบทสนทนา
      Dialogue.ContinueButton  เลิกใช้แล้ว โค้ดซ่อนไว้
      Dialogue.NPCPfp      ยังไม่ใช้
  GUI.Upgrade              Frame      ใช้ .Visible (UpgradeController คุมเนื้อหา)
    Upgrade.Body.Header.Close
    Upgrade.Body.Header.BalanceBox.Current  TextLabel  ยอดเงิน (BalanceController คุม เหมือน Main.Balance.Current)
    Upgrade.Body.Category.Cat1-3        GuiButton  เลือกหมวด (เลือกอยู่ 63,224,122 / ไม่ได้เลือก ขาว ใส 0.8)
      CatN.CategoryN                    TextLabel  ชื่อหมวด (Cat1.Category1, Cat2.Category2, ...)
      CatN.UpgradeNo                    TextLabel  ซื้อแล้ว/ทั้งหมดในหมวด
      CatN.UIShadow                     UIShadow   Enabled เฉพาะหมวดที่เลือกอยู่
    Upgrade.Body.Grid                   ScrollingFrame + UIGridLayout (โค้ดตั้ง SortOrder = LayoutOrder)
      Grid.UNLOCKED                     template ซ่อนไว้ตลอด clone เป็นการ์ดที่ซื้อได้
        UpgradeTitle / UpgradeDesc / PriceTag  TextLabel
        PurchaseButton                  GuiButton  ซื้อแล้ว "OWNED" / เงินไม่พอ = สี 99,99,99 กดไม่ได้
          PurchaseButton.UIShadow       UIShadow   Enabled เฉพาะตอนกดซื้อได้
      Grid.LOCKED                       template ซ่อนไว้ตลอด clone เป็นการ์ดที่ Store Level ยังไม่ถึง
        Requirement                     TextLabel  "Locked · Level N"
    Upgrade.Body.Footer.Title           TextLabel  "STORE LEVEL 1 → 2"
    Upgrade.Body.Footer.Desc            TextLabel  เงื่อนไขอัปเลเวล บรรทัดละหมวด
    Upgrade.Body.Footer.UpgradeStore    GuiButton  ครบเงื่อนไข = เขียวกดได้ / ไม่ครบ = หน้าตาเดิมใน Studio กดไม่ได้
  GUI.Desktop              Frame      หน้าจอคอมที่เคาน์เตอร์ (ยังไม่มีใน Studio สร้างด้วยโค้ด) DesktopController คุม
    App_ShopShip / App_Upgrade / App_SpecSearch / ShutDown  GuiButton (SpecSearch ยังไม่ทำ กดไม่ได้)
  GUI.ShopShip             Frame      แอปสั่งของ / ขายคืน (ยังไม่มีใน Studio สร้างด้วยโค้ด) ShopShipController คุม
  GUI.Result               Frame      หน้าคะแนน A-F (ยังไม่มีใน Studio สร้างด้วยโค้ด) ResultController คุม
    (Desktop / ShopShip / Result / WorkshopHUD.OrderBudget: วาง Frame ชื่อเดียวกันใน Studio แล้วโค้ดใช้ตัวนั้นแทนเอง
     ชื่อลูกที่ต้องมีดูหัวไฟล์ของ controller นั้น)
  GUI.Workshop             Frame      ใช้ .Visible (แสดงเฉพาะหน้า Workshop ซ่อนในหน้า Assemble)
    Workshop.Balance.Current   TextLabel  ยอดเงิน (BalanceController คุม)
    Workshop.BackToShopButton  GuiButton  กลับหน้าร้าน (ผ่านจอโหลด กล้องกลับ CamPart)
    Workshop.SettingButton / GuideButton  ยังไม่ผูก
  GUI.WorkshopHUD          Frame      ใช้ .Visible แสดงทั้งหน้า Workshop และ Assemble (อยู่นิ่งตอนสลับสองหน้านี้)
    WorkshopHUD.Day                   แถบ DAY (ยังไม่มีโค้ดคุม)
    WorkshopHUD.Require               แผง CUSTOMER NEEDS (OrderController คุม)
      Avatar.Initials / CustomerName / UseCase / Reward  TextLabel  (Reward = เงินสูงสุดที่จะได้ถ้าเครื่องตรงโจทย์)
      Req1-4 / BudgetLabel / Budget   โค้ดซ่อนไว้ ข้อความโจทย์แสดงใน label ที่สร้างด้วยโค้ดแทน
      HideHint                        ข้อความ "[Q] hide" ยังไม่มีโค้ดคุม (ปุ่ม Q ไม่ทำอะไรแล้ว)
    WorkshopHUD.OrderBudget           แผงงบเทียบราคาเครื่อง + กำไร (ยังไม่มีใน Studio สร้างด้วยโค้ด) BudgetController คุม
  GUI.AssembleDock         Frame      ใช้ .Visible หน้า Assemble (AssembleController คุมทั้งหมด)
    BenchBar                          สร้างด้วยโค้ด: ปุ่ม HIDE PARTS / REMOVE LID / LAY CASE DOWN / INSTALL FANS + แถบบอกขั้นตอนและ CANCEL
    Dock.BalanceBox.Current           TextLabel  ยอดเงิน (BalanceController คุม)
    Dock.BalanceBox.Spent             TextLabel  โค้ดซ่อนไว้ (ราคารวมไปอยู่ที่ OrderBudget)
    Dock.Hardware.Tabs.Tab_<หมวด>     GuiButton ×7 (ชื่อหมวดตาม Enums.CategoryList) มี Label ข้างใน
    Dock.Models.TypeTitle             TextLabel  ชื่อหมวดที่เลือก
    Dock.Models.Hint                  TextLabel  คำแนะนำขั้นปัจจุบัน / เหตุผลที่วางไม่ได้
    Dock.Models.List                  ScrollingFrame + UIGridLayout 2 คอลัมน์
      Card1                           template ซ่อนไว้ clone เป็นการ์ดทุกรุ่น (Card อื่นใน Studio เป็นตัวอย่าง ลบตอนเริ่ม)
        Preview                       ViewportFrame + Camera ใส่ model ของรุ่นนั้น หมุน 360 องศาช้าๆ (PartPreview)
        ModelName / Spec / Price / Tag  TextLabel  (Tag: TIER n / PICKED / NO FIT / LOW PSU)
        Stock / SoldOut               สร้างด้วยโค้ด: จำนวนที่เหลือ / แผ่นเทา OUT OF STOCK
        Select                        TextButton โปร่งใสทับเต็มการ์ด (NoButtonEffect)
    Dock.Stats.StatTitle / StatName   TextLabel  รุ่นที่ชี้อยู่ หรือรุ่นที่เลือกของหมวดนั้น
    Dock.Stats.Perf / Power / Heat    .Label .Value .Unit (กล่อง Heat แสดง TIER)
    Dock.Stats.BuildDraw / CpuTemp    TextLabel RichText (CpuTemp แสดง PARTS n/7 หรือ n/6 เมื่อใช้การ์ดจอในตัวซีพียู)
    Dock.Guidebook / Dock.Settings    ยังไม่ผูก
    Submit                            GuiButton  ไม่มีลูกค้า "NO ORDER" / ไม่ครบ เทา กดไม่ได้ / ไฟไม่พอ "CHECK PSU" / ครบ เขียว
    CloseTable                        GuiButton  กลับหน้า Workshop
PlayerGui.Loading          ScreenGui  (ยังไม่มีใน Studio) LoadingScreen สร้าง placeholder ด้วยโค้ดแทน
                                      ถ้าวางของจริงใน StarterGui จะใช้ตัวนั้นอัตโนมัติ
    TextLabel "Message"               ข้อความบนจอโหลด (หาแบบ recursive)

SoundService                             เสียง UI ทั้งหมด เล่นผ่าน UISound ฝั่ง client
  TextSFX                                ตัวอักษรใน Dialogue ขึ้นทีละตัว (ช่องว่างไม่มีเสียง)
  Click1                                 คลิกปุ่ม GUI สำเร็จ (Activated) ทุกปุ่ม
  SwipeSFX                               frame เลื่อนเข้า-ออก (slideIn/slideOut) เลื่อนพร้อมกันได้ยินเสียงเดียว

Workspace.CamPart                        จุดกล้องโหมด Store
Workspace.CamPart2                       จุดกล้องโหมด Workshop
Workspace.CamPart3                       กล้องสำรองของโหมด Assemble (ปกติใช้ OrbitCamera หมุนรอบเคส)
                                         CamPart ทั้งสามตัวโค้ดซ่อนให้ตอนรันเกม
Workspace.Store.Furnitures.Computer      คลิกเพื่อเปิดหน้า Desktop (อยู่ฝั่งซ้ายของร้าน)
  Computer.Highlight
Workspace.Workshop.Furnitures.Assemble Table  Model คลิกในหน้า Workshop → หน้า Assemble
  Assemble Table.Highlight                    กลับ Workshop ด้วยปุ่ม AssembleDock.CloseTable อย่างเดียว (ไม่มีปุ่ม Q แล้ว)
                                              โค้ดถอดออกจากโต๊ะระหว่างอยู่หน้า Assemble ไม่ให้ย้อมสีเคส
Workspace.Workshop.Furnitures.Assemble Table.Slots.Case  Part ล่องหน จุดวางเคส + SurfaceGui "Label" (เหลือช่องเดียว)
Workspace.AssemblePlaced                 Folder สร้างตอนรันเกม เก็บเคสและชิ้นที่วางบนโต๊ะ
ReplicatedStorage.Model.Parts.<หมวด>.<แบบ>  model ของแต่ละรุ่น/แบบ ใช้ทั้งบนโต๊ะและใน Preview (เลือกแบบใน PartPreview)
                                         pivot = จุดที่เสียบ จุดปลายทาง = Attachment "Snap_..." ฝาเคส = part ชื่อขึ้นต้น Lid
                                         เคส 5 รุ่น: พัดลมที่แถม = part Fan<ตำแหน่ง> (ใบพัด) + <ชื่อ>Frame / <ชื่อ>Screw1-4 (+ <ชื่อ>Glow ของ LANCOOL)
                                         หน้ากาก = part ชื่อขึ้นต้น FrontPanel (เลื่อนออกตอนติดพัดลมหน้า)
ReplicatedStorage.Model.Parts.SocketCover   ฝาพลาสติกซ็อกเก็ต LGA1700 / AM5
ReplicatedStorage.Model.CPUBox.Box_<รุ่น>     กล่องซีพียู 12 รุ่น (models/CPUBox/) จุดหมุนกลางก้นกล่อง หน้ากล่อง = -Z ยังไม่มีโค้ดใช้
ReplicatedStorage.Model.Parts.Cooler        พัดลมซีพียู LGA1700 = Intel Laminar RM1 / AM5, AM4 = AMD Wraith Stealth (models/Cooler/)
                                         Fastener1-4 = หมุด/น็อตแยกมุม (1 ทแยง 3, 2 ทแยง 4) ไม่มี = warn ครั้งเดียวแล้วข้ามขั้นทาซิลิโคนและพัดลม
ReplicatedStorage.Model.Parts.ThermalPaste  Syringe / Dot / Spread หลอดซิลิโคน หยด และคราบที่ถูกพัดลมกดแผ่
ReplicatedStorage.Model.Parts.Mainboard.<บอร์ด AMD>  มี part Bracket / BracketScrew ขายึดข้างซ็อกเก็ต ซ่อนตอนวางพัดลม
Workspace.NPCs.MainNPCs                  ที่อยู่ของ NPC ที่ clone มา
Workspace.NPCs.MainNPCsPath              Part: Checkpoint1 / Checkpoint2_1 / Checkpoint2_2
                                         จุดหมุนของ NPC = CFrame ของ part พอดี (ตำแหน่ง + ทิศ)

ReplicatedStorage.Model.NPCs             model ลูกค้า (R6: Male 1 ถึง Male 9) สุ่มหยิบมา clone
  <Male N>.Humanoid.Walk                 Animation (AnimationId ตั้งใน Studio) ท่าเดินของแต่ละตัว
ReplicatedStorage.Remotes                RemoteEvent สร้างเองใน Studio (อยู่ในไฟล์ place ไม่อยู่ใน git)
  GameStarted                            client → server ตอนกด Play (เริ่มส่งลูกค้า + ส่งข้อมูลร้านครั้งแรก)
  DialogueShow                           server → client ส่ง DialoguePayload (รับออเดอร์ และส่งมอบเครื่อง)
  DialogueFinished                       client → server ส่ง npcId ตอนกดผ่านท่อนสุดท้าย
  StateChanged                           server → client ส่ง ShopTypes.Snapshot ทั้งก้อนทุกครั้งที่ข้อมูลร้านเปลี่ยน
  PurchaseUpgrade                        client → server ส่ง upgradeId (server ตรวจเงิน/เลเวล/ซื้อซ้ำเอง)
  UpgradeStore                           client → server กดอัปเลเวลร้าน (server ตรวจเงื่อนไขเอง)
  SubmitBuild                            client → server ส่ง (npcId, BuildSelection) ตอนกด Submit (server ตรวจซ้ำด้วย BuildRules + คลัง)
  BuyPart / SellPart                     client → server ส่ง (partId, จำนวน) (server ตรวจเงิน / จำนวนเอง)
  (DialogueContinue / ShowDialogue / HideDialogue / UIStateChanged มีอยู่ในไฟล์ place ของ SRCS แต่ไม่มีโค้ดใช้)

## UI Architecture
- ห้ามฝัง LocalScript ในปุ่ม ทุกอย่างคุมผ่าน UIController
- เปลี่ยนหน้าจอผ่าน UIController.goTo() เท่านั้น
- tween ทุกตัวเรียกผ่าน UIAnimator ห้ามใช้ TweenService ตรงๆ ในไฟล์อื่น
  (ยกเว้นกล้องในห้องเดียวกัน CameraController / OrbitCamera คิดเองทุกเฟรม ไม่ใช้ TweenService)
  การขยับ model (ฝา คาน เคสเอน) ใช้ UIAnimator.animate
- UI ที่ยังสร้างด้วยโค้ด (mockup) ใช้สีและชิ้นส่วนจาก UIKit
- เสียง UI ทุกตัวเล่นผ่าน UISound ห้ามหา Sound แล้ว :Play() เองในไฟล์อื่น
- วัตถุ 3D ที่คลิกได้ใช้ InteractionService (raycast) ไม่ใช้ ClickDetector
  เพราะผู้เล่นไม่มีตัวละคร ClickDetector วัดระยะจาก Character จึงใช้ไม่ได้
- หา instance บน GUI/Workspace ผ่าน SafeFind.path() เสมอ (warn path เต็มแล้วคืน nil)
  SafeFind อยู่ที่ ReplicatedStorage.Shared.Util ใช้ได้ทั้ง client และ server
- สถานะของทุกหน้าจออยู่ในตาราง SCREENS ของ UIController
  (UI ที่แสดง, เบลอฉากหลัง, โหมดกล้อง, เอียงกล้อง, คลิก 3D, ข้อความจอโหลด)
- การย้ายกล้องข้ามห้อง (Store ↔ Workshop) ต้องผ่าน LoadingScreen.transition()
  ห้ามเลื่อนกล้องข้ามห้อง เพราะจะทะลุกำแพง
  (goTo() เรียก transition ให้เองเมื่อ room ของโหมดกล้องหน้าใหม่ต่างจากหน้าเดิม)
  กล้องในห้องเดียวกัน (Workshop ↔ Assemble) เลื่อนหากันได้โดยไม่มีจอโหลด

ไฟล์ฝั่ง client (init.client.luau ทำให้ src/client เป็น LocalScript ชื่อ Client ไฟล์อื่นเป็น ModuleScript ลูกของมัน)
  init.client.luau                     เริ่มระบบตามลำดับ Camera → Interaction → ShopState → UI (ห่อ pcall แยกกัน)
  Util/Format.luau                     number "1,500" / money "$1,500" / ความคืบหน้า "(1/2)" / ข้อความ task และ requirement
  Util/PartText.luau                   สเปกสั้นๆ ของชิ้นส่วนบนการ์ด (Assemble และ Shop & Ship)
  State/ShopState.luau                 เก็บ snapshot ล่าสุดจาก Remotes.StateChanged + subscribe (แสดงผลอย่างเดียว)
  UI/UIController.luau                 ตาราง SCREENS, goTo(), ผูกปุ่ม, ลงทะเบียนวัตถุ 3D ที่คลิกได้
                                       และเริ่ม controller ของทุกหน้า
  UI/LoadingScreen.luau                show / hide / transition จอโหลดบังตอนเปลี่ยนฉาก (placeholder สร้างด้วยโค้ด)
  UI/UIAnimator.luau                   slideIn / slideOut / scaleTo / blurIn / blurOut / highlightIn / highlightOut
                                       / fadeIn / fadeOut / popIn / animate (ไฟล์เดียวที่ใช้ TweenService)
                                       slide มีเสียง SwipeSFX เฉพาะตอนเลื่อนจริง ไม่ instant และตัวแม่ไม่ถูกซ่อน
                                       blur = BlurEffect "UIBlur" ใน Lighting, Enabled ค้าง true คุมด้วย Size
                                       highlight = Enabled ค้าง true คุมด้วย Fill/OutlineTransparency
  UI/ButtonEffect.luau                 ขยายตอนชี้/หดตอนกด + เสียง Click1 ตอน Activated ใส่ให้ทุก GuiButton อัตโนมัติ
                                       (Attribute NoButtonEffect ปิดแค่ขยาย/หด เสียงยังมี)
                                       ปุ่ม Interactable = false ไม่ขยาย/หด และไม่มีเสียง (ใช้เป็นปุ่มปิด)
  UI/UISound.luau                      click / swipe / text เสียงจาก SoundService (ไฟล์เดียวที่เล่นเสียง UI)
                                       swipe ซ้ำภายใน 0.1 วินาทีไม่มีเสียง
  UI/UIKit.luau                        สี ฟอนต์ และชิ้นส่วน UI ของหน้าที่สร้างด้วยโค้ด ย่อให้พอดีจอเล็ก
  Camera/CameraController.luau         โหมด Store (CamPart) / Workshop (CamPart2) เอียงตามเคอร์เซอร์ / Assemble ใช้ OrbitCamera
                                       มุมเอียงและ room ต่อโหมดในตาราง MODES
                                       setMode รีเซ็ตการเอียง คนละห้อง = ย้ายทันที (หลังจอโหลด)
                                       ห้องเดียวกัน = เลื่อนนุ่มๆ MOVE_TIME วินาที
  Camera/OrbitCamera.luau              กล้องหน้า Assemble: คลิกขวาค้างลาก = หมุน / ลูกกลิ้ง = ซูม / setView ย้ายไปมุมที่สั่ง
  Interaction/InteractionService.luau  raycast ชี้/คลิกวัตถุ 3D + drag ตามเคอร์เซอร์ตอนกดค้าง
  UI/DialogueController.luau           รับ DialoguePayload แสดงทีละท่อน กล่องขึ้น/ปุ่ม Setting+Workshop หลบลง กดตรงไหนก็ได้เพื่อไปต่อ
                                       พิมพ์ทีละตัว + เสียง TextSFX หลังกล่องเลื่อนขึ้นเสร็จ (ค่าจังหวะอยู่บนสุดของไฟล์)
                                       หยุดนานขึ้นหลัง , . ! ? ที่ตามด้วยช่องว่าง พักการพิมพ์ระหว่าง Main ถูกซ่อน
  UI/BalanceController.luau            ยอดเงินทุกจุด: Main / Workshop / AssembleDock "1,500" (มีไอคอน $) / Upgrade.Header / ShopShip "$1,500"
  UI/QuestController.luau              QuestBox (พักการแสดงระหว่าง Main ซ่อน กลับมาแล้วติ๊กเควสเก่าให้เห็นก่อนขึ้นเควสใหม่)
  UI/UpgradeController.luau            ปุ่มหมวด / การ์ด clone จาก template / Footer ส่ง PurchaseUpgrade, UpgradeStore
                                       การ์ดสร้างใหม่ทั้งหมดทุกครั้งที่ snapshot เปลี่ยนหรือเปลี่ยนหมวด
  UI/DesktopController.luau            หน้าจอคอมที่เคาน์เตอร์ ไอคอนเปิดแอป Shop & Ship / Upgrade
  UI/ShopShipController.luau           แอปสั่งของ (ORDER PARTS) และขายคืน (MY STOCK) ใส่ตะกร้าแล้วยืนยันทีเดียว
  UI/OrderController.luau              แผง CUSTOMER NEEDS: โจทย์ของลูกค้าที่รออยู่
  UI/BudgetController.luau             แผงราคาเครื่องเทียบกับงบลูกค้า และกำไรที่จะได้
  UI/ResultController.luau             หน้าคะแนน A-F + เงินที่ได้ / ต้นทุน / กำไร หลังคุยส่งมอบจบ
  UI/PartPreview.luau                  เลือก model ของแต่ละรุ่น + ภาพหมุนใน ViewportFrame (Assemble และ Shop & Ship)
  Assemble/Workbench.luau              เคสและชิ้นบนโต๊ะ: ตั้ง/นอน ฝา จุด snap ฝาพลาสติกซ็อกเก็ต ขายึดบอร์ด AMD (fadeBracket)
                                       พัดลมเคส (caseFans / fansInstalled ซ่อนจนติดตั้ง) หน้ากาก (applyFrontPanel)
  Assemble/Installer.luau              ขั้นตอนติดตั้งทีละชิ้น จุดเขียวที่ต้องคลิก (มีพร้อมกันหลายจุดได้) ยกเลิกกลางทาง
                                       ยึดพัดลมทีละมุม (fastenDiagonal) / ทำผิดลำดับเรียก onWarn (จุดเพิ่มมินิเกมคือ waitClick)
                                       startFans = ติดพัดลมเคสทีละตัว (installFan) CANCEL แล้วพัดลมรอบนั้นกลับเป็นยังไม่ติด
  UI/AssembleController.luau           หน้า Assemble: แท็บหมวด / การ์ด clone จาก Card1 / กติกาการวาง / BenchBar / STATS / Submit
                                       (ดูหัวข้อ Assemble V2)
                                       GUI.AssembleDock หาไม่เจอ = warn แล้วหน้า Assemble ไม่มี UI (ไม่มี placeholder แล้ว)

## Assemble V2 (หน้าประกอบ)
รายละเอียด ข้อตกลง และคำถามที่ยังเปิดอยู่ ดู docs/ASSEMBLE_V2.md
- ลำดับ: Case → Mainboard → ที่เหลือลำดับไหนก็ได้ / เอา Case หรือ Mainboard ออกไม่ได้ถ้ายังมีชิ้นที่วางหลังมัน
- เคสมาแบบตั้งและปิดฝา ผู้เล่นถอดฝาและกดนอนเคสเอง ต้องครบทั้งสองอย่างก่อนวางชิ้นอื่น
- คลิกการ์ด = ติดตั้ง (ไม่ลากจากการ์ดแล้ว) / คลิกการ์ดที่เลือกอยู่ซ้ำ = เอาออก / คลิกชิ้นบนโต๊ะ = สลับแท็บ
- CPU คลิกทีละขั้น: LGA1700 / AM5 7 ขั้น, AM4 5 ขั้น (ไม่มีฝาโลหะและฝาพลาสติก) สองขั้นท้ายคือทาซิลิโคน แล้ววางพัดลมซีพียู / ชิ้นอื่นเสียบเอง
  วางพัดลมแล้วยึดเองทีละมุม มุมถัดไปต้องเป็นมุมทแยง (Intel กดหมุด / AMD ขันน็อต) ผิดลำดับ = มุมไม่ขยับ + ข้อความเตือนแดงในแถบขั้นตอน
  นับรวมเป็นขั้นวางพัดลม / บอร์ด AMD ขายึดข้างซ็อกเก็ตจางหายตอนพัดลมลงมา
  พัดลมและซิลิโคนเป็นลูกของ model CPU บนโต๊ะ เอา CPU ออกหรือ CANCEL แล้วหายไปด้วย
- แรมทีละแท่ง: กดค้างแล้วลากลงจนล็อก ช่วงท้ายฝืด ปล่อยก่อนล็อก = ลอยกลับขึ้นไป (ค่าความฝืดอยู่บนสุดของ Installer)
- พัดลมเคส (ที่แถมกับเคส ไม่ใช่หมวด) ติดเป็นอย่างสุดท้าย: ใส่ชิ้นอื่นครบแล้วกด INSTALL FANS ใน BenchBar
  ทีละตัว หลังก่อนแล้วหน้าบนลงล่าง กล้องหันไปด้านนอกฝั่งนั้น คลิกพัดลมที่ลอยอยู่ แล้วขันน็อต 4 ตัวด้านนอกเคส ลำดับไหนก็ได้
  พัดลมหน้า: หน้ากากเลื่อนออกเองแล้วกลับเข้าที่ / ยังไม่ครบ = Submit ขึ้น "INSTALL FANS" (กันฝั่ง client อย่างเดียว)
  ติดแล้วถอดชิ้นอื่นได้ พัดลมยังอยู่ / เปลี่ยนหรือเอาเคสออก = ต้องติดใหม่
- มุมกล้องหลักเปลี่ยนเฉพาะตอนนอนเคส (มองจากด้านบน) หรือตั้งเคส (มองจากด้านหน้า) เลือกเคสแล้วกล้องไม่ขยับ
- CANCEL หรือออกจากโต๊ะกลางทาง = คาน ฝา และจำนวนในคลังกลับเหมือนเดิม
- ชิ้นบนโต๊ะยังนับเป็นของในคลัง (โต๊ะอยู่ฝั่ง client) ขายคืนไม่ได้จนเอาออก server ตัดจริงตอนรับเครื่อง
- NO FIT = วางไม่ได้ / LOW PSU = วางได้แต่ส่งไม่ได้ / Submit แล้วเคสปิดฝาและตั้งขึ้นเองก่อนส่ง

## Shop System (เงิน / คลัง / อัปเกรด / เควส)
- server เป็นเจ้าของข้อมูล (ShopState) client ได้แค่ snapshot ไว้แสดงผล คำขอจาก client ตรวจซ้ำที่ server เสมอ
- เก็บในหน่วยความจำของ server เท่านั้น ยังไม่ใช้ DataStore (ตั้งใจ) ออกจากเกมแล้วเริ่มใหม่
- เงินทั้งเกมเป็นดอลลาร์สหรัฐ จำนวนเต็ม (ราคา Pangoly 3 ธ.ค. 2026) แสดงด้วย Format.money
- เริ่มเกมเงิน $500 คลังว่าง (EconomyConfig) ร้านออกเงินซื้อชิ้นส่วนเอง งบลูกค้าคือเงินที่จะได้รับ ไม่ใช่เงินซื้อของ
- เงินเข้า: ลูกค้าจ่ายค่าเครื่อง + รางวัลเควส + ขายชิ้นส่วนคืน
  เงินออก: สั่งชิ้นส่วน + ซื้ออัปเกรด / อัปเลเวลร้านไม่เสียเงิน
- สูตรเงินอยู่ใน EconomyRules ที่เดียว: ต้นทุน = ราคา × 0.90 / ขายคืน = ต้นทุน × 0.80
  Fit 100 จ่ายเต็มงบสูงสุด / ต่ำกว่า = งบสูงสุด × Fit × 0.75 / Fit 0 = ไม่รับเครื่อง ไม่จ่าย ของกลับเข้าคลัง ไม่นับเควส
- โจทย์ที่สุ่มต้องเป็นโจทย์ที่เงินกับของในคลังทำไหว ลูกค้าคนแรกเป็น Easy เสมอ (RequestConfig)
- ยังไม่มีเงินกู้ / ปฏิเสธออเดอร์ / Game Over ใช้เงินจนประกอบไม่ครบแล้วเกมไปต่อไม่ได้ (docs/STOCK_PLAN.md)
- อัปเกรดซื้อได้ครั้งเดียว ยังไม่มีผลกับเกม นับแค่จำนวน (requirement ของ Store Level + task เควส)
- task เควส: TalkToCustomer นับลูกค้าที่รับเครื่องแล้ว ตั้งแต่เควสเริ่ม / PurchaseUpgrade นับสะสมทั้งเกม / ReachStoreLevel ดูเลเวลปัจจุบัน
  ครบทุก task → รอ NEXT_QUEST_DELAY → ได้รางวัล → เควสถัดไป ครบทุกเควส = "End of this Version"
- กติกาที่ต้องคิดตรงกันทั้งสองฝั่ง (นับอัปเกรด, อัปเลเวลได้ไหม, ความคืบหน้า task) อยู่ใน shared/ShopRules.luau

ไฟล์ shared ของระบบนี้
  ShopTypes.luau                       type ของหมวด / อัปเกรด / เควส / Snapshot
  ShopRules.luau                       กติกาที่ server กับ client ใช้ร่วมกัน
  EconomyRules.luau                    สูตรต้นทุน / ขายคืน / เงินที่ลูกค้าจ่าย (client แสดงผล server คิดเงินจริง)
  BuildRules.luau                      เครื่องครบและส่งได้ไหม (client เปิดปุ่ม Submit / server ตรวจซ้ำ)
  CompatibilityRules.luau              ชิ้นส่วนใส่ด้วยกันได้ไหม (NO FIT / LOW PSU)
  Config/EconomyConfig.luau            เงินและคลังเริ่มต้น, อัตราต้นทุน / ขายคืน / หักต่ำกว่าสเปก
  Config/ScoreConfig.luau              น้ำหนักคะแนน, เกณฑ์เกรด, ชื่อ Attribute ที่ส่งให้ client
  Config/UpgradeConfig.luau            หมวด, อัปเกรด (placeholder), เงื่อนไขอัปเลเวล (LEVEL_UP)
  Config/QuestConfig.luau              เควส 5 อัน, ดีเลย์ขึ้นเควสใหม่, ข้อความจบเวอร์ชัน

## NPC System
ลำดับ (ค่าเวลาใน shared/Config/NPCConfig.luau ไม่มีการสุ่ม):
  กด Play → รอ SPAWN_INTERVAL → spawn ที่ Checkpoint1 (Queued) → หัน → เดิน Checkpoint2_1 → แวะ
  → หัน → เดิน Checkpoint2_2 → หันตามหน้า part → รอ DIALOGUE_DELAY → DialogueShow
  → ผู้เล่นกดผ่านทีละท่อนจนจบ → DialogueFinished → ลูกค้ายืนรอ → ผู้เล่นประกอบแล้วส่ง SubmitBuild
  → server ตรวจ + ตัดคลัง + คิดคะแนนและเงิน (ติด Attribute บน model) → รอ HANDOVER_DELAY → บทส่งมอบเครื่อง (DialogueShow)
  → DialogueFinished → จ่ายเงิน + นับ task Talk (หรือไม่รับเครื่อง คืนของ) client เปิดหน้า Result
  → รอ LEAVE_DELAY → เดินกลับ Checkpoint1 → Destroy → Idle → วนใหม่
- เดินด้วย PivotTo เส้นตรงความเร็วคงที่ (anchor root part) ทะลุกำแพงได้ ไม่ใช้ Humanoid:MoveTo
- ท่าเดิน: เล่น Humanoid.Walk ผ่าน Animator ฝั่ง server เฉพาะตอนเคลื่อนที่ (ไม่เล่นตอนหันอยู่กับที่)
  หาไม่เจอหรือโหลดไม่ได้ = warn path แล้วเดินแบบไม่มีท่า
- dialogue แยกท่อน: Greetings → Intents → Details → (IntegratedGpuNote) → BudgetPhrases
  ใช้ RequestDialogue.buildSections ส่วน build() คือท่อนเดียวกันต่อกัน

ไฟล์ฝั่ง server (init.server.luau ทำให้ src/server เป็น Script ชื่อ Server ไฟล์อื่นเป็น ModuleScript)
  init.server.luau                     เริ่มระบบ ShopState → UpgradeService → StockService → NPCService (ห่อ pcall แยกกัน)
  Systems/ShopState.luau               ข้อมูลร้าน (data) + ส่ง snapshot ทาง StateChanged ครั้งเดียวต่อเฟรม
  Systems/CurrencyService.luau         add / trySpend (เปลี่ยนยอดเงินผ่านไฟล์นี้เท่านั้น)
  Systems/StockService.luau            คลังชิ้นส่วน: รับ BuyPart / SellPart, ตัดของตอนรับเครื่อง, คืนของตอนลูกค้าไม่รับ
  Systems/UpgradeService.luau          รับ PurchaseUpgrade / UpgradeStore แล้วตรวจทุกข้อก่อนทำ
  Systems/QuestService.luau            refresh / recordTalk / ให้รางวัล / ขึ้นเควสถัดไป
  Systems/NPCService.luau              StoreState, spawn/เดิน/ลบ NPC, สุ่มโจทย์, ส่ง/รับ dialogue remote, รับ SubmitBuild แล้วคิดคะแนนและจ่ายเงิน
  Systems/RequestGenerator.luau        สุ่มโจทย์ลูกค้า (CustomerRequest มี targetSpec)
  Systems/RequestDialogue.luau         ประโยคลูกค้า build / buildSections
  Systems/HandoverDialogue.luau        บทสนทนาตอนส่งมอบเครื่อง (mockup) แยกแค่รับกับไม่รับเครื่อง
  Systems/ScoringService.luau          คิดคะแนนเครื่องเทียบ targetSpec + งบ (NPCService เรียกตอนรับเครื่อง)

## ไฟล์ dev ที่ต้องลบก่อนส่ง
- src/server/Systems/DevTest.luau (พิมพ์ targetSpec ลง Output)
