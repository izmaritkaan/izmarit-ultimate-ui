# Learning protocol: study real game UI, then reuse the structure

Source: Interface In Game (https://interfaceingame.com). Credit it and the game in every note. Screenshots are the
studios' copyrighted art. The user allows a LOCAL study library (see "Download references" below). Never re-host or
publish it, never upload it to Roblox (no `upload_image`, no asset ids), never copy art, logos or text into a build.

## URL patterns (verified in the browser pane)

- All: `https://interfaceingame.com/screenshots/`
- Element filter: `?elements=<slug>`. Slugs seen: `store`, `main-menu`, `overlay`, `settings`, `character`, `in-game`,
  `inventory`, `stats`, `lobby`, `loading`, `map`, `level-selection`, `progress`, `quest`, `game-over`.
  More exist on the page (menu, skill-tree, scoreboard, dialogue, tutorial, start-screen, credits).
- Genre filter: `?genres=<slug>` (`rpg`, `fps`, `simulation`, `platformer`, `fighting`, `card-game`, `strategy`, `racing`, `action`, `adventure`, `mmo`, `puzzle`, `sport`).
  Theme filter: `?themes=<slug>` (`horror`, `fantasy`, `sci-fi`, `cartoon`, `medieval`, `pixel-art`...). Platform: `?platforms=mobile` (also `pc`).
  Combine with `&`: `?genres=rpg&elements=in-game`. Slugs other than the verified ones are the lowercase, dashed names from the site's filter lists. A wrong param silently returns the unfiltered list, so compare the first result to the unfiltered one.
- Sort: `&sortby=most_popular` (verified param; the other value is `recent_add`). 24 cards per page.
- Paging: `/screenshots/page/2/?genres=rpg&elements=in-game`.
- Verified filter values (2026-12-14). elements: character, credits, dialogue, game-over, in-game, inventory,
  level-selection, loading, lobby, map, main-menu, overlay, progress, quest, scoreboard, settings, skill-tree,
  start-screen, stats, store, tutorial. genres: action, adventure, card-game, fighting, fps, indie, mmo, music,
  platformer, puzzle, racing, rpg, simulation, sport, strategy. themes: cartoon, fantasy, horror, medieval, military,
  modern, pirate, pixel-art, sci-fi, western. platforms: arcade, mobile, nintendo-switch, pc, ps3-5, xbox-*, and more.
- Detail page: `/screenshots/<game>-<screen>/`. The page is a viewer: title, element tags, like count. Many items are short videos.
- Games index: `https://interfaceingame.com/games/`.

## Steps per link or per search (token-lean)

1. Run the local lookup in `ref/reference-pass.md`. Open the filtered page if the local matches are insufficient.
2. Compare two to four matching games, using a single 900 px contact sheet for local frames.
3. Inspect the actual screen and visible state, excluding unrelated tags and duplicates.
4. Write a study note from `studies/_TEMPLATE.md`: only what you saw. Estimated hex from sampling is "approx".
5. Append one line to `studies/INDEX.md`: `file | game | element | genre | key trick`.
6. When 3+ studies agree on a pattern, promote it into `ref/hud-anatomy.md` or `ref/genre-ui-map.md` and mark "studied".

## What to extract (checklist)

Layout (zones, anchors, grid, sizes in screen percent), hierarchy (what is biggest, what is dimmest),
shape language (corner radius, cuts, borders, frames), colour (3 to 5 hexes, roles 60-30-10), type (weight, case,
spacing, number style), depth (shadow, blur, glow, backing), states (hover, selected, disabled, locked, new),
motion (what moves, order, rough ms, easing feel), input hints (key prompts, controller glyph logic), and what a
Roblox build would need (Frames, UIStroke, UIGradient on frames, ViewportFrame, particles).

## Video items

Screenshots cannot show motion. For a video item take 2 to 3 frames (start, peak, end) and note order and timing as
"estimate". Say so in the note.

## Inbox

User links go in `inbox.md` (or just in chat). Handle them in order, then move each to `studies/INDEX.md`.
Non-interfaceingame links (YouTube, Behance, Dribbble, Roblox games): same checklist; for a YouTube video use
`izmarit-animation/modules/youtube-vfx-study/SKILL.md` first.

## Sources and bot checks (hard rule)

- Works: interfaceingame.com (verified 2026-12-14).
- Blocked: gameuidatabase.com sits behind a Cloudflare "verify you are human" check (HTTP 403 in the pane, 2026-12-14).
  Never solve, click through or work around a CAPTCHA or bot check, and never fetch the site by script or API to get past it.
  Skip such a source and say so. Use it only if the user passes the check themselves in the pane (the session then persists).
- Same rule for any future source: if the first load is a challenge page ("Just a moment", "Bir dakika lutfen", 403),
  stop that source and move to the next one in this list. Never use the browser for a source that blocks it.

## Quality and Roblox-fit filter (pick only what passes)

Take an item only if all hold; otherwise skip without a note.
1. Quality: popular on the site (like count in the top of its filter list), clean sharp frame, not a mockup or concept.
2. Roblox-fit: built from flat or lightly shaded panels, bars, icons, grids and text. These map to Frame, UICorner,
   UIStroke, UIGradient on frames, ImageLabel, UIListLayout. Skip items that depend on full 3D scenes, per-pixel
   painted textures, heavy particle or post effects, tiny text, or hover-only information.
3. Mobile-safe: readable at 44 px touch targets and a narrow landscape width.
4. Variety: different games and different elements per genre; no near-duplicates.

## Download references (local study library, automatic)

For an optional local study cache use the downloader. Tool: `tools/fetch_refs.py`
(plain HTTP, generic User-Agent, host allow-list `interfaceingame.com`). It never works around a block.

```powershell
python -I tools/fetch_refs.py --out "$HOME/.izmarit-ui/refs" --per 2 --videos --max-file-mb 6 --max-total-mb 70 --pair simulation:store --pair platforms=mobile,elements=main-menu
```

- A pair is `genre:element` or `key=value,key=value` (`platforms=mobile,elements=store`). Sorted by `most_popular`.
- Media goes to `refs/<pair>/` (a new directory, never the scripts dir). `refs/SOURCES.md` lists page, filter, file,
  size. Re-runs skip pages already listed. A 403, 429, 503 or a "Just a moment" page stops the run (hard rule above).
- Caps: per-file MB, total MB, magic-byte check (png, jpg, webp, mp4). Videos only if a detail page lists an mp4.
- Pick pairs by game genre using `ref/genre-ui-map.md`; apply the Quality and Roblox-fit filter to the result by
  looking at ONE 900 px contact sheet (Pillow, `python -I`), then delete misses (ask first) and write studies only for
  what you looked at.
- Local media stays in your cache or source folder. The installer excludes it. Art (c) its owners.
- Keep study downloads in the local cache. Never upload to Roblox or any host.

## Limits

- Viewer images are small in the pane; do not claim pixel sizes or exact hex. Write "approx".
- Do not log in, accept cookies beyond the minimum, or submit forms on the site.
