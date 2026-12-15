# HUD motion studies

## Roblox battlegrounds

In [Realm Rampage](https://www.sportskeeda.com/roblox-news/realm-rampage-a-beginner-s-guide), the mode meter and small numbered actions leave the center open. Compare the dual top bars in [Dead or Alive 6](https://interfaceingame.com/screenshots/dead-or-alive-6-hud/) with the corner health in [Hades](https://interfaceingame.com/screenshots/hades-fight/) and the grouped resources in [The Elder Scrolls Online](https://interfaceingame.com/screenshots/the-elder-scrolls-online-fight/). Choose by camera and attention, then adapt the count to the game. For a three-move action row, see [AirHUD](../ref/air-hud.md).

Sampled gameplay in [The Strongest Battlegrounds](https://www.youtube.com/watch?v=3v_Tfk5bZ1Y&t=23s), [Jujutsu Shenanigans](https://www.youtube.com/watch?v=NgoGZGAaM9E&t=185s) and [Heroes Battlegrounds](https://www.youtube.com/watch?v=n9X-PSg7ZSU&t=185s) places a wide mode meter above the move slots. The move count varies. Derive that count from the current kit.

### What the top battlegrounds HUDs actually show

Frames were inspected from TSB ([EiCFN4Q3dpc](https://www.youtube.com/watch?v=EiCFN4Q3dpc) at 314, 618 and 1210 s; [GuSk7W7-Fjk](https://www.youtube.com/watch?v=GuSk7W7-Fjk) at 20, 120, 300, 480, 700, 1000, 1300 and 1650 s), JJS at 190 s and Heroes Battlegrounds at 330 s. These are observations at those timestamps, not measured durations.

| Region | TSB / JJS | Heroes Battlegrounds |
|---|---|---|
| Move slots | Four square translucent grey tiles, small radius, small gaps, bottom centre, about a quarter of the width | Dark translucent tiles, key at the top left |
| Key and name | Bold white number with an outline on the tile's top edge. Small centred name, two lines, fixed position | Name inside the tile |
| Cooldown | Translucent fill in the move's colour draining top to bottom. No seconds | Similar fill |
| Mode gauge | Exactly as wide as the slot row, directly above it. Red fill on a translucent track with a thin light outline. Heavy italic white caps name with a dark stroke riding the top edge. No percentage | Parallelogram bar with an italic name inside and a portrait at the left end |
| Health | Small pill at top right, green at high health, yellow at middle | Top right |
| Top left | Roblox menu, chat, a "Characters" pill and a few small icons | Similar compact row |
| Enemies | Name and a thin red bar above the head | Similar |
| Ultimate cutscene | The bottom cluster hides completely. Only the health pill stays | Not sampled |

The transferable lesson: every surface is a flat translucent fill with at most a thin outline. There are no sheens, gradient strokes, shimmer, glow or textured frames. The spectacle is in the world VFX, and the HUD stays quiet so it never competes with a hit.

In the Rift desktop test, a menu reset moved the ultimate glyph back onto its title. The shop entrance tween also restored an outdated preview position. Check final bounds after both transitions. Verify shortcut clicks over the actual world with default Roblox overlays visible.

## Other games

Interface In Game, sampled frames. Times indicate observations within each clip. They do not measure the start or duration of a transition.

| Clip | Observed seconds | Transfer |
|---|---|---|
| [Diablo IV](https://interfaceingame.com/screenshots/diablo-iv-beta-in-game-4/) | 0.44, 2.27, 4.21 | A compact row holds its place across combat. Keep key positions fixed when cooldowns change. |
| [Rumbleverse](https://interfaceingame.com/screenshots/rumbleverse-in-game-hud-notifications-2/) | 1.08, 5.65, 10.47 | Central notices change while the lower status region remains in place. Separate announcements from resources. |
| [Valorant](https://interfaceingame.com/screenshots/valorant-ability/) | 0.20, 1.05, 1.94 | Targeting expands over the world. Keep ability controls quiet while the player aims. |
| [Apex Legends](https://interfaceingame.com/screenshots/apex-legends-beast-of-the-hunt/) | 0.31, 1.61, 2.98 | Scene colour changes while the active ability retains its accent. Check contrast against desaturated scenery. |
| [The Elder Scrolls Online](https://interfaceingame.com/screenshots/the-elder-scrolls-online-fight/) | 0.43, 2.22, 4.12 | Short gauges sit above a centred row. Keep the gap fixed across HUD scaling. |
| [Overwatch](https://interfaceingame.com/screenshots/overwatch-elimination/) | 0.36, 1.89, 3.50 | Elimination text occupies a temporary region above permanent controls. Do not displace shortcuts. |

## Lean workflow

- Run the screen lookup once. Use --motion for three frames per clip, --no-sheet to reuse prior inspection, --full for broad matches and --game for a specific title. Use --youtube to generate a targeted gameplay search. Open a credible gameplay source and verify what is actually visible at a timestamp. A search link or title is not evidence of animation.
- The portable directory contains links only. When the user requests local downloads run `python -I tools/collect_hud.py --out refs --videos 12 --images 16 --mb 120 --pages 2`. This collects public previews with conservative size caps, rate limits, duplicate checks and source records. Check the visible content, since game pages can include menus and unrelated states. Stop at access restrictions. No local media belongs in a customer archive.
- For selected MP4 files run `python -I tools/clip_sheet.py file1.mp4 file2.mp4` with Pillow and imageio-ffmpeg installed. Inspect one 900 px contact sheet. For precise timing inspect more frames around the event.
