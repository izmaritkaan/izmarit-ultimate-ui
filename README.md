# Izmarit Ultimate UI 3.0

**Turn a Roblox UI reference into editable Luau, from the first button outline to the last cooldown tick.**

Izmarit Ultimate UI is a skill for **Codex, Claude Code, and Gemini CLI**. Give your coding assistant a screenshot, a short gameplay clip, or a description of your game. It helps you break the interface into controls, build them in Roblox, and check what happens when players actually use them.

![AirHUD on dark and light test backgrounds in Roblox Studio](AirHUD.jpg)

*One layout, two combat states. The health bar spans the three actions. Each name stays put as its cooldown runs.*

**[Download the skill pack](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/izmarit-ultimate-ui-3.0.zip)** · **[Roblox HUD demo](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/AirHUD.rbxmx)** · **[Integration guide](ref/air-hud.md)**

## Try the HUD in Studio

Insert **AirHUD.rbxmx** under **StarterGui** in a blank place and press Play. The sample simulates three abilities and one ultimate. It does not modify your character or require a server.

| Key | Demo action |
| --- | --- |
| 1, 2, 3 | Start a cooldown and build charge |
| G | Spend a full charge |
| H | Cycle health and watch the delayed damage fill |
| K | Switch between four move sets |
| I | Toggle numbered and illustrated layouts |

For production, connect [AirHUD.luau](templates/AirHUD.luau) to the game's own state. The [design review](ref/anti-slop.md) explains the spacing, contrast tests, and checks for label collisions.

<details>
<summary>Also included · Dusk Menu</summary>

![Dusk Vista, the landscape drawn by the included Roblox menu demo](DuskVista.png)

*The background from the [Dusk Menu demo](DuskMenu.rbxmx). Try the interactive menu in a blank Roblox Studio project.*

</details>

## What you can build

- **Combat HUDs** with distinct ability icons, cooldowns, health bars, and a separate ultimate meter.
- **Menus and character selectors** with animated backgrounds, keyboard focus, button feedback, and reduced-motion support.
- **Skin shops** with material swatches and a preview that stays separate from the equipped theme.
- **Interfaces based on your references.** Measure visible controls, sample colors, trace simple high-contrast icons, and turn reviewed layouts into editable Luau data.

The kit includes **14 Luau files**, **16 ability icons**, and a searchable directory of **407 games**. The directory links to [Interface In Game](https://interfaceingame.com/). The [composition atlas](studies/composition-atlas.md) covers a smaller selection of reviewed examples.

## Install in a few minutes

1. On GitHub, select **Code → Download ZIP** and extract it.
2. Open a terminal in the folder containing `SKILL.md`. Use Python 3.11 or newer.
3. Run the check and the installer for your assistant. You only need one install command.

```sh
python -I tools/check.py
```

| Assistant | Install command |
| --- | --- |
| Codex | `python -I tools/install.py --agent codex --no-instructions` |
| Claude Code | `python -I tools/install.py --agent claude --no-instructions` |
| Gemini CLI | `python -I tools/install.py --agent gemini --no-instructions` |

4. Start a new session and mention **izmarit-ultimate-ui** in your request. For direct changes to an open game, connect your assistant to Roblox Studio through MCP.

These commands leave your global agent instructions unchanged. Add `--dry-run` to preview the destination. Reinstalling updates matching files, so back up any templates you customized. On Windows, you can use `py -3.11` in place of `python` if that is how you run Python 3.11.

### Other AI coding assistants

For assistants that support folder-based skills, extract the release and copy the entire **izmarit-ultimate-ui** directory into the assistant's skills directory. Keep SKILL.md and its sibling folders together. For a file-aware assistant without a skills installer, open the extracted folder and ask it to read SKILL.md and the relevant guide before editing your UI. File access, Python execution and Studio integration depend on the host.

### Optional screenshot and video tools

For local image analysis and frame sampling, run these commands in the same Python environment.

```sh
python -m pip install -r requirements.txt
python -I tools/check.py --media
```

The game directory, written studies, and geometry audit work without the media packages.

## Try it

**Start from a game idea**

> Use izmarit-ultimate-ui to design a desktop battlegrounds HUD. Put three abilities below a wide ultimate meter. Keep the move names fixed during cooldowns and place a translucent health bar underneath. Show me the layout before editing my game.

**Rebuild a reference**

> Use izmarit-ultimate-ui to study the attached menu. Keep its proportions and separate the buttons, icons, and labels. Check for overlaps, then export the reviewed controls as Luau. Flag any interaction you can’t see in the screenshot.

**Improve an existing shop**

> Use izmarit-ultimate-ui to review my shop in Roblox Studio. Keep the current art direction. Make the equipped skin easy to distinguish from the preview, then test cancel and reopen in Play mode.

## How reference learning works

The scanner finds candidate regions and samples colors or video frames. Your assistant reviews the controls and records their roles, positions, states, and icon paths. The geometry audit flags overlapping buttons, icons crossing text, and children extending beyond their parents.

A screenshot can establish layout and color. Use a clip to study timing. The export provides an editable starting point. Custom artwork, fonts, gameplay callbacks, and purchase logic may need project-specific work.

<details>
<summary>Command-line examples</summary>

Run from the skill folder. The first command works immediately. For the second, replace `menu.png` with a local file.

```sh
python -I tools/iig_lookup.py --project arena --genre battlegrounds --element skill-bar --platform desktop
python -I tools/reference.py scan --project arena --screen main-menu menu.png
python -I tools/reference.py recall --project arena --screen main-menu
```

Use the [reference workflow](ref/media-learning.md) for the review format, geometry audit, Luau export, and screenshot comparison. Keep the same project and screen names across sessions.

</details>

## Run the Roblox demo

Insert `DuskMenu.rbxmx` under **StarterGui** in a blank Studio project and start **Play**. Choose **ICONS** to browse twelve symbols, **PAUSE MOTION** to freeze the landscape, or **PLAY** to close the menu. Change the ScreenGui’s `Title` and `Subtitle` attributes to customize the heading.

The demo draws the scene in code. The PNG is a preview. A gradient sky is available when the device cannot create an EditableImage. See [Dusk Menu setup](ref/dusk-kit.md) before integrating it with an existing menu.

## Explore the kit

| Goal | Guide |
| --- | --- |
| Make abilities readable during combat | [Ability feedback](ref/ability-feedback.md) · [Gameplay studies](studies/hud-motion.md) |
| Animate a menu without covering its controls | [Menu motion](ref/menu-motion.md) |
| Add theme previews | [Skin shop](ref/skin-shop.md) |
| Tune clicks, focus cues, and volume | [Interface audio](ref/interface-audio.md) |
| Check typography and color | [Typography and motion](ref/typography-motion.md) |

## Local data and sharing

Learning means saving reviewed measurements and notes for later sessions. The tools store them under `~/.izmarit-ui` by default. Set `IZMARIT_UI_HOME` to change the location. Use `--project` to separate game-specific lessons. Unscoped lessons use the shared library.

Local analysis runs on your machine. Online research tools contact external sites when invoked. Your coding assistant’s own data settings also apply. Keep private references, generated contact sheets, and project notes out of public repositories. Only publish assets you have permission to share.
