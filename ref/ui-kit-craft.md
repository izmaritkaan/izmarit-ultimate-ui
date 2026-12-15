# Aesthetic kit: libraries, tokens and slop swaps

Read this when you pick a UI library, set up a theme, tune springs or port an idea from a web component gallery. Every API name below was checked in the installed sources under `gamedev-university-repos/` (game-ui-kit, Fusion, spr, TopbarPlus, TextPlus, fancy-text). Re-check the source before you use a member that is not listed here.

## Pick the tool

The project's existing stack wins. Add a library only when it removes more code than it adds.

| Need | Use | Notes |
|---|---|---|
| A few buttons and panels, no framework | Plain instances + `templates/UIAnimator.luau` + `templates/MotionKit.luau` | Default. Tags give hover, press and panel motion |
| Reactive UI in a Vide project | Vide: `create "TextButton" {...}`, `source(0)`, `spring(source, period, dampingRatio)` | Spring solver runs at 120 Hz on Heartbeat |
| Reactive UI in a Fusion project | Fusion `scope:Spring(goal, speed, damping)`; OnyxUI for ready components | Installed Fusion is 0.4.0-dev1, OnyxUI declares `^0.3.0`: pin versions that match before mixing |
| Fluid | Experimental Vide fork (pre-1.0) | Prototype only, not for a shipped game |
| Spring one property without a framework | `spr.target(obj, dampingRatio, frequencyHz, {props})`, `spr.stop(obj)`, `spr.completed(obj, cb)` | Tweens Color3, UDim2, number and more |
| Springs with impulses or React/Vide hooks | Ripple `createSpring(initial, {tension, friction})`, `spring:setGoal(v, {impulse = ...})` | Blends Color3 in Oklab, so mid-colours stay clean |
| Icons in the Roblox topbar | TopbarPlus `Icon.new():setLabel("Shop"):setImage(id):setCaption("...")` | MPL 2.0. Use instead of a custom top-left button row |
| Custom bitmap fonts, per-letter control | TextPlus `TextPlus.Create(frame, text, options)`, `TextPlus.GetBounds(frame)` | Uses its own sizing, not `TextScaled` |
| Dialogue reveal, one impact word | FancyText `MakeText(container, text, config)` with `<typewrite>` or `<fade>` | See the slop table for the effect tags |
| Debug and tuning panels | Iris (immediate mode) | Developers only, never shown to players |
| HUD anatomy and token naming | game-hud (HTML/CSS) | Study only: it is not Roblox code |

## Theme tokens

game-hud skins its markup through about 30 CSS variables, and OnyxUI does the same through colour roles. Copy the idea of a role-based theme, not their colours. Their glass skin is dark slate (`rgba(18,23,32,.62)`), which is banned here. Each role holds one value. Surfaces are a single tint at three transparencies, so you never add a second grey.

```lua
local Theme = {
	surface = Color3.fromHex("1D1B21"), -- warm charcoal; transparency 0.25 base, 0.15 raised, 0.05 pressed
	line = Color3.fromHex("FFF9F0"), -- the outline colour; UIStroke.Transparency 0.8, 0.6 on hover/focus
	text = Color3.fromHex("FFF9F0"), -- dim text = same colour at TextTransparency 0.35
	accent = Color3.fromHex("F4B860"), -- selection, the one primary action, ready state
	danger = Color3.fromHex("FF756E"), -- damage, destructive actions, low health
	ok = Color3.fromHex("9ED89A"), -- health and confirmation
	energy = Color3.fromHex("8CC2F2"), -- mana, stamina or a second resource
}
```

These values pass `palette_audit.py --hud` (families 4, black 0 %, white 0 %, neon 0 %). Text on the surface measures 16.3:1. Replace them with the project's or the reference's colours, and audit them again.

- One accent. The accent marks what can be chosen or what is ready, never decoration.
- Each resource bar gets a lighter partner for its damage ghost: `colour:Lerp(Color3.new(1, 1, 1), 0.7)`, the same mix game-hud uses.
- State changes from OnyxUI: hover lightens the fill slightly, press darkens it, and a disabled control drops to fill transparency 0.925 and content transparency 0.75. A disabled control never changes hue.

## Scales

OnyxUI keeps each scale as a base times a multiplier (default: type 16, padding 16, spacing 22, sizing 22, corner 4, stroke 2). Pick one base per project and use only its steps.

| Scale | Steps (px at 1080p) |
|---|---|
| Type, `UITextSizeConstraint.MaxTextSize` | 12, 14, 16, 20, 24, 32, 48 |
| Padding and gaps | 4, 8, 12, 16, 24, 32 |
| Corner radius | 4 or 8 everywhere; 0 for a sharp fighting-game style. Never mix |
| Stroke | 1 or 2 px, one per control. Thicker only for the selected slot |

At most two font families (see `ref/typography-motion.md`). Use `TextScaled` with a `UITextSizeConstraint`, and keep labels inside the padding.

## Motion

The house values are in `ref/build-workflow.md` section 5 and implemented in `templates/UIAnimator.luau`:

- Enter: 0.95 to 1, Back Out, 0.3 s.
- Exit: Quad Out, 0.15 s.
- Hover: 1.04, mouse only.
- Press: 0.96.

Animate pops with `UIScale`, never with `Size`. Bar fills are the exception: they resize along their width. They come from Emil Kowalski's rules:

- Exits are faster than entrances.
- Never scale from 0.
- Use ease-out for things that enter or leave. Never use ease-in for UI.
- Grow popovers from their trigger: set the `AnchorPoint` toward the trigger.
- Do not animate actions the player repeats hundreds of times, such as hotbar keys or opening the command list. They need instant feedback, not a show.

Libraries name spring stiffness differently. Convert before copying numbers between them:

| Library | Parameter | Same spring as 4 Hz |
|---|---|---|
| spr | `frequency` in Hz | 4 |
| Vide | `period` in seconds = 1 / Hz | 0.25 |
| Fusion, Fluid | `speed` = angular frequency ω = 2π × Hz | 25.1 |
| Ripple, `MotionKit.spring` | `tension` (or stiffness) k = ω², friction c = 2ζω | k 632; c 50 at ζ 1, 30 at ζ 0.6 |

Reference points:

| Spring | ω (rad/s) | Hz | Damping ratio ζ |
|---|---|---|---|
| Fusion default speed 10 | 10 | 1.6 | 1 |
| Ripple default 170/26 | 13 | 2.1 | 1 |
| `MotionKit.spring` 260/25 | 16 | 2.6 | 0.78 |
| OnyxUI speed 40 | 40 | 6.4 | 1 |

Use ζ 1 for anything that moves position. Use ζ 0.6 to 0.8 only for a single scale pop. Keep ζ ≥ 0.6: a wobble below that reads as cheap.

Patterns worth taking from game-hud:

- **Damage ghost.** A pale bar behind the health fill holds the old value, then drains. `AirHUD.luau` uses a 0.13 s delay and a 0.3 s drain for a fast versus HUD. game-hud uses 0.38 s and 0.55 s for slower RPG bars. Cancel the running drain on every new hit so a combo keeps the ghost held. On a heal, snap the ghost to the fill.
- **Staggered entrance.** HUD zones rise about 5 px from 0.975 scale, about 40 ms apart, and the whole group finishes by about 0.5 s. `MotionKit.enter(lead, supports, decor)` already does this. Never stagger more than six items.
- **Cooldown** sweeps linearly. Easing would make the remaining time unreadable. **Floating combat text** rises with ease-out for about 0.95 s, then fades.
- **Reduced motion.** When `GuiService.ReducedMotionEnabled` is on:
  - Snap scale and position.
  - Keep fades.
  - Stop loops.

  UIAnimator, MotionKit and AirHUD already do this.

## Web references, ported

| Reference | Take | Roblox form | Leave behind |
|---|---|---|---|
| Base UI, Radix | One state per control (open, selected, disabled) drives every visual. A dialog moves focus to its first control, closes on Escape, then returns focus to its trigger. Tooltips wait about 0.5 to 0.7 s the first time, then open instantly while one is already showing | Store the state in an attribute. Set `GuiService.SelectedObject` on open and restore it on close. Close on `ButtonB` and Escape | Web ARIA markup |
| Sonner | Newest toast in front, two older ones behind at 0.95 and 0.9 scale. A timer pauses while hovered | `MotionKit.toastStack` | Rich colours for every message type |
| Vaul | Drag a sheet with resistance past its bounds. A fast flick dismisses it | `MotionKit.dragSheet` | Background scale-down of the whole page |
| cmdk | Filter as you type, move with the arrow keys, Enter runs, and a clear "No results" row | A `TextBox` that filters on `GetPropertyChangedSignal("Text")`; at most 8 rows; opens without animation | Fuzzy-score UI chrome |
| NumberFlow | Only the digits that changed roll. Digit width is fixed so the number never jitters | `MotionKit.odometer` | Rolling on every frame of a fast counter |
| Emil Kowalski skills | The timing and easing rules above | UIAnimator values | n/a |
| Magic UI | Number ticker and marquee | `MotionKit.odometer`, `MotionKit.marquee` | Shimmer button, border beam, meteors, particles, animated grid |
| Aceternity | Ideas for layout rhythm in hero sections | Static layout only | Spotlight, background beams, aurora, sparkles, 3D tilt cards, glowing moving border |
| 21st.dev, beautifului, rareui | Component anatomy: one primary action, grouped controls, spacing rhythm | Rebuild the layout in Roblox from the token table | Zinc-black cards, neon outlines, glass blur, copied styling |

## Slop swaps

Check every screen against this table before you ship. A row passes only when its test passes.

| Slop | Swap | Test |
|---|---|---|
| Dark slate glass panel (`#10131A`, `#181D27`, game-hud glass) | Warm tint from the theme at 0.15 to 0.25 transparency | `palette_audit.py --hud` shows no cold slate |
| Sheen sweep or pulse loop on an idle control (game-hud `barsheen`, `selpulse`) | Nothing. Move only when the state changes | Idle screenshots taken 2 s apart are identical |
| Hover changes `Size` (the Ripple README example adds 20 px) | `UIScale` 1.04 on the button | Neighbours do not move on hover |
| Rainbow, wave, jitter, flicker or demonic text (FancyText) | Plain text. `<typewrite>` or `<fade>` for dialogue, `<smash>` for one impact word | Each line is readable in one still frame |
| Neon glow around the accent | Accent fill or outline on the selected state only | Zero glows on a screen with nothing selected |
| Bevels, inner shadows, grain, scanlines, glitch | A flat fill and one thin outline | Each control has one fill and one stroke |
| Every label in its own box | One surface per group, labels inside its padding | Count boxes; a group needs one |
| Emoji or Unicode symbols as icons | Vector icons from one set at one stroke weight | Icons share a weight and fit the same box |
| Hazard stripes on a danger button | Danger fill with a verb ("Delete loadout") | The verb names the result |
| Custom top-left icon row | TopbarPlus icons | Icons line up with the Roblox topbar on every device |
| `UIGradient` on a `TextButton`, gradient strokes | A solid fill. A gradient only on a child `Frame` the reference shows | No gradient under any `TextButton` |
| Pops from scale 0 or long bouncy entrances | 0.95 to 1, Back Out, 0.3 s | Whole panel settles within 0.3 s |
| Ease-in exits, exits as long as entrances | Quad Out, 0.15 s | Exit finishes in half the entrance time |
| Cooldown or health bars that bounce | Linear cooldown; Quad Out fill plus a damage ghost | Remaining time reads correctly at 50 % |
| Iris or debug panels left in a player build | Strip them or gate them to developers | Nothing debug-only appears on a fresh client |
| Mixed corner radii, three or more fonts | One radius, at most two families | Scan the screen for any odd corner or font |

## Licences

- Fusion, Vide, Ripple, spr, OnyxUI, Iris, TextPlus and game-hud are MIT. Credit the source when you copy code.
- TopbarPlus is MPL 2.0. Modified TopbarPlus files must stay MPL 2.0, but your own code that uses it does not.
- fancy-text has no licence file. Its README only says it may be used in Roblox projects. Credit the author, and copy only what you need.
- Borrowing a pattern needs no copying, but write it down in the study note.
- Keep third-party media in local study folders only.
