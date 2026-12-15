# Animated title and lobby backgrounds

For the RIFT focus pulse, call the second function returned by RiftSkins.decorate on a change of selection. Reuse one set of streaks across pointer and gamepad events. See [the shop guide](skin-shop.md) for the wiring.

Compose the scene around the first decision. Pick a recognizable game-specific silhouette, frame it away from the controls and reserve a calm strip behind the text. Use original project artwork or an authorized environment. With no artwork the module supplies a moving horizon and light wash. Add a custom motif appropriate to the brief before treating that fallback as final art.

| Direction | Composition and motion | Keep quiet |
|---|---|---|
| Fantasy RPG | Far skyline, pale atmospheric band, warm edge light. 15–20 s drift. | Title and list on the opposite edge |
| Horror | An off-axis doorway and a sliver of cool light. 22–30 s haze. | No flashing. Preserve the dark adaptation of the text area |
| Racing / action | Diagonal reflected track light, parked vehicle on the open side. 8–12 s sweep. | Keep gauges and starting action fixed |
| Simulator / cozy | Broad illustrated hills and drifting daylight. 12–18 s. | No looping bounce on shop buttons |
| Tactical lobby | Environment silhouette and soft directional light. 16–24 s. | Roster, status and primary action remain readable |

## Client integration

Use ScreenGui with sibling Z ordering. Place an empty full-size Frame named Backdrop at ZIndex 1 and a separate controls container at ZIndex 2. Keep layouts out of Backdrop. Place the module and a LocalScript alongside Backdrop. Optional SceneArt is a hidden ImageLabel template with a verified original image. The right-side switch moves the shade. Use the actual palette and the player's motion preference.

```lua
local menu = script.Parent
local host = menu:WaitForChild("Backdrop")
local motion = require(menu:WaitForChild("MenuBackdrop"))
local stop = motion.mount(host, {
    base = Color3.fromRGB(48, 34, 53),
    mist = Color3.fromRGB(162, 190, 177),
    accent = Color3.fromRGB(214, 163, 85),
    controlsOnRight = false,
    seconds = 16,
    artwork = menu:FindFirstChild("SceneArt"),
})
script.Destroying:Connect(stop)
```

Bind the user setting to host:SetAttribute("ReduceMotion", true) for a still composition. Visibility and ScreenGui.Enabled automatically pause and resume the tweens. Call stop() on teardown. Re-mount after changing sides on a responsive layout. Avoid a second UIAmbient loop here. Test the bright and dim phases against body text with the actual composited background. On narrow screens place controls on a solid tinted surface if art reaches the labels.
