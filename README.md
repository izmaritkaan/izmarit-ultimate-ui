<div align="center">

# Izmarit Ultimate UI

**A Roblox UI skill for coding agents, with a playable arena demo and editable Luau.**

[Download RIFT](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/RIFT.rbxmx) · [Install the skill](#install-the-skill) · [Get the icons](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/RiftIcons.rbxmx) · [Release notes](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest)

<img src="media/arena.gif" width="900" alt="RIFT in Roblox Studio, moving from the fighter dropdown to settings, controls and emote slots.">

*RIFT Arena · Recorded in Roblox Studio Play mode*

</div>

Izmarit helps a coding agent turn a screenshot, gameplay clip or design brief into a Roblox interface. It covers layout measurements, typography, motion, input and testing. The reference index links to **407 games**. The included RIFT model lets you try the interface without installing an agent.

[Install the skill](#install-the-skill) or [download the compact skill ZIP](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/izmarit-ultimate-ui.zip). The Studio examples are separate downloads.

## Try RIFT in Studio

1. Download [RIFT.rbxmx](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/RIFT.rbxmx) and open a blank place in Roblox Studio.
2. In **Explorer**, right-click **StarterGui**, choose **Insert from File**, and select the model. Check that **RIFT** is directly under **StarterGui**.
3. Press **Play**. Open **Characters** to change fighters or **Shop** to preview an emote.

The model includes its own icons and client scripts. Use a single copy. The standalone demo simulates combat inputs and cooldowns. It has no server combat system, purchases or persistent inventory. The recordings show the same interface connected to a test game.

| Control | Action |
| --- | --- |
| **1**, **2**, **3** | Start a move cooldown and build charge |
| **G** | Spend a full ultimate meter |
| **M1** | Try the basic attack input |
| **Locker** → **B** | Assign four reactions, then open the wheel |
| **Backspace** or click outside | Close the active panel |

[Complete arena pack](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/RIFT-Arena.zip) includes the model, separate icon module, editable Blender rig, motion keys and preview footage.

## Inside the arena

### Emote shop

<img src="media/emotes.gif" width="850" alt="A player previews Wave, Victory and Groove on a private avatar copy beside illustrated emote cards.">

Try six gestures on a copy of your avatar. Search by name, mark favorites and assign reactions to the wheel. Prices are illustrative. The preview leaves the live character untouched.



### Combat HUD

<img src="media/cooldowns.gif" width="640" alt="Three numbered abilities recover independently beside the basic attack tile.">

<img src="media/ultimate.jpg" width="640" alt="The charged Crimson Ruin meter turns red and displays Press G to activate.">

The four tiles keep the key, name and countdown in separate positions. At full charge, the meter replaces the percentage with the activation prompt. The RIFT layout keeps health hidden.



### Rift Ink · 18 vector icons

<img src="media/ink-icons.jpg" width="900" alt="Eighteen original vector icons for navigation, controls and gestures.">

For a separate project, insert [RiftIcons.rbxmx](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/RiftIcons.rbxmx) under **ReplicatedStorage**. Add a LocalScript to a 44 × 44 button.

```luau
local Icons = require(game:GetService("ReplicatedStorage"):WaitForChild("RiftIcons"))
Icons.draw(script.Parent, "Shop", 11, 11, 22)
```

Edit the [24-unit paths](templates/RiftIcons.luau) to change the silhouettes. No image uploads are required.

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
npx --yes skills@1.11.0 add izmaritkaan/izmarit-ultimate-ui -a codex claude-code cursor gemini-cli -y
```

Start a new agent session in the same project. Try this first.

> Use izmarit-ultimate-ui to build a battlegrounds HUD from my reference. Keep the center clear, separate cooldowns from labels and test the longest move name at three UI scales.

<details>
<summary><strong>Other assistants, global installation, and Python tools</strong></summary>

To pick another supported assistant or installation scope, run the interactive [Skills CLI](https://github.com/vercel-labs/skills).

```sh
npx --yes skills@1.11.0 add izmaritkaan/izmarit-ultimate-ui
```

Add `-g` to the first command to install across projects. The installer can replace a skill with the same name. Back up any local edits first.

**Without Node.js** — [download the compact skill ZIP](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/izmarit-ultimate-ui.zip) and extract it. For agents that load folder-based skills, copy the entire `izmarit-ultimate-ui` folder to the agent’s skills directory. If your assistant only reads project files, ask it to read [SKILL.md](SKILL.md) first. Assistants without file or skill access cannot install this package.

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
| [AirHUD.rbxmx](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/AirHUD.rbxmx) | **1–3** start cooldowns. **G** spends a full charge. **H** cycles health. **K** changes kits. **I** switches between numbered and icon layouts. |
| [DuskMenu.rbxmx](https://github.com/izmaritkaan/izmarit-ultimate-ui/releases/latest/download/DuskMenu.rbxmx) | **Icons** opens the gallery. **Pause Motion** freezes the landscape. **Play** closes the menu. |

Insert either model under **StarterGui** with **Insert from File**, then press **Play**.

<details>
<summary>Preview the Dusk landscape</summary>

![Procedural sunset landscape from the Dusk Menu demo](DuskVista.png)

Change the ScreenGui’s `Title` and `Subtitle` attributes to customize the heading. [Read the setup guide](ref/dusk-kit.md).

</details>

## Learning from gameplay

Send a screenshot or video and describe what to study. The agent compares it with [earlier studies](studies/INDEX.md), records measured changes and keeps the source media local. A reference alone starts a design review. Ask explicitly to change the game.

> Compare this menu with the last recording. Measure the left and right margins, identify what stays fixed when tabs change, and check whether the selected item survives an empty search.

See the [locker and shop study](studies/locker-shop-motion.md) and [visual review checklist](studies/visual-review.md).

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
