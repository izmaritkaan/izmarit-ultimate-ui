# AirHUD integration

A self-contained client ModuleScript. The default numbered layout has a translucent mode meter and three action slots. The health bar shares the width of the action group. No action is sent to the server. Supply the game's existing input handlers.

## Motion feedback

A delayed fill tracks recent damage. Healing sweeps once across the remaining health. Crossing 100 percent triggers a second sweep on the charge meter. A numbered move briefly lights up when its cooldown ends. The effect stays inside the existing slot. The button bounds and label anchors stay fixed. Reduced motion and preview mode suppress these cues.

## Try the sample

Import AirHUD.rbxmx under StarterGui in a blank Studio place. In Play, use 1–3 to simulate cooldowns, G at full charge, H to cycle health, K to switch kits and I to toggle icons. Clicks also work. The demo uses simulated values. Remove the sample controller when integrating a real game.

## Connect an existing game

Place AirHUD under your HUD LocalScript. Use a ScreenGui that respects the game's safe area. Keep one owner for key bindings. If an InputBinding already points to the button, omit onActivate to avoid firing twice.

```lua
local gui = script.Parent
local AirHUD = require(script:WaitForChild("AirHUD"))
local hud = AirHUD.mount(gui, {icons = false, hideFull = false})
hud:setKit("Kor", {"Ember Rush", "Ash Hook", "Fault Line", "Crimson Ruin"})
hud:setHealth(72, 100, true)
hud:update(1, 2.4, 5)
hud:update(4, 63)
local function resize()
    local size = gui.AbsoluteSize
    hud:fit(size, math.clamp(math.min(size.X / 1280, size.Y / 720), 0.75, 1.35))
end
resize()
local resizeConnection = gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
script.Destroying:Once(function()
    resizeConnection:Disconnect()
    hud:destroy()
end)
```

- Feed remaining seconds and total duration to slots 1–3. Call again as time changes. Zero means ready. Feed a percentage to slot 4.
- Use setHealth(current, maximum, instant) on health changes. Set instant for respawn. Use hideFull only when the player wants a contextual health bar.
- Optional mount settings include accent (Color3), preview (noninteractive), and onActivate (a function receiving the slot index). Set icons to true for Kor, Seren, Vex or Tala. Replace bindings through hud.slots[i].key.Text. Use hud:press(i) after accepting an action.
- The module expects three moves and one ultimate. Remeasure for extra actions, custom typefaces or longer localized names. Test input and safe areas on the actual target devices.
- For teardown, disconnect any external events and call hud:destroy(). The kit includes no server logic or game economy.
