-- The parent must be square. Destroy the returned layer when replacing an icon.
local WHITE=Color3.fromRGB(255,252,246)
local function new(class,props,parent)
	local object=Instance.new(class)
	for key,value in props do object[key]=value end
	object.Parent=parent
	return object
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
	u.gl:ClearAllChildren()
	u.paths={}
	for _,points in (SKILL_ART[kit] or SKILL_ART.Kor)[index] do
		for _,curve in ribbon(points) do
			local path=new("Path2D",{Name="Ink",ZIndex=if points[1]==0 then 6 else 5,Thickness=1.6},u.gl)
			path:SetControlPoints(curve)
			u.paths[path]=points[1]
		end
	end
end
local function styleSkill(u)
	for path,role in u.paths or {} do
		path.Thickness=math.clamp(u.gl.AbsoluteSize.X*0.033,1.1,3)
		path.Color3=if role==0 then Color3.fromRGB(35,33,36)
			elseif u.ult then (if u.ready then Color3.fromRGB(255,222,151) elseif role==-1 then Color3.fromRGB(209,177,121) else Color3.fromRGB(185,182,174))
			elseif role==-1 then Color3.fromRGB(164,163,157) else WHITE
	end
end

local function draw(parent,kit,index,ready)
	assert(SKILL_ART[kit] and SKILL_ART[kit][index],"Choose a kit and a slot from 1 to 4")
	local layer=new("Frame",{Name="Symbol",Size=UDim2.fromScale(1,1),BackgroundTransparency=1},parent)
	local u={gl=layer,ult=index==4,ready=ready~=false}
	paintSkill(u,kit,index)
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() styleSkill(u) end)
	styleSkill(u)
	return layer,function(on) u.ready=on styleSkill(u) end
end
return {draw=draw}
