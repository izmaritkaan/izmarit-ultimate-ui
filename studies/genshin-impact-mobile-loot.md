# Genshin Impact (mobile) - Loot (in-game HUD, mobile, action rpg)

Source: https://interfaceingame.com/screenshots/genshin-impact-mobile-loot/ (art (c) miHoYo; viewed only) | Studied: 2026-12-14 | Frames: 1, small | Video: no
Limited detail: sizes approximate.

## Layout
Top-left: round minimap and a small quest/mode chip row. Top-right: small icon buttons (menu, events) and an area label. Right side bottom: thumb cluster, one large round attack button with smaller round skill buttons arranged in an arc around it. Left bottom: virtual joystick area (empty until touched). Right-middle: loot pickup list, stacked rows with a small icon + item name, the focused row highlighted. Small floating prompt text near the character.

## Hierarchy
World first. Thumb buttons are the strongest UI. Pickup list is mid. Top chips are smallest.

## Shape and depth
Round buttons with a thin light rim and soft translucent fill; list rows are flat pills with a dark translucent backing.

## Colour (approx)
Translucent dark ~60, white text/rims ~30, element accent colours on skill icons ~10.

## Roblox build
Mobile first: bottom-right arc of ImageButtons (use Activated, 44 px minimum, bigger primary), ScreenInsets for safe area, pickup list as UIListLayout rows (UICorner pill, translucent Frame backing). Use the Input Action System for keys and Activated for touch. Roblox-fit: very high; this is the reference for a mobile combat HUD.

## Takeaways
1. Primary action large, secondary skills in an arc within thumb reach.
2. Pickup list on the right-middle, highlight the focused row.
3. Minimap and status stay small in the top corners.
