-- Original two-tone vector paths. Each path is {signed width, x1,y1, x2,y2, ...} in 100-unit space.
local marks = {
	Kor = {
		{{9,17,77,34,46,57,24,76,22,85,38,79,55,59,69,17,77},{-7,9,56,23,31,44,17},{-6,43,88,71,78},{-9,57,48,65,41}},
		{{9,25,76,47,65,60,40,54,16},{7,36,35,54,14,78,27},{-6,13,59,25,36},{-6,68,74,80,51,79,40},{-5,40,89,56,81}},
		{{8,12,72,32,68,42,56,49,79,62,61,87,69},{8,50,13,50,39},{-6,14,28,31,47},{-6,85,22,67,46},{-5,22,83,32,81},{-5,72,80,81,84}},
		{{8,48,89,29,81,19,64,21,42,33,52,48,30,49,9,70,33,76,51,83,43,84,66,72,82,48,89},{-9,44,74,53,54,61,73}},
	},
	Seren = {
		{{8,11,75,49,49,35,40,84,16,57,47,69,54,11,75},{-6,9,28,26,28},{-6,67,76,88,76}},
		{{8,18,79,35,46,55,58,79,20},{7,56,23,81,17,82,41},{-6,12,52,22,31,39,17},{-6,51,84,71,74,83,59}},
		{{8,19,58,37,37,51,65,79,38},{-10,12,61,17,61},{-10,80,34,85,34},{-5,26,20,46,11},{-5,55,86,76,76}},
		{{9,60,8,21,55,47,55,37,91,81,39,54,39,60,8},{-6,13,36,25,19},{-6,74,81,88,63}},
	},
	Vex = {
		{{7,8,28,28,49,8,72},{7,92,28,72,49,92,72},{-8,49,22,57,49,49,77,41,49,49,22}},
		{{8,22,55,26,35,41,22,63,22,78,38,79,58,66,74,45,78,30,69,22,55},{-7,42,56,55,41},{-5,12,46,17,27,31,14},{-5,65,86,79,78,88,62}},
		{{8,70,12,43,22,25,40,21,61,32,79,55,88,41,67,42,47,52,30,70,12},{-6,59,62,87,33},{-5,70,72,87,54}},
		{{8,11,49,29,30,51,23,72,31,89,49,71,67,51,74,29,67,11,49},{-10,50,39,50,57},{-5,26,13,34,19},{-5,66,81,74,87}},
	},
	Tala = {
		{{7,30,72,49,26,65,11,65,36,30,72},{-6,13,61,17,32,28,24,25,47,13,61},{-6,44,85,75,56,89,54,78,71,44,85}},
		{{8,14,74,48,61,76,28,86,25,76,53,55,70,14,74},{-6,12,42,36,32},{-5,21,54,46,42},{-5,52,84,82,78}},
		{{7,14,52,22,66,47,75,73,68,88,50,75,40},{7,28,41,12,51},{-7,49,12,61,33,49,56,38,33,49,12},{-5,30,84,49,89,67,84}},
		{{7,50,9,50,91},{7,15,30,85,70},{7,15,70,85,30},{-6,33,16,50,29,67,16},{-6,33,84,50,71,67,84},{-6,13,47,25,36,26,21},{-6,74,79,75,64,87,53}},
	},
}

local function draw(parent, kit, slot, color)
	local paths=assert(marks[kit] and marks[kit][slot],"Missing ability drawing")
	local layer=Instance.new("Frame")
	layer.Name="AbilityMark"
	layer.BackgroundTransparency=1
	layer.Size=UDim2.fromScale(1,1)
	layer.Parent=parent
	local widths={}
	for _,points in paths do
		assert(#points>=5 and #points%2==1 and points[1]~=0,"Invalid mark")
		local line=Instance.new("Path2D")
		line.Color3=if points[1]<0 then color else Color3.fromRGB(255,252,246)
		line.ZIndex=parent.ZIndex+1
		local curve={}
		for n=2,#points,2 do
			table.insert(curve,Path2DControlPoint.new(UDim2.fromScale(points[n]/100,points[n+1]/100)))
		end
		line:SetControlPoints(curve)
		widths[line]=math.abs(points[1])
		line.Parent=layer
	end
	local function resize()
		local size=math.min(layer.AbsoluteSize.X,layer.AbsoluteSize.Y)
		for line,width in widths do line.Thickness=math.clamp(width*size/88,1.9,7) end
	end
	layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	return layer
end
return {draw=draw, marks=marks}
