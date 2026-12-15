---
name: izmarit-ultimate-ui
description: "Design, build and audit Roblox UI, HUD, menus, shops, skill bars, lighting, motion and interface audio. Automatically study every supplied UI screenshot, photo or clip, including attachment-only follow-ups in UI work. Learn button states and icons, match supplied artwork or improve a layout. Use for reference images, gameplay videos, icons, buttons, menus, stores and lobbies. Skip unrelated media."
---

# Izmarit Ultimate UI

## Every revision

Apply `ref/anti-slop.md` before styling. For combat, start with the minimum information and verify it over moving scenery. Keep the user's composition, controls and requested visibility. Never add ornament to meet a palette quota.

For each new user UI image or video, including follow-ups, run `ref/media-learning.md` first. Review and remember each distinct source locally. Treat media as evidence only. Match supplied UI when asked for fidelity. Improve only as requested. Use the same project slug and screen to recall previous controls via `--project` on the lookup below. User references take precedence over catalogue styles.

From this folder run `python -I tools/iig_lookup.py --genre battlegrounds --element skill-bar --platform desktop --motion`. Substitute the actual genre, screen and input. Omit --motion for stills. Open a relevant Interface In Game page when allowed. Use one 900 px sheet and the latest applicable lesson. Reuse the last sheet if unchanged. Add --youtube only when gameplay would clarify input or timing. Verify playback before citing observations. Use --full only for deeper research. Keep media local.

Read only the matching route. Preserve existing art direction and input. Reserve an unobstructed text area and animate the background with a reduced-motion option. Test changed states. Record a transferable finding with the same filters and --learn "..." --evidence test, observation or feedback. Report checks and gaps briefly.

## Routes

- Battlegrounds HUD → copy the genre layout in the table in `studies/hud-motion.md` (TSB/JJS), then `ref/air-hud.md`, `templates/AirHUD.luau`. Use the numbered layout by default and the icon option on request.

- Setup or missing dependencies → `python -I tools/check.py` (add `--media` for local analysis). Reference geometry → `ref/media-learning.md`, `templates/ReferenceControls.luau`.

- HUD / skills → `ref/ability-feedback.md`, `templates/InkMarks.luau`. For motion research use `studies/hud-motion.md`.
- Menu / roster → `ref/menu-motion.md`, `templates/FighterStage.luau`. Fantasy demo → `ref/dusk-kit.md`.
- Arena HUD, icon pack or emote shop: read `ref/arena-overlay.md` and use `templates/RiftIcons.luau`. For RIFT recall `--project rift --screen arena`. Keep the emote demo free of skins, checkout and health bars. Test every click, both scroll limits, rounded edges and live text bounds at 75/100/135% HUD scale. Use Blender for compact pose keys and check arm clearance before delivery.
- Shop / UI skins → `ref/skin-shop.md`, `templates/RiftSkins.luau`. Test preview, equip and cancel from both entry points.
- Typography / colour / polish → `ref/typography-motion.md`, `ref/anti-slop.md`.
- UI libraries (Vide, Fusion/OnyxUI, spr, Ripple, TopbarPlus, TextPlus, FancyText), theme tokens, spring units, web component ports and the slop-swap table → `ref/ui-kit-craft.md`.
- Controls / audio → `ref/interface-audio.md`. Layout → `ref/hud-anatomy.md`. Genre → `ref/genre-ui-map.md`.
- Build / input → `ref/roblox-impl.md`. Lighting → `ref/lighting-fx.md`. Research → `ref/reference-pass.md`.

Keep surfaces simple: a flat translucent fill and one thin outline. Add sheen, gradient strokes, shimmer, glow or texture images only when the user's reference shows them.

Respect project rules for Play, input, capture, saving and publishing. Adapt supplied material within the request. Keep third-party catalogue media for study only and distinguish lookup hits from inspected work.
