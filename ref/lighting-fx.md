# Lighting and effects for UI, GUI and GFX

Read after `ref/anti-slop.md` (palette and layers) and before building any glow, shadow, blur, particle or post effect.

Default to none of this. The combat HUD and ordinary menus stay flat: a translucent fill and one thin outline. Use the effects below only for a moment the brief or reference actually shows, such as a reward reveal or a rarity frame, and use one effect per moment. World VFX carries the spectacle in top battlegrounds games; the UI stays quiet.
Colours always come from the 5-role palette (`anti-slop.md` section 3). A light is a tinted ramp value, never raw neon,
never `#FFFFFF` glow on `#000000`.

## 1. Verified engine facts (Roblox docs read 2026-12-14, classes created in the user's Studio)

| Class | Use | Facts that matter |
|---|---|---|
| `UIShadow` | drop shadow, inset shadow, text shadow, coloured glow | `Mode` Shape/Text; `Inset` true = shadow inside the parent; `BlurRadius` (UDim, scale vs shorter side); `Offset`, `Spread` (UDim2, scale vs parent); `Color`, `Transparency`; several allowed, `ZIndex` can only be negative; follows `UICorner` and rotation; a child `UIGradient` tints it; `ShowBehindParent=false` stops it darkening a transparent parent |
| `UIBlur` | frosted panel (blurs what is behind the parent, not its children) | `Strength` Light/Medium/Heavy, `Color` tint, `Transparency`; docs tag it NotBrowsable, so treat as new: test in Studio before relying on it |
| `ParticleEmitter2D` | native UI particles (sparks, dust, embers, glints) | parent must be a `GuiObject` (ScreenGui, SurfaceGui, BillboardGui); `Emit(n)` default 16; `Rate`, `Lifetime`, `Speed`, `Acceleration`, `Drag`, `SpreadAngle`, `EmissionMode` Point/BoundingBox, `Color`/`Size`/`Transparency` sequences, `Blend` 0 normal .. 1 additive, `Brightness` above 1 glows, flipbook, `TimeScale`; particles draw above the parent's strokes and inset shadows; `Size` is HALF size in offset (pixel) units; docs tag it NotBrowsable |
| `UIGradient` | light sweep, rim fade, vignette, beam fade | never on a `TextButton` (house ban); use a child `Frame`/`ImageLabel` named `Shine` |
| `ViewportFrame` | lit 3D icon | `Ambient`, `LightColor`, `LightDirection`, `ImageColor3` tints the result |
| `BloomEffect`, `ColorCorrectionEffect`, `BlurEffect`, `DepthOfFieldEffect` | full-screen post under `Lighting` | client-side look; restore on close; mobile cost |

All ten classes above were created successfully with `Instance.new` in the user's Studio on 2026-12-14. Nothing was
parented, saved or played. Their look in game was NOT checked.

Old pooled-`ImageLabel` particles are now a fallback only (use when `ParticleEmitter2D` is missing from a player's build).

## 2. What the references show (one 900 px sheet: Hades, Genshin, Fortnite shop, Armello, Deathloop, Fortnite win)

Defects of weak UI the sheet exposes, each with the fix:
1. Glow that spreads over the whole panel: in every reference the glow stays inside or hugs one element (Fortnite
   card edge, Deathloop icons, Genshin green beam). Fix: one hero light per screen.
2. Equal brightness for every card: Fortnite lights only the selected card (yellow edge, brighter body) and dims the
   rest. Fix: hierarchy by light, state change by light plus shape.
3. Light with no source: Hades tints the dialogue frame gold-cream and the scene vignette is dark teal, so the light
   reads as coming from the scene. Fix: pick the key light colour from the scene, tint panel highlight with it.
4. Hard-edged black drop shadows on a bright world (Genshin, Armello use soft, wide, low-opacity shadows). Fix:
   `UIShadow` with a large `BlurRadius` and `Transparency` 0.6 to 0.8, tinted by the panel's dark role.
5. Victory text in Fortnite sits on an ink-dark backing before the glow. Fix: backing first, glow second.

## 3. Light types (pick at most two per screen)

| Light | Build | Palette rule |
|---|---|---|
| Soft shadow | `UIShadow`, Offset (0,0.02), BlurRadius 0.12 to 0.2, Transparency 0.65 | dark role, never `#000000` |
| Inset rim light | `UIShadow` `Inset=true`, tiny Offset up, Transparency 0.5, colour = highlight ramp step | one step lighter than the panel, warm or cool to match the key light |
| Coloured glow (rarity, active) | `UIShadow` behind the element, `Spread` 0.02, `BlurRadius` 0.2, colour = accent ramp | needs a dark panel behind it or it vanishes |
| Pool of light behind the hero | large round `ImageLabel` (soft radial texture), accent colour, Transparency 0.7 | dark backing under it, 60-30-10 stays |
| Light sweep | the `Shine` child plus `UIGradient.Offset` tween (already in `templates/UIAnimator.luau`) | cream or tinted highlight, never pure white |
| Light beams (reward) | 3 to 6 thin rotated rectangles with a fading `UIGradient`, rotate 6 to 10 deg/s | accent colour, transparency 0.8 and up |
| Vignette | full-screen `Frame` with a radial `UIGradient` from clear to dark role, or `ColorCorrection` | tinted dark, never black |
| Impact flash | 1 to 2 frames of a cream `Frame` at 0.3 transparency | used for hit, level up only |
| Sparks, dust, embers | `ParticleEmitter2D`, `Blend` 0.6 to 1, accent `ColorSequence`, `Emit(8..24)` on events | lifetime under 1.2 s |
| Frosted panel | `UIBlur` Medium plus tint `Color` from panel role, `Transparency` 0.3 | text on top must pass contrast |
| Lit 3D icon | `ViewportFrame`, `LightDirection` from top-left, `LightColor` warm, `Ambient` cool-dark | same direction on every icon on screen |

## 4. Rules (hard)

1. Dark backing before any glow. A glow on a light or flat-mid panel is a defect.
2. Colours from the palette ramp. Check with `python -I tools/palette_audit.py --hex ...`: raw neon and `#000000` FAIL.
3. One light direction per screen (top-left default). Shadows and rim lights agree with it.
4. At most 2 light types per screen, at most 1 looping. Loops stop when hidden (`Visible=false`, `Enabled=false`,
   `TimeScale=0` for emitters).
5. Pulse only the hero element, 2 to 4 s, 10 to 15 percent of brightness. Never pulse everything.
6. Text never carries a glow. Use `UIShadow` `Mode=Text` with a dark role colour if it needs separation.
7. `ParticleEmitter2D` sizes are pixels. The scale-only layout rule has this one exception: compute from
   `AbsoluteSize` when the screen resizes (`UIFx.makeSparks` in `templates/UIFx.luau` reads it once; rebuild on resize).
8. No `UIGradient` on a `TextButton`. Light sweeps live on a `Shine` child.
9. Rarity or state colour comes from the genre map and `anti-slop.md` mood table, not from a brighter version of one hue.
10. Mobile: at most 2 `UIBlur`, at most 3 emitters with `Rate` over 0, no `DepthOfFieldEffect` on touch.
11. Post effects: only on a menu that covers the world. Save the old values, tween in over 0.25 to 0.35 s, tween out
    and restore on close. Never leave a `BlurEffect` active after the menu hides.
12. Do not copy a studio's art, glow textures or logos from `refs/`. Use an original soft mask or a directional fade on a separate layer.

## 5. World GFX (BasePart, Attachment, 3D)

Full 6-layer stack lives in `../izmarit-animation/ref/ui-gfx.md` section 4. Lighting additions:
- Pair every glowing emitter with a short-lived `PointLight` (Brightness 1 to 3, Range 8 to 14, ramp colour) tweened
  to 0 in under 0.4 s. A permanent light is a defect.
- `ParticleEmitter.LightEmission` 0.5 to 1 for glow layers; white textures, colour in the `ColorSequence`.
- A glow layer without an ink or smoke layer under it is the "white blob" defect.
- `LightInfluence` on `ParticleEmitter2D` works only for world-space SurfaceGui/BillboardGui, not ScreenGui.

## 6. Pre-ship lighting audit (write the answers)

1. Where is the key light, and does every shadow and rim agree? 2. Which one element is the hero light?
3. List every loop and what stops it. 4. Is every glow over a dark backing? 5. Colours audited with `palette_audit.py`?
6. Contrast of text over blur or glow (aim at least 4.5:1)? 7. Does closing the menu restore Lighting and clear emitters?
8. Cost: counts of `UIBlur`, running emitters, post effects. 9. Any raw neon, pure white glow, `#000000`, emoji?
10. Anything copied from `refs/`? Must be no.

Report what you could not see (no Play, no mobile device): the look of blur, bloom and particles is unchecked until the
user opens the place.
