--!strict
-- QuestConfig.luau — เควสของเวอร์ชันนี้ (ทำตามลำดับทีละอัน) และค่าการแสดงผลของ QuestBox
-- วิธีนับ task แต่ละชนิดดู ShopTypes.TaskKind / ShopRules.taskProgress
-- freeze ไว้กันเผลอแก้ค่าตอน runtime

local ShopTypes = require(script.Parent.Parent.ShopTypes)

type QuestDef = ShopTypes.QuestDef

export type QuestConfig = {
	QUESTS: { QuestDef },
	NEXT_QUEST_DELAY: number,
	END_TEXT: string,
	END_REWARD_TEXT: string,
}

--[[
	1 เควสมีได้สูงสุด 3 task (QuestBox มี 3 แถว) ทุก task เสร็จ = ได้ reward แล้วขึ้นเควสถัดไป
	ราคาอัปเกรดกับรางวัลยังเล็กมากเมื่อเทียบกับกำไรต่อเครื่อง (หลักพันถึงหมื่น) ต้องตั้งใหม่ตอนปรับสมดุล
]]
local QUESTS: { QuestDef } = table.freeze({
	table.freeze({
		reward = 500,
		tasks = table.freeze({
			table.freeze({ kind = "TalkToCustomer", goal = 1 }),
			table.freeze({ kind = "PurchaseUpgrade", goal = 1 }),
		}),
	}),
	table.freeze({
		reward = 800,
		tasks = table.freeze({
			table.freeze({ kind = "PurchaseUpgrade", goal = 1, category = "Cat2" }),
			table.freeze({ kind = "PurchaseUpgrade", goal = 1, category = "Cat3" }),
			table.freeze({ kind = "TalkToCustomer", goal = 1 }),
		}),
	}),
	table.freeze({
		reward = 1000,
		tasks = table.freeze({
			table.freeze({ kind = "PurchaseUpgrade", goal = 2, category = "Cat1" }),
			table.freeze({ kind = "ReachStoreLevel", goal = 2 }),
		}),
	}),
	table.freeze({
		reward = 1200,
		tasks = table.freeze({
			table.freeze({ kind = "PurchaseUpgrade", goal = 6 }),
			table.freeze({ kind = "TalkToCustomer", goal = 2 }),
		}),
	}),
	table.freeze({
		reward = 1500,
		tasks = table.freeze({
			table.freeze({ kind = "ReachStoreLevel", goal = 3 }),
		}),
	}),
} :: { QuestDef })

local QuestConfig: QuestConfig = table.freeze({
	QUESTS = QUESTS,
	-- ทุก task ติ๊กครบแล้วค้างไว้ให้เห็นกี่วินาที ก่อนได้เงินรางวัลและขึ้นเควสถัดไป
	NEXT_QUEST_DELAY = 1.5,
	-- ทำครบทุกเควส: แสดงใน QuestBox.Body.Quest1 (แถวอื่นซ่อน) และ QuestBox.Reward
	END_TEXT = "End of this Version",
	END_REWARD_TEXT = "999,999",
})

return QuestConfig
