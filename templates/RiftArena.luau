-- RIFT | Arena overlay. All equipment and progress here are session-local.
local draw=require(script.Parent:WaitForChild("RiftIcons")).draw
local Emotes=require(script.Parent:WaitForChild("RiftEmotes"))
local GS=game:GetService("GuiService")
local TS=game:GetService("TweenService")
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local px=UDim2.fromOffset
local rgb=Color3.fromHex
local paper,ink,cyan=rgb("FFFFFF"),rgb("141518"),rgb("6AFAEE")
local hand,sans=Enum.Font.Cartoon,Enum.Font.BuilderSansBold
local Arena={names={"Kor","Seren","Vex","Tala"}}
Arena.moves={
	Kor={element="EMBER",desc="Close the gap and launch enemies into the air.",
		"Ember Rush","Ash Hook","Fault Line","Crimson Ruin"},
	Seren={element="STORM",desc="Blink behind enemies and chain lightning between them.",
		"Phase Step","Arc Line","Storm Link","Sky Verdict"},
	Vex={element="SHADOW",desc="Pull enemies together, then trap them in the dark.",
		"Shadow Bind","Night Seed","Black Crescent","Eclipse Throne"},
	Tala={element="FROST",desc="Slide into range and freeze nearby enemies.",
		"Frost Fan","Ice Slide","Rime Seal","Crystal Palace"},
}
local function node(kind,parent,name,x,y,w,h,color,alpha)
	local a=Instance.new(kind)
	a.Name=name
	a.BorderSizePixel=0
	a.Position=px(x,y)
	a.Size=px(w,h)
	a.BackgroundColor3=color or paper
	a.BackgroundTransparency=alpha or (if color then 0 else 1)
	if a:IsA("GuiButton") then a.AutoButtonColor=false a.Text="" end
	a.Parent=parent
	return a
end
local function frame(...) return node("Frame",...) end
local function label(parent,s,x,y,w,h,size,center,font,color)
	local a=node("TextLabel",parent,"Caption",x,y,w,h)
	a.Text=s
	a.Font=font or hand
	a.TextColor3=color or ink
	a.TextSize=size
	a.TextXAlignment=if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
	a.TextWrapped=true
	return a
end
local function stroke(obj)
	local s=Instance.new("UIStroke",obj)
	s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	s.Color=ink s.Thickness=1 s.Transparency=0.22
	s.LineJoinMode=Enum.LineJoinMode.Round
	return s
end
local function round(obj,pixels)
	Instance.new("UICorner",obj).CornerRadius=if pixels then UDim.new(0,pixels) else UDim.new(0.5,0)
end
function Arena.mount(gui,opt)
	local audio=opt.sound
	local prefs=opt.settings
	local page,tab=nil,1
	local equipped={1,2,3,4}
	local picked=1
	local counts={0,0,0}
	local connections={}
	local function listen(signal,fn) table.insert(connections,signal:Connect(fn)) end
	local function motion(o,d,props)
		if GS.ReducedMotionEnabled or prefs.still then
			for k,v in props do o[k]=v end
		else TS:Create(o,TweenInfo.new(d,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play() end
	end
	local function button(p,id,x,y,w,h,color,alpha,fn)
		local b=node("TextButton",p,id,x,y,w,h,color,alpha)
		local normal=b.BackgroundTransparency
		local shine=Instance.new("UIStroke")
		shine.Name="FocusRing" shine.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		shine.Color=paper shine.Thickness=2 shine.Transparency=1
		if id=="volume" or id=="noHints" or id=="still" or id=="damage" or id=="combo" or id=="vignette" then shine.Enabled=false end
		shine.Parent=b
		local function on()
			audio.play("focus")
			motion(shine,0.11,{Transparency=0.32})
			motion(b,0.1,{BackgroundTransparency=math.max(0,normal-0.21)})
		end
		local function off() motion(shine,0.13,{Transparency=1}) motion(b,0.13,{BackgroundTransparency=normal}) end
		b.MouseEnter:Connect(on) b.MouseLeave:Connect(off)
		b.SelectionGained:Connect(on) b.SelectionLost:Connect(off)
		b.MouseButton1Down:Connect(function() motion(b,0.06,{BackgroundTransparency=0}) end)
		b.MouseButton1Up:Connect(off)
		b.Activated:Connect(function()
			off() audio.play("press") fn()
		end)
		return b
	end
	local open,render,close
	local veil=node("TextButton",gui,"Dismiss",0,0,0,0)
	veil.Size=UDim2.fromScale(1,1)
	veil.Visible=false veil.Selectable=false
	veil.ZIndex=6
	veil.Activated:Connect(function() close() end)
	local dock=frame(gui,"ArenaBar",0,0,510,44)
	dock.ZIndex=10
	local scaling=Instance.new("UIScale",dock)
	local panel=frame(gui,"Sheet",0,0,1000,584,paper,0.61)
	panel.Active=true
	panel.ZIndex=8 panel.AnchorPoint=Vector2.new(0.5,0.5)
	panel.Visible=false
	local border=stroke(panel)
	local zoom=Instance.new("UIScale",panel)
	local header=frame(panel,"Tabs",0,0,1000,46)
	local body=frame(panel,"Body",0,49,1000,535)
	local drop=frame(gui,"CharacterList",0,0,218,238,ink,0.08)
	drop.Active=true drop.Visible=false drop.ZIndex=9 round(drop,7)
	local dropdownScale=Instance.new("UIScale",drop)
	local tooltip=label(dock,"",0,54,118,32,16,true,sans,paper)
	tooltip.BackgroundColor3=ink tooltip.BackgroundTransparency=0.1
	tooltip.Visible=false tooltip.ZIndex=20 round(tooltip,5)
	local nav={}
	local right=0
	for i,id in {"Characters","Shop","Settings","Locker","Goals","Search","Wheel"} do
		local w=if i==1 then 130 elseif i==2 then 96 else 44
		local b=button(dock,id,right,0,w,44,ink,0.09,function()
			tooltip.Visible=false
			if page==id then close() else open(id) end
		end)
		round(b)
		local glyph=draw(b,id,if i<=2 then 10 else 11,11,22)
		local function tilt(degrees) motion(glyph,0.14,{Rotation=degrees}) end
		b.MouseEnter:Connect(function() tilt(if id=="Settings" then 35 else -8) end)
		b.MouseLeave:Connect(function() tilt(0) end)
		if i<=2 then label(b,id,34,0,w-41,44,16,true,sans,paper) end
		nav[id]=b
		if i>2 then
			local pos=right
			b.MouseEnter:Connect(function()
				if not prefs.noHints and not page then
					tooltip.Text=if id=="Wheel" then "Reactions  [B]" else id
					tooltip.Position=px(pos-36,51) tooltip.Visible=true
				end
			end)
			b.MouseLeave:Connect(function() tooltip.Visible=false end)
		end
		right+=w+8
	end
	local function fit()
		local v=gui.AbsoluteSize
		local inset=GS.TopbarInset
		local left=if inset.Width>10 then inset.Min.X+8 else 222
		local width=if inset.Width>10 then inset.Max.X-left-10 else v.X-left-12
		local nextLine=width<(right-8)*0.8
		if nextLine then left=10 width=v.X-20 end
		local s=math.clamp(width/(right-8),0.45,1)
		local y=if nextLine then math.max(inset.Height,58)+4 else math.max(6,(math.max(58,inset.Height)-44*s)/2)
		scaling.Scale=s
		dock.Position=px(left,y)
		drop.Position=px(left,y+44*s+7)
		dropdownScale.Scale=math.min(1,math.max(0.65,v.Y/640))
		-- Keep the sheet clear of both the platform bar and the outer HUD title at every scale.
		local ceiling=y+44*s+13
		local hudScale=math.clamp(math.min(v.X/1280,v.Y/720)*0.87,0.92,1.16)*prefs.scale
		local floor=v.Y-18-157*hudScale
		local available=math.max(0,floor-ceiling)
		local scale=math.clamp(math.min((v.X-124)/1000,available/584,math.max(v.X/1840,v.Y/1090)),0.16,1.4)
		zoom.Scale=scale
		local low=ceiling+292*scale
		local high=math.max(low,floor-292*scale)
		panel.Position=px(v.X/2,math.clamp(v.Y/2-6,low,high))
	end
	fit()
	listen(gui:GetPropertyChangedSignal("AbsoluteSize"),fit)
	listen(GS:GetPropertyChangedSignal("TopbarInset"),fit)
	local function list(p,x,y,w,h)
		local f=node("ScrollingFrame",p,"List",x,y,w,h)
		f.ScrollBarImageColor3=ink f.ScrollBarThickness=9
		f.ScrollingDirection=Enum.ScrollingDirection.Y
		f.CanvasSize=px(0,0)
		f.AutomaticCanvasSize=Enum.AutomaticSize.Y
		f.ElasticBehavior=Enum.ElasticBehavior.WhenScrollable
		return f
	end
	local function feedback(s)
		local char=Players.LocalPlayer and Players.LocalPlayer.Character
		local head=char and char:FindFirstChild("Head")
		if not head then return end
		local old=gui:FindFirstChild("Reaction")
		if old then old:Destroy() end
		local bb=Instance.new("BillboardGui")
		bb.Name="Reaction" bb.Size=px(168,49) bb.StudsOffset=Vector3.new(0,2.5,0)
		bb.Adornee=head bb.AlwaysOnTop=true bb.Parent=gui
		local l=label(bb,s,3,3,162,42,25,true)
		l.BackgroundTransparency=0.05 round(l,10) stroke(l)
		motion(bb,0.22,{StudsOffset=Vector3.new(0,3.2,0)})
		game:GetService("Debris"):AddItem(bb,2.5)
	end
	local dots={}
	for i,name in Arena.names do
		local b=button(drop,name,4,5+(i-1)*57,210,55,paper,1,function()
			opt.pick(name) close()
		end)
		label(b,name,16,0,91,55,20,false,sans,paper)
		label(b,Arena.moves[name].element,105,0,82,55,14,true,sans,rgb("C2C9CC"))
		local point=frame(b,"Equipped",191,24,7,7,cyan) round(point)
		dots[name]=point
	end
	local liked={}
	local function shop()
		local filtering=page=="Search" or tab==3
		local top=if filtering then 75 else 9
		local scroll=list(body,8,top,752,504-top)
		scroll.AutomaticCanvasSize=Enum.AutomaticSize.None
		scroll.ScrollBarThickness=9
		local stand=frame(body,"Stand",767,0,226,517)
		local note=label(stand,"Try an emote!",0,22,222,81,31,true)
		note.BackgroundTransparency=0.04 round(note,14)
		local tail=frame(stand,"Tail",74,90,20,20,paper,0.04) tail.Rotation=45
		local host=frame(stand,"Model",-52,120,322,296)
		local act=Emotes.portrait(host,prefs)
		if not act then
			draw(host,"Wave",118,110,84,ink,4)
		end
		local counter=frame(stand,"Counter",4,392,219,109,rgb("755843"))
		stroke(counter)
		local surface=Instance.new("UIGradient",counter)
		surface.Color=ColorSequence.new(rgb("FFEDC3"),rgb("948374")) surface.Rotation=85
		for i=1,4 do frame(counter,"Grain",0,20*i,219,2,ink,0.68) end
		local rim=frame(stand,"Stone",-6,378,239,22,rgb("4A5358"))
		frame(rim,"Edge",0,0,239,6,rgb("ADC1C7"))
		local sign=frame(stand,"Sign",22,413,180,68,rgb("FFF7D9")) stroke(sign) sign.Rotation=-3
		label(sign,"DEMO",0,1,180,38,29,true,Enum.Font.PermanentMarker)
		label(sign,"No purchases",0,36,180,25,19,true,sans)
		local baseline=note.Position
		local function preview(i)
			local item=Emotes.items[i]
			note.Text=item[5]
			stand:SetAttribute("Preview",item[1])
			if act then act(i) end
			audio.play("select")
			note.Rotation=-3 note.Position=baseline+px(0,9)
			motion(note,0.23,{Rotation=0,Position=baseline})
		end
		local function populate(q)
			scroll:ClearAllChildren()
			local n=0
			for i,item in Emotes.items do
				if tab==2 and not liked[i] then continue end
				if not item[1]:lower():find(q:lower(),1,true) then continue end
				local id=item[1]
				local row=frame(scroll,id,3,3+n*165,728,153,paper,0.25)
				n+=1 stroke(row)
				Emotes.draw(row,i)
				local try=button(row,"Try",0,0,631,153,paper,1,function() preview(i) end)
				label(try,id:upper(),10,0,415,58,45,false,Enum.Font.PermanentMarker)
				label(try,item[2],12,53,395,93,36)
				local price=button(row,"Preview",517,91,202,54,ink,0.20,function() preview(i) end)
				round(price,8)
				draw(price,"Play",9,12,30,paper,2.4)
				label(price,"Try",44,0,59,54,31,false,hand,paper)
				frame(price,"Separator",99,10,2,34,paper,0.52)
				label(price,"$"..item[6],102,0,94,54,29,true,sans,paper)
				local fav
				local function heart()
					fav.BackgroundColor3=if liked[i] then rgb("AA2B48") else ink
					fav:SetAttribute("Selected",liked[i]==true)
				end
				fav=button(row,"Favorite",669,8,49,49,ink,0.25,function()
					liked[i]=not liked[i] heart()
					if tab==2 then populate(q) else
						fav.Icon.Rotation=if liked[i] then -16 else 12
						motion(fav.Icon,0.21,{Rotation=0})
					end
				end)
				round(fav,8) draw(fav,"Favorite",10,10,29,paper,2.5)
				heart()
			end
			scroll.CanvasSize=px(0,math.max(0,n*165-6))
			if n==0 then
				label(scroll,if tab==2 then "Tap a heart to save an emote here." else "No emotes found.",10,98,704,130,32,true)
			end
		end
		if filtering then
			local input=node("TextBox",body,"Search",12,6,731,59,paper,0.28)
			input.ClearTextOnFocus=false input.Text="" input.TextSize=28 input.Font=hand input.TextColor3=ink
			input.PlaceholderText="Search emotes" input.PlaceholderColor3=rgb("3C4048") stroke(input)
			input:GetPropertyChangedSignal("Text"):Connect(function()
				scroll.CanvasPosition=Vector2.zero
				populate(input.Text)
			end)
		end
		populate("")
	end
	local function locker(wheel)
		local left=if wheel then 254 else 505
		if not wheel then
			for i,item in Emotes.items do
				local b=button(body,"Emote"..i,10,8+(i-1)*86,474,77,paper,0.36,function() picked=i render() end)
				stroke(b)
				if picked==i then b.BackgroundColor3=cyan end
				draw(b,item[1],24,20,37,ink,2.9)
				label(b,item[1],65,0,353,77,35,true)
				if table.find(equipped,i) then draw(b,"Check",416,25,27,ink,2.8) end
			end
			label(body,"Choose an emote, then a slot.",left,2,482,75,31,true)
		end
		for i,xy in {{179,89},{322,232},{179,375},{36,232}} do
			local item=Emotes.items[equipped[i]]
			local b=button(body,"Slot"..i,left+xy[1],xy[2],126,126,paper,if wheel then 0.15 else 0.32,function()
				if wheel then
					feedback(item[5]) close()
				else
					local old=table.find(equipped,picked)
					if old then equipped[old]=equipped[i] end
					equipped[i]=picked audio.play("select") render()
				end
			end)
			stroke(b)
			draw(b,item[1],37,15,52,ink,3.4)
			label(b,item[1],1,73,124,44,26,true)
		end
		local key=frame(body,"Hub",left+209,264,64,64,ink,0.09)
		round(key) label(key,"B",0,0,64,64,29,true,sans,paper)
	end
	local function goals()
		local rows={{"Use abilities",10},{"Charge and use your ultimate",2},{"Land basic attacks",12}}
		if opt.demo then rows[3][1]="Practice basic attacks" end
		local total=0
		for i,data in rows do
			local f=frame(body,"Goal"..i,13,9+(i-1)*133,974,121,paper,0.44) stroke(f)
			local v=math.min(counts[i],data[2])
			local progress=v/data[2] total+=progress
			draw(f,({"Wheel","Cheer","Victory"})[i],18,17,44,ink,3)
			label(f,data[1],79,0,696,78,36)
			label(f,v.." / "..data[2],775,0,183,79,28,true,sans)
			local track=frame(f,"Track",13,79,947,28,ink,0.47)
			local progressInk=frame(track,"Fill",0,0,0,28,cyan)
			motion(progressInk,0.19,{Size=px(947*progress,28)})
		end
		local totalText=label(body,"Session progress   "..math.floor(total/3*100).."%",12,409,976,58,35,true)
		totalText.BackgroundTransparency=0.45
		local track=frame(body,"Total",13,472,974,42,paper,0.44) stroke(track)
		local fill=frame(track,"Progress",0,0,0,42,cyan)
		local g=Instance.new("UIGradient",fill)
		g.Color=ColorSequence.new(paper,rgb("45ADFF")) g.Rotation=90 g.Parent=fill
		motion(fill,0.25,{Size=px(974*total/3,42)})
	end
	local function settings()
		local scroll=list(body,10,8,980,515)
		local n=0
		local function row(title,desc)
			local step=102
			local a=frame(scroll,"Option"..n,2,2+n*step,955,step-8,paper,0.36)
			stroke(a)
			label(a,title,10,0,581,48,37)
			label(a,desc,11,44,if tab==2 then 922 else 592,45,28)
			n+=1 return a
		end
		local function toggle(key,title,desc)
			local r=row(title,desc)
			local switch,knob
			local function paint()
				local on=prefs[key]
				motion(switch,0.14,{BackgroundColor3=if on then rgb("95F679") else rgb("D65A60")})
				motion(knob,0.14,{Position=px(if on then 56 else 3,3),BackgroundColor3=if on then rgb("E3FFE7") else rgb("57121C")})
			end
			switch=button(r,key,807,17,118,61,paper,0.04,function()
				prefs[key]=not prefs[key] paint()
				audio.play(if prefs[key] then "enable" else "disable")
			end)
			round(switch)
			knob=frame(switch,"Thumb",3,3,55,55,paper) round(knob)
			paint()
		end
		local function slider(key,title,desc,lo,hi)
			local r=row(title,desc)
			local track=frame(r,"Track",613,26,212,43,ink,0.6)
			round(track)
			local fill=frame(track,"Value",0,0,0,43,cyan) round(fill)
			local value=label(r,"",841,20,98,55,22,true,sans)
			value.BackgroundTransparency=0.08 round(value) stroke(value)
			local function set(v)
				prefs[key]=math.round(math.clamp(v,lo,hi)*20)/20
				fill.Size=UDim2.fromScale((prefs[key]-lo)/(hi-lo),1)
				value.Text=math.round(prefs[key]*100).."%"
				if key=="volume" then audio.volume(prefs[key]) else opt.resize() end
			end
			local target=node("TextButton",track,"Slider",0,-10,212,63)
			local moving
			local function scrub(x)
				set(lo+(hi-lo)*(x-track.AbsolutePosition.X)/math.max(1,track.AbsoluteSize.X))
			end
			target.InputBegan:Connect(function(io)
				if io.UserInputType~=Enum.UserInputType.MouseButton1 and io.UserInputType~=Enum.UserInputType.Touch then return end
				scrub(io.Position.X)
				if moving then moving:Disconnect() end
				moving=UIS.InputChanged:Connect(function(change)
					if change==io or (io.UserInputType==Enum.UserInputType.MouseButton1 and change.UserInputType==Enum.UserInputType.MouseMovement) then scrub(change.Position.X) end
				end)
				local drag=moving
				local watcher
				watcher=io:GetPropertyChangedSignal("UserInputState"):Connect(function()
					if io.UserInputState==Enum.UserInputState.End or io.UserInputState==Enum.UserInputState.Cancel then
						drag:Disconnect() watcher:Disconnect()
						if moving==drag then
							moving=nil
							if key=="scale" then task.defer(function() if gui.Parent then fit() end end) end
						end
					end
				end)
			end)
			target.Destroying:Once(function() if moving then moving:Disconnect() end end)
			target.Activated:Connect(function(io)
				if key=="scale" then fit() end
				if io and io.UserInputType==Enum.UserInputType.Gamepad1 then set(if prefs[key]>=hi then lo else prefs[key]+0.1) fit() end
				audio.play("select")
			end)
			set(prefs[key])
		end
		if tab==1 then
			slider("scale","UI scale","Resize the ability bar.",0.75,1.35)
			toggle("noHints","Hide tooltips","Hide the labels below top bar icons.")
			toggle("still","Reduce motion","Shorten panel and switch transitions.")
			if prefs.combo~=nil then
				toggle("combo","Combo counter","Show consecutive hits.")
				toggle("damage","Damage counter","Show damage dealt.")
				toggle("vignette","Damage flash","Tint the edges when hit.")
			end
		elseif tab==2 then
			for _,r in {{"Characters","Choose your fighter from the top bar."},{"Skills","Use the numbered tiles or click a move."},{"Ultimate","Use the key on the meter when full."},{"Reactions","Press B to open your wheel."},{"Close","Click outside a panel or press Backspace."}} do row(r[1],r[2]) end
		else
			slider("volume","Interface audio","Adjust menu and selection sounds.",0,1)
		end
	end
	local tabs={Shop={"Emote Shop","Favorites","Search"},Settings={"General","Controls","Audio"},Locker={"Emote slots"},Goals={"Session goals"},Search={"Find an emote"},Wheel={"Emotes"}}
	render=function(prev)
		body:ClearAllChildren()
		header:ClearAllChildren()
		local items=tabs[page]
		local w=1000/#items
		if #items==1 then
			frame(header,"Heading",0,0,1000,45,paper,0.16)
			label(header,items[1],0,0,1000,44,37,true)
		else for i,title in items do
			local b=button(header,"Tab"..i,(i-1)*w,0,w,45,paper,if i==tab then 0.13 else 0.41,function()
				if tab==i then return end
				local prev=tab tab=i render(prev)
			end)
			label(b,title,0,0,w,44,37,true)
		end end
		local selectLine=frame(header,"Selected",((prev or tab)-1)*w,41,w,5,cyan)
		motion(selectLine,0.18,{Position=px((tab-1)*w,41)})
		if page=="Settings" then settings()
		elseif page=="Goals" then goals()
		elseif page=="Search" or page=="Shop" then shop()
		elseif page=="Wheel" then locker(true)
		else locker(false) end
	end
	local cross=button(panel,"Close",1009,0,46,46,ink,0.09,function() close() end)
	round(cross) draw(cross,"Close",11,11,24)
	close=function()
		if not page then return end
		audio.play("back")
		page=nil
		body:ClearAllChildren()
		panel.Visible=false drop.Visible=false veil.Visible=false tooltip.Visible=false
		for _,b in nav do b.BackgroundColor3=ink end
		opt.onOpen(false)
	end
	open=function(id)
		page=id tab=1
		panel.BackgroundTransparency=if id=="Wheel" then 1 else 0.61
		header.Visible=id~="Wheel" border.Enabled=id~="Wheel"
		panel.Active=id~="Wheel" cross.Visible=id~="Wheel"
		veil.Visible=true tooltip.Visible=false
		panel.Visible=id~="Characters" drop.Visible=not panel.Visible
		for name,b in nav do b.BackgroundColor3=if name==id then rgb("454B55") else ink end
		opt.onOpen(true)
		if drop.Visible then
			fit()
			local rest=drop.Position
			drop.Position=rest-UDim2.fromOffset(0,8)
			motion(drop,0.16,{Position=rest})
			body:ClearAllChildren()
			for name,d in dots do d.Visible=opt.current()==name end
		else
			render()
			fit()
			local s=zoom.Scale
			zoom.Scale=s*0.97 motion(zoom,0.14,{Scale=s})
		end
	end
	listen(UIS.InputBegan,function(io,used)
		if used or not gui.Enabled or UIS:GetFocusedTextBox() then return end
		local key=io.KeyCode
		if key==Enum.KeyCode.Backspace or key==Enum.KeyCode.ButtonB then close()
		elseif key==Enum.KeyCode.B then
			if page=="Wheel" then close() else open("Wheel") end
		end
	end)
	gui.Destroying:Once(function()
		for _,c in connections do c:Disconnect() end
		if page then opt.onOpen(false) end
	end)

	return {open=open,close=close,record=function(i) counts[i]+=1 end,
		selectTab=function(i) if page and tabs[page] and tabs[page][i] then tab=i render() end end}
end
return Arena
