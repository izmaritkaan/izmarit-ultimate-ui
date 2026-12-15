<div align="center">

# Izmarit Ultimate UI

**A Roblox UI skill for AI coding agents. Turn a screenshot, gameplay clip or brief into a clean, tested Roblox interface.**

[Install the skill](#install-the-skill) · [Download the skill ZIP](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/izmarit-ultimate-ui.zip) · [Release notes](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest)

<img src="media/hud.gif" width="672" alt="AirHUD shows three cooldowns, health falling and recovering, and the ultimate meter reaching MAX.">

*AirHUD · Recorded in Roblox Studio Play mode with simulated values*

</div>

Izmarit gives your agent a working method for Roblox UI: study the reference, measure it, build it in Luau and verify it. It covers HUDs, skill bars, menus, shops, typography, motion, input, lighting and interface audio. The reference index links to **407 games**.

## What the skill covers

| Area | Guide | Template |
| --- | --- | --- |
| Battlegrounds HUD and skill bar | [air-hud](ref/air-hud.md), [ability-feedback](ref/ability-feedback.md), [HUD motion studies](studies/hud-motion.md) | [AirHUD](templates/AirHUD.luau), [InkMarks](templates/InkMarks.luau) |
| Menus and rosters | [menu-motion](ref/menu-motion.md), [dusk-kit](ref/dusk-kit.md) | [FighterStage](templates/FighterStage.luau), [MenuBackdrop](templates/MenuBackdrop.luau) |
| Shops and UI skins | [skin-shop](ref/skin-shop.md) | [RiftSkins](templates/RiftSkins.luau) |
| Motion | [typography-motion](ref/typography-motion.md) | [MotionKit](templates/MotionKit.luau), [UIAnimator](templates/UIAnimator.luau) |
| UI libraries and slop swaps | [ui-kit-craft](ref/ui-kit-craft.md): Vide, Fusion/OnyxUI, spr, Ripple, TopbarPlus, TextPlus, FancyText | |
| Style rules | [anti-slop](ref/anti-slop.md), [hud-anatomy](ref/hud-anatomy.md), [genre-ui-map](ref/genre-ui-map.md) | |
| Build, input and audio | [roblox-impl](ref/roblox-impl.md), [interface-audio](ref/interface-audio.md), [lighting-fx](ref/lighting-fx.md) | [InterfaceAudio](templates/InterfaceAudio.luau) |
| Copy a reference | [media-learning](ref/media-learning.md) | [ReferenceControls](templates/ReferenceControls.luau) |

The house style is simple: a flat translucent fill and one thin outline. Sheen, gradients, shimmer and glow are added only when your reference shows them. Motion respects Reduced Motion, and hover effects run only for mouse input.

## Install the skill

Run this in your project folder with Node.js and npm installed. One command sets up **Codex, Claude Code, Cursor, and Gemini CLI** for that project.

```sh
npx --yes skills@1.11.0 add Pembiskaan/izmarit-ultimate-ui -a codex claude-code cursor gemini-cli -y
```

Start a new agent session in the same project. Try this first.

> Use izmarit-ultimate-ui to build a battlegrounds HUD from my reference. Keep the center clear, separate cooldowns from labels and test the longest move name at three UI scales.

<details>
<summary><strong>Other assistants, global installation, and Python tools</strong></summary>

To pick another supported assistant or installation scope, run the interactive [Skills CLI](https://github.com/vercel-labs/skills).

```sh
npx --yes skills@1.11.0 add Pembiskaan/izmarit-ultimate-ui
```

Add `-g` to the first command to install across projects. The installer can replace a skill with the same name. Back up any local edits first.

**Without Node.js** — [download the compact skill ZIP](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/izmarit-ultimate-ui.zip) and extract it. For agents that load folder-based skills, copy the entire `izmarit-ultimate-ui` folder to the agent’s skills directory. If your assistant only reads project files, ask it to read [SKILL.md](SKILL.md) first. Assistants without file or skill access cannot install this package.

**Python 3.11+** runs the optional local tools. Run these from the folder that contains `SKILL.md`. The project installer places it at `.agents/skills/izmarit-ultimate-ui`.

```sh
python -I tools/check.py
python -m pip install -r requirements.txt
python -I tools/check.py --media
```

The first check needs only Python. The other two commands install and verify the image and video dependencies. The included [Python installer](tools/install.py) can also install to a user profile, for example `python -I tools/install.py --agent codex --no-instructions`.

Direct edits and Play tests require an assistant connected to Roblox Studio through MCP. The downloadable Studio examples run independently.

</details>

## Studio examples

| Download | What to try |
| --- | --- |
| [AirHUD.rbxmx](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/AirHUD.rbxmx) | **1–3** start cooldowns. **G** spends a full charge. **H** cycles health. **K** changes kits. **I** switches between numbered and icon layouts. |
| [DuskMenu.rbxmx](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/DuskMenu.rbxmx) | **Icons** opens the gallery. **Pause Motion** freezes the landscape. **Play** closes the menu. |

Insert either model under **StarterGui** with **Insert from File**, then press **Play**.

<details>
<summary>Preview the Dusk landscape</summary>

![Procedural sunset landscape from the Dusk Menu demo](DuskVista.png)

Change the ScreenGui’s `Title` and `Subtitle` attributes to customize the heading. [Read the setup guide](ref/dusk-kit.md).

</details>

## Reference workflow

| Step | What your agent does |
| --- | --- |
| **Study** | Find a comparable screen in the [game index](ref/game-links.tsv) or inspect your own screenshot or clip. |
| **Measure** | Review control bounds, icon paths, colors, and sampled states. Use video for timing. |
| **Build** | Export reviewed geometry as Luau and connect [editable controls](templates/ReferenceControls.luau) to your callbacks. |
| **Verify** | Check overlap, text fit, cooldowns, focus, and reduced motion. Save a short project-specific lesson. |

> Use izmarit-ultimate-ui to study this screenshot. Preserve the proportions, separate each icon from its label, and flag any controls that overlap. Export the reviewed layout as Luau.

[Media learning](ref/media-learning.md) · [Composition atlas](studies/composition-atlas.md) · [HUD motion studies](studies/hud-motion.md) · [Typography](ref/typography-motion.md)

### Local data and attribution

The local tools keep measurements and notes in `~/.izmarit-ui`. Use `--project` to separate games and `IZMARIT_UI_HOME` to change the location. Online research and your assistant’s own services follow their respective data settings.

The game index links to [Interface In Game](https://interfaceingame.com/). Third-party reference footage is excluded from this repository. Use artwork you have permission to publish.
