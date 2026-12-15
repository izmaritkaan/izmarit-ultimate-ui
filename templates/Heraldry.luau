-- Heraldry | paths use a normalized square and a common light direction.
local Heraldry = {}
Heraldry.gold = Color3.fromRGB(234, 193, 125)
Heraldry.parchment = Color3.fromRGB(255, 239, 202)
Heraldry.umber = Color3.fromRGB(56, 35, 32)

local function circle(radius, n)
	local path = {c = true}
	for i = 0, n-1 do
		local angle = 2*math.pi*i/n
		table.insert(path, 0.5 + radius*math.cos(angle))
		table.insert(path, 0.5 + radius*math.sin(angle))
	end
	return path
end

local glyphs = {
	crest = {
		{0.5,0.04, 0.64,0.35, 0.87,0.2, 0.75,0.62, 0.5,0.9, 0.25,0.62, 0.13,0.2, 0.36,0.35, c=true},
		{0.36,0.48, 0.5,0.32, 0.64,0.48, 0.5,0.67, c=true},
		{0.07,0.47, 0.15,0.69, 0.36,0.89}, {0.93,0.47, 0.85,0.69, 0.64,0.89},
	},
	play = {
		{0.31,0.16, 0.86,0.5, 0.31,0.84, c=true}, {0.13,0.26, 0.13,0.74},
	},
	swords = {
		{0.5,0.07, 0.87,0.21, 0.82,0.59, 0.68,0.79, 0.5,0.94, 0.32,0.79, 0.18,0.59, 0.13,0.21, c=true},
		{0.33,0.32, 0.5,0.23, 0.67,0.32, 0.63,0.53, 0.5,0.71, 0.37,0.53, c=true},
	},
	sliders = {circle(0.15,16)},
	dash = {
		{0.37,0.14, 0.92,0.5, 0.37,0.86, 0.57,0.5, c=true},
		{0.07,0.31, 0.35,0.31}, {0.14,0.5, 0.41,0.5}, {0.04,0.69, 0.35,0.69},
	},
	up = {
		{0.15,0.46, 0.5,0.08, 0.85,0.46, 0.5,0.33, c=true},
		{0.32,0.51, 0.5,0.87, 0.68,0.51}, {0.11,0.63, 0.22,0.85}, {0.89,0.63, 0.78,0.85},
	},
	slam = {
		{0.5,0.05, 0.7,0.31, 0.5,0.67, 0.3,0.31, c=true},
		{0.04,0.48, 0.26,0.73, 0.05,0.79, 0.35,0.82, 0.45,0.95},
		{0.96,0.48, 0.74,0.73, 0.95,0.79, 0.65,0.82, 0.55,0.95},
	},
	orb = {
		circle(0.18,16),
		{0.18,0.5, 0.32,0.2, 0.5,0.06, 0.68,0.2, 0.82,0.5, 0.68,0.8, 0.5,0.94, 0.32,0.8, c=true},
		{0.05,0.32, 0.13,0.5, 0.05,0.68}, {0.95,0.32, 0.87,0.5, 0.95,0.68},
	},
	zap = {
		{0.04,0.4, 0.29,0.56, 0.39,0.25, 0.56,0.64, 0.72,0.36, 0.96,0.56},
		{0.09,0.25, 0.28,0.12, 0.55,0.1}, {0.45,0.9, 0.72,0.88, 0.91,0.75},
	},
	spear = {
		{0.08,0.9, 0.37,0.39, 0.65,0.18, 0.93,0.07, 0.82,0.36, 0.61,0.63, c=true},
		{0.08,0.9, 0.69,0.31}, {0.12,0.5, 0.28,0.22}, {0.5,0.87, 0.79,0.72},
	},
	sweep = {
		{0.09,0.67, 0.15,0.43, 0.3,0.26, 0.5,0.19, 0.68,0.24, 0.82,0.39, 0.91,0.63},
		{0.23,0.74, 0.36,0.53, 0.52,0.47, 0.71,0.54}, {0.7,0.64, 0.93,0.72, 0.97,0.47},
	},
	star = {{0.5,0.03, 0.61,0.36, 0.94,0.5, 0.61,0.64, 0.5,0.97, 0.39,0.64, 0.06,0.5, 0.39,0.36, c=true}},
}
local gear = {c=true}
for i = 0, 31 do
	local angle = math.pi*(i + 0.5)/16
	local radius = if i%4 < 2 then 0.44 else 0.34
	table.insert(gear, 0.5 + radius*math.cos(angle))
	table.insert(gear, 0.5 + radius*math.sin(angle))
end
table.insert(glyphs.sliders,gear)
Heraldry.glyphs = glyphs

function Heraldry.metal(target)
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 90
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255,249,214)),
		ColorSequenceKeypoint.new(0.08, Color3.fromRGB(245,209,143)),
		ColorSequenceKeypoint.new(0.74, Color3.fromRGB(205,151,83)),
		ColorSequenceKeypoint.new(0.95, Color3.fromRGB(176,119,66)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(111,65,46)),
	})
	gradient.Parent = target
	return gradient
end

function Heraldry.rim(target, radius)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.6
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.new(1,1,1)
	Heraldry.metal(stroke)
	stroke.Parent = target
	local inner = Instance.new("Frame")
	inner.Name = "InnerBead"
	inner.BackgroundTransparency = 1
	inner.Size = UDim2.new(1,-8,1,-8)
	inner.Position = UDim2.fromOffset(4,4)
	inner.ZIndex = target.ZIndex
	local curve = Instance.new("UICorner")
	curve.CornerRadius = UDim.new(0, math.max(0,radius-4))
	curve.Parent = inner
	local edge = Instance.new("UIStroke")
	edge.Color = Heraldry.gold
	edge.Transparency = 0.63
	edge.Parent = inner
	inner.Parent = target
	return stroke
end

function Heraldry.rule(parent, x, y, width)
	for _,side in {-1,1} do
		local line = Instance.new("Frame")
		line.Name = "Fillet"
		line.BorderSizePixel = 0
		line.Size = UDim2.fromOffset(width/2-12,1)
		line.Position = UDim2.fromOffset(x + (if side < 0 then -width/2 else 12),y)
		line.BackgroundColor3 = Heraldry.gold
		local fade = Instance.new("UIGradient")
		fade.Rotation = if side < 0 then 0 else 180
		fade.Transparency = NumberSequence.new(1,0.1)
		fade.Parent = line
		line.Parent = parent
	end
	local inlay = Instance.new("Frame")
	inlay.Name = "Lozenge"
	inlay.AnchorPoint = Vector2.new(0.5,0.5)
	inlay.Position = UDim2.fromOffset(x,y)
	inlay.Size = UDim2.fromOffset(8,8)
	inlay.Rotation = 45
	inlay.BackgroundColor3 = Heraldry.gold
	inlay.BorderSizePixel = 0
	inlay.Parent = parent
end

return Heraldry

