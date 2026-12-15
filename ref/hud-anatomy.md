# HUD / menu element anatomy

For each element: structure (back to front), states, motion, Roblox note. Timings are starting points; confirm against a
study note and tune in your own playtest. Motion vocabulary lives in `izmarit-animation/ref/ui-gfx.md` section 3.

## Health / resource bar
- Back to front: translucent track, damage-lag bar (pale, delayed), live flat fill. Battlegrounds use a small pill at the top right whose colour moves green, yellow, red. No highlight strip, frame or icon cap unless the reference shows one.
- States: full idle (calm), taking damage (live drops instantly, lag bar follows after ~0.4 s over ~0.5 s), low (<25 %: slow pulse on fill, not on frame), heal (fill grows, no glow).
- Roblox uses rectangular clipping. Round the track, fill and trail separately. Use an arc for a circular dial and inspect a partial state. For bar-only requests omit all text and use a translucent track above the ability keys. Cancel any delayed trail on healing or respawn.

## Skill / ability bar
- Slot: flat translucent body, key number on the top edge, centred name, cooldown fill in the move's colour draining top-down. Seconds and icons are optional. See the battlegrounds table in `studies/hud-motion.md`.
- States: ready (still, no idle pulse), pressed (scale 0.94 -> 1, 0.16 s), cooling (fill drains), ready-again (pop 1.1 -> 1, 0.24 s), unavailable (dimmed). Labels never move between states.
- Lessons from the first build: countdown text must not sit on the icon (reserve a text strip or dim the icon); key tab >= 34x20 px; give the bar a DisplayOrder above menus that dim the screen but below modal dialogs.
- Input: keyboard/gamepad via Input Action System, click and touch via the button's `Activated`.

## Minimap / compass
- Circle or rounded square mask, player arrow centred, north marker, edge pips for objectives, zone ring for BR.
- Roblox: ViewportFrame with a top-down camera, or a drawn map image with a moving offset. Cheap: compass strip with a UIListLayout of heading marks.

## Quest / objective tracker
- Title, one active objective line, progress `2/5`, optional distance. Collapsible. Slides in from the edge, checks off with a stamp + short flash, then the next line replaces it.

## Currency strip
- Icon + number, count-up on change, "+120" float-up chip, brief colour flash. Keep widths stable (tabular layout) so it does not jitter.

## Inventory grid
- Grid (`UIGridLayout`), slot with rarity-coloured border/corner mark, stack count bottom-right, equipped tick, selected = lift + outline. Right panel = item name, rarity, stats, primary action.
- Hover (PC) and long-press (mobile) show the same detail. Drag-and-drop gets a ghost icon and a slot highlight.

## Shop / store
- Categories left, items centre, detail right, currency pinned top. Buy button states: affordable, not enough (shake + red flash on the missing currency), owned. Purchase = pop + sparkle + count-down of currency.
- Robux purchases go through the engine prompt only; never fake a confirm.

## Toast / notification
- Slide + fade in 0.25 s, hold 2-3 s, exit 0.15 s. Stack with `UIListLayout`, max 3 visible, oldest leaves first. Colour-coded by type, always with an icon shape, not colour alone.

## Damage numbers / hit feedback
- World-space BillboardGui; rise 40-60 px, fade, random x jitter; crit = bigger + accent colour + slight rotation. Cap count and reuse labels (object pool).

## Crosshair / hit marker
- Centre, thin, contrast-safe (light with dark stroke). Hit marker = 4 ticks scale-in 0.08 s, red on kill. Spread animates with movement.

## Boss bar
- Top centre or bottom, name + phase pips, segmented fill, enter with a wipe + brief shake, phase change = flash + pip fills.

## Level up / rank up
- Dim backdrop, hero banner overshoot in, number rolls old->new, reward cards stagger 50 ms, one big confirm. Total 1.5-2.5 s before input is allowed.

## Menu / pause
- Backdrop blur or dim (not black), panel eases in from the side it opens from, focus ring for gamepad, back action always visible bottom-left.

## Settings
- Tabs on top or left; rows of label + control; sliders show value; changes apply live; "Reset" and "Back" always reachable.

## Loading / title
- Brand mark centre, progress with real percent if known, tip text, subtle animated element so it never looks frozen.
