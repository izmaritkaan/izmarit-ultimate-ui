# Build workflow: Figma first, Studio Edit-mode fallback, animated by default

Role: autonomous Roblox UI/UX architect and technical artist. Do this after the genre map and the reference pass
(`SKILL.md` flow). Respect the project instructions and user authorization for Play, capture, saving and publishing.

## 1. Pick the source (decide once, say it in one line)

```
Figma link / file given, or Figma MCP tools reachable?  -> yes: section 2
no                                                      -> section 3 (build from scratch in Studio, Edit mode)
```

- Figma tools are not always loaded. Check with ToolSearch "figma". If none surface and the user gave a Figma link,
  say the Figma connector needs authorising (`/mcp`) and continue with section 3 from the studies. Do not ask for tokens.
- With access, use the `figma:figma-design-to-code` and `figma:figma-use` skills to read the file.

## 2. Figma to Roblox mapping

Read the layer structure, not a screenshot: Auto Layout, Frames, Vectors, colour styles, text styles.

| Figma | Roblox |
|---|---|
| Frame, Group | `Frame` (main panels: `CanvasGroup`, see cost note) |
| Auto Layout (row / column / wrap) | `UIListLayout` / `UIGridLayout` + `UIPadding` (gap = `Padding`, as scale) |
| Fill | `BackgroundColor3` + `BackgroundTransparency` (flat). A gradient only when the reference clearly shows one, on a Frame child via `UIGradient` |
| Stroke | `UIStroke` (thickness is pixels: keep 1 to 2) |
| Corner radius | `UICorner` (use a scale value so it follows size) |
| Component variants: Default, Hover, Pressed, Disabled | button states driven by `templates/UIAnimator.luau`; Disabled = `AutoButtonColor=false` plus dimmer colours |
| Text style | `TextLabel` + `FontFace`, `TextScaled = true` capped by `UITextSizeConstraint` |
| Complex vector icon, special background shape | high-resolution PNG, 9-slice: `ImageLabel.ScaleType = Enum.ScaleType.Slice`, `SliceCenter` set, `Image = "rbxassetid://0"` PLACEHOLDER |

Placeholder ids: write `rbxassetid://0` and list every placeholder in the report with its Figma node name. Never invent
an id. The user uploads their own art; do not call `upload_image` on reference screenshots from the study library.

## 3. No Figma: build from scratch in Studio (Edit mode only)

- Target `StarterGui`. Create every `ScreenGui`, `Frame`, `LocalScript`, `ModuleScript` as a persistent object in Edit
  mode (Studio MCP `execute_luau` or `multi_edit`). Do not press Play, do not send key presses, no screenshots unless
  the user asks. The user tests.
- Scripts: one `LocalScript` per ScreenGui for logic, one shared `UIAnimator` ModuleScript (`templates/UIAnimator.luau`),
  input through the Input Action System (`ref/roblox-impl.md`).
- After building: print the instance tree (names only) so the user knows what was added and can delete it.
- Call `get_best_practices` before engine APIs. Note: it lists the Audio API (`AudioPlayer`) as the newer sound system;
  the user asked for `Sound` objects for UI clicks, so the template uses `Sound`. Say so once.

## 4. Technical standards (hard)

1. Size and position with scale only: `UDim2.fromScale`. Pixels only for `UIStroke.Thickness` and similar fixed values.
2. `UIAspectRatioConstraint` on every card and button.
3. Layout by `UIListLayout`, `UIGridLayout`, `UIPadding`. No hand-placed rows.
4. Main panels are `CanvasGroup` (one fade for the whole panel). Cost: it renders to a texture, so only main panels, never
   nested, never one per list item.
5. Depth: `UICorner` and one thin `UIStroke`. Default surfaces are flat translucent fills. Do not add sheen strips,
   gradient strokes, shimmer, rotating gradients, glow or textured images unless the user's reference shows them.
   Top Roblox games (TSB, JJS) keep the HUD flat and put the spectacle in world VFX. Never a `UIGradient` on a `TextButton`.
6. `TextScaled = true` always paired with `UITextSizeConstraint` (MaxTextSize set).
7. Colours: 60-30-10, no `#000000`, no raw neon (s>0.9 and v>0.9), no cold slate boxes `#10131A`/`#11141B`/`#181D27`,
   no Unicode emoji, no 1 px neon border. Palettes: `izmarit-animation/ref/palettes-kits-studies.md`.
   Keep the palette appropriate to the genre. In combat, prefer transparent controls and stable text anchors.
   Full rules and the pre-ship audit: `ref/anti-slop.md`. Check hex values with `tools/palette_audit.py --hud --hex ...`.
8. Touch: 44 px (or ~0.07 of screen height) minimum targets, `Activated` for clicks, nothing important hover-only.

## 5. Animation architecture (mandatory)

`templates/UIAnimator.luau` handles controls and panel transitions. It wires by CollectionService tags, so any new UI gets motion by
adding a tag, not by new code.

| Moment | Rule |
|---|---|
| Panel enter | `UIScale` 0.95 to 1, `Back` Out, 0.3 s, plus `CanvasGroup.GroupTransparency` 1 to 0 (Quad, 0.25 s) |
| Panel exit | Quad Out, 0.15 s (shorter than enter, never ease-in), then `Visible = false` (a newer `show` cancels it) |
| Hover (mouse only) | `UIScale` 1.04, `UIStroke` brighter. No sweep |
| Press | `UIScale` 0.96 (Quad, 0.08 s), release back with `Back` Out |
| Sound | `hover`, `click`, `open`, `close` Sound objects, short, soft, high-pitched. Ids are config values |

For rolling counters, toasts, drag sheets and staged entrances use `templates/MotionKit.luau`. It holds only functional motion; do not add decorative loops to it.

Sound ids: never guess. With Studio access search with `search_asset`, pick short UI sounds, record the id and the
creator in the study note. Without it, leave the ids empty (silent) and list them as missing.

Tags: `UIButton` (TextButton/ImageButton). The template still supports an optional `Shine` child and a `UIAmbient` tag. Use them only when the user's reference shows a sweep or rotating rarity frame.
For full-screen menus follow `ref/menu-motion.md` and mount `templates/MenuBackdrop.luau` behind the controls. Call the returned cleanup function on teardown.

Lighting and effects (glow, shadow, sparks, vignette, menu blur/bloom, lit icons): `ref/lighting-fx.md` for the rules,
`templates/UIFx.luau` for the code. Same cleanup rule: every `UIFx` loop returns a stop function; call it on hide.

## 6. Check without Play

- Read-only audit through `execute_luau`: count of `UIAspectRatioConstraint` vs cards/buttons, any `TextButton` with a
  `UIGradient` child, any `Size` that uses Offset, `TextScaled` without `UITextSizeConstraint`. Record observed defects and retest fixes. Check offsets in context, including intentional fixed touch sizes.
- Report actual verification coverage. Distinguish compilation, runtime, device and visual tests.
