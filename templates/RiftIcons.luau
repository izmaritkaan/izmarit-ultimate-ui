-- RIFT Ink. Original 24-unit paths, optically centered for 20-24 px buttons.
local Icons={}
local function arc(x,y,r,a,b,n)
	local line={}
	for i=0,n do
		local theta=math.rad(a+(b-a)*i/n)
		table.insert(line,x+r*math.cos(theta))
		table.insert(line,y+r*math.sin(theta))
	end
	return line
end
local function loop(x,y,r) return arc(x,y,r,0,360,24) end
local tooth={}
for i=0,7 do
	for j,r in {8,10.4,10.4,8} do
		local a=math.rad(i*45+({-14,-10,10,14})[j])
		table.insert(tooth,12+math.cos(a)*r)
		table.insert(tooth,12+math.sin(a)*r)
	end
end
table.insert(tooth,tooth[1]) table.insert(tooth,tooth[2])
local paths={
	Characters={{5,20,5.5,17,8,15,12,14,16,15,18.5,17,19,20,5,20},{6,18.5,18,18.5},{7,17,17,17},{9,15.6,15,15.6}},
	Shop={{3,12,3,21,21,21,21,12},{2,8,4.5,3,19.5,3,22,8},{2,8,2,10,4,11,6,10,7,8,8,10,10,11,12,9,14,11,16,10,17,8,18,10,20,11,22,10,22,8},{7,21,7,15,12,15,12,21},{16,15,18,15}},
	Settings={tooth,loop(12,12,7.2),loop(12,12,5.4)},
	Locker={{4,20,4,11,5,7,8,5,16,5,19,7,20,11,20,20,18,21,6,21,4,20},{9,5,9,3,10,2,14,2,15,3,15,5},{7,20,7,15,9,13,15,13,17,15,17,20},{8,9,16,9},{11,16,13,16}},
	Goals={{6,3,18,3,17,10,15,13,12,15,9,13,7,10,6,3},{6,5,2,5,3,9,5,11,8,12},{18,5,22,5,21,9,19,11,16,12},{12,14,12,20},{7,21,17,21},{9,18.5,15,18.5}},
	Search={loop(10,10,6.6),{15,15,21,21}},
	Wheel={{4,9,10,10,14,9,19,4},{12,10,11,15,7,21},{11,15,16,16,19,20}},
	Close={{5,5,19,19},{19,5,5,19}},
	Favorite={{12,21,3,12,2,8,3,5,6,3,9,3,12,6,15,3,18,3,21,5,22,8,21,12,12,21}},
	Play={{6,3,20,12,6,21,6,3}},
	Ticket={{2,6,22,6,22,10,20,12,22,14,22,18,2,18,2,14,4,12,2,10,2,6},{15,7,15,10},{15,14,15,17}},
	Check={{3,12,9,18,21,5}},
	Wave={{3,13,6,11,10,14,6,5,8,4,12,10,10,3,13,2,16,10,16,4,19,5,21,14,19,19,15,22,10,21,3,13}},
	Victory={{4,9,8,11,6,3,9,2,12,10,16,2,19,3,16,12,20,11,20,16,17,21,10,22,6,19,4,9},{8,11,15,13,14,16,10,16}},
	Shrug={{2,12,4,9,7,11},{17,11,20,9,22,12},{8,19,12,17,16,19}},
	Groove={{9,18,9,6,20,3,20,15},{9,9,20,6},loop(6,18,3),loop(17,15,3)},
	Bow={{4,11,12,16,20,11},{4,6,12,11,20,6}},
	Cheer={{3,8,5,3,9,6,12,2,15,6,19,3,21,8,18,18,6,18,3,8},{7,21,17,21}},
}
local dots={Characters={{12,7,8.5}},Wheel={{11,5,5}},Shrug={{9,6,3},{15,6,3}}}
function Icons.path(parent,line,color,width,alpha)
	local pts={}
	for i=1,#line,2 do
		table.insert(pts,Path2DControlPoint.new(UDim2.fromScale(line[i]/24,line[i+1]/24)))
	end
	local path=Instance.new("Path2D")
	path.Color3=color path.Thickness=width
	path:SetControlPoints(pts)
	if alpha then Instance.new("UIGradient",path).Transparency=NumberSequence.new(alpha) end
	path.Parent=parent
	return path
end
function Icons.draw(parent,name,x,y,size,color,weight)
	local o=Instance.new("Frame")
	o.Name="Icon" o.Size=UDim2.fromOffset(size,size)
	o.Position=UDim2.fromOffset(x,y) o.BackgroundTransparency=1
	o.Parent=parent
	local tint=color or Color3.new(1,1,1)
	local width=weight or (if name=="Wheel" or name=="Search" then 3.25 elseif name=="Settings" then 2.25 else 2.05)
	for _,line in paths[name] do Icons.path(o,line,tint,width) end
	for _,d in dots[name] or {} do
		local f=Instance.new("Frame")
		f.AnchorPoint=Vector2.new(0.5,0.5)
		f.Position=UDim2.fromScale(d[1]/24,d[2]/24) f.Size=UDim2.fromScale(d[3]/24,d[3]/24)
		f.BorderSizePixel=0 f.BackgroundColor3=tint
		Instance.new("UICorner",f).CornerRadius=UDim.new(0.5,0)
		f.Parent=o
	end
	return o
end
return Icons
