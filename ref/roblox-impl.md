# Roblox implementation notes (UI)

Call Studio MCP `get_best_practices` before engine APIs; read the doc page before writing from memory.
Only touch a place when the user says so (SKILL.md section 4).

## Structure

- One `ScreenGui` per concern (HUD, menus, toasts, modals). `ResetOnSpawn = false` for HUD.
- `DisplayOrder` plan: HUD 0-5, menus 10, modals 20, toasts 30, loading 100. A dimmed overlay at a higher order mutes
  everything below it. This happened: a HUD at order 0 sat under a character-select overlay at order 10.
- Sizes: scale for layout, `UIAspectRatioConstraint` for shapes, `UIScale` for press/pop animation (never tween Size for a pop).
- Safe area: check the `ScreenInsets` property on ScreenGui and `GuiService` before placing edge UI. Keep status clear of the topbar and notches.
- Layout: `UIListLayout`, `UIGridLayout`, `UIPadding`, `UICorner`, `UIStroke`. `UIGradient` is allowed on Frames, not on `TextButton`.

## Input (Input Action System, per Studio best practices)

- `InputContext` > `InputAction` (Type Bool) > `InputBinding` (KeyCode). Events `Pressed`, `Released`.
  `PreferredBinding` is read-only; `InputBinding.DisplayName` and `DisplayImage` override what a hint shows.
- Click and touch: use the button's `Activated`. A touch `InputBinding.UIButton` link breaks when StarterGui is cloned to PlayerGui.
- Show key hints from `PreferredBinding` and re-read on change, so rebinding and gamepad update the hint.
- Prefer `UserInputService.PreferredInput` over `TouchEnabled` checks for switching prompts.

## Motion

- `TweenService` for fades and one-offs; a small spring helper or `spr` / Ripple / Fusion for movement and scale. Their spring units differ: convert with the table in `ref/ui-kit-craft.md`.
- House values live in `ref/build-workflow.md` section 5 and `templates/UIAnimator.luau`: enter UIScale 0.95 -> 1 Back Out 0.3 s with GroupTransparency 1 -> 0; exit Quad Out 0.15 s; hover 1.04 (mouse only); press 0.96 in 80 ms, release Back Out 0.2 s. Staged entrances use `MotionKit.enter`.
- Bars: live fill and a delayed lag fill behind it. Numbers count up with a Heartbeat step, not a tween on text.
- Cooldown overlay: tween Size Y from 1 to 0 linearly over the cooldown, countdown text from a Heartbeat loop. Cap text updates to 0.1 s.
- Pool damage numbers and toasts; do not Instance.new per event at high rates.

## Cleanup

Keep connections in one cleanup list per screen (use Janitor if installed) and clear on close. Cancel tweens before destroying.

## Mobile

Touch targets at least 44 px, bottom corners for thumbs, no hover-only information, test the narrowest landscape width.

## Lessons from builds (append here)

1. Skill bar, first build: countdown text overlapped the icon (fixed by moving it to a bottom strip with a stroke);
   key tabs were too small (34x20 px, size 15 text works better); the overlay order issue above.
   Press, cooldown and countdown were seen working in Play via keyboard input; ready pop, gamepad and touch were not checked.
