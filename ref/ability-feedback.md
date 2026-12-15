# Ability feedback

Run the live Interface In Game reference pass with the game's genre and in-game screen. For Roblox also look up the relevant game's controls. Separate documented mechanics from visual observations. The [Strongest Battlegrounds controls](https://thegamershub.co/the-strongest-battlegrounds/guides/tsb-controls-guide/) distinguish numbered moves from G. [Jujutsu Shenanigans](https://rblxguide.com/games/jujutsu-shenanigans/updates/awakening-guide) uses a charge threshold for awakening. Preserve actual bindings, costs and cooldowns. Neither guide establishes a particular animation duration.

## Filled marks

Require templates/InkMarks.luau. Use `local layer, setReady = marks.draw(squareFrame, kit, slot, true)`. Call `setReady(false)` to dim an ultimate. Destroy the returned layer on replacement. Each section has two edge coordinates, expressed as x1, y1, x2, y2. Paths share one edge at each 96-point boundary. Cache coordinates and avoid rebuilding on each frame.

For a quiet combat strip, reserve colour for charge and readiness. Keep the name and input still. Replace the normal icon with seconds during recovery. Reveal the progress line only during cooldown. Use a persistent percentage and MAX marker for the ultimate. Run the full roster through empty, half, nearly ready and ready states.

## Alternative outline set

Use templates/AbilityMarks.luau as a ModuleScript. Call marks.draw(squareFrame, kit, slot, accentColor) with Kor, Seren, Vex or Tala and slot 1 through 4. The result is a layer to destroy on replacement. Replace the paths to match a different game. Positive stroke widths describe the silhouette. Negative widths describe elemental detail. Use a square parent, a contrasting backing and a separate key label. Never add a second input binding for visual feedback.

## Verify in context

- Compare the entire roster on one 900 px sheet. Look for repeated silhouettes at input size, including the same position across different characters. Compare without colour. Repeat at the smaller size used for countdown.
- If names do not fit on the strip, show the move name on focus or hover. Keep the name clear of health. Reset the hint on menu entry and refresh it on a kit change.
- Press moves only the artwork. Use actual cooldown or charge state to confirm use. Give recovery a short highlight on the icon. Respect reduced motion and suppress idle loops.
- Test empty, first progress step, half, last step, full, interrupted cooldown and respawn. Cache the arc geometry. Use floor to avoid showing full early. Use separate readout space when showing icon and number together. A full ultimate must differ by shape or text as well as hue.
- A simulated charge tests the display only. Verify gameplay separately before claiming a cast succeeded. Save each reproduced issue and fix through the lookup.
