--!strict
-- Client ModuleScript. Host is an empty full-size Frame behind the controls.
-- Optional original artwork: pass an ImageLabel template with a valid Image.
local TweenService = game:GetService("TweenService")
local MenuBackdrop = {}
local active: { [Frame]: () -> () } = {}

type Options = {
    base: Color3,
    mist: Color3,
    accent: Color3,
    artwork: ImageLabel?,
    controlsOnRight: boolean?,
    seconds: number?,
}

function MenuBackdrop.mount(host: Frame, options: Options): () -> ()
    local previous = active[host]
    if previous then previous() end

    local duration = math.clamp(options.seconds or 14, 6, 40)
    local direction = if options.controlsOnRight then -1 else 1
    local root = Instance.new("Frame")
    root.Name = "MenuAtmosphere"
    root.Size = UDim2.fromScale(1, 1)
    root.ClipsDescendants = true
    root.BackgroundColor3 = options.base
    root.BorderSizePixel = 0
    root.ZIndex = host.ZIndex
    root.Parent = host

    local tweens: { Tween } = {}
    local function drift(target: Instance, period: number, goal: { [string]: any })
        local info = TweenInfo.new(period, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
        table.insert(tweens, TweenService:Create(target, info, goal))
    end

    local artwork = options.artwork
    if artwork and artwork.Image ~= "" then
        local scene = Instance.new("ImageLabel")
        scene.Name = "Scenery"
        scene.Image = artwork.Image
        scene.ImageColor3 = artwork.ImageColor3
        scene.ScaleType = Enum.ScaleType.Crop
        scene.BackgroundTransparency = 1
        scene.Size = UDim2.fromScale(1.08, 1.08)
        scene.Position = UDim2.fromScale(-0.06, -0.05)
        scene.ZIndex = root.ZIndex
        scene.Parent = root
        drift(scene, duration * 1.5, { Position = UDim2.fromScale(-0.02, -0.03) })
    end

    local function wash(name: string, color: Color3, angle: number, opacity: NumberSequence): UIGradient
        local layer = Instance.new("Frame")
        layer.Name = name
        layer.BorderSizePixel = 0
        layer.Size = UDim2.fromScale(1, 1)
        layer.BackgroundColor3 = color
        layer.ZIndex = root.ZIndex
        local gradient = Instance.new("UIGradient")
        gradient.Rotation = angle
        gradient.Transparency = opacity
        gradient.Parent = layer
        layer.Parent = root
        return gradient
    end

    local key = NumberSequenceKeypoint.new
    local haze = wash("Horizon", options.mist, 90 - direction * 12, NumberSequence.new({
        key(0, 1), key(0.48, 0.86), key(0.68, 0.44), key(1, 1),
    }))
    haze.Offset = Vector2.new(0, -0.06)
    drift(haze, duration, { Offset = Vector2.new(0, 0.07) })

    local light = wash("Light", options.accent, 90 + direction * 46, NumberSequence.new({
        key(0, 1), key(0.28, 0.67), key(0.64, 1), key(1, 1),
    }))
    light.Offset = Vector2.new(-0.08 * direction, 0)
    drift(light, duration * 0.8, { Offset = Vector2.new(0.10 * direction, 0) })
    wash("TextShade", options.base, if direction == 1 then 0 else 180, NumberSequence.new({
        key(0, 0.04), key(0.30, 0.13), key(0.70, 0.87), key(1, 1),
    }))

    local watchers: { RBXScriptConnection } = {}
    local disposed = false
    local playing = false
    local function refresh()
        local visible = host:IsDescendantOf(game) and host:GetAttribute("ReduceMotion") ~= true
        local parent: Instance? = host
        while visible and parent do
            if parent:IsA("GuiObject") then
                visible = parent.Visible
            elseif parent:IsA("ScreenGui") then
                visible = parent.Enabled
            end
            parent = parent.Parent
        end
        if playing == visible then return end
        playing = visible
        for _, tween in tweens do
            if playing then tween:Play() else tween:Pause() end
        end
    end

    local function clear()
        for _, connection in watchers do connection:Disconnect() end
        table.clear(watchers)
    end

    local function dispose()
        if disposed then return end
        disposed = true
        active[host] = nil
        clear()
        for _, tween in tweens do tween:Cancel() end
        root:Destroy()
    end

    local function watch()
        if disposed then return end
        clear()
        table.insert(watchers, host.Destroying:Connect(dispose))
        table.insert(watchers, host.AncestryChanged:Connect(watch))
        table.insert(watchers, host:GetAttributeChangedSignal("ReduceMotion"):Connect(refresh))
        local parent: Instance? = host
        while parent do
            if parent:IsA("GuiObject") then
                table.insert(watchers, parent:GetPropertyChangedSignal("Visible"):Connect(refresh))
            elseif parent:IsA("ScreenGui") then
                table.insert(watchers, parent:GetPropertyChangedSignal("Enabled"):Connect(refresh))
            end
            parent = parent.Parent
        end
        refresh()
    end

    active[host] = dispose
    watch()
    return dispose
end

return MenuBackdrop
