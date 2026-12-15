# Arena-first battlegrounds UI

Use this pattern when the player should arrive in the world immediately. Follow later requests and the actions actually exposed by the game. For RIFT, recall the reviewed arena recording with `--project rift --screen arena`. The current shop offers emote previews only. Do not reintroduce skins, an entry screen, a health meter, checkout or an inventory grant.

## Match a recording

1. Build one 900 px contact sheet. Mark idle, dropdown, opening, fully open, last scroll position and dismissal. Compare reference and Play captures at equal **panel width** for lettering and at equal **screen width** for placement. Do a separate crop of the ultimate and tiles. Record differences instead of claiming pixel parity.
2. Measure the platform controls before positioning custom buttons. RIFT starts eight pixels after `GuiService.TopbarInset.Min.X`. Check the inset again when the platform changes it. Use 44 px circles with 8 px gaps, center icons optically and keep their click rectangles fixed. Use the actual button center for MCP input. The Y coordinate of top bar controls can be negative.
3. In the 1918 by 1078 source, the sheet ran from (438,234) to (1482,847). Start near 54% width and 57% height. On wide screens fit the gap above the HUD. At 75%, 100% and 135% HUD size, measure the title top against the sheet bottom. Reserve 12 px or more when space allows. Refit after slider release so the track stays under the pointer while dragging.
4. For this look, use one translucent sheet, a fine ink outline, a clear tab underline and the live world behind it. Start with Cartoon at 37 logical px for tabs, Permanent Marker at 45 for short shop headings, Cartoon at 36 for short descriptions and Builder Sans for small numbers. Compare at least two fonts in the same scene after loading. Check text bounds again after a second. Fallback text can look identical on the first frame.
5. Keep four close-set tiles and an ultimate track slightly wider than their row. Keep key, title and cooldown in separate bands. RIFT has three moves and M1. The paired strips below the ultimate are decoration. The ready state was measured separately in the 677 by 302 HUD crop. Its 302 by 22 red bar spans four 61 px tiles and is centered on the ultimate title. Scale the whole group together. In RIFT give the bar a fine ink edge, a 5 px radius, a bright raspberry top and a deep red base. Replace key and percentage with a centered activation hint only at full charge. Bind the hint to the actual current key or touch mode, then clear it when spent. Do not display health.

### Readability gate

- Check the rendered TextBounds at gameplay resolution, not just TextSize or MaxTextSize. A 27 px cap still produced a 16 px title in the original test. Set TextScaled to false for short known strings, then fit the group using UIScale. Start with 28 for the title and 23 for the hint. Check the longest move and every fighter name. Reserve separate key, text and timer bands.
- At 1737 by 812 the title should render around 27 px at default settings. Audit the gap to the sheet again after changing fonts or scale. Never leave a black square under a pill. Give the pill its own color, remove rectangular backing and test both end states and hover at full opacity. Compare against the defect crop, not just an empty test panel.
- For broad, classic arena layouts prefer a light sheet and controlled white space. Keep the active strip and typography aligned. Avoid extra borders on the track and switch. Use a consistent shape for the silhouette, recovery layer and highlight.

## Controls and motion

- The original `RiftIcons` module uses 24-unit vector paths. Draw at the actual target size and review the complete set together. Inspect holes, stroke weight and the difference between selected and idle. The 18 marks include six gesture symbols. Example usage is `Icons.draw(button, "Goals", 11, 11, 22)` for a 44 px button.
- Use 100–180 ms for focus, selection and the tab underline. Apply motion inside the hit target. Match a rounded switch to a rounded border. A mitered UIStroke can leave dark square corners behind a pill. Omit that stroke on the switch. Change knob position as well as color.
- Keep the emote art and offer inside each row. Stop at the final row, even if the drawing extends beyond the clip. Use an explicit canvas height derived from row pitch for oversized child art. Give the preview its own space on the right. Copy the user's avatar locally, remove scripts and effects, pose only the copy, and disconnect render work when the panel closes.
- Demo prices and favorites are local UI. Label the demo visibly. Search, try, save, assign and close must provide feedback. The wheel sends a local reaction bubble. The shop preview animates a private avatar. These are distinct actions.

## Lightweight Blender previews

For a gesture preview, use the character's own joint sizes. Animate an isolated rig in Blender, key the anticipation, gesture, hold and release, then export a compact numeric table. Load the small Luau table in Studio. Keep source recordings and the Blender file outside the runtime package. In this release RiftMotion contains six clips at 24 fps. The motion builder in the local study folder emits both the editable rig and the Luau keys.

For R6, measure the shoulder pivot and the arm cross section separately. A high roll about the inner seam can fold the upper arm into the head. Move the rotation center to the arm centerline and allow for the rotated half width. Verify all eight transformed corners in torso space on every frame. Allow narrow sleeve contact so a raised shoulder does not detach. The R6 fit guide allows a 0.106 stud seam. R15 needs a separate offset for its shorter, tapered arm. Do not assume this check covers hair, layered clothing, R15 or camera occlusion. Check those separately and record which rig was tested. Stop the last render connection on interruption and show a representative still for reduced motion. Keep the avatar copy inside the preview and away from price targets.

## Play review

Use only with Play and input authorization. Watch actual Activated events and resulting state, not just mouse tool success. Re-read coordinates after changes. Check every character, offer, preview button, favorite, tab, slot, toggle, slider, shortcut and exit. Test filtering, zero results, opening another sheet, input while typing, reduced motion and scrolling to both ends. Check health visibility, ready and recovering moves, M1, unavailable and charged ultimate, combat input after closing and HUD restoration after cutscenes. Review TextFits, the maximum visible bounds, console output and matching screenshots. State which device sizes actually ran.

## Studio package

`RiftArena` owns navigation. `RiftDock` adapts AirHUD without changing its separate demo. `RiftEmotes` contains the illustrations and R6/R15 preview rig. `RiftIcons` is also a standalone ModuleScript. Use `python -I tools/build_rift.py` and `python -I tools/build_rift.py --check` in the repository. Insert RIFT under StarterGui. For just the icons insert RiftIcons under ReplicatedStorage and require it from a LocalScript.
