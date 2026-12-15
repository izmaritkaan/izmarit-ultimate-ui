-- Mount a reviewed reference inside a Frame with the same aspect ratio as the source.
-- The caller supplies callbacks and may replace any placeholder with project artwork.
local M = {}
local function color(value)
	return Color3.fromHex(value:sub(2))
end

function M.mount(host, spec, actions)
	local root = Instance.new("Frame")
	root.Name = "ReferenceLayer"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1,1)
	local controls, bounds, sizes = {}, {}, {}
	local function resize()
		local scale = math.min(host.AbsoluteSize.X/spec.size[1], host.AbsoluteSize.Y/spec.size[2])
		for obj, fields in sizes do
			for prop, px in fields do
				if prop == "CornerRadius" then
					obj.CornerRadius = UDim.new(0, px*scale)
				else
					obj[prop] = math.max(1, px*scale)
				end
			end
		end
	end
	for z, row in spec.controls do
		local s, b = row.style, row.box
		local parent = row.parent and controls[row.parent] or root
		local p = row.parent and bounds[row.parent] or {0,0,spec.size[1],spec.size[2]}
		local isButton = row.role == "button"
		local hasText = s.text ~= nil or row.role == "label" or row.role == "key"
		local node = Instance.new(if isButton then "TextButton" elseif hasText then "TextLabel" else "Frame")
		node.Name = row.name
		node.Position = UDim2.fromScale((b[1]-p[1])/p[3], (b[2]-p[2])/p[4])
		node.Size = UDim2.fromScale(b[3]/p[3], b[4]/p[4])
		node.BorderSizePixel = 0
		node.ZIndex = z
		node.BackgroundTransparency = s.transparency or (if s.fill then 0 else 1)
		if s.fill then node.BackgroundColor3 = color(s.fill) end
		local ink = color(s.ink or "#FFFFFF")
		if hasText or isButton then
			node.Text = s.text or ""
			node.TextColor3 = ink
			node.TextScaled = s.textSize == nil
			if s.textSize then sizes[node] = {TextSize=s.textSize} end
		end
		if isButton then
			node.AutoButtonColor = false
			local handler = actions and actions[row.name]
			node.Interactable = handler ~= nil
			node.Selectable = handler ~= nil
			if handler then node.Activated:Connect(handler) end
		end
		if s.radius then
			local corner = Instance.new("UICorner",node)
			sizes[corner] = {CornerRadius=s.radius}
		end
		if s.border then
			local border = Instance.new("UIStroke",node)
			border.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			border.Color = color(s.border)
			sizes[border] = {Thickness=s.stroke or 1}
		end
		for _, line in row.paths do
			local curve = Instance.new("Path2D")
			curve.Name = "ReferenceInk"
			curve.ZIndex = z
			curve.Color3 = ink
			local points = {}
			for i=1,#line,2 do
				points[#points+1] = Path2DControlPoint.new(UDim2.fromScale(line[i]/100,line[i+1]/100))
			end
			curve:SetControlPoints(points)
			sizes[curve] = {Thickness=s.stroke or 1}
			curve.Parent = node
		end
		controls[row.name],bounds[row.name] = node,b
		node.Parent = parent
	end
	root.Parent = host
	root:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
	resize()
	return root, controls
end
return M
