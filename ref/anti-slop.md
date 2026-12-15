# Anti-slop review for Roblox interfaces

Start with the player's decision. In a fight, a player needs to see the opponent, know whether a move is ready and notice a change in health. Every visible layer competes with that task.

## Choose the right reference

Use the supplied brief and screen first. Compare the same state and camera type. A versus overlay with two fighters needs a different health layout from a roaming arena. Read the relevant row in [the HUD studies](../studies/hud-motion.md) and check the current project notes. Do not mix a store's framing into the combat HUD just because both share a theme.

For each reference, identify the first thing you notice, the largest quiet area, which pieces stay fixed, and what changes with input. Record uncertainty when a screenshot hides a state. Sample video around the event before claiming a duration.

## Subtract before adding

| Symptom | Revision | Test |
| --- | --- | --- |
| The game is hidden by a color wash | Remove the full-width background. Put contrast behind the actual text or control. | Inspect the scene through gaps between slots. |
| Every action has a badge, icon, label and border | Choose a primary cue and keep the others only when they convey independent information. | Cover the icon. Can you still tell which input and action belong together? |
| Decorative dividers surround real meters | Remove dividers, duplicate borders, ornamental end caps and idle glints. | Every moving fill should answer a gameplay question. |
| Health fights the slot row for attention | In battlegrounds, keep health in its own corner (top right, small pill) and leave the bottom cluster for moves and the mode gauge. | Glance at the centre of the screen. Health should read in peripheral vision without pulling the eye down. |
| Surfaces carry texture: sheen strips, gradient strokes, shimmer, rotating gradients, glow, brush or noise images | Use one flat translucent fill and at most one thin outline per surface. Let colour change only with state. Spend spectacle on world VFX, not on the HUD. | Screenshot during a big VFX hit. If the HUD competes with the effect, remove another layer. |
| Labels jump during a cooldown | Reserve independent rectangles for key, name, and time. Reuse the same anchors for all states. | Compare the longest label in idle, fractional cooldown, ready, hover and gamepad focus. |
| Every screen has the same colors | Base contrast on the specific scene. Save saturated accents for meaningful transitions. | Use a light sky, dark ground, detailed floor and an effect flash. Check the design without relying on hue. |
| A hover animation obscures other content | Animate the local symbol or label. Keep the button hit area stable. | Move rapidly between neighbors, then reopen the screen with reduced motion. |

When the slop comes from a library default or a web component (glass panels, text effects, Size-tween hovers, shimmer buttons), use the swap table in [the aesthetic kit guide](ui-kit-craft.md#slop-swaps).

## Combat layout

Use [AirHUD](air-hud.md) as the editable example and [the battlegrounds study](../studies/hud-motion.md) as evidence. The layout is copied from the genre, not invented:

- One compact cluster at bottom centre, about 22–28% of the screen width at 1280x720. Three 84-unit square slots with 6-unit gaps make a 264-unit row. Change the arithmetic when the move count changes.
- The mode gauge is exactly as wide as the slot row and sits directly above it. Red or accent fill on a translucent track. The mode name is heavy italic white caps with a dark text stroke, centred on the gauge's top edge. No percentage is needed.
- Each slot: a near-square translucent tile with a small radius (4–6). The key number is bold white with an outline, centred on the tile's top edge. The move name is centred, 14–15 px, wrapping to two lines and never moving between states.
- Cooldown is a translucent fill in the move's colour that drains top to bottom inside the tile. Seconds are optional and small. Ready state is a short scale pop, not a glow.
- Health is a small pill in the top-right corner. It turns green, then yellow, then red as it falls. Overhead health on enemies is a thin bar with the name above it.
- Hide the whole cluster during ultimate cutscenes and restore it afterwards.
- Keep menu art direction in silhouette, type and motion. Do not repaint the combat strip per theme. Build separate hit areas and visuals. For high-contrast footage, add an outline to the glyph before raising card opacity.

## Menus, shops and inventory

One screen should have one clear first action. Distinguish selected, equipped, focused and unavailable items by shape, position or words as well as color. Limit moving scenery to the uncovered part of the frame. Keep each call to action readable at the brightest point in the background animation. Use a shared illustration or material where it groups related information. Avoid giving each label its own container.

Never let preview buttons trigger live actions. Test cancel, reopen and equip from each entry point. Check final positions after tweens complete. Watch for two controllers writing the same property, stale animations after respawn and input blocked by Roblox overlays.

## Contrast and verification

Count hue families as observations only. A game screenshot includes world pixels. A monochrome HUD can be effective. Never add a color simply to reach a count.

```sh
python -I tools/palette_audit.py --hud --hex FFF9F0 171519 --pair FFF9F0 171519
python -I tools/palette_audit.py --hud --img capture.png
```

Pair contrast checks the two supplied colors. For a translucent control, sample the composited result under the foreground. A passing pair alone cannot establish motion legibility. Keep warnings separate from measured failures. Use the geometry audit in [media learning](media-learning.md) for reviewed source boxes. Confirm live bounds after the layout settles.

Test the states that changed. Include 0, 1, 50, 99 and 100 percent, damage followed by healing, the last cooldown tenth, input changes, and returning from the menu. Compare one contact sheet. Record what actually ran, what changed and what remains untested. Never present a simulated UI state as a successful combat action.
