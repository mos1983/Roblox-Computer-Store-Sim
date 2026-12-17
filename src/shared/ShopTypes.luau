--!strict
-- ShopTypes.luau — type กลางของระบบร้าน (เงิน / อัปเกรด / Store Level / เควส) ใช้ทั้ง server และ client
-- แยกจาก Types.luau (ชิ้นส่วนคอมพิวเตอร์ 7 หมวด) และ NPCTypes.luau (ลูกค้า NPC)

-- id ของหมวดอัปเกรด = ชื่อปุ่มใน GUI.Upgrade.Body.Category
export type CategoryId = "Cat1" | "Cat2" | "Cat3"

export type CategoryDef = {
	id: CategoryId,
	displayName: string, -- ชื่อบนปุ่มหมวด และในข้อความ requirement / task เช่น "Category 1"
}

-- อัปเกรดซื้อได้ครั้งเดียว ตอนนี้ยังไม่มีผลกับเกม นับแค่จำนวนที่มี (requirement ของ Store Level + เควส)
export type UpgradeDef = {
	id: string,
	category: CategoryId,
	title: string, -- UpgradeTitle บนการ์ด
	description: string, -- UpgradeDesc บนการ์ด
	price: number,
	requiredLevel: number, -- Store Level ขั้นต่ำที่ซื้อได้ (ต่ำกว่านี้เป็นการ์ด LOCKED)
}

-- จำนวนอัปเกรดที่ต้องมีในแต่ละหมวด (นับสะสมทั้งเกม) ก่อนอัปเลเวลร้านขั้นถัดไป
export type LevelRequirement = { [CategoryId]: number }

--[[
	ชนิดของ task ในเควส (วิธีนับอยู่ใน ShopRules.taskProgress)
	- TalkToCustomer  : คุยกับลูกค้าจบกี่คน นับตั้งแต่เควสนี้เริ่ม
	- PurchaseUpgrade : มีอัปเกรดกี่ตัว (สะสมทั้งเกม) ใส่ category = นับเฉพาะหมวดนั้น
	- ReachStoreLevel : Store Level ปัจจุบัน
]]
export type TaskKind = "TalkToCustomer" | "PurchaseUpgrade" | "ReachStoreLevel"

export type TaskDef = {
	kind: TaskKind,
	goal: number,
	category: CategoryId?, -- ใช้กับ PurchaseUpgrade เท่านั้น (nil = ทุกหมวด)
}

export type QuestDef = {
	tasks: { TaskDef }, -- สูงสุด 3 task (QuestBox มี 3 แถว)
	reward: number, -- เงินที่ได้ตอนทำครบทุก task
}

export type QuestSnapshot = {
	index: number, -- เควสที่ทำอยู่ (เกินจำนวนเควสใน QuestConfig = ทำครบแล้ว จบเวอร์ชันนี้)
	progress: { number }, -- ความคืบหน้าของแต่ละ task เรียงตาม tasks (จบเวอร์ชันแล้ว = ตารางว่าง)
}

--[[
	สถานะร้านทั้งก้อนที่ server ส่งให้ client ทาง Remotes.StateChanged ทุกครั้งที่มีอะไรเปลี่ยน
	client ใช้แสดงผลอย่างเดียว การเปลี่ยนค่าจริงทำที่ server เท่านั้น
]]
export type Snapshot = {
	balance: number,
	storeLevel: number,
	owned: { [string]: boolean }, -- upgradeId → ซื้อแล้ว (มีแต่ค่า true)
	stock: { [string]: number }, -- partId → จำนวนในคลัง (มีแต่ค่ามากกว่า 0 รวมชิ้นที่วางอยู่บนโต๊ะประกอบ)
	quest: QuestSnapshot,
}

return {}
