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
| แคตตาล็อกชิ้นส่วน 7 หมวด (46 ชิ้น) | เสร็จ | 5f32b9a, 9aa32bc, cd0b71c |
| Customer System: สุ่มโจทย์ + บทสนทนา + งบจาก CatalogInspector | เสร็จ (โจทย์แก้ได้ 100%) | 198ce67, cd0b71c |
| UI หลัก 3 หน้า + กล้อง + InteractionService | เสร็จ | 4e1d607 |
| NPC เดินตามเส้นทาง + Dialogue ทีละท่อน | เสร็จ (demo ข้ามการประกอบ PC) | 6e1ab5a |
| เสียง UI (UISound) | เสร็จ | 3ae4770 |
| Shop System: เงิน / อัปเกรด / Store Level / เควส | เสร็จ (อัปเกรดยังไม่มีผลกับเกม) | cbc6db5 |
| PC Building เวอร์ชันเทส: คลิกช่องบนโต๊ะ → เลือกรุ่น → วาง placeholder → Submit → ลูกค้าเดินออก | เสร็จ (ยังไม่ตรวจ Compatibility / ไม่คิดคะแนน) | (ยังไม่ commit) |

## กำลังทำ

- (ว่าง)

## งานค้าง

### ต้องทำ / ดูแลระบบ
- ลบไฟล์เก่า: `git rm src/client/Systems/FirstPersonCamera.luau src/shared/Hello.luau` (ยังอยู่)
- ลบ LocalScript "OnClick" ใน Title.Buttons.Play ใน Studio ถ้ายังอยู่
- รัน DevTest ใน Studio อีกรอบ ยืนยันบทสนทนา + งบ หลังแก้ RequestDialogue
- ติดตั้ง luau-lsp เพื่อ typecheck (ยังไม่เคยผ่านตัวตรวจ)
- RequestDialogue: Greetings / Intents มีประโยคซ้ำอย่างละ 1 ประโยค
- ลบ src/server/Systems/DevTest.luau ก่อนส่งงาน (พิมพ์ targetSpec)

### ระบบหลักที่ยังไม่ได้ทำ
- **PC Building ตัวจริง** — model จริง 7 หมวด, ตำแหน่งช่องจริง (ตอนนี้กริด 4x2 บนโต๊ะ), UI จริง (GUI.Assemble),
  ลำดับการประกอบ (เช่น ต้องมี Mainboard ก่อน CPU/RAM?) ยังไม่ได้ตัดสินใจ
- **Compatibility** — ข้อมูลพร้อม (socket, ramType, ramSlots, formFactor, watt, GPU length)
- **Scoring** — FitScore 50% + BudgetScore 30% + BalanceScore 20%
- flow เต็ม: รางวัลจากการขายจริง + ประโยคขอบคุณก่อนเดินออก
  (ตอนนี้ส่งเครื่องครบ 7 หมวดได้ CUSTOMER_REWARD คงที่ ลูกค้าเดินออกทันที)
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
| ReplicatedStorage.Model.Parts.<หมวด> (7 Folder) แต่ละอันมี Model "<หมวด>Placeholder" ที่มี PrimaryPart "Root" | Folder / Model | AssembleController |
| Workspace.Workshop.Furnitures.Assemble Table.Slots.<หมวด> (7 Part ล่องหน + SurfaceGui "Label") | Part | AssembleController |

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
