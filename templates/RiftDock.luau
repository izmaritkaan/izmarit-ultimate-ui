-- RIFT dock. The host owns combat. The charge strip never reads health.
local HUD=require(script.Parent:WaitForChild("AirHUD"))
local GS=game:GetService("GuiService")
local TS=game:GetService("TweenService")
local px=UDim2.fromOffset
local rgb=Color3.fromHex
local Dock={}
local function edge(o,r)
	Instance.new("UICorner",o).CornerRadius=UDim.new(0,r)
end
local function outline(o,c,a)
	local f=Instance.new("UIStroke",o)
	f.Thickness=1 f.Color=rgb(c) f.Transparency=a f.LineJoinMode=Enum.LineJoinMode.Round
end
local function tone(o,high,low)
	local g=Instance.new("UIGradient",o)
	g.Rotation=90 g.Color=ColorSequence.new(rgb(high),rgb(low))
	return g
end
function Dock.mount(gui,activate)
	local air=HUD.mount(gui,{onActivate=activate})
	air.health.Visible=false
	air.root.Position=UDim2.new(0.5,0,1,-6)
	local controls=air.root.AbilityDials
	local u=air.slots[4]
	local track=u.fill.Parent
	controls.Ult.Position=px(8,-24)
	controls.Ult.Size=px(356,62)
	air:setAccent(rgb("FFF7EF"))
	for i=1,3 do
		local slot=air.slots[i]
		slot.btn.Parent.Position=px(25+82*(i-1),52)
		slot.title.Font=Enum.Font.BuilderSansMedium
		slot.title.UITextSizeConstraint.MaxTextSize=17
		slot.title.Size=px(74,39)
		slot.key.Font=Enum.Font.Cartoon
		slot.key.UITextSizeConstraint.MaxTextSize=22
		slot.key.Position=px(38,2)
		slot.key.UIStroke.Thickness=1.7
		slot.title.UIStroke.Thickness=1.1
		slot.cd.UITextSizeConstraint.MaxTextSize=15
		slot.cd.Position=px(0,53)
		slot.cd.Font=Enum.Font.BuilderSansBold
		slot.recovery.BackgroundColor3=rgb("B22A52")
		slot.recovery.BackgroundTransparency=0.4
		edge(slot.tile,5) edge(slot.recovery,5)
		outline(slot.tile,"FFF9EF",0.67)
		tone(slot.tile,"FFFFFF","918893")
		tone(slot.recovery,"F3BDCB","873A5D")
	end
	u.title.Font=Enum.Font.Cartoon
	u.title.UITextSizeConstraint.MaxTextSize=30
	u.title.TextScaled=false
	u.title.TextSize=28
	u.title.UIStroke.Thickness=1.85
	u.title.Position=px(178,8)
	u.title.Size=px(310,34)
	u.cd.Font=Enum.Font.BuilderSansBold
	u.cd.UITextSizeConstraint.MaxTextSize=16
	track.BackgroundColor3=rgb("F6F2F1")
	track.BackgroundTransparency=0.25
	track.Size=px(356,26)
	track.Position=px(0,26)
	u.key.Position=px(18,39)
	u.key.UITextSizeConstraint.MaxTextSize=18
	u.key.UIStroke.Thickness=1.7
	u.cd.Position=px(300,26)
	u.cd.Size=px(52,26)
	track.UIStroke.LineJoinMode=Enum.LineJoinMode.Round
	edge(track,5) edge(u.fill,4)
	tone(track,"FFFFFF","ACABB7")
	u.fill.BackgroundColor3=Color3.new(1,1,1)
	u.fill.BackgroundTransparency=0.02
	local fillTone=tone(u.fill,"FF385E","9E063B")
	local prompt=u.title:Clone()
	prompt.Name="ReadyPrompt"
	prompt.UIScale:Destroy()
	prompt.Size=px(330,27)
	prompt.Position=px(178,39)
	prompt.UITextSizeConstraint.MaxTextSize=24
	prompt.TextScaled=false
	prompt.TextSize=23
	prompt.UIStroke.Thickness=1.55
	prompt.TextColor3=Color3.new(1,1,1)
	prompt.Visible=false
	prompt.ZIndex=8
	prompt.Parent=u.btn
	local function hint()
		local key=u.key.Text
		prompt.Text=if u.key.Visible and key~="" then "Press "..key.." to activate" else "Tap to activate"
	end
	u.key:GetPropertyChangedSignal("Text"):Connect(hint)
	u.key:GetPropertyChangedSignal("Visible"):Connect(hint)
	hint()
	for i,colors in {{"4AB7DC","103549"},{"FF4474","74173E"}} do
		local line=Instance.new("Frame")
		line.Name="Trim"
		line.Position=px((i-1)*181,57)
		line.Size=px(175,6)
		line.BackgroundColor3=Color3.new(1,1,1)
		line.BorderSizePixel=0 line.Parent=u.btn
		edge(line,2) outline(line,"19161E",0.3) tone(line,colors[1],colors[2])
	end
	local last=air.slots[1].btn.Parent:Clone()
	last.Name="Basic" last.Position=px(271,52) last.Parent=controls
	last.Key.Text="M1" last.Key.Size=px(43,24)
	local b=last.Trigger
	b.Move.Text="Basic\nAttack"
	b.Readout.Text="" b.Recovery.Visible=false
	air.basic=b
	local function press()
		if GS.ReducedMotionEnabled then return end
		b.Surface.BackgroundTransparency=0.25
		TS:Create(b.Surface,TweenInfo.new(0.18),{BackgroundTransparency=0.61}):Play()
	end
	air.pressBasic=press
	if activate then b.Activated:Connect(function() press() activate(5) end) end
	local set,update=air.setKit,air.update
	function air:setKit(kit,moves)
		set(self,kit,moves)
		u.title.Text=moves[4]
	end
	local ready=false
	function air:update(i,value,duration)
		update(self,i,value,duration)
		if i~=4 or (value>=100)==ready then return end
		ready=value>=100
		prompt.Visible=ready
		u.cd.Visible=not ready
		u.key.TextTransparency=if ready then 1 else 0
		u.key.UIStroke.Enabled=not ready
		fillTone.Color=if ready then ColorSequence.new(rgb("FF1151"),rgb("8F0034")) else ColorSequence.new(rgb("FF385E"),rgb("9E063B"))
		if ready and not GS.ReducedMotionEnabled then
			prompt.TextTransparency=0.65
			TS:Create(prompt,TweenInfo.new(0.22),{TextTransparency=0}):Play()
		end
	end
	return air
end
return Dock
