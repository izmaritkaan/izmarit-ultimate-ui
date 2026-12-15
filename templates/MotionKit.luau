--!strict
-- MotionKit: functional motion patterns from web UI libraries, rebuilt for Roblox. ModuleScript next to UIAnimator.
-- Studied for patterns only, no code copied: Sonner and Vaul (Emil Kowalski), NumberFlow (Max Barvian),
-- Magic UI. Timing rules follow Emil Kowalski's animation standards (MIT).
-- Kept simple on purpose: every helper here answers a gameplay or navigation question. Decorative effects
-- (shimmer, border beams, ripples, text scramble, cursor magnet) were removed; top Roblox games keep UI flat.
-- There is no palette in this file. Every colour comes from the caller.
--
--   local Motion = require(path.MotionKit)
--   local setCoins = Motion.odometer(frame, digitCell)        setCoins(1250)
--   local toasts = Motion.toastStack(host, makeCard)           toasts.push("Quest complete")
--   local sheet = Motion.dragSheet(panel, grabber, onClosed)   sheet.open()
--   Motion.enter(lead, supports, decor)   Motion.exit(items)   Motion.marquee(strip, row)
--   Motion.nudge(cta)
-- GuiService.ReducedMotionEnabled keeps fades and drops movement everywhere in this file.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Motion = {}

local OUT = Enum.EasingDirection.Out

local function still(): boolean
	return GuiService.ReducedMotionEnabled
end
Motion.still = still

local function tween(obj: Instance, seconds: number, props: { [string]: any }, style: Enum.EasingStyle?, dir: Enum.EasingDirection?): Tween
	local tw = TweenService:Create(obj, TweenInfo.new(seconds, style or Enum.EasingStyle.Quint, dir or OUT), props)
	tw:Play()
	return tw
end

local function scaleOf(gui: GuiObject): UIScale
	local found = gui:FindFirstChildOfClass("UIScale")
	if found then
		return found
	end
	local made = Instance.new("UIScale")
	made.Parent = gui
	return made
end

local function chars(text: string): { string }
	local out = {}
	for _, code in utf8.codes(text) do
		table.insert(out, utf8.char(code))
	end
	return out
end

export type Spring = {
	set: (target: number, velocity: number?) -> (),
	snap: (value: number) -> (),
	stop: () -> (),
	value: () -> number,
}

-- Spring for anything a pointer touches (drag, cursor follow). Retargeting keeps the current velocity, so a
-- grabbed or redirected element never jumps. 260/25 = damping ratio ~0.78: one small settle, no wobble.
function Motion.spring(onStep: (number) -> (), onRest: ((number) -> ())?, stiffness: number?, damping: number?): Spring
	local k, c = stiffness or 260, damping or 25
	local value, velocity, target = 0, 0, 0
	local conn: RBXScriptConnection? = nil
	local function halt()
		if conn then
			conn:Disconnect()
			conn = nil
		end
	end
	local function snap(v: number)
		halt()
		value, velocity, target = v, 0, v
		onStep(v)
	end
	local function settle()
		snap(target)
		if onRest then
			onRest(target)
		end
	end
	local function set(v: number, v0: number?)
		target = v
		if v0 then
			velocity = v0
		end
		if still() then
			settle()
			return
		end
		if conn then
			return
		end
		conn = RunService.Heartbeat:Connect(function(dt)
			dt = math.min(dt, 1 / 30)
			velocity += (k * (target - value) - c * velocity) * dt
			value += velocity * dt
			if math.abs(target - value) < 0.05 and math.abs(velocity) < 2 then
				settle()
			else
				onStep(value)
			end
		end)
	end
	return { set = set, snap = snap, stop = halt, value = function()
		return value
	end }
end

-- NumberFlow odometer: every digit is a rolling strip, so a changing count reads as motion instead of a flicker.
-- cell = a TextLabel styled as ONE digit (font, size, colour, UIStroke). It becomes the hidden template.
-- host = an empty Frame; digits right-align in it. For values that change a few times a minute, not per frame.
function Motion.odometer(host: GuiObject, cell: TextLabel, format: ((number) -> string)?): (number) -> ()
	cell.Visible = false
	local row = Instance.new("UIListLayout")
	row.FillDirection = Enum.FillDirection.Horizontal
	row.HorizontalAlignment = Enum.HorizontalAlignment.Right
	row.VerticalAlignment = Enum.VerticalAlignment.Center
	row.SortOrder = Enum.SortOrder.LayoutOrder
	row.Parent = host
	local fmt = format or function(n: number): string
		return tostring(math.floor(n))
	end
	type Slot = { frame: Frame, strip: Frame?, char: string }
	local slots: { Slot } = {}

	local function glyph(parent: Instance, text: string, y: number, h: number): TextLabel
		local l = cell:Clone()
		l.Visible = true
		l.Text = text
		l.AnchorPoint = Vector2.zero
		l.Position = UDim2.fromScale(0, y)
		l.Size = UDim2.fromScale(1, h)
		l.Parent = parent
		return l
	end

	local function makeSlot(ch: string, order: number): Slot
		local f = Instance.new("Frame")
		f.Name = "Digit"
		f.BackgroundTransparency = 1
		f.ClipsDescendants = true
		f.LayoutOrder = order
		local w = cell.Size.X
		local digit = tonumber(ch)
		f.Size = if digit then cell.Size else UDim2.new(w.Scale * 0.45, w.Offset * 0.45, cell.Size.Y.Scale, cell.Size.Y.Offset)
		local strip: Frame? = nil
		if digit then
			local s = Instance.new("Frame")
			s.Name = "Strip"
			s.BackgroundTransparency = 1
			s.Size = UDim2.fromScale(1, 10)
			-- a new digit rolls up into place instead of popping in
			s.Position = UDim2.fromScale(0, -digit + (if still() then 0 else 0.6))
			for d = 0, 9 do
				glyph(s, tostring(d), d / 10, 0.1)
			end
			s.Parent = f
			tween(s, 0.45, { Position = UDim2.fromScale(0, -digit) })
			strip = s
		else
			glyph(f, ch, 0, 1)
		end
		f.Parent = host
		return { frame = f, strip = strip, char = ch }
	end

	return function(n: number)
		local list = chars(fmt(n))
		local count = #list
		for i = 1, count do -- i counts from the right, so units stay put when the number grows
			local ch = list[count - i + 1]
			local digit = tonumber(ch)
			local slot = slots[i]
			if slot and (if slot.strip then digit == nil else slot.char ~= ch) then
				slot.frame:Destroy()
				slot = nil
			end
			if not slot then
				slots[i] = makeSlot(ch, -i)
			elseif slot.strip and digit and slot.char ~= ch then
				slot.char = ch
				tween(slot.strip, if still() then 0 else 0.45, { Position = UDim2.fromScale(0, -digit) })
			end
		end
		for i = #slots, count + 1, -1 do
			slots[i].frame:Destroy()
			slots[i] = nil
		end
	end
end

-- Marquee (Magic UI): constant linear drift for tickers (patch notes, featured items). Pauses under the cursor
-- so it can be read; stops with reduced motion. row = child of viewport, AutomaticSize X, wider than viewport.
function Motion.marquee(viewport: GuiObject, row: GuiObject, pxPerSec: number?): () -> ()
	viewport.ClipsDescendants = true
	local twin = row:Clone()
	twin.Parent = row.Parent
	local speed = pxPerSec or 40
	local x, paused = 0, false
	local y = row.Position.Y
	local conns = {
		viewport.MouseEnter:Connect(function()
			paused = true
		end),
		viewport.MouseLeave:Connect(function()
			paused = false
		end),
		RunService.Heartbeat:Connect(function(dt)
			local span = row.AbsoluteSize.X + 32
			if paused or still() or not viewport.Visible or span <= 32 then
				return
			end
			x = (x + speed * dt) % span
			row.Position = UDim2.new(0, -x, y.Scale, y.Offset)
			twin.Position = UDim2.new(0, span - x, y.Scale, y.Offset)
		end),
	}
	return function()
		for _, conn in conns do
			conn:Disconnect()
		end
		twin:Destroy()
	end
end

-- Choreographed entrance: lead lands first, supports follow on shrinking gaps, decoration last.
-- The whole group finishes inside ~0.5 s however many items there are. CanvasGroups fade; others only scale.
local generation: { [GuiObject]: number } = setmetatable({}, { __mode = "k" }) :: any

local function arrive(gui: GuiObject, delay: number)
	local gen = (generation[gui] or 0) + 1
	generation[gui] = gen
	local s = scaleOf(gui)
	s.Scale = if still() then 1 else 0.96
	if gui:IsA("CanvasGroup") then
		gui.GroupTransparency = 1
	end
	task.delay(delay, function()
		if generation[gui] ~= gen then
			return -- an exit or a newer entrance took over
		end
		tween(s, 0.3, { Scale = 1 })
		if gui:IsA("CanvasGroup") then
			tween(gui, 0.22, { GroupTransparency = 0 })
		end
	end)
end

function Motion.enter(lead: GuiObject?, supports: { GuiObject }, decor: { GuiObject }?)
	if lead then
		arrive(lead, 0)
	end
	local n = #supports
	for i, gui in supports do
		local p = if n > 1 then (i - 1) / (n - 1) else 0
		arrive(gui, if still() then 0 else 0.06 + 0.16 * (1 - (1 - p) ^ 2))
	end
	for _, gui in decor or {} do
		arrive(gui, if still() then 0 else 0.26)
	end
end

-- Exit: everything at once, shorter than the entrance. Safe to call mid-entrance.
function Motion.exit(items: { GuiObject }, done: (() -> ())?)
	for _, gui in items do
		generation[gui] = (generation[gui] or 0) + 1
		if not still() then
			tween(scaleOf(gui), 0.15, { Scale = 0.97 })
		end
		if gui:IsA("CanvasGroup") then
			tween(gui, 0.15, { GroupTransparency = 1 })
		end
	end
	if done then
		task.delay(0.15, done)
	end
end

-- Attention nudge for an idle call to action: a short wiggle after 2.5 s, then every 6 s, while visible.
-- Uses Rotation, so it never fights UIAnimator's UIScale hover. Stops for good once the button is used.
function Motion.nudge(gui: GuiObject): () -> ()
	local alive = true
	local used: RBXScriptConnection? = nil
	if gui:IsA("GuiButton") then
		used = gui.Activated:Connect(function()
			alive = false
		end)
	end
	task.spawn(function()
		task.wait(2.5)
		while alive and gui.Parent do
			if gui.Visible and not still() then
				for _, angle in { -4, 3.5, -2, 0 } do
					tween(gui, 0.08, { Rotation = angle }, Enum.EasingStyle.Sine).Completed:Wait()
				end
			end
			task.wait(6)
		end
		if used then
			used:Disconnect()
		end
	end)
	return function()
		alive = false
	end
end

export type Toasts = { push: (text: string) -> (), clear: () -> () }

-- Sonner stack: newest card in front, two older ones peek behind it at 0.95 and 0.9 scale.
-- Hover (mouse) or tap (touch) fans the stack out and pauses every timer, so nothing vanishes mid-read.
-- host: AnchorPoint Y = 1 (it grows upward when fanned), sized like one card. make(text) returns a styled
-- CanvasGroup the size of host. A fourth toast pushes the oldest out.
function Motion.toastStack(host: GuiObject, make: (string) -> CanvasGroup, life: number?): Toasts
	type Toast = { card: CanvasGroup, scale: UIScale, left: number }
	local live: { Toast } = {}
	local fanned = false
	local rest = host.Size
	local ticker: RBXScriptConnection? = nil
	local GAP, PEEK, MAX = 8, 14, 3

	local function layout()
		local y = 0
		for i, t in live do
			local depth = i - 1
			t.card.ZIndex = 100 - i
			local targetY = if fanned then -y else -depth * PEEK
			y += t.card.AbsoluteSize.Y + GAP
			tween(t.card, 0.4, { Position = UDim2.new(0.5, 0, 1, targetY), GroupTransparency = 0 })
			tween(t.scale, 0.4, { Scale = if fanned then 1 else 1 - 0.05 * depth })
		end
		host.Size = if fanned and y > 0
			then UDim2.new(rest.X.Scale, rest.X.Offset, 0, y - GAP)
			else rest
	end

	local function remove(t: Toast)
		local idx = table.find(live, t)
		if not idx then
			return
		end
		table.remove(live, idx)
		local drop = if still() then 0 else 12
		tween(t.card, 0.2, { GroupTransparency = 1, Position = t.card.Position + UDim2.fromOffset(0, drop) }).Completed:Once(function()
			t.card:Destroy()
		end)
		layout()
	end

	local function tick(dt: number)
		if fanned then
			return
		end
		for i = #live, 1, -1 do
			local t = live[i]
			t.left -= dt
			if t.left <= 0 then
				remove(t)
			end
		end
		if #live == 0 and ticker then
			ticker:Disconnect()
			ticker = nil
		end
	end

	local function setFanned(on: boolean)
		if fanned ~= on then
			fanned = on
			layout()
		end
	end
	local function touch(): boolean
		return UserInputService.PreferredInput == Enum.PreferredInput.Touch
	end
	host.MouseEnter:Connect(function()
		if not touch() then
			setFanned(true)
		end
	end)
	host.MouseLeave:Connect(function()
		if not touch() then
			setFanned(false)
		end
	end)
	host.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch then
			setFanned(not fanned)
		end
	end)

	local function push(text: string)
		local card = make(text)
		card.AnchorPoint = Vector2.new(0.5, 1)
		card.Position = UDim2.new(0.5, 0, 1, if still() then 0 else 24)
		card.GroupTransparency = 1
		local t: Toast = { card = card, scale = scaleOf(card), left = life or 4 }
		card.Parent = host
		table.insert(live, 1, t)
		if #live > MAX then
			remove(live[#live])
		end
		layout()
		if not ticker then
			ticker = RunService.Heartbeat:Connect(tick)
		end
	end

	return {
		push = push,
		clear = function()
			for i = #live, 1, -1 do
				remove(live[i])
			end
		end,
	}
end

export type Sheet = { open: () -> (), close: () -> (), destroy: () -> () }

-- Vaul bottom sheet: drag the grabber down to dismiss, flick to throw it, overdrag upward meets resistance.
-- sheet: AnchorPoint Y = 1, resting at its open Position. Release past 40% of its height or faster than
-- 500 px/s closes it; anything else springs back. The release speed seeds the spring, so a throw keeps its
-- speed and a sheet can be caught mid-close. Only the first touch drives it; extra fingers are ignored.
function Motion.dragSheet(sheet: GuiObject, grabber: GuiObject, onClosed: (() -> ())?): Sheet
	local home = sheet.Position
	local closing = false
	local function height(): number
		return math.max(sheet.AbsoluteSize.Y, 1)
	end
	local spring = Motion.spring(function(y)
		sheet.Position = home + UDim2.fromOffset(0, y)
	end, function(y)
		if closing and y >= height() - 1 then
			sheet.Visible = false
			if onClosed then
				onClosed()
			end
		end
	end, 300, 30)

	local active: InputObject? = nil
	local grabAt, lastY, lastT, speed = 0, 0, 0, 0
	local function follows(a: InputObject, input: InputObject): boolean
		if a.UserInputType == Enum.UserInputType.Touch then
			return input == a
		end
		return input.UserInputType == Enum.UserInputType.MouseMovement
	end

	local conns = {
		grabber.InputBegan:Connect(function(input)
			local kind = input.UserInputType
			if active or (kind ~= Enum.UserInputType.MouseButton1 and kind ~= Enum.UserInputType.Touch) then
				return
			end
			active = input
			closing = false
			local y = spring.value()
			spring.snap(y) -- catch it where it is, mid-flight included
			grabAt = input.Position.Y - math.max(y, 0)
			lastY, lastT, speed = input.Position.Y, os.clock(), 0
		end),
		UserInputService.InputChanged:Connect(function(input)
			local a = active
			if not a or not follows(a, input) then
				return
			end
			local raw = input.Position.Y - grabAt
			local h = height()
			-- rubber band: pulling up past open moves less and less
			spring.snap(if raw >= 0 then raw else -(1 - 1 / (-raw * 0.55 / h + 1)) * h)
			local now = os.clock()
			if now > lastT then
				speed = (input.Position.Y - lastY) / (now - lastT)
			end
			lastY, lastT = input.Position.Y, now
		end),
		UserInputService.InputEnded:Connect(function(input)
			local a = active
			if not a then
				return
			end
			local same = input == a
				or (a.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseButton1)
			if not same then
				return
			end
			active = nil
			if os.clock() - lastT > 0.08 then
				speed = 0 -- held still before letting go: not a flick
			end
			local h = height()
			if spring.value() > h * 0.4 or speed > 500 then
				closing = true
				spring.set(h, speed)
			else
				spring.set(0, speed)
			end
		end),
	}

	return {
		open = function()
			closing = false
			sheet.Visible = true
			spring.snap(height())
			spring.set(0)
		end,
		close = function()
			closing = true
			spring.set(height())
		end,
		destroy = function()
			spring.stop()
			for _, conn in conns do
				conn:Disconnect()
			end
		end,
	}
end

return Motion
