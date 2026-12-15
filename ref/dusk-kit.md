# Dusk menu kit

Use for an illustrated fantasy menu, a historical game or a warm dark lobby. Check studies/composition-atlas.md and studies/menu-depth.md. For unrelated genres choose a matching direction first. Keep the same hierarchy principles and replace motifs deliberately.

## Install the interactive sample

Insert DuskMenu.rbxmx from the distribution into StarterGui once. The model contains a ScreenGui and one LocalScript with two child ModuleScripts. PLAY closes the sample by setting Enabled to false. Re-enable the ScreenGui from the game menu controller to reopen it. ICONS opens the twelve-symbol gallery. PAUSE MOTION pauses the landscape. Set Title and Subtitle string attributes on the ScreenGui to change the heading. Connect the play callback to the host project's own game flow as needed.

## Reuse parts

- DuskVista.mount(screenGui) returns the background Frame. Mount first under a ScreenGui with sibling Z ordering. Set the frame's Paused attribute for local control. ScreenGui.Enabled and GuiService.ReducedMotionEnabled also govern motion. Destroy the returned frame to release the image and tweens.
- DuskVista.paint(pause) creates an 896×504 RGBA buffer. Supply a cooperative callback. Painting runs once on mount. A gradient sky is visible while loading and remains available if EditableImage creation fails. Reuse one instance across menu visits. Verify availability and memory on target devices.
- Heraldry.glyphs contains normalized paths with an optional c flag for closed contours. DuskMenu.client.luau shows how to draw them with Path2D. Use distinct silhouettes at 24–40 px, thinner strokes on large emblems relative to their size, and test counters against the smallest label.
- Heraldry.metal(frame) adds the light ramp. Start with a white multiplier on the backing Frame. Use separate labels above it. Heraldry.rim(target, radius) follows a round or rounded base with a second inset line. Heraldry.rule(parent, x, y, width) creates an engraved divider.
- Use a single focal motion. DuskVista and MenuBackdrop are independent backgrounds. Choose one. Keep the controls on a stable layer and leave a calm strip at every aspect ratio.

## Delivery check

Test the gallery, back and close actions, oversized headings, hide/show, narrow phones and gamepad navigation. Report simulation, Edit-mode checks and live play separately. The sample supplies presentation and local controls. Game state, persistence and transactions belong to the integrating game.
