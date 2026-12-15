-- DuskVista | one procedural RGBA painting, generated once on the client.
-- The drawing function accepts a yield callback to distribute work across frames.
local Vista = {}
local W, H = 896, 504
local function rgb(r, g, b)
	return 4278190080 + math.clamp(math.floor(r), 0, 255)
		+ math.clamp(math.floor(g), 0, 255) * 256 + math.clamp(math.floor(b), 0, 255) * 65536
end

function Vista.paint(pause)
	local pixels = buffer.create(W * H * 4)
	local noise = math.noise
	local function pixel(x, y, color)
		if x >= 0 and x < W and y >= 0 and y < H then
			buffer.writeu32(pixels, 4 * (math.floor(y) * W + math.floor(x)), color)
		end
	end
	local function line(x, y, x2, y2, color)
		local n = math.max(1, math.ceil(math.max(math.abs(x2 - x), math.abs(y2 - y))))
		for i = 0, n do
			pixel(x + (x2 - x) * i / n, y + (y2 - y) * i / n, color)
		end
	end
	local seed = 1523
	local function random()
		seed = seed * 16807 % 2147483647
		return seed / 2147483647
	end

	-- Copper sky. The pale disk is low enough to silhouette the eastern keep.
	local sunX, sunY = 629, 172
	for y = 0, 313 do
		local horizon = math.min(1, y / 250)
		for x = 0, W - 1 do
			local distance = math.sqrt((x - sunX)^2 + (y - sunY)^2)
			local light = math.max(0, 1 - distance / 324)^2
			local vapor = noise(x / 175, y / 32, 1.7) + 0.42 * noise(x / 71, y / 11, 0.7)
			local streak = math.max(0, vapor + 0.12) * (1 - horizon * 0.45)
			local v = random() * 7 - 3 - streak * 62
			local r = 58 + 174 * horizon + 109 * light + v
			local g = 55 + 102 * horizon + 82 * light + v
			local b = 69 + 49 * horizon + 30 * light + v
			if distance < 67 then
				r, g, b = 255 + v * 0.26, 239 + v * 0.52, 185 + v
			end
			pixel(x, y, rgb(r, g, b))
		end
		if y % 16 == 0 then pause() end
	end

	local function pine(x, base, size, color)
		line(x, base, x, base - size, color)
		for k = 2, size - 1 do
			local reach = k * (0.07 + 0.14 * random())
			line(x - reach, base - size + k, x, base - size + k - reach * 0.8, color)
			line(x, base - size + k - reach * 0.7, x + reach, base - size + k, color)
		end
	end
	-- Each ridge has its own profile, light-facing facets and atmospheric fade.
	local function ridge(points, roughness, tone, trees, bottom)
		local index, prev = 1, 0
		for x = 0, W - 1 do
			if x > points[index + 2] then index += 2 end
			local a, b, c, d = points[index], points[index+1], points[index+2], points[index+3]
			local depth = (b + (d-b) * (x-a) / (c-a))
			local top = math.floor(depth + roughness * (noise(x/54, tone/91, 1.3) * 0.56
				+ noise(x/12, 0.3, 0.5) * 0.25 + noise(x/3, 0.8, 2.4) * 0.12))
			local facet = math.clamp((prev - top) * 1.6, -5, 5)
			local base = tone + facet + random() * 2
			local shade = rgb(base * 1.18 + 6, base * 0.8 + 6, base * 0.72 + 16)
			for y = top, bottom do
				if y > top and (y - top) % 6 == 0 then
					local mist = math.clamp((y - top)/100, 0, 1) * tone * 0.42
					local t = tone + mist + facet * math.max(0, 1 - (y - top)/28) + random() * 3
						+ noise((x + y*0.45)/10, y/36, tone*0.01)*tone*0.12
					shade = rgb(t * 1.18 + 6, t * 0.8 + 6, t * 0.72 + 16)
				end
				pixel(x, y, shade)
			end
			if trees > 0 and random() < 0.29 then
				pine(x, top + 2, math.floor(trees * (0.25 + random() * 0.75)), rgb(base+6,base*0.8+6,base*0.72+16))
			end
			prev = top
			if x % 96 == 0 then pause() end
		end
	end
	ridge({0,130, 386,190, 493,127, 571,212, 657,248, 795,155, 896,205}, 55, 149, 0, 313)
	ridge({0,200, 342,117, 430,225, 502,192, 615,273, 755,227, 896,133}, 44, 106, 0, 313)
	ridge({0,213, 376,190, 545,272, 640,300, 730,259, 822,235, 896,203}, 29, 69, 12, 313)

	local shadow, stone = rgb(51,38,44), rgb(93,57,47)
	local trim, lit = rgb(194,111,62), rgb(255,191,93)
	local function tower(x, foot, width, height, spire)
		local top = foot - height
		local half = math.floor(width / 2)
		for i = -half, half do
			local wall = if i == -half then trim elseif i < -half * 0.38 then stone else shadow
			line(x+i, top, x+i, foot, wall)
			if spire > 0 then
				local peak = top - (1 - math.abs(i)/half) * spire
				line(x+i, peak, x+i, top, if i < -half * 0.18 then stone else shadow)
			end
		end
		for j = 0, 3 do
			line(x-half-2, top+j, x+half+2, top+j, shadow)
		end
		if spire == 0 then
			for i = -half, half, 4 do
				line(x+i,top-3,x+i,top,shadow)
				line(x+i+1,top-3,x+i+1,top,shadow)
			end
		end
		for i = -half + 3, half-1, 5 do
			for y = top + 8, foot-3, 12 do
				line(x+i, y, x+i, y+3, if random() < 0.26 then lit else rgb(37,28,36))
			end
		end
	end
	tower(708,246,68,47,0)
	tower(683,222,14,51,25)
	tower(713,221,23,69,42)
	tower(729,223,10,47,22)
	tower(697,232,19,52,0)
	tower(746,250,16,39,17)
	tower(668,252,13,43,16)
	tower(716,243,28,38,0)
	line(713,110,713,84,shadow)
	for x = 0, 37 do
		local y = 85 + math.sin(x * 0.18) * 2 + x * 0.1
		line(712-x,y,712-x,y+11-x*0.25,rgb(159,48,32))
	end
	for i = 0, 8 do
		local x, y = 508 + 85*random(), 89 + random()*60
		local w = 2 + 4*random()
		line(x-w,y-2,x,y+1,shadow)
		line(x,y+1,x+w,y-1,shadow)
	end
	ridge({0,248, 367,218, 515,295, 557,319, 616,303, 665,242, 703,218, 758,243, 837,276, 896,230}, 23, 37, 7, 313)
	for y = 314, H-1 do
		local band = math.max(0, 1 - (y-314)/95)
		local shimmer = random()
		for x = 0, W-1 do
			local f = math.max(0, 1 - math.abs(x-sunX + (shimmer-0.5)*95)/143)
			local glare = f*f * band * (1 + 0.52*noise(x/24,y*0.61,1.8))
			local grain = random()*7 + shimmer*9
			pixel(x,y,rgb(40+84*band+117*glare+grain,30+57*band+85*glare+grain,44+39*band+38*glare+grain))
		end
		if y % 16 == 0 then pause() end
	end
	ridge({0,162, 247,219, 391,276, 466,359, 553,382, 605,449, 704,385, 813,313, 896,282}, 32, 18, 31, H-1)
	ridge({0,293, 356,331, 512,433, 629,475, 718,421, 820,393, 896,357}, 22, 7, 54, H-1)
	return pixels
end

-- Use behind the navigation, under a separate readability scrim.
function Vista.mount(parent)
	local tweenService = game:GetService("TweenService")
	local guiService = game:GetService("GuiService")
	local root = Instance.new("Frame")
	root.Name = "DuskVista"
	root.Size = UDim2.fromScale(1,1)
	root.BackgroundColor3 = Color3.fromRGB(51,35,45)
	root.BorderSizePixel = 0
	root.ClipsDescendants = true
	root.Parent = parent
	local sky = Instance.new("UIGradient")
	sky.Rotation = 90
	sky.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(58,54,70)),
		ColorSequenceKeypoint.new(0.48, Color3.fromRGB(213,137,92)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(29,22,32)),
	})
	root.BackgroundColor3 = Color3.new(1,1,1)
	sky.Parent = root
	local art = Instance.new("ImageLabel")
	art.Name = "Valley"
	art.Size = UDim2.fromScale(1.045,1.045)
	art.Position = UDim2.fromScale(-0.032,-0.023)
	art.BackgroundTransparency = 1
	art.ImageTransparency = 1
	art.ScaleType = Enum.ScaleType.Crop
	art.Parent = root
	local veil = Instance.new("Frame")
	veil.Name = "RakingLight"
	veil.Size = UDim2.fromScale(1,1)
	veil.BorderSizePixel = 0
	veil.BackgroundColor3 = Color3.fromRGB(255,198,125)
	veil.Parent = root
	local ray = Instance.new("UIGradient")
	ray.Rotation = 26
	ray.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0,1), NumberSequenceKeypoint.new(0.48,1),
		NumberSequenceKeypoint.new(0.56,0.91), NumberSequenceKeypoint.new(0.6,0.98),
		NumberSequenceKeypoint.new(0.64,0.84), NumberSequenceKeypoint.new(0.76,1),
		NumberSequenceKeypoint.new(1,1),
	})
	ray.Parent = veil
	local image
	local disposed = false
	local running = false
	local connections = {}
	local motion = {}
	local function drift(object, duration, goal)
		local info = TweenInfo.new(duration,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true)
		table.insert(motion,tweenService:Create(object,info,goal))
	end
	drift(art, 19, {Position=UDim2.fromScale(-0.009,-0.015)})
	drift(ray, 11, {Offset=Vector2.new(0.09,0.02)})
	local function refresh()
		local active = parent.Enabled and root.Visible and not root:GetAttribute("Paused") and not guiService.ReducedMotionEnabled
		if active == running then return end
		running = active
		for _, animation in motion do
			if active then animation:Play() else animation:Pause() end
		end
	end
	local function release()
		if disposed then return end
		disposed = true
		for _, c in connections do c:Disconnect() end
		for _, t in motion do t:Cancel() end
		if image then image:Destroy() end
	end
	table.insert(connections,parent:GetPropertyChangedSignal("Enabled"):Connect(refresh))
	table.insert(connections,root:GetPropertyChangedSignal("Visible"):Connect(refresh))
	table.insert(connections,guiService:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(refresh))
	table.insert(connections,root:GetAttributeChangedSignal("Paused"):Connect(refresh))
	table.insert(connections,root.Destroying:Connect(release))
	refresh()
	task.defer(function()
		local ok, reason = pcall(function()
			if disposed then return end
			image = game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(W,H)})
			if not image then return end
			local deadline = os.clock() + 0.004
			local pixels = Vista.paint(function()
				if os.clock() > deadline then
					task.wait()
					if disposed then error("closed") end
					deadline = os.clock() + 0.004
				end
			end)
			image:WritePixelsBuffer(Vector2.zero, Vector2.new(W,H), pixels)
			art.ImageContent = Content.fromObject(image)
			if guiService.ReducedMotionEnabled then
				art.ImageTransparency = 0
			else
				tweenService:Create(art,TweenInfo.new(0.55),{ImageTransparency=0}):Play()
			end
		end)
		if not ok and not disposed then
			if image then image:Destroy() image = nil end
			warn("DuskVista: using sky fallback", reason)
		end
	end)
	return root
end

return Vista

