--!strict
--[[
	UIKit.luau — ชิ้นส่วน UI พื้นฐานสำหรับหน้าจอที่ยังสร้างด้วยโค้ด (mockup รอ UI จริงใน Studio)
	สี ฟอนต์ มุมโค้ง และเงาชุดเดียวกับ GUI.Main / Upgrade / AssembleDock
	ตำแหน่งและขนาดเป็น pixel บนจอออกแบบ 1920×1080 (fitToScreen ย่อให้พอดีจอที่เล็กกว่า)
]]

local UIKit = {}

UIKit.COLORS = table.freeze({
	BLUE = Color3.fromRGB(31, 111, 208), -- 1f6fd0 พื้นหน้า Upgrade
	PANEL = Color3.fromRGB(18, 33, 58), -- 12213a
	PANEL_SHADOW = Color3.fromRGB(24, 47, 77), -- 182f4d
	INNER = Color3.fromRGB(9, 38, 74), -- 09264a
	GREEN = Color3.fromRGB(63, 224, 122), -- 3fe07a
	GREEN_SHADOW = Color3.fromRGB(29, 156, 76), -- 1d9c4c
	ORANGE = Color3.fromRGB(245, 181, 68), -- f5b544
	RED = Color3.fromRGB(226, 72, 61), -- e2483d
	GRAY = Color3.fromRGB(99, 99, 99), -- 636363
	MUTED = Color3.fromRGB(141, 141, 141), -- 8d8d8d
	WHITE = Color3.fromRGB(255, 255, 255),
	BLACK = Color3.fromRGB(0, 0, 0),
})

local FONT = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold)
local DESIGN_SIZE = Vector2.new(1920, 1080)

function UIKit.corner(parent: Instance, radius: number): ()
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

function UIKit.shadow(parent: Instance, color: Color3, offset: number): UIShadow
	local shadow = Instance.new("UIShadow")
	shadow.Color = color
	shadow.Transparency = 0
	shadow.BlurRadius = UDim.new(0, 0)
	shadow.Offset = UDim2.fromOffset(0, offset)
	shadow.Parent = parent
	return shadow
end

function UIKit.frame(parent: Instance, name: string, position: Vector2, size: Vector2, color: Color3, radius: number): Frame
	local frame = Instance.new("Frame")
	frame.Name = name
	frame.Position = UDim2.fromOffset(position.X, position.Y)
	frame.Size = UDim2.fromOffset(size.X, size.Y)
	frame.BackgroundColor3 = color
	frame.BorderSizePixel = 0
	if radius > 0 then
		UIKit.corner(frame, radius)
	end
	frame.Parent = parent
	return frame
end

function UIKit.label(parent: Instance, name: string, position: Vector2, size: Vector2, textSize: number, color: Color3, text: string): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = UDim2.fromOffset(position.X, position.Y)
	label.Size = UDim2.fromOffset(size.X, size.Y)
	label.BackgroundTransparency = 1
	label.FontFace = FONT
	label.TextSize = textSize
	label.TextColor3 = color
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = text
	label.Parent = parent
	return label
end

-- ปุ่มข้อความตรงกลาง ยึดจุดกึ่งกลาง ButtonEffect จึงขยาย/หดจากตรงกลาง (position = มุมซ้ายบนเหมือนตัวอื่น)
function UIKit.button(parent: Instance, name: string, position: Vector2, size: Vector2, textSize: number, color: Color3, radius: number, text: string): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.AnchorPoint = Vector2.new(0.5, 0.5)
	button.Position = UDim2.fromOffset(position.X + size.X / 2, position.Y + size.Y / 2)
	button.Size = UDim2.fromOffset(size.X, size.Y)
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.AutoButtonColor = false
	button.FontFace = FONT
	button.TextSize = textSize
	button.TextColor3 = UIKit.COLORS.WHITE
	button.Text = text
	UIKit.corner(button, radius)
	button.Parent = parent
	return button
end

-- frame ใสเต็มจอ ซ่อนไว้ก่อน ใช้เป็นตัวที่ UIAnimator เลื่อนเข้า-ออก
function UIKit.screenRoot(parent: Instance, name: string, zIndex: number): Frame
	local root = Instance.new("Frame")
	root.Name = name
	root.Size = UDim2.fromScale(1, 1)
	root.BackgroundTransparency = 1
	root.ZIndex = zIndex
	root.Visible = false
	root.Parent = parent
	return root
end

-- ย่อ panel ให้พอดีจอที่เล็กกว่า 1920×1080 (ไม่ขยายเกินขนาดจริง) ตามขนาดจอที่เปลี่ยนด้วย
function UIKit.fitToScreen(panel: GuiObject, root: GuiObject): ()
	local scale = Instance.new("UIScale")
	scale.Parent = panel
	local function update(): ()
		local size = root.AbsoluteSize
		if size.X > 0 and size.Y > 0 then
			scale.Scale = math.min(1, size.X / DESIGN_SIZE.X, size.Y / DESIGN_SIZE.Y)
		end
	end
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
end

-- หา instance ตามชื่อ ลึกแค่ไหนก็ได้ ไม่เจอหรือชนิดไม่ตรง = warn แล้วคืน nil
function UIKit.findIn(root: Instance, name: string, className: string): Instance?
	local found = root:FindFirstChild(name, true)
	if found ~= nil and found:IsA(className) then
		return found
	end
	warn(`[UIKit] ไม่เจอ {className} ชื่อ "{name}" ใน {root:GetFullName()} ข้ามส่วนนี้`)
	return nil
end

return table.freeze(UIKit)
