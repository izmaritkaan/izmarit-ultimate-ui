<div align="center">

# Izmarit Ultimate UI

**Design Roblox interfaces with your coding agent. Ship editable Luau.**

[Install](#install) · [In-game gallery](#in-game-gallery) · [Studio demos](#studio-demos) · [Reference workflow](#reference-workflow) · [Releases](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases)

<img src="media/menu.gif" width="900" alt="RIFT Battlegrounds in Roblox Studio. A gold highlight moves between Play, Fighters, Shop and Settings as a light ring expands behind the avatar.">

*RIFT Battlegrounds · Recorded in Roblox Studio Play mode*

</div>

Start with a game idea, a screenshot, or a gameplay clip. Izmarit gives your agent a way to study the layout, build individual controls, and catch issues like overlapping labels and changing hit areas. The kit includes **14 Luau files**, **16 ability icons**, **two playable demos**, and a searchable index of **407 games**.

## Install

Run this in your project folder with Node.js and npm installed. One command sets up **Codex, Claude Code, Cursor, and Gemini CLI** for that project.

```sh
npx --yes skills@1.11.0 add Pembiskaan/izmarit-ultimate-ui -a codex claude-code cursor gemini-cli -y
```

Start a new agent session in the same project. Try this first.

> Use izmarit-ultimate-ui to build a three-move Roblox HUD. Keep health above the ultimate meter and reserve a separate space for cooldowns. Test the longest move name on bright and dark backgrounds.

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

Direct edits and Play tests require an assistant connected to Roblox Studio through MCP. The downloadable Studio demos run independently.

</details>

## In-game gallery

### Menu · Follow the selection

The angled highlight moves while each button’s clickable area stays fixed. A short pulse behind the character echoes a focus change. The backdrop stays quiet behind the text.

[Menu animation guide](ref/menu-motion.md) · [Character stage](templates/FighterStage.luau) · [UI audio](templates/InterfaceAudio.luau)

### Shop · Preview before equipping

The outline follows the preview. The check stays on the equipped material until the player confirms. Watch it move from Sunbreak to Moonveil and back.

<p align="center"><img src="media/shop.gif" width="864" alt="Skin Shop cycles through Glacier, Oxblood and Moonveil, equips Moonveil, then returns to Sunbreak."></p>

[Skin shop integration](ref/skin-shop.md) · [Four material themes](templates/RiftSkins.luau)

### Combat · Read the next move

The three move names stay in place as the cooldowns run. A delayed health trail shows recent damage. A single light sweep signals healing or a full ultimate meter.

<p align="center"><img src="media/hud.gif" width="672" alt="AirHUD shows three cooldowns, health falling and recovering, and the ultimate meter reaching MAX."></p>

[HUD integration](ref/air-hud.md) · [AirHUD source](templates/AirHUD.luau) · [Layout review](ref/anti-slop.md)

All three clips were captured in Studio. The HUD close-up uses simulated values to demonstrate the states. The RIFT menu and shop show a game-specific integration. The downloads below include the reusable components and two standalone demos.

## Studio demos

Insert **one** model under **StarterGui** in a blank Roblox Studio place and press **Play**.

| Download | What to try |
| --- | --- |
| [AirHUD.rbxmx](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/AirHUD.rbxmx) | **1–3** start cooldowns. **G** spends a full charge. **H** cycles health. **K** changes kits. **I** switches between numbered and icon layouts. |
| [DuskMenu.rbxmx](https://github.com/Pembiskaan/izmarit-ultimate-ui/releases/latest/download/DuskMenu.rbxmx) | **Icons** opens the gallery. **Pause Motion** freezes the landscape. **Play** closes the menu. |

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
