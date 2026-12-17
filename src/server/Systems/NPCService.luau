--!strict
--[[
	NPCService.luau — ลูกค้า NPC: spawn → เดินเข้าเคาน์เตอร์ → dialogue → เดินออก → ลบ
	เกมเป็น singleplayer (server จำกัด 1 คน) ร้านจึงมีลูกค้าได้ทีละคน

	ลำดับ (ค่าเวลาทั้งหมดอยู่ใน NPCConfig)
		client ส่ง Remotes.GameStarted ตอนกด Play → ร้าน Idle → รอ SPAWN_INTERVAL
		→ spawn ที่ Checkpoint1 (Queued) → หัน → เดินไป Checkpoint2_1 → หยุด PAUSE_AT_CP2_1
		→ หัน → เดินไป Checkpoint2_2 → หันตามหน้าของ part → รอ DIALOGUE_DELAY
		→ สุ่มโจทย์ แล้วส่ง DialoguePayload ทาง Remotes.DialogueShow
		→ รอ client ส่ง Remotes.DialogueFinished (กด Continue ท่อนสุดท้าย)
		→ รอ client ส่ง Remotes.SubmitBuild (ประกอบครบและเข้ากันได้ ตรวจด้วย BuildRules + มีของในคลังครบ)
		  รับแล้วตัดของออกจากคลังทันที (StockService)
		  ถ้าส่งเครื่องมาก่อนคุยจบ จะเก็บไว้แล้วไปต่อทันทีหลังคุยจบ ไม่ต้องรอซ้ำ
		→ คิดคะแนน (ScoringService) และเงินที่ลูกค้าจ่าย (EconomyRules) ติดเป็น Attribute บน model ให้หน้าคะแนน
		→ รอ HANDOVER_DELAY → บทสนทนาส่งมอบ (HandoverDialogue) ทาง DialogueShow → รอ DialogueFinished อีกรอบ
		→ ลูกค้าจ่ายเงิน + นับ task "Talk to N Customer(s)" ของเควส
		  หรือไม่รับเครื่อง (Fit = 0): ไม่จ่าย ไม่นับเควส ชิ้นส่วนกลับเข้าคลัง
		→ รอ LEAVE_DELAY
		→ หัน → เดินกลับ Checkpoint1 → ลบ model → Idle → วนรอบใหม่

	การเดิน: anchor root part แล้วเลื่อนด้วย PivotTo เป็นเส้นตรงด้วยความเร็วคงที่
	ไม่ใช้ Humanoid:MoveTo เพราะชนกำแพงแล้วติด หมดเวลาเองใน 8 วินาที และความเร็วไม่คงที่
	แบบนี้เดินทะลุกำแพงช่วงที่ผู้เล่นมองไม่เห็นได้ตามเอกสาร และจุดหมุนของ model ตรงกับ checkpoint พอดี
	ท่าเดิน: Animation "Walk" ใต้ Humanoid ของแต่ละ model (AnimationId ตั้งใน Studio) เล่นผ่าน Animator ฝั่ง server
	เล่นเฉพาะตอนเคลื่อนที่ ไม่เล่นตอนหันอยู่กับที่ หาไม่เจอหรือโหลดไม่ได้จะ warn แล้วเดินแบบไม่มีท่า

	โจทย์เต็ม (มี targetSpec) เก็บไว้ฝั่ง server เท่านั้น client ได้แค่ DialoguePayload
	instance ทั้งหมดอยู่ใน Studio (รวม RemoteEvent) หาไม่เจอจะ warn path แล้วไม่เริ่มระบบนี้ ระบบอื่นไม่พังตาม
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)
local NPCTypes = require(ReplicatedStorage.Shared.NPCTypes)
local Enums = require(ReplicatedStorage.Shared.Data.Enums)
local NPCConfig = require(ReplicatedStorage.Shared.Config.NPCConfig)
local RequestConfig = require(ReplicatedStorage.Shared.Config.RequestConfig)
local ScoreConfig = require(ReplicatedStorage.Shared.Config.ScoreConfig)
local SafeFind = require(ReplicatedStorage.Shared.Util.SafeFind)
local BuildRules = require(ReplicatedStorage.Shared.BuildRules)
local EconomyRules = require(ReplicatedStorage.Shared.EconomyRules)
local RequestGenerator = require(script.Parent.RequestGenerator)
local RequestDialogue = require(script.Parent.RequestDialogue)
local HandoverDialogue = require(script.Parent.HandoverDialogue)
local ScoringService = require(script.Parent.ScoringService)
local ShopState = require(script.Parent.ShopState)
local CurrencyService = require(script.Parent.CurrencyService)
local StockService = require(script.Parent.StockService)
local QuestService = require(script.Parent.QuestService)

type StoreState = NPCTypes.StoreState
type DialoguePayload = NPCTypes.DialoguePayload

-- instance ใน Studio ที่ระบบนี้ต้องใช้ (หาครั้งเดียวตอน init)
type World = {
	templates: { Model }, -- ReplicatedStorage.Model.NPCs สุ่มหยิบมา clone
	spawnParent: Instance, -- Workspace.NPCs.MainNPCs
	checkpoint1: BasePart, -- จุดเกิดและจุดลบ
	checkpoint2_1: BasePart, -- จุดแวะก่อนเข้าเคาน์เตอร์
	checkpoint2_2: BasePart, -- หน้าเคาน์เตอร์ (คุยตรงนี้)
	gameStarted: RemoteEvent,
	dialogueShow: RemoteEvent,
	dialogueFinished: RemoteEvent,
	submitBuild: RemoteEvent,
}

type Customer = {
	npcId: string,
	model: Model,
	walkTrack: AnimationTrack?, -- ท่าเดินจาก Humanoid.Walk (nil = เดินแบบไม่มีท่า)
	request: Types.CustomerRequest?, -- เฉลยอยู่ server เท่านั้น เก็บไว้ตรวจเครื่องที่ผู้เล่นประกอบ (ขั้นถัดไป)
	waitingThread: thread?, -- thread ที่รอผู้เล่นกด Continue ท่อนสุดท้าย หรือรอเครื่องที่ประกอบ
	waitingFor: ("Dialogue" | "Build")?, -- thread ข้างบนรออะไรอยู่
	build: BuildRules.BuildSelection?, -- เครื่องที่ผู้เล่นส่งมา (ผ่าน BuildRules.validate แล้ว)
}

local NPC_TYPE_CUSTOMER: string = "CUSTOMER"
local WALK_ANIMATION_NAME: string = "Walk" -- Animation ใต้ Humanoid ของ model ลูกค้า

local NPCService = {}

local initialized: boolean = false
local storeState: StoreState = "Idle"
local storePlayer: Player? = nil -- ผู้เล่นที่กด Play (singleplayer มีคนเดียว)
local current: Customer? = nil
local nextNpcNumber: number = 0

-- seed เดียวต่อ server แยก rng ของข้อความออกมา ไม่ให้ไปกวนลำดับสุ่มของโจทย์ (แบบเดียวกับ DevTest)
local seed: number = os.time()
local rng: Random = Random.new(seed) -- สุ่ม model + ระดับความยาก + โจทย์
local dialogueRng: Random = Random.new(seed + 1)

-- หา instance ทั้งหมดที่ต้องใช้ ขาดตัวไหนคืน nil (SafeFind warn บอก path ไปแล้ว) ระบบ NPC จะไม่ทำงาน
local function loadWorld(): World?
	local templateFolder = SafeFind.path(ReplicatedStorage, "Model.NPCs")
	local spawnParent = SafeFind.path(workspace, "NPCs.MainNPCs")
	local checkpoint1 = SafeFind.path(workspace, "NPCs.MainNPCsPath.Checkpoint1", "BasePart")
	local checkpoint2_1 = SafeFind.path(workspace, "NPCs.MainNPCsPath.Checkpoint2_1", "BasePart")
	local checkpoint2_2 = SafeFind.path(workspace, "NPCs.MainNPCsPath.Checkpoint2_2", "BasePart")
	local gameStarted = SafeFind.path(ReplicatedStorage, "Remotes.GameStarted", "RemoteEvent")
	local dialogueShow = SafeFind.path(ReplicatedStorage, "Remotes.DialogueShow", "RemoteEvent")
	local dialogueFinished = SafeFind.path(ReplicatedStorage, "Remotes.DialogueFinished", "RemoteEvent")
	local submitBuild = SafeFind.path(ReplicatedStorage, "Remotes.SubmitBuild", "RemoteEvent")
	if
		templateFolder == nil
		or spawnParent == nil
		or checkpoint1 == nil
		or checkpoint2_1 == nil
		or checkpoint2_2 == nil
		or gameStarted == nil
		or dialogueShow == nil
		or dialogueFinished == nil
		or submitBuild == nil
	then
		return nil
	end

	local templates: { Model } = {}
	for _, child in templateFolder:GetChildren() do
		if child:IsA("Model") then
			table.insert(templates, child)
		end
	end
	if #templates == 0 then
		warn(`[NPCService] ไม่มี Model ใน {templateFolder:GetFullName()} ระบบ NPC จะไม่ทำงาน`)
		return nil
	end

	return {
		templates = templates,
		spawnParent = spawnParent,
		checkpoint1 = checkpoint1 :: BasePart,
		checkpoint2_1 = checkpoint2_1 :: BasePart,
		checkpoint2_2 = checkpoint2_2 :: BasePart,
		gameStarted = gameStarted :: RemoteEvent,
		dialogueShow = dialogueShow :: RemoteEvent,
		dialogueFinished = dialogueFinished :: RemoteEvent,
		submitBuild = submitBuild :: RemoteEvent,
	}
end

--[[
	ยึด model ไว้กับที่: anchor แค่ root part ส่วนอื่นติดกันด้วย Motor6D จะนิ่งตามเอง
	ไม่ anchor ทั้งตัว เพราะ animation (ท่าเดิน) ขยับได้เฉพาะ part ที่ไม่ anchor
]]
local function anchorRoot(model: Model): ()
	local root = model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
	if root ~= nil and root:IsA("BasePart") then
		root.Anchored = true
		return
	end
	warn(`[NPCService] {model.Name} ไม่มี PrimaryPart หรือ HumanoidRootPart จะ anchor ทุก part แทน`)
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
		end
	end
end

-- หันอยู่กับที่จากทิศปัจจุบันไปทิศ goal ด้วย TURN_SPEED (yield จนหันเสร็จ)
local function turnTo(model: Model, goal: CFrame): ()
	local start = model:GetPivot()
	local goalRotation = goal.Rotation
	local _, angle = (start.Rotation:Inverse() * goalRotation):ToAxisAngle()
	local duration = math.deg(math.abs(angle)) / NPCConfig.TURN_SPEED

	local elapsed = 0
	while elapsed < duration and model.Parent ~= nil do
		elapsed += task.wait()
		local alpha = math.min(elapsed / duration, 1)
		model:PivotTo(start.Rotation:Lerp(goalRotation, alpha) + start.Position)
	end
	if model.Parent ~= nil then
		model:PivotTo(goalRotation + start.Position)
	end
end

-- เดินเป็นเส้นตรงไป target ด้วย WALK_SPEED ทิศที่หันอยู่คงเดิม เล่นท่าเดินระหว่างเคลื่อนที่ (yield จนถึง)
local function walkTo(model: Model, target: Vector3, walkTrack: AnimationTrack?): ()
	local start = model:GetPivot()
	local duration = (target - start.Position).Magnitude / NPCConfig.WALK_SPEED
	if walkTrack ~= nil then
		walkTrack:Play()
	end

	local elapsed = 0
	while elapsed < duration and model.Parent ~= nil do
		elapsed += task.wait()
		local alpha = math.min(elapsed / duration, 1)
		model:PivotTo(start.Rotation + start.Position:Lerp(target, alpha))
	end
	if model.Parent ~= nil then
		model:PivotTo(start.Rotation + target)
	end
	if walkTrack ~= nil then
		walkTrack:Stop()
	end
end

-- เดินหนึ่งช่วง: หันไปทาง checkpoint ก่อน (มองแนวราบ ไม่ก้มเงย) แล้วค่อยเดิน
local function walkLeg(customer: Customer, checkpoint: BasePart): ()
	local model = customer.model
	local from = model:GetPivot().Position
	local target = checkpoint.Position
	local flat = Vector3.new(target.X - from.X, 0, target.Z - from.Z)
	if flat.Magnitude > 1e-3 then
		turnTo(model, CFrame.lookAt(Vector3.zero, flat))
	end
	walkTo(model, target, customer.walkTrack)
end

--[[
	โหลดท่าเดินจาก Animation "Walk" ใต้ Humanoid ของ model (AnimationId ตั้งไว้ใน Studio)
	ต้องเรียกหลัง model อยู่ใน Workspace แล้ว เพราะ LoadAnimation ใช้กับ instance นอก DataModel ไม่ได้
	Animator สร้างฝั่ง server ท่าที่เล่นจึงส่งไปถึง client เอง
	หาไม่เจอหรือโหลดไม่สำเร็จ: warn path ของ template แล้วคืน nil ลูกค้าจะเดินแบบไม่มีท่า
]]
local function loadWalkTrack(template: Model, model: Model): AnimationTrack?
	local path = `{template:GetFullName()}.Humanoid.{WALK_ANIMATION_NAME}`
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	local animation = if humanoid ~= nil then humanoid:FindFirstChild(WALK_ANIMATION_NAME) else nil
	if humanoid == nil or animation == nil or not animation:IsA("Animation") then
		warn(`[NPCService] หา {path} (Animation) ไม่เจอ ลูกค้าจะเดินแบบไม่มีท่า`)
		return nil
	end

	local animator: Animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local ok, result = pcall(function(): AnimationTrack
		return animator:LoadAnimation(animation :: Animation)
	end)
	if not ok then
		warn(`[NPCService] โหลด {path} ไม่สำเร็จ ลูกค้าจะเดินแบบไม่มีท่า: {result}`)
		return nil
	end
	-- บังคับซ้ำในโค้ด เผื่อตอน save ใน Animation Editor ไม่ได้เปิด Loop หรือตั้ง Priority
	result.Looped = true
	result.Priority = Enum.AnimationPriority.Movement
	return result
end

-- clone model แบบสุ่มมาวางที่ Checkpoint1 ตำแหน่งและทิศเดียวกับ part
local function spawnCustomer(world: World): Customer
	nextNpcNumber += 1
	local npcId = string.format("npc_%04d", nextNpcNumber)

	local template = world.templates[rng:NextInteger(1, #world.templates)]
	local model = template:Clone()
	model.Name = npcId
	anchorRoot(model)

	-- Humanoid แสดงชื่อ model ลอยบนหัว ("npc_0001") ปิดไว้
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid ~= nil then
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	end

	model:PivotTo(world.checkpoint1.CFrame)
	model.Parent = world.spawnParent
	local walkTrack = loadWalkTrack(template, model) -- โหลดได้หลังอยู่ใน Workspace แล้วเท่านั้น
	return { npcId = npcId, model = model, walkTrack = walkTrack, request = nil, waitingThread = nil, waitingFor = nil, build = nil }
end

-- คิดคะแนนและเงินแล้วติดผลเป็น Attribute บน model ลูกค้า client อ่านไปแสดงหน้าคะแนนหลังคุยส่งมอบจบ
-- ส่งเฉพาะผลลัพธ์ ไม่มี targetSpec (งบสูงสุดติดไว้แล้วตั้งแต่ตอนให้โจทย์) คืนเงินที่ลูกค้าจะจ่าย (0 = ไม่รับเครื่อง)
local function publishScore(model: Model, request: Types.CustomerRequest, build: BuildRules.BuildSelection): number
	local score = ScoringService.evaluate(request, build)
	if score == nil then
		warn(`[NPCService] คิดคะแนนของ {model.Name} ไม่ได้ ข้ามหน้าคะแนน และคืนชิ้นส่วนเข้าคลัง`)
		return 0
	end
	local payment = EconomyRules.payment(request.budgetMax, score.fit)
	local names = ScoreConfig.ATTRIBUTES
	model:SetAttribute(names.PAYMENT, payment)
	model:SetAttribute(names.COST, if payment > 0 then EconomyRules.buildCost(BuildRules.toBuild(build)) else 0)
	model:SetAttribute(names.TOTAL, math.round(score.total))
	model:SetAttribute(names.FIT, score.fit)
	model:SetAttribute(names.BUDGET, score.budget)
	model:SetAttribute(names.PRICE, score.totalPrice)
	model:SetAttribute(names.GRADE, score.grade)
	return payment
end

-- แสดงบทสนทนาแล้วรอ (yield) จนผู้เล่นกด Continue ท่อนสุดท้าย: onDialogueFinished จะปลุก thread นี้
local function talk(world: World, player: Player, customer: Customer, info: { string }): ()
	local payload: DialoguePayload = {
		npcId = customer.npcId,
		npcType = NPC_TYPE_CUSTOMER,
		info = info,
	}
	customer.waitingThread = coroutine.running()
	customer.waitingFor = "Dialogue"
	world.dialogueShow:FireClient(player, payload)
	coroutine.yield()
end

-- ลูกค้า 1 คนตั้งแต่เกิดจนเดินกลับถึง Checkpoint1 (yield ตลอดทาง) การลบ model อยู่ที่ runStore
local function serveCustomer(world: World, player: Player): ()
	local customer = spawnCustomer(world)
	current = customer
	storeState = "Queued"
	local model = customer.model

	walkLeg(customer, world.checkpoint2_1)
	task.wait(NPCConfig.PAUSE_AT_CP2_1)
	walkLeg(customer, world.checkpoint2_2)
	turnTo(model, world.checkpoint2_2.CFrame)
	task.wait(NPCConfig.DIALOGUE_DELAY)

	-- nextNpcNumber เพิ่มตอน spawn แล้ว 1 จึงหมายถึงลูกค้าคนแรก
	local difficulty = if nextNpcNumber == 1
		then RequestConfig.FIRST_CUSTOMER_DIFFICULTY
		else Enums.DifficultyList[rng:NextInteger(1, #Enums.DifficultyList)]
	-- เฉพาะโจทย์ที่เงินและของในร้านตอนนี้ทำไหว
	local request = RequestGenerator.generate(difficulty, rng, {
		cash = CurrencyService.getBalance(),
		stock = ShopState.data.stock,
	})
	customer.request = request
	-- งบสูงสุดคือเงินที่ลูกค้าจ่ายถ้าเครื่องตรงโจทย์ (ลูกค้าบอกตัวเลขนี้ในบทสนทนาอยู่แล้ว ไม่ใช่เฉลย)
	model:SetAttribute(ScoreConfig.ATTRIBUTES.BUDGET_MAX, request.budgetMax)

	talk(world, player, customer, RequestDialogue.buildSections(request, dialogueRng))

	-- รอเครื่องที่ประกอบ: onSubmitBuild จะปลุก thread นี้ (ส่งมาก่อนคุยจบแล้วก็ข้ามไปเลย)
	if customer.build == nil then
		customer.waitingThread = coroutine.running()
		customer.waitingFor = "Build"
		coroutine.yield()
	end
	-- เครื่องที่มาถึงตรงนี้ครบ เข้ากันได้ และตัดของออกจากคลังแล้ว (onSubmitBuild)
	local build = customer.build
	local payment = if build ~= nil then publishScore(model, request, build) else 0

	-- ส่งมอบเครื่อง: คุยกันก่อนค่อยจ่ายเงินและเดินออก (npcId เดิม client จึงรู้ว่าไม่ใช่ออเดอร์ใหม่)
	task.wait(NPCConfig.HANDOVER_DELAY)
	talk(world, player, customer, HandoverDialogue.build(dialogueRng, payment > 0))

	if payment > 0 then
		CurrencyService.add(payment)
		QuestService.recordTalk() -- นับ task "Talk to N Customer(s)" เฉพาะลูกค้าที่รับเครื่อง
	elseif build ~= nil then
		StockService.giveBack(build)
	end

	task.wait(NPCConfig.LEAVE_DELAY)
	walkLeg(customer, world.checkpoint1)
end

-- วนรับลูกค้าไปเรื่อยๆ ทีละคน จนผู้เล่นออกจากเกม ลูกค้าคนไหนพังจะ warn แล้วข้ามไปคนถัดไป
local function runStore(world: World, player: Player): ()
	while player.Parent ~= nil do
		task.wait(NPCConfig.SPAWN_INTERVAL)
		if player.Parent == nil then
			break
		end

		local ok, message = pcall(serveCustomer, world, player)
		if not ok then
			warn(`[NPCService] ลูกค้าคนนี้ทำงานไม่สำเร็จ ข้ามไปคนถัดไป: {message}`)
		end

		local customer = current
		current = nil
		if customer ~= nil then
			customer.model:Destroy()
		end
		storeState = "Idle"
	end
end

-- client กด Play: เริ่มรับลูกค้าครั้งเดียวต่อเกม (กดซ้ำหรือส่งซ้ำไม่มีผล)
local function onGameStarted(world: World, player: Player): ()
	if storePlayer ~= nil then
		return
	end
	storePlayer = player
	task.spawn(runStore, world, player)
end

-- client กด Continue ท่อนสุดท้าย: ปลุกลูกค้าที่รออยู่ให้เดินออก (ค่าไม่ตรงกับลูกค้าที่รออยู่ = ไม่ทำอะไร)
local function onDialogueFinished(player: Player, npcId: unknown): ()
	local customer = current
	if player ~= storePlayer or customer == nil or typeof(npcId) ~= "string" or npcId ~= customer.npcId then
		return
	end
	local thread = customer.waitingThread
	if thread == nil or customer.waitingFor ~= "Dialogue" then
		return -- ยังไม่ถึงช่วงคุย หรือกดซ้ำหลังปลุกไปแล้ว
	end
	customer.waitingThread = nil
	customer.waitingFor = nil
	task.spawn(thread)
end

--[[
	client ส่งเครื่องที่ประกอบ (npcId, selection) ตรวจทุกข้อที่ server ก่อนรับ แล้วตัดของออกจากคลัง
	ส่งก่อนคุยจบได้ (ลูกค้ามาถึงเคาน์เตอร์แล้ว) จะเก็บไว้ก่อน ส่งซ้ำหรือข้อมูลไม่ผ่าน = warn แล้วไม่รับ
]]
local function onSubmitBuild(player: Player, npcId: unknown, raw: unknown): ()
	local customer = current
	if player ~= storePlayer or customer == nil or typeof(npcId) ~= "string" or npcId ~= customer.npcId then
		return
	end
	if customer.request == nil or customer.build ~= nil then
		return -- ยังไม่ได้รับโจทย์ หรือส่งเครื่องไปแล้ว
	end
	local selection, reason = BuildRules.validate(raw)
	if selection == nil then
		warn(`[NPCService] ไม่รับเครื่องของ {npcId}: {reason}`)
		return
	end
	local consumed, missingId = StockService.consume(selection)
	if not consumed then
		warn(`[NPCService] ไม่รับเครื่องของ {npcId}: ไม่มี {missingId} ในคลัง`)
		return
	end
	customer.build = selection

	local thread = customer.waitingThread
	if thread ~= nil and customer.waitingFor == "Build" then
		customer.waitingThread = nil
		customer.waitingFor = nil
		task.spawn(thread)
	end
end

-- สถานะร้านตอนนี้ (Idle = spawn ลูกค้าใหม่ได้, Queued = มีลูกค้าอยู่)
function NPCService.getStoreState(): StoreState
	return storeState
end

--[[
	เริ่มระบบ เรียกครั้งเดียวจาก init.server.luau (เรียกซ้ำไม่มีผล)
	หา instance ใน background ไม่บล็อกระบบอื่น ครบแล้วค่อยรอ GameStarted จาก client
]]
function NPCService.init(): ()
	if initialized then
		return
	end
	initialized = true

	task.spawn(function(): ()
		local world = loadWorld()
		if world == nil then
			return
		end
		world.gameStarted.OnServerEvent:Connect(function(player: Player): ()
			onGameStarted(world, player)
		end)
		world.dialogueFinished.OnServerEvent:Connect(onDialogueFinished)
		world.submitBuild.OnServerEvent:Connect(onSubmitBuild)
	end)
end

return table.freeze(NPCService)
