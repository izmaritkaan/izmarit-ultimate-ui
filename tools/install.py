"""Install the izmarit skills into Claude Code, Codex CLI and Gemini CLI.

    python -I tools/install.py            # copy skills + add the trigger block
    python -I tools/install.py --dry-run  # show what would happen, change nothing
    python -I tools/install.py --no-instructions   # skills only, leave AGENTS.md / GEMINI.md alone

The UI skill is self-contained. Pass --with-animation to also copy the optional Claude animation skill.
Targets: ~/.claude/skills, ~/.codex/skills, ~/.gemini/skills (a target is used only if its agent folder exists).
The trigger block in ~/.codex/AGENTS.md and ~/.gemini/GEMINI.md sits between izmarit markers, so a re-run replaces it
and nothing else; the first run saves a *.bak-izmarit copy. Nothing is deleted. `refs/` (copyrighted studio art) is
never copied. Safe to re-run: it overwrites files in place.
"""
import argparse
import shutil
import sys
from pathlib import Path

HOME = Path.home()
UI_SRC = Path(__file__).resolve().parent.parent
ANIM_SRC = HOME / ".claude" / "skills" / "izmarit-animation"
SKILLS = {"izmarit-ultimate-ui": UI_SRC}
AGENTS = {  # name -> (agent folder, skills folder, instruction file or None)
    "claude": (HOME / ".claude", HOME / ".claude" / "skills", None),  # Claude Code uses its hooks
    "codex": (HOME / ".codex", HOME / ".codex" / "skills", HOME / ".codex" / "AGENTS.md"),
    "gemini": (HOME / ".gemini", HOME / ".gemini" / "skills", HOME / ".gemini" / "GEMINI.md"),
}
START, END = "<!-- izmarit:start -->", "<!-- izmarit:end -->"

BLOCK = f"""{START}
## Izmarit skills
- For Roblox UI, HUD, graphics and lighting, read `{{skills}}/izmarit-ultimate-ui/SKILL.md`. For animation, read `{{skills}}/izmarit-animation/SKILL.md` once per session.
- Only use Play, input, capture, save or publish in Studio when requested. Respect site access controls.
{END}
"""


def skip(dirpath: str, names: list[str], root: Path) -> set[str]:
    ignored = {n for n in names if n in {"__pycache__"} or n.endswith(".pyc")}
    if Path(dirpath) == root:  # only the top-level refs/ (studio art) stays home
        ignored |= {n for n in names if n in {"refs", "dist", ".git", ".venv"}}
    return ignored


def copy_skill(src: Path, dst: Path, dry: bool) -> int:
    if src.resolve() == dst.resolve():
        print(f"  = {dst} (is the source, skipped)")
        return 0
    if src == UI_SRC:
        files = [src / n for n in ("SKILL.md", "README.md", "requirements.txt", "inbox.md") if (src/n).is_file()]
        for folder, extensions in {"tools":{".py"}, "ref":{".md",".tsv"}, "studies":{".md"}, "templates":{".luau"}}.items():
            files.extend(p for p in (src/folder).iterdir() if p.is_file() and p.suffix in extensions and not p.name.startswith("."))
        print(f"  + {dst} ({len(files)} skill files)")
        for file in files:
            target = dst / file.relative_to(src)
            if file.is_symlink() or not target.resolve().is_relative_to(dst.resolve()):
                raise ValueError(f"Unsafe file path: {file.name}")
            if dry or (file.name == "inbox.md" and target.exists()):
                continue
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(file, target)
        return len(files)
    n = sum(1 for p in src.rglob("*") if p.is_file()
            and p.relative_to(src).parts[0] not in {"refs", "dist", ".git", ".venv"}
            and "__pycache__" not in p.parts and p.suffix != ".pyc")
    print(f"  + {dst} ({n} files)")
    if not dry:
        shutil.copytree(src, dst, dirs_exist_ok=True, ignore=lambda d, names: skip(d, names, src))
    return n


def write_block(path: Path, skills_dir: Path, dry: bool) -> None:
    block = BLOCK.replace("{skills}", skills_dir.as_posix().replace(HOME.as_posix(), "~"))
    if "izmarit-animation" not in SKILLS and not (skills_dir / "izmarit-animation/SKILL.md").is_file():
        block = block.replace(". For animation, read `" + skills_dir.as_posix().replace(HOME.as_posix(), "~") + "/izmarit-animation/SKILL.md`", "")
    text = path.read_text(encoding="utf-8") if path.exists() else ""
    if (text.count(START), text.count(END)) not in ((0, 0), (1, 1)) or text.find(END) < text.find(START):
        raise ValueError(f"Malformed Izmarit markers in {path}")
    if START in text and END in text:
        head, rest = text.split(START, 1)
        new = head + block.rstrip("\n") + rest.split(END, 1)[1]
    else:
        new = text.rstrip("\n") + ("\n\n" if text else "") + block
    print(f"  ~ {path} ({'replace' if START in text else 'append'} block)")
    if dry:
        return
    bak = path.with_name(path.name + ".bak-izmarit")
    if path.exists() and not bak.exists():
        shutil.copy2(path, bak)
    path.write_text(new, encoding="utf-8")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--no-instructions", action="store_true")
    ap.add_argument("--with-animation", action="store_true")
    ap.add_argument("--agent", choices=AGENTS)
    a = ap.parse_args()
    if a.with_animation:
        SKILLS["izmarit-animation"] = ANIM_SRC
    for name, src in SKILLS.items():
        if not (src / "SKILL.md").exists():
            print(f"missing source: {src}", file=sys.stderr)
            return 1
    installed = 0
    for agent, (home, skills, instr) in AGENTS.items():
        if a.agent and a.agent != agent:
            continue
        if not home.exists() and not a.agent:
            print(f"[{agent}] not installed ({home}), skipped")
            continue
        print(f"[{agent}]")
        installed += 1
        for name, src in SKILLS.items():
            copy_skill(src, skills / name, a.dry_run)
        if instr and not a.no_instructions:
            write_block(instr, skills, a.dry_run)
    if not installed:
        print("No agent directory found. Select --agent codex, claude or gemini.", file=sys.stderr)
        return 1
    print("done" + (" (dry run, nothing written)" if a.dry_run else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
