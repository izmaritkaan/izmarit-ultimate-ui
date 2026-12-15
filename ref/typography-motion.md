# Typography, colour and motion review

## Pick the face from a real specimen

1. Read the latest brief for the requested language and device. Record the immediate action in one verb. Remove duplicate instructions, product slogans, empty badges and fictional stats. Match the verb to the resulting state. A button that starts combat should say "Enter arena". A button that opens a roster should say "Fighters".
2. Compare at least three available families with the actual title, longest label, digits, punctuation and translated glyphs, at the planned screen size. Check upright, bold and italic separately. A family may substitute a different weight. Use a single 900 px review sheet and inspect actual TextBounds at final scale.
3. For an energetic arena, try Oswald Bold upright for short commands, Builder Sans Bold for mixed-case instructions, or Roboto Condensed for compact controls. For a quieter game compare an upright book face and a neutral sans. Retain only two UI families. A custom title can be a separate piece of lettering. Keep the visual gap between title and subtitle smaller than the gap to navigation.
4. Set explicit sizes for repeated rows, give them equal baselines, and reserve a column for time or status. For fitted single lines test TextScaled with a UITextSizeConstraint. Check TextFits after layout. Geometry or owned artwork can replace a display word if it hits the renderer's size limit. Avoid multiple coincident strokes that close counters. Verify the fallback in Play when authorized.
5. Test the widest word, 100%, 115%, an empty value and a localized string. Count actual visible text labels and inspect whether each one answers a player question.

[Roblox Font families](https://create.roblox.com/docs/reference/engine/enums/Font) · [Size constraints](https://create.roblox.com/docs/ui/size-modifiers) · [Measuring text](https://create.roblox.com/docs/reference/engine/classes/TextService/GetTextBoundsAsync)

## Vary the palette on purpose

Compare the last approved palette with two new directions from this game's references. Choose colours by the environment, character and interaction. Keep health and danger meanings predictable across characters. A bright field behind a button can erase its edge. At the worst frame, check normal, selected, pressed, disabled and gamepad focus over the brightest and darkest scenery. Pair colour with a shape, position or value change. Keep transient effects and persistent labels in different layers. Test the shortest distance between the rightmost control and the diagonal at each row's bottom edge, including drift, stroke and press motion. A positive margin must remain throughout.

## Motion budget for an arena menu

These are starting settings for a prototype. Reference thumbnails provide no timing evidence.

- Give each animated property one owner. The click target stays fixed. Animate the backing, indicator or icon, keeping the text legible from the first frame. Switch ink and backing contrast together. Keep movement inside the reserved space.
- Try 70 ms press, 140–190 ms release or focus, 210 ms page entrance. Reverse direction mid-transition and press twice before a tween finishes. Cancel a delayed trail when health recovers. Avoid scheduling old state after a newer selection.
- Give the portrait a small camera drift and a clear pose. Test the extremes for an arm covering the face. Put action lines behind the portrait and focal disk. At reduced motion remove drift, kicks and jitter. Pause hidden scenes and disconnect listeners when destroyed.
- In an arena HUD, give health and abilities one shared scale and separate child bounds. For a bar-only brief, remove labels, numbers, character names, separate cards and idle effects. Try a translucent track with a narrow dark edge and immediate remaining length. Test low, full, zero, rapid heal after damage, max-health change, respawn and the smallest available gap to key hints.
- Record the visible result, measured clearances and missing checks. Scope exact project preferences to the current project. Promote transferable lessons through the reference pass.

## Optional portrait template

Mount the FighterStage ModuleScript under your client. Pass a ScreenGui and an optional folder of owned R6 KeyframeSequences to Stage.mount(screen, clips). Use the returned function with an index from 1 to 4 and a Color3 tint. Adapt the four move names, times and angles to the actual roster. Missing clips use the static avatar. The preview copies the local character into a ViewportFrame and leaves the world camera and Lighting alone. Destroy the scene when retiring the menu.

## Layer order check

Set the menu ScreenGui to Enum.ZIndexBehavior.Sibling. Keep scene, controls and detail overlays in separate branches, with the overlay above the scene. A raised ViewportFrame can otherwise draw between the text and its backing under global ordering. Inspect the brightest pose over the detail region. TextFits alone cannot detect lost contrast.
