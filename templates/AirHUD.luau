-- AirHUD | lightweight client-side skin. No remotes, downloads or gameplay logic.
local TS=game:GetService("TweenService")
local Gui=game:GetService("GuiService")
local px=UDim2.fromOffset
local rgb=Color3.fromHex
local ink=rgb("171519")
local paper=rgb("FFF9F0")
local title=Font.new(Font.fromEnum(Enum.Font.Oswald).Family,Enum.FontWeight.Bold,Enum.FontStyle.Italic)
local body=Font.fromEnum(Enum.Font.BuilderSansBold)
local function new(class,props,parent)
	local o=Instance.new(class)
	for k,v in props do o[k]=v end
	o.Parent=parent
	return o
end
local function frame(parent,name,x,y,w,h,color,alpha)
	return new("Frame",{Name=name,Position=px(x,y),Size=px(w,h),BorderSizePixel=0,
		BackgroundColor3=color or ink,BackgroundTransparency=alpha or 1},parent)
end
local function tween(o,d,props)
	TS:Create(o,TweenInfo.new(if Gui.ReducedMotionEnabled then 0 else d,Enum.EasingStyle.Quint),props):Play()
end
local function label(p,name,x,y,w,h,size,font)
	local l=new("TextLabel",{Name=name,BackgroundTransparency=1,Position=px(x,y),Size=px(w,h),
		Text="",TextScaled=true,FontFace=font,TextColor3=paper,ZIndex=7},p)
	new("UITextSizeConstraint",{MaxTextSize=size,MinTextSize=9},l)
	new("UIStroke",{Color=ink,Thickness=1.6,Transparency=0.09,LineJoinMode=Enum.LineJoinMode.Round},l)
	return l
end
-- Ink shapes are pairs of outside edges, in a 100 by 100 design square.
-- One connected path per brush stroke, cached in local coordinates.
local function turn(shape,a)
	local t={shape[1]}
	local c,s=math.cos(a),math.sin(a)
	for i=2,#shape,2 do
		local x,y=shape[i]-50,shape[i+1]-50
		table.insert(t,50+x*c-y*s)
		table.insert(t,50+x*s+y*c)
	end
	return t
end
local function facets(shape,n)
	local paths={}
	for i=0,n-1 do
		for _,part in shape do table.insert(paths,turn(part,i*math.pi*2/n)) end
	end
	return paths
end
local SKILL_ART={
	Kor={
		{ -- Ember Rush. A split fire trail behind a comet.
			{1,9,87,9,87, 25,54,55,69, 50,29,74,60, 68,23,84,45, 80,25,85,34, 85,29,85,29},
			{-1,11,62,11,62, 20,37,31,38, 46,14,46,14},
			{-1,34,90,34,90, 64,79,65,87, 87,62,87,62},
			{0,43,57,43,57, 62,35,68,47, 75,34,75,34},
		},
		{ -- Ash Hook. Rising hooked fist.
			{1,13,87,13,87, 40,64,62,75, 51,42,73,50, 48,26,72,31},
			{1,35,21,35,21, 45,13,42,28, 65,8,70,33, 79,18,79,26, 76,34,76,34},
			{0,47,47,47,47, 54,37,60,39, 64,29,64,29},
			{-1,10,66,10,66, 24,42,33,48, 30,28,30,28},
			{-1,46,94,46,94, 74,78,80,84, 91,47,91,47},
		},
		{ -- Fault Line
			{1,27,9,27,9, 47,28,60,15, 49,46,65,35, 51,61,51,61},
			{1,4,73,4,73, 27,57,34,71, 41,63,36,85, 51,71,51,71},
			{1,50,71,50,71, 64,57,60,91, 83,60,70,70, 96,78,96,78},
			{-1,12,24,12,24, 29,35,23,42, 37,53,37,53},
			{-1,68,51,68,51, 77,30,85,37, 93,17,93,17},
		},
		{ -- Crimson Ruin
			{1,47,3,47,3, 41,28,66,22, 29,54,70,44, 14,63,86,58, 23,81,77,81, 48,94,48,94},
			{1,14,37,14,37, 12,58,35,60, 24,80,24,80},
			{1,87,28,87,28, 66,57,87,51, 77,79,77,79},
			{0,50,39,50,39, 34,64,67,64, 36,78,64,78, 51,90,51,90},
			{-1,51,58,51,58, 44,76,58,76, 51,91,51,91},
		},
	},
	Seren={
		{
			{1,91,12,91,12, 55,23,58,41, 21,46,66,51, 42,55,57,65, 9,88,9,88},
			{-1,5,33,5,33, 26,19,28,27, 51,12,51,12},
			{-1,45,87,45,87, 72,70,76,79, 95,65,95,65},
		},
		{
			{1,5,86,5,86, 41,42,57,56, 93,7,93,7},
			{1,51,20,51,20, 93,7,61,28, 72,41,72,41},
			{-1,6,59,6,59, 29,23,31,36, 16,27,16,27},
			{-1,44,85,44,85, 68,56,80,54, 68,75,68,75},
		},
		{
			{1,5,73,5,73, 21,41,31,52, 43,19,36,61, 51,52,57,80, 94,23,94,23},
			{-1,7,37,7,37, 15,15,23,21, 39,8,39,8},
			{-1,62,92,62,92, 80,77,88,80, 95,57,95,57},
		},
		{
			{1,55,5,77,5, 20,57,42,45, 46,57,82,39, 30,96,30,96},
			{-1,9,48,9,48, 16,21,24,25, 42,8,42,8},
			{-1,58,91,58,91, 77,78,86,78, 91,50,91,50},
		},
	},
	Vex={
		{
			{1,50,12,50,12, 36,50,64,50, 50,88,50,88},
			{1,8,17,8,17, 5,49,28,49, 8,83,8,83},
			{1,92,17,92,17, 72,49,95,49, 92,83,92,83},
			{0,50,32,50,32, 46,50,54,50, 50,68,50,68},
		},
		facets({{1,50,25,50,25, 37,32,51,48, 26,50,50,50, 37,68,51,52, 50,75,50,75},
			{-1,46,4,46,4, 12,21,31,22, 6,54,15,49, 16,72,16,72}},2),
		{
			{1,69,5,69,5, 26,21,47,32, 12,46,36,55, 19,75,48,81, 53,94,53,94},
			{-1,46,64,46,64, 64,46,69,55, 92,32,92,32},
			{1,71,47,71,47, 64,65,79,65, 71,82,71,82},
		},
		facets({{1,3,50,3,50, 26,22,31,39, 50,14,50,33, 74,22,69,39, 97,50,97,50},
			{-1,50,28,50,28, 38,50,62,50, 50,53,50,53}},2),
	},
	Tala={
		{
			{1,31,71,31,71, 44,28,63,43, 71,4,71,4},
			{-1,18,66,18,66, 7,35,28,40, 24,17,24,17},
			{1,40,85,40,85, 69,58,77,75, 95,50,95,50},
			{0,46,47,46,47, 53,31,59,31, 64,17,64,17},
		},
		{
			{1,5,78,5,78, 42,54,54,73, 90,14,78,63, 93,55,93,55},
			{-1,13,48,13,48, 32,27,44,29, 65,12,65,12},
			{-1,28,91,28,91, 64,79,68,87, 90,70,90,70},
		},
		{
			{1,50,5,50,5, 31,29,69,29, 50,66,50,66},
			{0,50,12,50,12, 50,30,61,30, 50,55,50,55},
			{1,25,32,25,32, 17,50,6,50, 33,67,23,78, 50,73,50,90, 67,67,77,78, 83,50,94,50, 75,32,75,32},
		},
		facets({{1,50,3,50,3, 42,18,58,18, 50,52,50,52},
			{-1,29,14,29,14, 28,36,36,29, 50,41,50,41}},6),
	},
}
local curves={}
-- Split long strokes below the engine limit and overlap the seam by one edge.
local function ribbon(points)
	if curves[points] then return curves[points] end
	local line={}
	local function add(x,y)
		table.insert(line,Path2DControlPoint.new(UDim2.fromScale(x/100,y/100)))
	end
	for i=2,#points-7,4 do
		local x,y,p,q,a,b,c,d=table.unpack(points,i,i+7)
		local n=math.max(1,math.ceil(math.max(math.sqrt((x-a)^2+(y-b)^2),math.sqrt((p-c)^2+(q-d)^2))/1.25))
		for k=0,n-1 do
			local u=k/n
			add(x+(a-x)*u,y+(b-y)*u)
			add(p+(c-p)*u,q+(d-q)*u)
		end
	end
	add(points[#points-3],points[#points-2])
	add(points[#points-1],points[#points])
	local sections={}
	for first=1,#line-1,94 do
		local slice={}
		table.move(line,first,math.min(#line,first+95),1,slice)
		table.insert(sections,slice)
	end
	curves[points]=sections
	return sections
end
local function paintSkill(u,kit,index)
	for _,child in u.gl:GetChildren() do
		if child:IsA("Path2D") then child:Destroy() end
	end
	u.paths={}
	for _,points in (SKILL_ART[kit] or SKILL_ART.Kor)[index] do
		if points[1]~=0 then
			local outline={}
			local function point(i)
				local pt=Path2DControlPoint.new(UDim2.fromScale(points[i]/100,points[i+1]/100))
				table.insert(outline,pt)
			end
			for j=2,#points,4 do point(j) end
			for j=#points-1,4,-4 do point(j) end
			local rim=new("Path2D",{Name="Underprint",Color3=ink,Thickness=4.6,Closed=true,ZIndex=3},u.gl)
			rim:SetControlPoints(outline)
		end
		for _,curve in ribbon(points) do
			local path=new("Path2D",{Name="Ink",ZIndex=if points[1]==0 then 6 else 5,Thickness=1.6},u.gl)
			path:SetControlPoints(curve)
			u.paths[path]=points[1]
		end
	end
end

local M={}
function M.mount(host,options)
	local opt=options or {}
	local classic=opt.icons~=true
	local row=frame(host,"CombatDock",0,0,372,if classic then 124 else 119)
	row.AnchorPoint=Vector2.new(0.5,1)
	row.Position=UDim2.new(0.5,0,1,-14)
	local scale=new("UIScale",{},row)
	local controls=frame(row,"AbilityDials",0,0,372,119)
	local hp=frame(row,"Health",0,0,240,10,ink,0.38)
	hp.AnchorPoint=Vector2.new(0.5,0)
	hp.Position=UDim2.new(0.5,0,0,-14)
	hp.Visible=not opt.preview
	
	new("UIStroke",{Thickness=1.45,Color=ink,Transparency=0.2},hp)
	local lost=frame(hp,"Lost",0,0,0,10,paper,0.36)
	local life=frame(hp,"Remaining",0,0,0,10,paper,0.1)
	for _,o in {hp,lost,life} do new("UICorner",{CornerRadius=UDim.new(0.5,0)},o) end
	new("UIGradient",{Rotation=90,Color=ColorSequence.new({
		ColorSequenceKeypoint.new(0,rgb("FFFFFF")),ColorSequenceKeypoint.new(0.55,rgb("F4FFFA")),
		ColorSequenceKeypoint.new(1,rgb("ABBFC4"))})},life)
	-- A single sweep per event. No loop or extra render connection.
	local function sheen(surface)
		local gloss=frame(surface,"Sweep",0,0,0,0,paper,0.32)
		gloss.Size=UDim2.fromScale(1,1)
		gloss.ZIndex=surface.ZIndex+1
		new("UICorner",{CornerRadius=UDim.new(0.5,0)},gloss)
		local g=new("UIGradient",{Rotation=18,Offset=Vector2.new(-1.4,0),
			Transparency=NumberSequence.new({
				NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.36,1),
				NumberSequenceKeypoint.new(0.49,0),NumberSequenceKeypoint.new(0.62,1),
				NumberSequenceKeypoint.new(1,1)})},gloss)
		local active
		return function(show)
			if active then active:Cancel() active=nil end
			g.Offset=Vector2.new(-1.4,0)
			if not show or Gui.ReducedMotionEnabled or opt.preview then return end
			active=TS:Create(g,TweenInfo.new(0.58,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Offset=Vector2.new(1.4,0)})
			active:Play()
		end
	end
	local heal=sheen(life)
	local slots={}
	local api={root=row,health=hp,scale=scale,slots=slots}
	local accent=opt.accent or rgb("F2ECD9")
	local function style(u)
		local on=u.focus or (u.ult and u.ready)
		if classic then
			u.key.TextColor3=paper
			u.title.TextColor3=if u.ult and u.ready then accent else paper
			u.cd.TextColor3=paper
			if u.tile then tween(u.tile,0.12,{BackgroundTransparency=if u.focus then 0.4 else 0.61}) end
			return
		end
		u.key.TextColor3=if on then accent else paper
		u.title.TextColor3=if on then accent elseif u.ready==false and not u.ult then rgb("DDDADB") else paper
		u.cd.TextColor3=if u.ult and u.ready then accent else paper
		for path,role in u.paths or {} do
			path.Color3=if role==0 then ink elseif role==-1 then rgb("ADA7A0") elseif on then accent else paper
			path.Thickness=1.9
		end
	end
	for i,name in {"Skill1","Skill2","Skill3","Ult"} do
		local ult=i==4
		local w=if classic then (if ult then 292 else 76) elseif ult then 316 else 118
		local h=if classic then (if ult then 44 else 72) elseif ult then 39 else 73
		local hold=frame(controls,name,if ult then 28 else (i-1)*127,if ult then 0 else 45,w,h)
		if classic then
			hold.Position=if ult then px(40,0) else px(66+(i-1)*82,52)
		end
		local b=new("TextButton",{Name="Trigger",Text="",BackgroundTransparency=1,AutoButtonColor=false,
			Size=UDim2.fromScale(1,1),Interactable=not opt.preview,Selectable=not opt.preview},hold)
		local u={btn=b,ult=ult,focus=false}
		slots[i]=u
		u.key=label(hold,"Key",if ult then 1 else 10,if ult then 4 else 1,28,21,16,body)
		u.key.Text=if ult then "G" else tostring(i)
		u.gl=frame(b,"Glyph",if ult then 47 else 59,if ult then 14 else 22,if ult then 27 else 40,if ult then 27 else 40)
		u.gl.AnchorPoint=Vector2.new(0.5,0.5)
		u.gl.ZIndex=4
		u.sc=new("UIScale",{},u.gl)
		u.title=label(b,"Move",if ult then 67 else 0,if ult then 0 else 43,if ult then 182 else w,if ult then 28 else 23,if ult then 23 else 17,if ult then title else body)
		u.cd=label(b,"Readout",if ult then 262 else 25,if ult then 3 else 0,if ult then 54 else 68,if ult then 23 else 41,if ult then 16 else 30,if ult then body else title)
		if classic then
			u.gl.Visible=false
			u.sc.Parent=u.title
			u.title.AnchorPoint=Vector2.new(0.5,0.5)
			u.key.AnchorPoint=Vector2.new(0.5,0.5)
			u.key.Position=if ult then px(17,31) else px(38,4)
			u.key.UIStroke.Thickness=1.2
			u.key.UITextSizeConstraint.MaxTextSize=14
			u.title.UIStroke.Thickness=if ult then 1.5 else 1.1
			u.title.Position=if ult then px(146,10) else px(38,36)
			u.title.Size=if ult then px(230,23) else px(70,37)
			u.title.TextWrapped=not ult
			if ult then
				u.title.FontFace=Font.new(Font.fromEnum(Enum.Font.BuilderSansExtraBold).Family,Enum.FontWeight.Heavy,Enum.FontStyle.Italic)
				u.title.TextScaled=false
				u.title.TextSize=17
				u.title.Size=px(248,25)
				u.title.TextScaled=true
				u.title.TextWrapped=false
			end
			u.title.UITextSizeConstraint.MaxTextSize=if ult then 17 else 15
			if not ult then u.title.UITextSizeConstraint.MinTextSize=10 end
			u.cd.Position=if ult then px(246,20) else px(0,54)
			u.cd.Size=if ult then px(44,22) else px(76,18)
			u.cd.UITextSizeConstraint.MaxTextSize=12
			u.cd.UIStroke.Thickness=1
			if not ult then
				u.tile=frame(b,"Surface",0,0,w,h,ink,0.61)
				u.recovery=frame(b,"Recovery",0,h,w,0,rgb("983838"),0.48)
				u.recovery.AnchorPoint=Vector2.new(0,1)
				u.recovery.ZIndex=2
			end
		end
		if ult then
			local track=frame(b,"Progress",0,if classic then 24 else 31,w,if classic then 14 else 5,ink,0.53)
			new("UIStroke",{Color=ink,Transparency=0.28,Thickness=1},track)
			u.fill=frame(track,"Fill",0,0,0,5,accent,0.09)
			u.sweep=sheen(u.fill)
			if classic then
				u.fill.BackgroundTransparency=0.35
			else for _,o in {track,u.fill} do new("UICorner",{CornerRadius=UDim.new(0.5,0)},o) end end
		end
		local function focus(value)
			u.focus=value
			style(u)
			tween(u.sc,0.15,{Scale=if value and not Gui.ReducedMotionEnabled then 1.12 else 1})
		end
		u.focusHook=focus
		if not opt.preview then
			b.MouseEnter:Connect(function() focus(true) end)
			b.MouseLeave:Connect(function() focus(false) end)
			b.SelectionGained:Connect(function() focus(true) end)
			b.SelectionLost:Connect(function() focus(false) end)
			if opt.onActivate then b.Activated:Connect(function() opt.onActivate(i) end) end
		end
	end
	function api:setKit(kit,names)
		assert((classic or SKILL_ART[kit]) and #names==4,"Use Kor, Seren, Vex or Tala and four labels")
		for i,u in slots do
			u.title.Text=if classic and i==4 then string.upper(names[i]) elseif classic then (names[i]:gsub(" ","\n",1)) else names[i]
			if not classic then paintSkill(u,kit,i) end
			style(u)
		end
	end
	function api:setAccent(c)
		accent=c
		slots[4].fill.BackgroundColor3=c
		for _,u in slots do style(u) end
	end
	function api:resetFocus()
		for _,u in slots do u.focusHook(false) end
	end
	function api:press(i)
		local u=slots[i]
		if not u.ready or Gui.ReducedMotionEnabled then return end
		u.sc.Scale=0.82
		tween(u.sc,0.18,{Scale=if u.focus then 1.12 else 1})
	end
	function api:update(i,value,duration)
		local u=slots[i]
		local ready=if u.ult then value>=100 else value<=0
		local step=if u.ult then math.clamp(math.floor(value*4),0,400) elseif value>=1 then math.ceil(value)*10 else math.max(0,math.ceil(value*10))
		if u.recovery then
			if value<=0 then u.duration=nil else u.duration=math.max(duration or 0,u.duration or 0,value) end
			local height=math.ceil(math.clamp(value/(u.duration or 1),0,1)*72)
			if height~=u.height then u.height=height u.recovery.Size=px(76,height) end
		end
		if step==u.step then return end
		u.step=step
		if u.ult then
			u.fill.Size=UDim2.fromScale(step/400,1)
			u.cd.Text=if ready then "MAX" else math.floor(step/4).."%"
		else
			u.cd.Text=if ready then "" elseif step<10 then string.format("%.1f",step/10) else tostring(math.ceil(step/10))
		end
		if ready==u.ready then return end
		local was=u.ready
		u.ready=ready
		if u.ult then u.sweep(was==false and ready) end
		u.cd.Visible=u.ult or not ready
		u.gl.Visible=not classic and (u.ult or ready)
		if classic and not u.ult then u.title.Position=px(38,36) end
		style(u)
		if was==false and ready and not opt.preview and not Gui.ReducedMotionEnabled then
			if u.tile then
				u.tile.BackgroundColor3=accent
				tween(u.tile,0.42,{BackgroundColor3=ink})
			end
			u.sc.Scale=if classic then 1.08 else 1.18
			tween(u.sc,0.28,{Scale=if u.focus then 1.12 else 1})
		end
	end
	local last,trail=1,nil
	function api:setHealth(value,maximum,instant)
		local f=math.clamp(value/math.max(maximum,1),0,1)
		hp.Visible=not opt.preview and (f<1 or opt.hideFull~=true)
		life.BackgroundTransparency=if f==1 then 0.24 else 0.06
		life.BackgroundColor3=if f<0.3 then rgb("FF756E") elseif f<0.55 then rgb("FFD486") else rgb("9DE7C2")
		life.Size=UDim2.fromScale(f,1)
		heal(not instant and f>last)
		if trail then trail:Cancel() trail=nil end
		if instant or f>=last or Gui.ReducedMotionEnabled then lost.Size=life.Size else
			trail=TS:Create(lost,TweenInfo.new(0.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out,0,false,0.13),{Size=life.Size})
			trail:Play()
		end
		last=f
	end
	function api:fit(vp,factor)
		scale.Scale=math.min(factor or 1,math.max(0.1,(vp.X-24)/372))
	end
	function api:destroy()
		if trail then trail:Cancel() end
		row:Destroy()
	end
	api:setHealth(1,1,true)
	for i=1,4 do api:update(i,0) end
	return api
end
return M
