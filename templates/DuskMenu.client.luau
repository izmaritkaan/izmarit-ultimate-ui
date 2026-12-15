-- LocalScript under a ScreenGui in StarterGui. Children: DuskVista and Heraldry.
-- Change these strings or set Title and Subtitle on the ScreenGui.
local screen = script.Parent
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local theme = require(script:WaitForChild("Heraldry"))
local landscape = require(script:WaitForChild("DuskVista")).mount(screen)
local ink = Color3.fromRGB(24,20,26)
local center = Vector2.new(0.5,0.5)
local function place(class, parent, position, size)
	local item = Instance.new(class)
	item.Position = position
	item.Size = size
	item.BackgroundTransparency = 1
	item.BorderSizePixel = 0
	item.Parent = parent
	return item
end

local function glyph(parent, name, point, side, color)
	local holder = place("Frame",parent,point,UDim2.fromOffset(side,side))
	holder.AnchorPoint = center
	for _, shape in theme.glyphs[name] do
		local path = Instance.new("Path2D")
		path.Color3 = color
		path.Thickness = 2.4
		local points = {}
		for i = 1,#shape-1,2 do
			table.insert(points,Path2DControlPoint.new(UDim2.fromScale(shape[i],shape[i+1])))
		end
		path:SetControlPoints(points)
		path.Closed = shape.c == true
		path.Parent = holder
	end
end

local shade = place("Frame",screen,UDim2.new(),UDim2.fromScale(1,1))
shade.BackgroundColor3 = ink
shade.BackgroundTransparency = 0
local mask = Instance.new("UIGradient")
mask.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0,0.04), NumberSequenceKeypoint.new(0.3,0.2),
	NumberSequenceKeypoint.new(0.65,1), NumberSequenceKeypoint.new(1,0.9),
})
mask.Parent = shade
local panel = place("Frame",screen,UDim2.fromScale(0,0.5),UDim2.fromOffset(480,660))
panel.AnchorPoint = Vector2.new(0,0.5)
local scale = Instance.new("UIScale")
scale.Parent = panel
local function resize()
	local viewport = screen.AbsoluteSize
	scale.Scale = math.min(viewport.X/490,viewport.Y/675,1.65)
	mask.Offset = if viewport.Y > viewport.X then Vector2.new(0.42,0) else Vector2.zero
end
resize()
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
glyph(panel,"crest",UDim2.fromOffset(240,65),52,theme.gold)
local function heading(title,y,size,color)
	local label = place("TextLabel",panel,UDim2.fromOffset(26,y),UDim2.fromOffset(428,size+18))
	label.Text = title
	label.TextColor3 = color
	label.FontFace = Font.new(Font.fromEnum(Enum.Font.Merriweather).Family,Enum.FontWeight.Bold)
	label.TextScaled = true
	local limit = Instance.new("UITextSizeConstraint")
	limit.MaxTextSize = size
	limit.Parent = label
end
heading(screen:GetAttribute("Title") or "DUSK",96,76,theme.parchment)
heading(screen:GetAttribute("Subtitle") or "VALLEY",183,46,theme.gold)
theme.rule(panel,240,265,368)
local commands = place("Frame",panel,UDim2.fromOffset(48,304),UDim2.fromOffset(390,306))
local gallery = place("Frame",panel,commands.Position,commands.Size)
gallery.Visible = false
local selected
local function command(parent, y, title, symbol, action)
	local button = place("TextButton",parent,UDim2.fromOffset(0,y),UDim2.fromOffset(385,68))
	button.Name = symbol
	button.Text = ""
	button.AutoButtonColor = false
	local ribbon = place("Frame",button,UDim2.fromOffset(26,7),UDim2.fromOffset(0,54))
	ribbon.BackgroundTransparency = 0
	ribbon.BackgroundColor3 = Color3.new(1,1,1)
	theme.metal(ribbon)
	local seal = place("Frame",button,UDim2.fromOffset(0,4),UDim2.fromOffset(60,60))
	seal.BackgroundColor3 = theme.umber
	seal.BackgroundTransparency = 0
	local edge = Instance.new("UICorner")
	edge.CornerRadius = UDim.new(0.5,0)
	edge.Parent = seal
	theme.rim(seal,30)
	glyph(seal,symbol,UDim2.fromScale(0.5,0.5),32,theme.parchment)
	local label = place("TextLabel",button,UDim2.fromOffset(85,0),UDim2.fromOffset(290,68))
	label.Text = title
	label.TextColor3 = theme.parchment
	label.Font = Enum.Font.BuilderSansBold
	label.TextSize = 25
	label.TextXAlignment = Enum.TextXAlignment.Left
	local function paint(on)
		local duration = if GuiService.ReducedMotionEnabled then 0 else 0.18
		TweenService:Create(ribbon,TweenInfo.new(duration),{Size=UDim2.fromOffset(if on then 346 else 0,54)}):Play()
		label.TextColor3 = if on then ink else theme.parchment
	end
	local function focus()
		if selected then selected(false) end
		selected = paint
		paint(true)
	end
	button.MouseEnter:Connect(focus)
	button.SelectionGained:Connect(focus)
	button.Activated:Connect(function()
		focus()
		action()
	end)
	return button,focus
end
local function focusPad(button)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = button
	end
end
local play, selectPlay = command(commands,0,"PLAY","play",function()
	GuiService.SelectedObject = nil
	screen.Enabled = false
end)
local back, selectBack = command(gallery,204,"BACK","play",function()
	gallery.Visible, commands.Visible = false, true
	selectPlay()
	focusPad(play)
end)
command(commands,82,"ICONS","swords",function()
	gallery.Visible, commands.Visible = true, false
	selectBack()
	focusPad(back)
end)
local motion
motion = command(commands,164,"PAUSE MOTION","sliders",function()
	local paused = not landscape:GetAttribute("Paused")
	landscape:SetAttribute("Paused",paused)
	motion.TextLabel.Text = if paused then "RESUME MOTION" else "PAUSE MOTION"
end)
for i,key in {"crest","swords","sliders","star","dash","up","slam","orb","zap","spear","sweep","play"} do
	local x = (i-1)%4
	local y = math.floor((i-1)/4)
	glyph(gallery,key,UDim2.fromOffset(45+92*x,26+65*y),40,theme.gold)
end
selectPlay()
if screen.Enabled then focusPad(play) end
screen:GetPropertyChangedSignal("Enabled"):Connect(function()
	if screen.Enabled then
		gallery.Visible,commands.Visible = false,true
		selectPlay()
		focusPad(play)
	end
end)

