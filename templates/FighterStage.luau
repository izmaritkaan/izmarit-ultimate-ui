-- FighterStage. Native GUI print layers and a local, non-interactive character portrait.
local Stage = {}
local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local center = Vector2.new(0.5,0.5)
local ink = Color3.fromRGB(24,20,23)
local paper = Color3.fromRGB(255,235,189)
local vermilion = Color3.fromRGB(238,65,38)
local yellow = Color3.fromRGB(255,187,50)

local function panel(parent, name, pos, size, tint, angle)
	local f = Instance.new("Frame")
	f.Name = name
	f.BackgroundColor3 = tint
	f.BorderSizePixel = 0
	f.AnchorPoint = center
	f.Position = pos
	f.Size = size
	f.Rotation = angle or 0
	f.Parent = parent
	return f
end

local function ramp(parent, angle, a, b)
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(a,b)
	grad.Rotation=angle
	grad.Parent=parent
	return grad
end

-- Pose a private copy by evaluating the project's own R6 keyframe against its joints.
local function pose(model, clips, name, time)
	local clip = clips and clips:FindFirstChild(name)
	local closest, distance = nil, math.huge
	if clip then
		for _,frame in clip:GetChildren() do
			if frame:IsA("Keyframe") and math.abs(frame.Time-time)<distance then
				closest, distance = frame, math.abs(frame.Time-time)
			end
		end
	end
	local transforms = {}
	if closest then
		for _, p in closest:GetDescendants() do
			if p:IsA("Pose") then transforms[p.Name]=p.CFrame end
		end
	end
	local joints = {}
	for _,o in model:GetDescendants() do
		if o:IsA("BasePart") then
			o.Anchored=true
			o.LocalTransparencyModifier=0
			o.CanCollide=false
		elseif o:IsA("JointInstance") and o.Part0 and o.Part1 then
			table.insert(joints,{o.Part0,o.Part1,o.C0,o.C1,o:IsA("Motor6D")})
		elseif (o:IsA("AnimationConstraint") or o:IsA("RigidConstraint")) and o.Attachment0 and o.Attachment1 then
			local a,b=o.Attachment0,o.Attachment1
			table.insert(joints,{a.Parent,b.Parent,a.CFrame,b.CFrame,o:IsA("AnimationConstraint")})
		end
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	root.CFrame=CFrame.identity
	local done = {[root]=true}
	for _=1,12 do
		local changed=false
		for _,j in joints do
			local a,b,c0,c1,poseable=table.unpack(j)
			local transform = if poseable then transforms[b.Name] or CFrame.identity else CFrame.identity
			-- A neutral guard for places that have no uploaded animation clips.
			if not closest and poseable then
				local side=if b.Name:find("Right") then 1 else -1
				local lead=if name=="Rift_Kor2" or name=="Rift_Vex3" then 1 else -1
				if b.Name:find("UpperArm") or b.Name:find(" Arm") then
					local a=if lead==side then 0.92 else 0.43
					local basis=c0.Rotation
					transform=basis:Inverse()*CFrame.Angles(a,0,side*0.24)*basis
				elseif b.Name:find("LowerArm") then
					transform=CFrame.Angles(1.12,0,0)
				elseif b.Name=="Head" then
					transform=CFrame.Angles(0,-0.13*lead,0)
				end
			end
			local relative = c0 * transform * c1:Inverse()
			if done[a] and not done[b] then
				b.CFrame=a.CFrame * relative
				done[b]=true
				changed=true
			elseif done[b] and not done[a] then
				a.CFrame=b.CFrame * relative:Inverse()
				done[a]=true
				changed=true
			end
		end
		if not changed then break end
	end
end

function Stage.mount(screen, clips)
	local player = Players.LocalPlayer
	local scene = panel(screen,"Print",UDim2.fromScale(0.5,0.5),UDim2.fromScale(1,1),ink)
	scene.ClipsDescendants=true
	local field = panel(scene,"Field",UDim2.fromScale(0.82,0.5),UDim2.fromScale(0.87,1.8),Color3.new(1,1,1),13)
	local gradient = ramp(field,86,yellow,vermilion)
	local sun = panel(scene,"Sun",UDim2.fromScale(0.705,0.44),UDim2.fromScale(0.81,0.81),paper)
	local ratio = Instance.new("UIAspectRatioConstraint")
	ratio.AspectRatio=1
	ratio.DominantAxis=Enum.DominantAxis.Height
	ratio.AspectType=Enum.AspectType.ScaleWithParentSize
	ratio.Parent=sun
	Instance.new("UICorner",sun).CornerRadius=UDim.new(0.5,0)
	local rng = Random.new(176)
	local streaks={}
	for i=1,28 do
		local edge=if i%2==0 then 1 else 0.533
		local y=rng:NextNumber(-0.05,1.08)
		local length=rng:NextNumber(0.045,0.195)
		local h=if i%4==0 then rng:NextInteger(6,15) else rng:NextInteger(1,4)
		local x=edge + (0.5-y)*0.13
		local mark=panel(scene,"DryBrush",UDim2.fromScale(x,y),UDim2.new(length,0,0,h),
			if i%5==0 then paper else ink,-18)
		local g=Instance.new("UIGradient")
		g.Transparency=NumberSequence.new(0,1)
		g.Rotation=if edge==1 then 180 else 0
		g.Parent=mark
		if i%3==0 then table.insert(streaks,{mark,x,y}) end
	end
	for i=1,3 do
		panel(scene,"Cut",UDim2.fromScale(0.364+i*0.013,0.5),UDim2.new(0,if i==1 then 13 else 3,1.8,0),if i==2 then yellow else ink,13)
	end
	-- A small patch of halftone in the printed corner, away from the face.
	for y=0,7 do
		for x=0,9-y do
			local d=(10-x-y)*0.8
			local dot=panel(scene,"Ink",UDim2.new(1,-7-x*14,0,8+y*14),UDim2.fromOffset(d,d),ink)
			dot.BackgroundTransparency=0.48
			Instance.new("UICorner",dot).CornerRadius=UDim.new(0.5,0)
		end
	end
	local view=Instance.new("ViewportFrame")
	sun.ZIndex=2
	view.ZIndex=3
	view.Name="Fighter"
	view.BackgroundTransparency=1
	view.AnchorPoint=center
	view.Ambient=Color3.fromRGB(147,129,135)
	view.LightColor=Color3.fromRGB(217,193,151)
	view.LightDirection=Vector3.new(-0.4,-0.5,0.85)
	view.Parent=scene
	local cam=Instance.new("Camera")
	cam.FieldOfView=30
	cam.Parent=view
	view.CurrentCamera=cam
	local model
	local current=1
	local moves={{"Rift_Kor2",0.34,0.18},{"Rift_Seren3",0.34,0.18},{"Rift_Vex3",0.22,-0.32},{"Rift_Tala2",0.22,-0.32}}
	local yaw=0.18
	local palettes={
		{Color3.fromRGB(255,169,69),Color3.fromRGB(205,53,44)},
		{Color3.fromRGB(119,219,250),Color3.fromRGB(45,79,176)},
		{Color3.fromRGB(226,142,234),Color3.fromRGB(96,48,156)},
		{Color3.fromRGB(162,246,213),Color3.fromRGB(17,132,151)},
	}
	local focus=Vector3.new(0,0.65,0)
	local function updatePose()
		if not model then return end
		local move=moves[current] or moves[1]
		pose(model,clips,move[1],move[2])
		local head=model:FindFirstChild("Head")
		if head then
			focus=head.Position-Vector3.new(0,1.00,0)
			local look=head.CFrame.LookVector
			yaw=math.atan2(-look.X,-look.Z)+move[3]
		end
	end
	local function rebuild()
		local char=player.Character
		if not char or not char:FindFirstChild("Head") or not char:FindFirstChild("HumanoidRootPart") then return end
		local saved=char.Archivable
		char.Archivable=true
		local copy=char:Clone()
		char.Archivable=saved
		if not copy then return end
		for _,o in copy:GetDescendants() do
			if o:IsA("LuaSourceContainer") or o:IsA("Tool") or o:IsA("BillboardGui") or o:IsA("ParticleEmitter")
				or o:IsA("Beam") or o:IsA("Trail") or o:IsA("Sound") or o:IsA("Highlight") or o:IsA("ForceField") then
				o:Destroy()
			end
		end
		if model then model:Destroy() end
		model=copy
		updatePose()
		model.Parent=view
	end
	local function size()
		local tall=scene.AbsoluteSize.X < scene.AbsoluteSize.Y*1.15
		view.Size=if tall then UDim2.fromScale(1.25,0.53) else UDim2.fromScale(0.84,1.24)
		view.Position=if tall then UDim2.fromScale(0.59,0.31) else UDim2.fromScale(0.707,0.60)
		sun.Position=if tall then UDim2.fromScale(0.72,0.28) else UDim2.fromScale(0.709,0.44)
		sun.Size=if tall then UDim2.fromScale(0.4,0.4) else UDim2.fromScale(0.8,0.8)
	end
	size()
	scene:GetPropertyChangedSignal("AbsoluteSize"):Connect(size)
	local connections={}
	local function connect(signal,fn) table.insert(connections,signal:Connect(fn)) end
	local alive=true
	local function delayed()
		task.delay(0.35,function() if alive then rebuild() end end)
	end
	-- Appearance can finish streaming after both character events have fired.
	local function awaitRig(char)
		task.spawn(function()
			local root=char:WaitForChild("HumanoidRootPart",12)
			local head=char:WaitForChild("Head",12)
			if alive and root and head and player.Character==char then rebuild() end
		end)
	end
	connect(player.CharacterAdded,awaitRig)
	if player.Character then awaitRig(player.Character) end
	connect(player.CharacterAppearanceLoaded,delayed)
	connect(screen:GetPropertyChangedSignal("Enabled"),function()
		if screen.Enabled then rebuild() end
	end)
	local clock, kick=0,0
	local function step(dt)
		if not screen.Enabled or not scene.Visible then return end
		if GuiService.ReducedMotionEnabled then kick=0 else clock+=dt end
		kick=math.max(0,kick-dt*3)
		local angle=yaw+math.sin(clock*0.63)*0.055
		local distance=9.65+0.16*math.sin(clock*0.96)+kick*0.43
		cam.CFrame=CFrame.lookAt(focus+Vector3.new(-math.sin(angle)*distance,0.03,-math.cos(angle)*distance),focus)*CFrame.Angles(0,0,math.rad(-6))
		for i,data in streaks do
			local offset=math.sin(clock*0.85+i)*0.018
			data[1].Position=UDim2.fromScale(data[2]+offset,data[3]-offset*0.5)
		end
	end
	connect(RunService.RenderStepped,step)
	scene.Destroying:Connect(function()
		alive=false
		for _,connection in connections do connection:Disconnect() end
	end)
	return function(index,tint)
		current=index or 1
		updatePose()
		local pair=palettes[current] or palettes[1]
		gradient.Color=if tint then ColorSequence.new(pair[1]:Lerp(tint,0.16),pair[2]) else ColorSequence.new(yellow,vermilion)
		if not GuiService.ReducedMotionEnabled then kick=1 end
	end
end
return Stage
