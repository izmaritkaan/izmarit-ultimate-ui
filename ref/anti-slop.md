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
| Health looks detached | Align it with the relevant group, then derive its width from that group. | Compare the two ends against the slot row, at full health and after damage. |
| Labels jump during a cooldown | Reserve independent rectangles for key, name, and time. Reuse the same anchors for all states. | Compare the longest label in idle, fractional cooldown, ready, hover and gamepad focus. |
| Every screen has the same colors | Base contrast on the specific scene. Save saturated accents for meaningful transitions. | Use a light sky, dark ground, detailed floor and an effect flash. Check the design without relying on hue. |
| A hover animation obscures other content | Animate the local symbol or label. Keep the button hit area stable. | Move rapidly between neighbors, then reopen the screen with reduced motion. |

## Combat layout

Use [AirHUD](air-hud.md) as an editable example. Derive dimensions from visible content. The sample uses three 76-unit actions separated by two 6-unit gaps. The health width is therefore 240. At ten units high it remains distinguishable from the wider 292 by 14 charge meter. Change both the layout and the arithmetic when the number of moves changes. A single screenshot cannot establish touch usability.

- Keep health, charge and cooldowns distinguishable by placement and fill behavior. A bar-only request excludes names, portraits and numeric embellishments on health.
- A mode title sits above the charge meter. Reserve the two ends of the meter for the binding and progress value. The title must never collide with either.
- Use a shared baseline for labels and a deliberate two-line break for short two-word names. On longer translations, remeasure rather than shrinking every label. Check actual TextBounds, TextFits and the visible ink against adjacent controls.
- Keep menu art direction in the silhouette, type and motion. A theme may change the active ink. Do not repaint the whole combat strip.
- Build separate hit areas and visuals. For high contrast footage, test an outline around the glyph before increasing the opacity of a card.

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
