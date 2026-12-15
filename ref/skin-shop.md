# UI skin shop

Start with `python -I tools/iig_lookup.py --genre battlegrounds --element skin-shop --platform desktop`. Review only the relevant sheet. For Rift, [Hi-Fi Rush](https://interfaceingame.com/games/hi-fi-rush/) informed the diagonal print treatment and [BlazBlue Cross Tag Battle](https://interfaceingame.com/games/blazblue-cross-tag-battle/) informed the split between selection and character art. Draw original marks. Leave a quiet column for names and controls.

## Build

1. Mount FighterStage before calling `RiftSkins.decorate(menu)` once. It expects `menu.Print` with Field, Sun and Cut elements. Capture both results with `local apply, pulse = RiftSkins.decorate(menu)`. Call `apply(theme, true)` when the view changes. Call `pulse(theme)` once when the selected row changes. It reuses the ring and streaks and honors reduced motion. Stop ambient motion when hidden or when reduced motion is enabled.
2. Use `banner(button,w,h)` for the angled navigation focus and `swatch(frame,theme)` for each material sample. The row outline tracks the trial. A check identifies the equipped theme even with colour removed. Give each material a different pattern and preserve the text lane.
3. Keep the equipped index, trial index and return destination separate. For AirHUD use `AirHUD.mount(host, {preview=true, accent=theme.accent})`. Destroy the old preview before replacing it. For a custom dock, disable interaction and selection on every cloned button. The older `dress(dock,theme)` helper needs Ink and Health.Filigree with Inlay details. Do not call it on AirHUD. Keep the health fill and alert colours independent of the material.
4. Apply the trial on EQUIP SKIN. After confirming the change, call `RiftSkins.stamp(check)` on the centered, 45-degree check background. Keep the hit target outside the animated object. On BACK discard it, restore the current theme and return to the originating screen. State that free local choices last for this session. Paid inventory requires a separate server implementation.

## Check in Play

Open from home and battle. Preview a different material, cancel and compare the live dock. Equip, reopen and compare the check, HUD and preview. Repeat after changing fighter. Check labels at 0%, 50%, 99% and MAX. Replace only generated Path2D artwork when repainting abilities so the press UIScale survives. Disable motion and verify focus still reads clearly. Inspect the left cut, cursor target, material swatch and HUD together on one 900 px contact sheet.
