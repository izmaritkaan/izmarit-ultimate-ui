# Call of Duty: Modern Warfare - Custom loadout (inventory, stats, FPS)

Source: https://interfaceingame.com/screenshots/call-of-duty-modern-warfare-custom-loadout/ (Interface In Game; art (c) Activision / Infinity Ward, viewed only)
Studied: 2026-12-14 | Frames viewed: 1 (small, 480x360 view) | Video: tagged no
Limited detail: sizes, hex and text are approximate. This note proves the workflow, not a full study.

## Layout
- Header "CUSTOM LOADOUT 1" top-left, large caps. A small level + XP strip top-right.
- A narrow vertical list panel on the left third: stacked rows for Primary Weapon, Secondary Weapon, Perks, Lethal, Tactical.
- The rest of the screen is the 3D/photo backdrop with the weapon shown large, centre-right. The UI does not cover the hero object.
- A small "Back" key hint bottom-left.

## Hierarchy
1. Weapon render (biggest). 2. Header. 3. Selected row (highlighted). 4. Other rows (dim). 5. Hints.

## Shape and depth
- Rows are flat, thin, slightly translucent dark panels with a thin divider; no heavy rounding.
- Selected row has a bright cool-blue fill/accent, the only saturated colour on screen.
- Dark desaturated backdrop with shallow depth of field so the list reads.

## Colour (approx)
| Role | Hex approx | Share |
|---|---|---|
| Backdrop/panels | near-black grey-green | ~60 |
| Text, dividers | light grey | ~30 |
| Selected accent | cool blue | ~10 |

## States
Selected = blue fill. Unselected = dim translucent. Category rows show a small icon row (perks, grenades).

## Motion
Not visible in a still. Unknown.

## Roblox build
Frame list (`UIListLayout`) + selected row tinted with the accent + a ViewportFrame or ViewportFrame-fed model for the item preview.
Copy: left list / right hero layout, single accent colour for selection, UI kept off the hero. Do not copy art, logo, text or icons.

## Takeaways
1. One saturated accent for selection, everything else muted (this is the 60-30-10 rule in practice).
2. Keep the hero object unobstructed; list on one side.
3. Always show the back/confirm key hint in a corner.
