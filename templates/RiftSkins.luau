-- Rift surface collection. Client presentation only. No currency or entitlement logic.
local TS=game:GetService("TweenService")
local Gui=game:GetService("GuiService")
local Run=game:GetService("RunService")
local rgb=Color3.fromHex
local M={}
-- Accent, paper, dark cloth, horizon, shadow, outer seam, sun, material.
local function theme(title,material,accent,paper,base,sky,low,edge,sun,sign)
	return {title=title,material=material,accent=rgb(accent),paper=rgb(paper),
		base=rgb(base),sky=rgb(sky),low=rgb(low),edge=rgb(edge),sun=rgb(sun),sign=sign}
end
M.list={
	theme("Sunbreak","Printed ink","FFC449","FFF6E1","19151A","FFA332","CF4024","E94A2A","FFEDC4","Kor"),
	theme("Glacier","Frosted steel","92E3FF","EEFCFF","0F1D2C","71CEE5","24498B","399CC3","D5F7FF","Tala"),
	theme("Oxblood","Stitched leather","F2C18C","FFE8CE","301918","DC8052","701F31","AF453B","FFD2A8","Vex"),
	theme("Moonveil","Iridescent silk","E6BCFF","FCF3FF","21182F","BD7CDB","342574","9862BF","FFE4F2","Seren"),
}
local function plate(parent,name,pos,size,tone,angle,alpha,z)
	local f=Instance.new("Frame")
	f.Name=name
	f.BorderSizePixel=0
	f.AnchorPoint=Vector2.new(0.5,0.5)
	f.Position=pos
	f.Size=size
	f.Rotation=angle or 0
	f.BackgroundColor3=tone
	f.BackgroundTransparency=alpha or 0
	f.ZIndex=z or 1
	f.Parent=parent
	return f
end
local function fade(parent,angle,l,r)
	local g=Instance.new("UIGradient")
	g.Rotation=angle
	g.Transparency=NumberSequence.new(l,r)
	g.Parent=parent
	return g
end
local function change(o,d,values)
	if Gui.ReducedMotionEnabled then d=0 end
	TS:Create(o,TweenInfo.new(d,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),values):Play()
end
local near=UDim2.fromScale
local px=UDim2.fromOffset
function M.decorate(menu)
	local scene=menu.Print
	local sun=scene.Sun
	local field=scene.Field
	local tinted,drift,cuts={},{},{}
	local white=Color3.new(1,1,1)
	local function tint(f,role)
		tinted[f]=role
		return f
	end
	-- Two broad, raked lighting planes follow the same cut as the illustrated stage.
	for i=1,3 do
		local f=plate(scene,"PaperFold",near(0.025+i*0.079,0.5),near(0.135,1.9),white,13,0.955,1)
		tint(f,"accent")
		fade(f,0,1,0)
	end
	-- The boundary belongs to the background. Never draw over navigation.
	for _,v in scene:GetChildren() do
		if v.Name=="Cut" then table.insert(cuts,v) end
	end
	local grain=plate(scene,"Registration",near(0.025,0.08),px(0,0),white,0,1)
	for j=0,9 do
		for i=0,9-j do
			local r=(10-i-j)*0.48
			local f=plate(grain,"Ink",px(i*12,j*12),px(r,r),white,45,0.83)
			tint(f,"accent")
		end
	end
	local halo=Instance.new("UIStroke")
	halo.Thickness=1.6 halo.Transparency=0.38 halo.Parent=sun
	local orbit=plate(sun,"Orbit",near(0.5,0.5),near(1.06,1.06),white,0,1)
	local rounding=Instance.new("UICorner")
	rounding.CornerRadius=UDim.new(0.5,0) rounding.Parent=orbit
	local rim=Instance.new("UIStroke")
	rim.Thickness=1.3 rim.Transparency=0.47 rim.Parent=orbit
	for i=1,4 do
		local theta=i*math.pi/2
		tint(plate(orbit,"Star",near(0.5+0.5*math.cos(theta),0.5+0.5*math.sin(theta)),px(7,7),white,45,0.15),"paper")
	end
	for i=1,9 do
		local y=(i*0.381)%1
		local f=plate(scene,"Speed",near(0.5,y),UDim2.new(i%3==0 and 0.093 or 0.047,0,0,i%2+1),white,-18,0.18)
		tint(f,"paper")
		fade(f,0,1,0)
		table.insert(drift,{f,y})
	end
	local runes={}
	for i=1,3 do
		local slash=plate(scene,"Spark",near(0.364+0.013*i,0.5),px(if i==2 then 3 else 2,if i==2 then 96 else 57),white,0,1)
		slash.Parent=cuts[i]
		slash.Rotation=0
		slash.Position=near(0.5,0.5)
		tint(slash,"paper")
		fade(slash,90,1,0)
		table.insert(runes,slash)
	end
	-- Reuse the same wave and streaks for every navigation event.
	local ring=plate(sun,"FocusEcho",near(0.5,0.5),near(1,1),white,0,1)
	Instance.new("UICorner",ring).CornerRadius=UDim.new(0.5,0)
	local border=Instance.new("UIStroke",ring)
	border.Thickness=2.5
	border.Transparency=1
	local ticks={}
	for i=1,5 do
		local mark=plate(sun,"LightCut",near(0.5,0.5),px(0,3),white,-20,1)
		fade(mark,0,1,0)
		ticks[i]=mark
	end
	local function pulse(t)
		if not menu.Enabled or not scene.Visible or Gui.ReducedMotionEnabled then return end
		ring.Size=near(0.98,0.98)
		border.Transparency=0.24
		border.Color=t.paper
		change(ring,0.62,{Size=near(1.29,1.29)})
		TS:Create(border,TweenInfo.new(0.55,Enum.EasingStyle.Sine),{Transparency=1}):Play()
		for i,mark in ticks do
			local a=math.rad(({158,172,211,311,337})[i])
			local function radial(d) return near(0.5+d*math.cos(a),0.5+d*math.sin(a)) end
			mark.Rotation=math.deg(a)
			mark.Position=radial(0.46)
			mark.Size=px(38+i*10,if i%2==0 then 2 else 5)
			mark.BackgroundColor3=t.paper
			mark.BackgroundTransparency=0.14
			change(mark,0.42+i*0.036,{Position=radial(0.68+i*0.014),Size=px(4,1),BackgroundTransparency=1})
		end
	end
	local clock=0
	local con=Run.RenderStepped:Connect(function(dt)
		if not menu.Enabled or not scene.Visible or Gui.ReducedMotionEnabled then return end
		clock+=dt
		orbit.Rotation=(clock*2.1)%360
		for i,slash in runes do
			local p=(clock*0.29+i*0.05)%1
			slash.Position=near(0.5,0.13+0.75*p)
			slash.BackgroundTransparency=0.22+0.78*math.abs(2*p-1)^3
		end
		for i,item in drift do
			local a=(clock*(0.14+i%3*0.026)+item[2])%1
			local x=0.50+0.55*a
			item[1].Position=near(x,(0.21+i*0.267)%1-0.16*a)
			item[1].BackgroundTransparency=1-0.55*math.sin(a*math.pi)
		end
	end)
	menu.Destroying:Once(function() con:Disconnect() end)
	return function(t,art)
		change(scene,0.25,{BackgroundColor3=t.base})
		change(sun,0.3,{BackgroundColor3=t.sun})
		halo.Color=t.paper rim.Color=t.paper
		for f,key in tinted do f.BackgroundColor3=t[key] end
		for i,cut in cuts do cut.BackgroundColor3=if i==2 then t.accent else t.base end
		if art then field.UIGradient.Color=ColorSequence.new(t.sky,t.low) end
	end,pulse
end

-- Confirm an equipped material without moving its hit rectangle.
function M.stamp(check)
	if Gui.ReducedMotionEnabled then return end
	local scale=check:FindFirstChildOfClass("UIScale") or Instance.new("UIScale",check)
	scale.Scale=1.55
	check.Rotation=24
	change(check,0.28,{Rotation=45})
	TS:Create(scale,TweenInfo.new(0.32,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
end

-- A taper drawn inside the button. This never changes its input rectangle.
function M.banner(button,w,h)
	local rail=plate(button,"Banner",near(0,0),px(w,h),Color3.new(),0,1)
	rail.AnchorPoint=Vector2.zero
	local body=plate(rail,"Pigment",px((w-22)/2,h/2),px(w-22,h),Color3.new())
	local tip={}
	for i=0,31 do
		local d=22*(1-i/32)
		local strip=plate(rail,"Edge",px(w-23+d/2,h*(i+0.5)/32),px(d+2,h/32+0.8),Color3.new())
		table.insert(tip,strip)
	end
	local tab=plate(rail,"Slash",px(w-1,h/2),px(5,h-3),Color3.new(),17)
	local edge=plate(rail,"Trail",px(-9,h/2),px(4,h),Color3.new())
	local sheen=plate(body,"Polish",near(0.5,0.5),near(1,1),Color3.new(1,1,1),0,0.71)
	local g=Instance.new("UIGradient")
	g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.39,1),NumberSequenceKeypoint.new(0.5,0),NumberSequenceKeypoint.new(0.61,1),NumberSequenceKeypoint.new(1,1)})
	g.Rotation=17 g.Offset=Vector2.new(1,0) g.Parent=sheen
	local function select(t)
		body.BackgroundColor3=t.accent
		for _,strip in tip do strip.BackgroundColor3=t.accent end
		tab.BackgroundColor3=t.edge
		edge.BackgroundColor3=t.paper
		if not Gui.ReducedMotionEnabled then
			g.Offset=Vector2.new(-1,0)
			TS:Create(g,TweenInfo.new(0.48,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Offset=Vector2.new(1,0)}):Play()
		end
	end
	return rail,select
end

-- Material signatures repeated on each sample without loading outside textures.
function M.swatch(f,t)
	local substrate=plate(f,"Material",px(262,39),px(258,78),t.edge,0,0.36)
	fade(substrate,0,1,0.2)
	local function line(x,y,w,h,angle,a)
		return plate(f,"Pattern",px(x,y),px(w,h),t.accent,angle,a)
	end
	if t.sign=="Kor" then
		for i=0,8 do
			for j=0,3 do
				local d=2+i*0.6
				line(214+12*i-j*2,17+j*14,d,d,45,0.88-0.032*i)
			end
		end
		for i=0,2 do line(302+10*i,40,3+i*1.3,74,18,0.78-i*0.12) end
	elseif t.sign=="Tala" then
		for i=0,6 do
			local l=line(214+i*18,39,if i%2==0 then 16 else 2,73,28,0.36+i*0.046)
			fade(l,90,if i%2==0 then 0.04 else 1,if i%2==0 then 1 else 0.14)
		end
	elseif t.sign=="Vex" then
		for i=0,12 do
			for j=0,1 do line(234+i*11-j*6,9+j*60,7,1.5,-12,0.34) end
		end
		for i=0,5 do
			for j=-1,1,2 do line(232+i*14,39,1,52,j*28,0.73) end
		end
	else
		for i=0,5 do
			local x=plate(f,"Wave",px(245+i*11,39),px(58+i*2,58+i*2),t.paper,0,1)
			Instance.new("UICorner",x).CornerRadius=UDim.new(0.5,0)
			local st=Instance.new("UIStroke",x)
			st.Color=t.accent st.Thickness=1.3 st.Transparency=0.76-0.076*i
		end
	end
end
function M.dress(dock,t)
	local paper=dock.Ink
	paper.BackgroundColor3=t.base
	local texture=paper:FindFirstChild("Finish")
	if texture then texture:Destroy() end
	local finish=plate(paper,"Finish",near(0.5,0.5),near(1,1),t.edge,0,1)
	if t.sign=="Vex" then
		for j=1,2 do
			for i=0,37 do
				plate(finish,"Stitch",UDim2.new((i+0.5)/38,0,j-1,if j==1 then 4 else -4),px(7,1),t.accent,-9,0.43)
			end
		end
	elseif t.sign=="Tala" or t.sign=="Seren" then
		for i=1,7 do
			local f=plate(finish,"Weave",near(i/8,0.5),px(if t.sign=="Tala" then 15 else 7,86),t.accent,if t.sign=="Tala" then 16 else -15,0.85)
			fade(f,90,0.35,1)
		end
	end
	for _,o in dock.Health.Filigree:GetDescendants() do
		if o.Name=="Inlay" then o.BackgroundColor3=t.accent end
	end
end
return M
