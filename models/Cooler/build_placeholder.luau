--[[
	build_placeholder.luau — สร้างพัดลมซีพียูชั่วคราวลง ReplicatedStorage.Model.Parts.Cooler (LGA1700 / AM5 / AM4)
	วิธีใช้: เปิดไฟล์ place ใน Studio (โหมด Edit) แล้ววางทั้งไฟล์ลงใน Command Bar / รันซ้ำได้ ของเดิมถูกแทน กด Undo ได้
	ไม่ได้อยู่ใน Rojo ไม่ใช่สคริปต์ของเกม
	⚠️ เลิกใช้แล้ว (2026-12-22) ตัวจริงอยู่ใน laminar_rm1/ และ wraith_stealth/ รันไฟล์นี้ = พัดลมตัวจริงใน Studio ถูกแทนด้วยตัวชั่วคราว

	ข้อตกลงของ model (ตัวจริงที่ปั้นทีหลังต้องทำตาม โค้ดจะใช้ต่อได้เลย)
	- ชื่อ model = ชื่อซ็อกเก็ต / จุดหมุน = กลางหน้าสัมผัสด้านล่างที่แตะฝาโลหะของ CPU (วางที่ Snap_Cooler) ด้านบน = +Y
	- part ที่ชื่อขึ้นต้น Fastener = หมุดหรือน็อตที่กดลงตอนติดตั้ง วางไว้ตำแหน่งที่กดสุดแล้ว
	ขนาดเป็นค่าประมาณให้ไม่ชนแรมและซิงก์บนบอร์ดทั้ง 8 รุ่น ไม่ใช่ขนาดจากผู้ผลิต
	สร้างที่ขนาด 10 เท่าแล้วย่อ เพราะ CSG ชิ้นเล็กมากเพี้ยนง่าย
]]
local GeometryService = game:GetService("GeometryService")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local BLACK, DARK = Color3.fromRGB(28, 29, 32), Color3.fromRGB(46, 48, 53)
local ALU, STEEL = Color3.fromRGB(176, 180, 186), Color3.fromRGB(140, 144, 150)
local PLASTIC, METAL = Enum.Material.SmoothPlastic, Enum.Material.Metal
local UP = CFrame.Angles(0, 0, math.pi / 2)
local CSG = { CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Precise, SplitApart = false }

local function part(name, size, cframe, color, material, shape)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Color, p.Material = name, size, cframe, color, material
	if shape then
		p.Shape = shape
	end
	p.Anchored, p.CanCollide, p.CanTouch = true, false, false
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	return p
end

local function cylinder(name, radius, y0, y1, color, material, x, z)
	return part(name, Vector3.new(y1 - y0, radius * 2, radius * 2), CFrame.new(x or 0, (y0 + y1) / 2, z or 0) * UP,
		color, material, Enum.PartType.Cylinder)
end

local function finish(p, source, name)
	p.Name, p.Color, p.Material, p.UsePartColor = name, source.Color, source.Material, true
	p.Anchored, p.CanCollide, p.CanTouch = true, false, false
	return p
end

local function union(name, list)
	local rest = {}
	for i = 2, #list do
		rest[i - 1] = list[i]
	end
	return finish(GeometryService:UnionAsync(list[1], rest, CSG)[1], list[1], name)
end

local function ring(name, outer, inner, y0, y1, color)
	local solid = cylinder("solid", outer, y0, y1, color, PLASTIC)
	local hole = cylinder("hole", inner, y0 - 1, y1 + 1, color, PLASTIC)
	return finish(GeometryService:SubtractAsync(solid, { hole }, CSG)[1], solid, name)
end

local function build(name, d)
	local model = Instance.new("Model")
	model.Name = name
	local function add(p)
		p.Parent = model
	end
	add(cylinder("Base", d.coreR, 0, d.finTop, d.coreColor, METAL))

	local fins, finLength = {}, d.finR - d.coreR + 0.3
	for i = 0, d.fins - 1 do
		table.insert(fins, part("Fin", Vector3.new(finLength, d.finTop - d.finBottom, 0.16),
			CFrame.Angles(0, i * 2 * math.pi / d.fins, 0)
				* CFrame.new(d.coreR - 0.3 + finLength / 2, (d.finTop + d.finBottom) / 2, 0)
				* CFrame.Angles(0, 0.25, 0),
			ALU, METAL))
	end
	add(union("Fins", fins))
	add(ring("FanFrame", d.R, d.R - 0.3, d.finTop - d.skirt, d.top, BLACK))
	add(ring("FanRing", d.R - 0.02, d.R - 0.28, d.top, d.top + 0.12, d.accent))

	-- ใบพัดเป็นชิ้นแยก จุดหมุนอยู่กลางแกน ไว้ทำพัดลมหมุนทีหลัง
	local blades, bladeLength = { cylinder("Hub", 1.45, d.finTop + 0.25, d.top - 0.1, DARK, PLASTIC) }, d.R - 1.65
	for i = 0, d.blades - 1 do
		table.insert(blades, part("Blade", Vector3.new(bladeLength, 0.14, 1.9),
			CFrame.Angles(0, i * 2 * math.pi / d.blades, 0)
				* CFrame.new(1.2 + bladeLength / 2, (d.finTop + d.top) / 2, 0)
				* CFrame.Angles(math.rad(32), 0, 0),
			DARK, PLASTIC))
	end
	add(union("Fan", blades))
	add(cylinder("FanCap", 1.1, d.top - 0.1, d.top - 0.04, d.accent, PLASTIC))

	for i, corner in d.corners do
		local x, z = corner[1], corner[2]
		local from, to = d.R - 0.5, math.sqrt(x * x + z * z) + 0.45
		add(part("Arm" .. i, Vector3.new(to - from, 0.3, 0.9),
			CFrame.Angles(0, math.atan2(-z, x), 0) * CFrame.new((from + to) / 2, d.armY, 0), d.armColor, d.armMaterial))
		add(cylinder("Post" .. i, 0.42, d.board, d.armY, d.armColor, d.armMaterial, x, z))
		add(cylinder("Fastener" .. i, d.capR, d.armY + 0.2, d.capTop, d.capColor, d.armMaterial, x, z))
		add(part("FastenerSlot" .. i, Vector3.new(0.12, 0.06, d.capR * 1.3),
			CFrame.new(x, d.capTop, z) * CFrame.Angles(0, 0.7, 0), BLACK, PLASTIC))
	end
	model.WorldPivot = CFrame.new()
	model:ScaleTo(0.1)
	return model
end

local INTEL = {
	R = 4.75, coreR = 1.75, finR = 4.45, finBottom = 0.75, finTop = 3.1, top = 5.1, skirt = 0.5, fins = 36, blades = 7,
	coreColor = Color3.fromRGB(184, 115, 74), accent = Color3.fromRGB(58, 120, 190), -- แกนทองแดง ขอบฟ้า
	corners = { { 4.35, 4.35 }, { 4.35, -4.35 }, { -4.35, -4.35 }, { -4.35, 4.35 } },
	armY = 2.2, board = -0.95, armColor = BLACK, armMaterial = PLASTIC, capR = 0.5, capTop = 3.3, capColor = DARK,
}
local AMD = {
	R = 4.2, coreR = 1.9, finR = 4.05, finBottom = 0.6, finTop = 3.6, top = 5.5, skirt = 0.3, fins = 44, blades = 9,
	coreColor = ALU, accent = Color3.fromRGB(205, 80, 45), -- ขอบส้ม
	corners = { { 5, 3 }, { 5, -3 }, { -5, -3 }, { -5, 3 } },
	armY = 1.6, board = -1.05, armColor = STEEL, armMaterial = METAL, capR = 0.4, capTop = 2.7, capColor = STEEL,
}

local parts = game:GetService("ReplicatedStorage").Model.Parts
local folder = Instance.new("Folder")
folder.Name = "Cooler"
build("LGA1700", INTEL).Parent = folder
build("AM5", AMD).Parent = folder
build("AM4", AMD).Parent = folder

local recording = ChangeHistoryService:TryBeginRecording("Build placeholder CPU coolers")
local old = parts:FindFirstChild("Cooler")
if old then
	old.Parent = nil
end
folder.Parent = parts
if recording then
	ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)
end
print("[build_placeholder] สร้าง " .. folder:GetFullName() .. " แล้ว อย่าลืม Save ไฟล์ place")
