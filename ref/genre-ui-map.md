# Genre -> UI map (Roblox)

Seed knowledge from common game-UI practice. An entry becomes "studied" when a note in `studies/` backs it.
Pick the genre, take its screens and HUD, drop everything else. Reference games are for the learning step, not for copying art.

Include only the controls and status values required by the current gameplay. Use safe areas and keep the central action clear.

| Genre | HUD (always visible) | Screens (opened) | Signature feel | Search on interfaceingame |
|---|---|---|---|---|
| Simulator / clicker | Currency stack (top or left), pet/boost icons, progress to next zone, big action button on mobile | Shop (gamepasses, boosts), Pets/inventory grid, Rebirth, Index/collection, Daily reward | Numbers count up, pop on pickup, rarity colours, chunky buttons, constant reward juice | `?genres=simulation` + `elements=store`, `inventory`, `progress` |
| Tycoon | Cash, income/s, build prompts near plot, plot owner tag | Upgrade/buy menu, Rebirth, Settings | Clear cost vs have, satisfying purchase pop | `simulation` + `store`, `stats` |
| Obby / platformer | Stage counter, timer, checkpoint toast, skip-stage button | Stage select, Shop (trails), Leaderboard, Win screen | Minimal HUD, readable on busy 3D, fast respawn feedback | `platformer` + `level-selection`, `game-over` |
| Battlegrounds / arena fighter | Health, equipped abilities and input hints | Fighter selection, settings | One selected verb, stable keys, thin health track and a clear portrait | `fighting` + `main-menu`, `character`, `in-game` |
| Anime fighter / action RPG | Health + stamina/energy bars, skill bar (4-6 slots, cooldowns, key hints), target/boss bar, combo counter, damage numbers | Character/stats, Skill tree, Inventory/equipment, Quest log, Shop, Character select | Impact frames, bar lag trail, skill ready pop, ink/brush style possible | `action`, `rpg`, `fighting` + `in-game`, `stats`, `skill-tree` |
| MMO / RPG | Health/mana, XP bar, skill bar, minimap, quest tracker, chat, buff row | Inventory, Equipment, Skill tree, Map, Quest, Party/friends, Trade | Dense but ordered; tooltips with rarity borders | `mmo`, `rpg` + `inventory`, `map`, `quest`, `skill-tree` |
| FPS / shooter | Crosshair, ammo/mag, health, grenade/ability, hit marker, killfeed, minimap/compass, scoreboard on hold | Loadout/custom class, Match end, Settings (sensitivity, keybinds), Lobby | HUD stays at screen edges, centre clear, hit markers instant | `fps` + `in-game`, `inventory`, `scoreboard`, `lobby` |
| Horror | Almost nothing: stamina pip, item prompt, flashlight/battery, subtle objective | Pause, Settings, Death screen | Diegetic and sparse, vignette, fade-ins, no bright chrome | `?themes=horror` + `in-game`, `game-over` |
| Racing | Speedometer, position (1st/8), lap, minimap, nitro bar, wrong-way | Garage/car select, Race result, Track select | Speed lines, big numerals, gauge motion | `racing` + `in-game`, `level-selection` |
| Tower defense | Wave counter, lives, currency, speed toggle, next-wave button, tower build bar | Tower select/upgrade panel, Map select, Loadout, Result | Clear affordability states, range preview | `strategy` + `in-game`, `inventory` |
| Card / strategy | Hand, mana/energy, turn banner, deck count, phase indicator | Deck builder, Collection, Match result, Shop packs | Card hover lift, play arc, pack-open reveal | `card-game`, `strategy` + `inventory`, `store` |
| Survival / crafting | Health/hunger/thirst/stamina, hotbar, compass/time, status effects | Inventory + crafting grid, Build menu, Map, Storage | Hotbar scroll feedback, item stack numbers | `adventure`, `simulation` + `inventory`, `in-game` |
| Roleplay / social | Name tags, emote wheel, chat, money, quick actions | Avatar/outfit, Houses/shop, Phone/menu, Settings | Friendly rounded shapes, big icons, low text | `simulation` + `menu`, `character` |
| Battle royale / PvP | Health/shield, minimap + zone timer, players left, kills, inventory quick slots | Lobby/party, Loadout, Match result, Battle pass | Fast readable, urgency colours only in danger | `fps`, `action` + `lobby`, `progress` |

## Cross-genre screens (build once, reskin per game)

- Level up / rank up (`elements=progress`): banner enter, number count, reward cards, dismiss. Short, 1.5-2.5 s hero beat.
- Store / shop (`elements=store`): left categories, centre item grid, right detail + buy button, currency always visible.
- Settings (`elements=settings`): tabs, sliders with live value, reset to default, apply feedback.
- Loading (`elements=loading`): brand mark, progress, rotating tip. Never a bare bar.
- Game over / result (`elements=game-over`): outcome first, stats second, next action third.

## Layout zones (single rule set)

- Corners: persistent status (health, currency, minimap). Bottom centre: action bar. Top centre: objective/timer.
- Keep the central 40 percent free in action games. Hold detail panels for pause or contextual open.
- On phones thumbs own the lower corners: put the action button and joystick there, push status up.
