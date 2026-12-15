# Hades - Fight (in-game HUD, action rpg)

Source: https://interfaceingame.com/screenshots/hades-fight/ (art (c) Supergiant Games; viewed only) | Studied: 2026-12-14 | Frames: 1, small | Video: no
Limited detail: text unreadable at this size; positions only.

## Layout
Top centre: thin boss health bar with a small name label. Left edge: vertical column of small round boon icons. Bottom left: player health bar with a numeric readout and a small resource counter. Bottom right: currency number. Centre of screen is left completely clear for the action.

## Hierarchy
Action first; HUD is small and pushed to the edges. Boss bar is the widest element; everything else is icon-sized.

## Shape and depth
Slim flat bars with dark backing and a coloured fill (red health). Round icons with a thin rim. Almost no panels.

## Colour (approx)
HUD stays muted and dark; red for health, a few jewel colours for boon icons. The game art carries the saturation, not the HUD.

## Roblox build
Frame bars (backing + fill + optional lag fill), a UIListLayout column for status icons, one TextLabel for currency. Copy: edge-pinned minimal HUD, thin boss bar, icon column for buffs. Roblox-fit: high (very cheap to build, mobile-safe if bars are enlarged).

## Takeaways
1. Keep the centre clear; HUD at the edges.
2. Buffs as a compact vertical icon column.
3. Boss bar thin and wide at top centre, name above it.
