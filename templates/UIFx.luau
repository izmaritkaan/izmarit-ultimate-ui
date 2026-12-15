--!strict
-- UIFx: lighting and effects helpers for Roblox UI. NOT run-tested (no Luau runtime here, Studio Play was off).
-- Put this ModuleScript next to UIAnimator (StarterPlayerScripts) and require it from a LocalScript:
--     local UIFx = require(script.Parent:WaitForChild("UIFx"))
--     local stopPulse = UIFx.pulseGlow(card, ACCENT)          -- hero element only, returns a stop function
--     local sparks = UIFx.makeSparks(card, ACCENT); UIFx.burst(sparks, 16)
--     UIFx.openScene() ... UIFx.closeScene()                    -- blur + grade + bloom behind a full-screen menu
--     UIFx.lightIcon(viewportFrame)                              -- same light direction on every 3D icon
-- Rules this file serves: ref/lighting-fx.md section 4. Colours are passed IN from the palette ramp; there are no
-- colour defaults here on purpose (no raw neon, no pure white, no #000000).
-- ParticleEmitter2D and UIShadow are new classes: every use is guarded so an older client does not error.

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local UIFx = {}

local CFG = {
	glowPulse = TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
	sceneIn = TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	sceneOut = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
	-- target look of an open full-screen menu; tune per game, then keep it
	blurSize = 14,
	saturation = -0.12,
	contrast = 0.06,
	bloomIntensity = 0.5,
	bloomSize = 24,
	bloomThreshold = 1.0,
	glowTransparencyLow = 0.55, -- shadow transparency range of the pulse (10 to 15 percent brightness swing)
	glowTransparencyHigh = 0.7,
}

-- Coloured glow behind an element: a UIShadow (never on text; use Mode=Text with a dark colour for text).
-- Needs a dark panel behind the element or the glow vanishes.
function UIFx.addGlow(target: GuiObject, color: Color3, blur: number?): Instance?
	local ok, shadow = pcall(Instance.new, "UIShadow")
	if not ok then
		return nil
	end
	local s = shadow :: any
	s.Name = "Glow"
	s.Color = color
	s.Transparency = CFG.glowTransparencyHigh
	s.BlurRadius = UDim.new(blur or 0.2, 0)
	s.Spread = UDim2.fromScale(0.02, 0.02)
	s.Parent = target
	return shadow
end

-- Slow pulse for the ONE hero element. Returns stop(); call it when the element hides.
function UIFx.pulseGlow(target: GuiObject, color: Color3): () -> ()
	local glow = UIFx.addGlow(target, color)
	if not glow then
		return function() end
	end
	local tween = TweenService:Create(glow, CFG.glowPulse, { Transparency = CFG.glowTransparencyLow })
	tween:Play()
	return function()
		tween:Cancel()
		glow:Destroy()
	end
end

-- Spark emitter on a GuiObject. Sizes are PIXELS (half size), so they come from AbsoluteSize.
-- Not enabled: call burst() on events (hit, reward, level up). Lifetime stays under 1.2 s.
function UIFx.makeSparks(parent: GuiObject, color: Color3): Instance?
	local ok, emitter = pcall(Instance.new, "ParticleEmitter2D")
	if not ok then
		return nil
	end
	local e = emitter :: any
	local px = math.max(3, parent.AbsoluteSize.Y * 0.012)
	e.Name = "Sparks"
	e.Enabled = false
	e.Rate = 0
	e.Lifetime = NumberRange.new(0.6, 1.1)
	e.Speed = NumberRange.new(px * 12, px * 28)
	e.SpreadAngle = 360
	e.Drag = 1.2
	e.Blend = 0.7
	e.Color = ColorSequence.new(color)
	e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, px), NumberSequenceKeypoint.new(1, 0) })
	e.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.7, 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	-- e.TextureContent: set a soft dot (your own radial texture). Empty = default square.
	e.Parent = parent
	return emitter
end

function UIFx.burst(emitter: Instance?, count: number?)
	if emitter then
		(emitter :: any):Emit(count or 12)
	end
end

-- Vignette from four edge frames (UIGradient is linear, not radial). `color` = a dark ramp value, never #000000.
function UIFx.addVignette(screen: GuiObject, color: Color3, strength: number?): Frame
	local root = Instance.new("Frame")
	root.Name = "Vignette"
	root.BackgroundTransparency = 1
	root.Size = UDim2.fromScale(1, 1)
	root.Active = false
	root.ZIndex = 0
	local a = strength or 0.35 -- transparency at the edge, lower = darker
	local edges: { { any } } = {
		{ UDim2.fromScale(1, 0.25), UDim2.fromScale(0, 0), 90 },
		{ UDim2.fromScale(1, 0.25), UDim2.fromScale(0, 0.75), 270 },
		{ UDim2.fromScale(0.2, 1), UDim2.fromScale(0, 0), 0 },
		{ UDim2.fromScale(0.2, 1), UDim2.fromScale(0.8, 0), 180 },
	}
	for _, d in edges do
		local f = Instance.new("Frame")
		f.BackgroundColor3 = color
		f.BorderSizePixel = 0
		f.Active = false
		f.Size = d[1]
		f.Position = d[2]
		local g = Instance.new("UIGradient")
		g.Rotation = d[3]
		g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, a), NumberSequenceKeypoint.new(1, 1) })
		g.Parent = f
		f.Parent = root
	end
	root.Parent = screen
	return root
end

-- Lit 3D icon: one light direction for every ViewportFrame on the screen (top-left).
function UIFx.lightIcon(viewport: ViewportFrame, lightColor: Color3?, ambient: Color3?)
	viewport.LightDirection = Vector3.new(-0.6, -1, -0.5)
	if lightColor then
		viewport.LightColor = lightColor
	end
	if ambient then
		viewport.Ambient = ambient
	end
end

-- Brief world light for a GFX hit/pickup: a PointLight that fades out in under 0.4 s, then removes itself.
function UIFx.flashLight(part: BasePart, color: Color3, range: number?)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Range = range or 12
	light.Brightness = 3
	light.Parent = part
	local t = TweenService:Create(light, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Brightness = 0 })
	t.Completed:Once(function()
		light:Destroy()
	end)
	t:Play()
end

-- Post effects for a menu that covers the world. We create our own effects, so closing just removes them.
local scene: { blur: BlurEffect, grade: ColorCorrectionEffect, bloom: BloomEffect }? = nil

function UIFx.openScene()
	if scene then
		return
	end
	local blur = Instance.new("BlurEffect")
	blur.Name = "UIFx_Blur"
	blur.Size = 0
	local grade = Instance.new("ColorCorrectionEffect")
	grade.Name = "UIFx_Grade"
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "UIFx_Bloom"
	bloom.Intensity = 0
	bloom.Size = CFG.bloomSize
	bloom.Threshold = CFG.bloomThreshold
	blur.Parent = Lighting
	grade.Parent = Lighting
	bloom.Parent = Lighting
	scene = { blur = blur, grade = grade, bloom = bloom }
	TweenService:Create(blur, CFG.sceneIn, { Size = CFG.blurSize }):Play()
	TweenService:Create(grade, CFG.sceneIn, { Saturation = CFG.saturation, Contrast = CFG.contrast }):Play()
	TweenService:Create(bloom, CFG.sceneIn, { Intensity = CFG.bloomIntensity }):Play()
end

function UIFx.closeScene()
	local s = scene
	if not s then
		return
	end
	scene = nil
	TweenService:Create(s.blur, CFG.sceneOut, { Size = 0 }):Play()
	TweenService:Create(s.grade, CFG.sceneOut, { Saturation = 0, Contrast = 0 }):Play()
	local last = TweenService:Create(s.bloom, CFG.sceneOut, { Intensity = 0 })
	last.Completed:Once(function()
		s.blur:Destroy()
		s.grade:Destroy()
		s.bloom:Destroy()
	end)
	last:Play()
end

return UIFx
