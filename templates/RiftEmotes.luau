-- Local previews only. No purchases, saved ownership or game character changes.
local Icons=require(script.Parent:WaitForChild("RiftIcons"))
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local GS=game:GetService("GuiService")
local rgb=Color3.fromHex
local px=UDim2.fromOffset
local E={}
local motion=require(script.Parent:WaitForChild('RiftMotion'))
E.items={
	{"Wave","Wave to the crowd.","FFD697","9B461E","Hey there!",250},
	{"Victory","Strike a winning pose.","BFDDF7","244568","Good game!",250},
	{"Groove","Dance between rounds.","DBB5EF","603953","Let's go!",500},
	{"Bow","Show a little respect.","A3DFD2","19585C","Well played!",250},
	{"Shrug","Play it cool.","F3C4AF","722D44","Who knows?",300},
	{"Cheer","Cheer on your team.","FCE38D","885018","Nice one!",500},
}
local function area(parent,id,x,y,w,h,tint)
	local f=Instance.new("Frame")
	f.Name=id f.Size=px(w,h) f.Position=px(x,y)
	f.BorderSizePixel=0 f.BackgroundColor3=tint or Color3.new(1,1,1)
	f.BackgroundTransparency=if tint then 0 else 1
	f.Parent=parent return f
end
-- Oversized comic panels. The drawing changes with the expression, not just the tint.
function E.draw(card,index)
	local item=E.items[index]
	local tone,ink=rgb(item[3]),rgb(item[4])
	local base=area(card,"Print",0,0,728,153,tone)
	base.ClipsDescendants=true
	local wash=Instance.new("UIGradient",base)
	wash.Transparency=NumberSequence.new(0.89,0.17)
	local art=area(base,"Expression",277,-52,357,282)
	art.Rotation=({-12,8,-10,11,-6,2})[index]
	art.Position=px(({245,284,263,269,265,286})[index],({-50,-55,-62,-31,-51,-53})[index])
	local function pen(t,w,a) Icons.path(art,t,ink,w or 3,a or 0.40) end
	for i=1,9 do
		local y=8+i*1.05
		pen({-6+i%3,y,8-i*0.45,y-1.45},if i%3==0 then 4 else 1.3,0.73)
		pen({21,y-2,33,y-5+i*0.33},if i%4==0 then 6 else 1.8,0.61)
	end
	-- Fringe, brows, cheek hatching and the bridge of the nose.
	pen({1,8,6,3,3,12,8,6,7,10,11,4,10,9,15,3,13,9,17,6,15,10,20,5,20,10,23,7},4)
	pen({2,10,4,17,8,21,12,23,16,21,21,15,22,9},3)
	pen({5,8,3,16,7,6},2)
	pen({19,7,22,14,21,5},3)
	pen({12,12,11.4,14,12,14.3},2)
	for side=0,1 do
		local function mirror(path,w,a)
			if side==1 then for j=1,#path,2 do path[j]=24-path[j] end end
			pen(path,w,a)
		end
		local shy=index==4 or index==1 or (index==2 and side==1)
		local raised=index==5 and side==0
		mirror({5,if raised then 8 else 9,7,if raised then 7 else 9,10,if index==6 then 10.6 else 9.6},4)
		if shy then
			mirror(if index==4 then {5,11,7,12,9.8,11.2} else {5,12,7.5,10.5,10,12},5)
		elseif index==3 then
			mirror({3.7,10,11.8,10,10.6,13,9,14,6,13.7,3.7,10},4)
			for k=1,4 do mirror({5+k*0.85,10.5,6.5+k*0.8,13},6,0.23) end
		else
			mirror({4.8,10.4,6.5,10.2,9,10.7,10.5,11.6},5,0.25)
			mirror({5,10.5,6.6,13.3,9.2,13.3,10.5,11.6},2)
			mirror({8,11,8,12.6},10,0.19)
			mirror({8.25,11.3,8.6,11.4},2,0.05)
		end
		for j=0,3 do mirror({5+j*0.55,14,5.45+j*0.55,13.3},1.5) end
	end
	if index==5 then pen({10,16,12,15.6,14,16},3)
	elseif index==4 then pen({10,15.6,12,16,14,15.6},3)
	else pen({8,15,12,15.9,16,14.7,14,17.2,12,18,10,17.6,8,15},3) end
	if index==1 then
		pen({18,9,18,7,20,7,22,9,22,6,24,5,25,7,25,5,27,4,28,6,30,5,31,7,30,13},3.3)
		pen({19,6,18,3,19,1},3)
	elseif index==2 then
		pen({3,16,2,11,1,7,2,6,4,10,5,11,6,6,7,5,8,6,7,13,8,14,7,18},4)
	elseif index==3 then
		pen({19,12,19,6,25,4,25,10},5)
		pen({17,12,18.5,12},9) pen({23,10,24.5,10},9)
	elseif index==4 then
		pen({7,6,8,4,12,3,17,4,19,7},5)
		pen({1,2,0,6,1,9,2,10},4)
	elseif index==5 then
		pen({21,8,22,6,25,6,26,8,25,10,23,11,23,12},5)
		pen({23,13,23,13.3},6)
	else
		pen({7,6,6,2,9,4,12,1,15,4,19,2,18,6},5)
		pen({9,15,12,17.6,15,15},6)
	end
	for i=1,6 do
		local dot=area(base,"Screen",624+i*9,11+(i%2)*5,7-i*0.6,7-i*0.6,ink)
		dot.Rotation=45 dot.BackgroundTransparency=0.5
	end
	local fade=area(base,"Paper",0,0,490,153,rgb("FFFEF7"))
	Instance.new("UIGradient",fade).Transparency=NumberSequence.new({
		NumberSequenceKeypoint.new(0,0.12),NumberSequenceKeypoint.new(0.56,0.23),NumberSequenceKeypoint.new(1,1)})
end

-- Evaluate joint frames on the anchored viewport copy. Works with Motor6D and the newer avatar constraints.
function E.portrait(host,prefs)
	local char=Players.LocalPlayer and Players.LocalPlayer.Character
	if not char or not char:FindFirstChild("Head") then return end
	local saved=char.Archivable
	char.Archivable=true
	local model=char:Clone()
	char.Archivable=saved
	if not model then return end
	local root=model:FindFirstChild("HumanoidRootPart")
	if not root or not model:FindFirstChild("Head") then model:Destroy() return end
	local joints={}
	for _,o in model:GetDescendants() do
		if o:IsA("LuaSourceContainer") or o:IsA("LayerCollector") or o:IsA("Tool") or o:IsA("Sound")
			or o:IsA("ParticleEmitter") or o:IsA("Beam") or o:IsA("Trail") or o:IsA("Highlight") or o:IsA("ForceField") then
			o:Destroy()
		elseif o:IsA("BasePart") then
			o.Anchored=true o.CanCollide=false o.LocalTransparencyModifier=0
		elseif o:IsA("JointInstance") and o.Part0 and o.Part1 then
			table.insert(joints,{o.Part0,o.Part1,o.C0,o.C1:Inverse()})
		elseif (o:IsA("AnimationConstraint") or o:IsA("RigidConstraint")) and o.Attachment0 and o.Attachment1 then
			local a,b=o.Attachment0,o.Attachment1
			table.insert(joints,{a.Parent,b.Parent,a.CFrame,b.CFrame:Inverse()})
		end
	end
	local sorted,done={},{[root]=true}
	for pass=1,14 do
		local n=#sorted
		for _,j in joints do
			local a,b=j[1],j[2]
			if done[a] and not done[b] then table.insert(sorted,j) done[b]=true
			elseif done[b] and not done[a] then
				table.insert(sorted,{b,a,j[4]:Inverse(),j[3]:Inverse()}) done[a]=true
			end
		end
		if n==#sorted then break end
	end
	local view=Instance.new("ViewportFrame")
	view.Name="Portrait" view.Size=UDim2.fromScale(1,1) view.BackgroundTransparency=1
	view.Ambient=rgb("C6BFBB") view.LightColor=rgb("FFF2DC") view.LightDirection=Vector3.new(-0.5,-0.5,0.8)
	local cam=Instance.new("Camera")
	cam.FieldOfView=32 cam.Parent=view view.CurrentCamera=cam view.Parent=host
	model.Parent=view
	local function pose(i,t)
		local keys=motion[i]
		local frame=math.clamp(t*24,0,54)
		local k=2
		while k<#keys and keys[k][1]<frame do k+=1 end
		local a,b=keys[k-1],keys[k]
		local u=(frame-a[1])/(b[1]-a[1])
		u=u*u*(3-2*u)
		local function get(col) return a[col]+(b[col]-a[col])*u end
		local nod,lean,yaw=math.rad(get(6)),math.rad(get(7)),math.rad(get(8))
		root.CFrame=CFrame.new(0,get(9)/100,0)*CFrame.Angles(0,0.12+yaw,0)*CFrame.Angles(nod,0,lean)
		for _,j in sorted do
			local src,dest,c0,c1=table.unpack(j)
			local name=dest.Name
			local side=if name:find("Right") then 1 else -1
			local angle=CFrame.identity
			local offset=c0.Position
			if name:find("UpperArm") or name:find(" Arm") then
				local p=if side==1 then 2 else 4
				local roll=math.rad(get(p+1))
				local pitch=math.rad(get(p))
				angle=CFrame.Angles(pitch,0,side*roll)
				local half=dest.Size.X*0.5
				local reach=math.abs(math.cos(roll))+math.sin(roll)
				-- Preserve a narrow sleeve seam. R15 has tapered, shorter shoulder caps.
				local clearance=if name:find("UpperArm") then -half*(0.19+0.24*math.sin(roll))
					else -0.105+math.max(0,half*(reach-1))
				-- Shift from the inner shoulder seam to the center of the arm cross section.
				local pivot=Vector3.new(side*(src.Size.X*0.5+half+clearance),offset.Y,offset.Z)
				local rest=(c0*c1).Position
				offset=pivot+angle:VectorToWorldSpace(Vector3.new(0,rest.Y-offset.Y,rest.Z-offset.Z))
				dest.CFrame=src.CFrame*CFrame.new(offset)*angle*(c0*c1).Rotation
				continue
			elseif name:find("LowerArm") then
				angle=CFrame.Angles(math.rad(math.min(16,get(if side==1 then 3 else 5)*0.15)),0,0)
			elseif name=="Head" then
				angle=CFrame.Angles(nod*0.22,0,lean*0.55)
			end
			dest.CFrame=src.CFrame*CFrame.new(offset)*angle*c0.Rotation*c1
		end
	end
	pose(1,0)
	local focus=Vector3.new(0,model.Head.Position.Y-0.66,0)
	cam.CFrame=CFrame.lookAt(focus+Vector3.new(0,0.1,-12.25),focus)
	local anim
	local function stop()
		if anim then anim:Disconnect() anim=nil end
	end
	view.Destroying:Once(stop)
	return function(i)
		stop()
		if GS.ReducedMotionEnabled or prefs.still then pose(i,0.72) return end
		local t=0
		anim=Run.RenderStepped:Connect(function(dt)
			t+=dt
			if t>=2.25 or not host.Parent then
				stop()
				if host.Parent then pose(1,0) end
				return
			end
			pose(i,t)
		end)
	end
end
return E
