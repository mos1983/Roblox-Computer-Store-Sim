--!strict
--[[
	HandoverDialogue.luau — บทสนทนาตอนส่งมอบเครื่อง (หลัง Submit ก่อนลูกค้าเดินออก)

	⚠️ MOCKUP: บทตายตัว สุ่มมา 1 ชุด ไม่ขึ้นกับว่าเครื่องดีหรือไม่ดี (ยังไม่ได้เรียก ScoringService)
	ต่อไปให้ build() รับผลคะแนนแล้วเลือกบทตามความพอใจของลูกค้า

	ท่อนที่ผู้เล่นพูดขึ้นต้นด้วย NPCConfig.PLAYER_LINE_PREFIX (DialogueController ตัดออกแล้วเปลี่ยนชื่อคนพูดให้)
	ท่อนที่ไม่มี = ลูกค้าพูด
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NPCConfig = require(ReplicatedStorage.Shared.Config.NPCConfig)

type Line = { speaker: "You" | "Customer", text: string }

local Scripts: { { Line } } = table.freeze({
	{
		{ speaker = "You", text = "Thanks for waiting! Your new PC is ready." },
		{ speaker = "Customer", text = "Oh nice, that was quick! Let me have a look." },
		{ speaker = "You", text = "Everything is installed, so you can just plug it in and start." },
		{ speaker = "Customer", text = "Perfect. Thank you, see you around!" },
	},
	{
		{ speaker = "You", text = "Here you go, one freshly built PC." },
		{ speaker = "Customer", text = "So this is the one? I can't wait to turn it on." },
		{ speaker = "You", text = "If anything feels off, just bring it back and I'll check it." },
		{ speaker = "Customer", text = "Good to know. Here's your payment, thanks!" },
	},
	{
		{ speaker = "You", text = "Your build is done. Want to check it before you go?" },
		{ speaker = "Customer", text = "No need, I trust you. It looks really clean inside." },
		{ speaker = "You", text = "Thanks! Carry it carefully, the glass panel is fragile." },
		{ speaker = "Customer", text = "Will do. Have a great day!" },
	},
})

local HandoverDialogue = {}

-- ท่อนข้อความเรียงตามลำดับการแสดง ใส่ใน DialoguePayload.info ได้เลย
function HandoverDialogue.build(rng: Random): { string }
	local script = Scripts[rng:NextInteger(1, #Scripts)]
	local sections: { string } = {}
	for _, line in script do
		table.insert(sections, if line.speaker == "You" then NPCConfig.PLAYER_LINE_PREFIX .. line.text else line.text)
	end
	return sections
end

return table.freeze(HandoverDialogue)
