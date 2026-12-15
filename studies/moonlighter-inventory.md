# Moonlighter - Inventory (inventory, rpg)

Source: https://interfaceingame.com/screenshots/moonlighter-inventory/ (art (c) Digital Sun; viewed only) | Studied: 2026-12-14 | Frames: 1, small | Video: no | Site likes: 33
Limited detail: sizes and colours are approximate.

## Layout
Open-book metaphor. Left page: grid of square item slots (about 5 columns, 4 rows), top bar with a health strip. Right page: character art, detail and tab ribbons on the right edge. Key hints along the bottom.

## Hierarchy
Item grid first, character second, tabs third, key hints last.

## Shape and depth
Flat pixel-style panels on a paper/leather page; thin dark outlines; slots are the same size with a small inset. No blur.

## Colour (approx)
Cream paper ~60, brown leather and ink ~30, teal and orange tabs/accents ~10.

## States
Selected slot has a brighter frame; empty slots dim; tabs are coloured ribbons.

## Roblox build
Frame with UIGridLayout for slots (UICorner small), UIStroke for outline, ImageLabel for page paper texture from your own kit. Tabs = TextButton row (no UIGradient on buttons). Copy: theme-as-container (book, crate, backpack) + uniform slot grid. Do not copy art or icons.
Roblox-fit: high (flat, grid, tabs, mobile-friendly with larger slots).

## Takeaways
1. Give the inventory a physical container metaphor that matches the game theme.
2. Uniform slot size, one selected-state frame.
3. Tabs as coloured ribbons on the page edge.
