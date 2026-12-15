--!strict
-- UIAnimator: tag-driven UI motion for Roblox. Verify input and timing in the target experience.
-- Put this ModuleScript in StarterPlayerScripts (or next to your UI LocalScript), then in ONE LocalScript:
--     local UIAnimator = require(script.Parent:WaitForChild("UIAnimator"))
--     UIAnimator.Init()
--     UIAnimator.show(panel) / UIAnimator.hide(panel)     -- panel = CanvasGroup
-- Tags (CollectionService, add them in Studio's Tag Editor or with AddTag):
--     "UIButton"   any TextButton/ImageButton: hover 1.04, press 0.96, stroke brighter, Shine sweep, sounds
--     "UIAmbient"  a Frame/ImageLabel (NOT a TextButton) with a UIGradient child: slow rotation (rarity frames)
-- Child names it looks for on a UIButton: UIStroke (any name), "Shine" (a Frame with a UIGradient, ClipsDescendants
-- on the button, UICorner on the Shine). Never put a UIGradient on a TextButton itself.
-- Hover reacts only when PreferredInput is KeyboardAndMouse (a touch tap fires MouseEnter without MouseLeave, so the
-- button would stay enlarged); gamepad selection always focuses. GuiService.ReducedMotionEnabled snaps scale changes
-- and skips Shine and UIAmbient; fades stay. Sound ids below are EMPTY on purpose: fill verified ids.

local CollectionService = game:GetService("CollectionService")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local CFG = {
	startScale = 0.95, -- never from 0: 0.9-0.97 plus fade reads as "arriving", lower reads as "popping"
	hoverScale = 1.04,
	pressScale = 0.96,
	ambientDegPerSec = 25,
	enter = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	exit = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), -- exits are shorter and never ease-in
	fade = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	hover = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	press = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	release = TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
	shine = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
	strokeBoost = 0.4, -- Transparency removed from the stroke on hover
	sounds = { hover = "", click = "", open = "", close = "" }, -- "rbxassetid://<id>"; empty = silent
}

local sounds: { [string]: Sound } = {}
for name, id in CFG.sounds do
	if id ~= "" then
		local s = Instance.new("Sound")
		s.Name = "UI_" .. name
		s.SoundId = id
		s.Volume = 0.4
		s.Parent = SoundService
		sounds[name] = s
	end
end

local function play(name: string)
	local s = sounds[name]
	if s then
		s.TimePosition = 0
		s:Play()
	end
end

local function scaleOf(gui: GuiObject): UIScale
	local existing = gui:FindFirstChildOfClass("UIScale")
	if existing then
		return existing
	end
	local made = Instance.new("UIScale")
	made.Parent = gui
	return made
end

local generation: { [Instance]: number } = setmetatable({}, { __mode = "k" }) :: any

local UIAnimator = {}

function UIAnimator.show(panel: CanvasGroup)
	generation[panel] = (generation[panel] or 0) + 1
	local scale = scaleOf(panel)
	panel.GroupTransparency = 1
	panel.Visible = true
	play("open")
	if GuiService.ReducedMotionEnabled then
		scale.Scale = 1
	else
		scale.Scale = CFG.startScale
		TweenService:Create(scale, CFG.enter, { Scale = 1 }):Play()
	end
	TweenService:Create(panel, CFG.fade, { GroupTransparency = 0 }):Play()
end

function UIAnimator.hide(panel: CanvasGroup)
	local id = (generation[panel] or 0) + 1
	generation[panel] = id
	play("close")
	if not GuiService.ReducedMotionEnabled then
		TweenService:Create(scaleOf(panel), CFG.exit, { Scale = CFG.startScale }):Play()
	end
	local fade = TweenService:Create(panel, CFG.exit, { GroupTransparency = 1 })
	fade.Completed:Once(function()
		if generation[panel] == id then -- a newer show() cancels this hide
			panel.Visible = false
		end
	end)
	fade:Play()
end

local function wireButton(btn: GuiButton)
	local scale = scaleOf(btn)
	local stroke = btn:FindFirstChildOfClass("UIStroke")
	local baseStroke = if stroke then stroke.Transparency else 0
	local shine = btn:FindFirstChild("Shine")
	local shineGradient = if shine then shine:FindFirstChildOfClass("UIGradient") else nil
	local hovering = false

	local function scaleTo(target: number, info: TweenInfo)
		if GuiService.ReducedMotionEnabled then
			TweenService:Create(scale, TweenInfo.new(0), { Scale = target }):Play() -- also cancels a running scale tween
		else
			TweenService:Create(scale, info, { Scale = target }):Play()
		end
	end
	local function strokeTo(transparency: number)
		if stroke then
			TweenService:Create(stroke, CFG.hover, { Transparency = math.max(transparency, 0) }):Play()
		end
	end

	local function focus()
		hovering = true
		scaleTo(CFG.hoverScale, CFG.hover)
		strokeTo(baseStroke - CFG.strokeBoost)
		play("hover")
		if shineGradient and not GuiService.ReducedMotionEnabled then
			shineGradient.Offset = Vector2.new(-1, 0)
			TweenService:Create(shineGradient, CFG.shine, { Offset = Vector2.new(1, 0) }):Play()
		end
	end
	btn.MouseEnter:Connect(function()
		if UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then
			focus()
		end
	end)
	btn.SelectionGained:Connect(focus)
	local function blur()
		hovering = false
		scaleTo(1, CFG.hover)
		strokeTo(baseStroke)
	end
	btn.MouseLeave:Connect(blur)
	btn.SelectionLost:Connect(blur)
	btn.MouseButton1Down:Connect(function()
		scaleTo(CFG.pressScale, CFG.press)
	end)
	btn.MouseButton1Up:Connect(function()
		scaleTo(if hovering then CFG.hoverScale else 1, CFG.release)
	end)
	btn.Activated:Connect(function()
		play("click")
	end)
end

local ambient: { [UIGradient]: boolean } = {}
local ambientConnection: RBXScriptConnection? = nil

local function startAmbient()
	if ambientConnection then
		return
	end
	ambientConnection = RunService.Heartbeat:Connect(function(dt: number)
		local any = false
		local still = GuiService.ReducedMotionEnabled
		for gradient in ambient do
			if gradient:IsDescendantOf(game) then
				if not still then
					gradient.Rotation = (gradient.Rotation + CFG.ambientDegPerSec * dt) % 360
				end
				any = true
			else
				ambient[gradient] = nil
			end
		end
		if not any and ambientConnection then
			ambientConnection:Disconnect()
			ambientConnection = nil
		end
	end)
end

local function bindTag(tag: string, handler: (Instance) -> ())
	for _, inst in CollectionService:GetTagged(tag) do
		handler(inst)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(handler)
end

local initialized = false

function UIAnimator.Init()
	if initialized then
		return
	end
	initialized = true
	bindTag("UIButton", function(inst)
		if inst:IsA("GuiButton") then
			wireButton(inst)
		end
	end)
	bindTag("UIAmbient", function(inst)
		if inst:IsA("TextButton") then
			warn("UIAmbient: a UIGradient on a TextButton is banned; put it on a child Frame/ImageLabel", inst:GetFullName())
			return
		end
		local gradient = inst:FindFirstChildOfClass("UIGradient")
		if gradient then
			ambient[gradient] = true
			startAmbient()
		end
	end)
end

return UIAnimator
