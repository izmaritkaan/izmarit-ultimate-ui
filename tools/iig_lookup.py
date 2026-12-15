"""Find Interface In Game references and recall local, verified design lessons."""
import argparse
import subprocess
import csv
import json
import os
import re
import sqlite3
import sys
import tempfile
import unicodedata
from pathlib import Path
from urllib.parse import urlencode

ROOT = Path(__file__).resolve().parents[1]
HOME = Path.home()
STATE = Path(os.getenv("IZMARIT_UI_HOME", HOME / ".izmarit-ui"))
GENRES = {
    "battleground": "fighting", "battlegrounds": "fighting", "arena-fighter": "fighting",
    "anime-fighter": "fighting", "dovus-oyunu": "fighting", "brawler": "fighting",
    "simulator": "simulation", "simulasyon": "simulation", "tycoon": "simulation",
    "clicker": "simulation", "obby": "platformer", "shooter": "fps", "yaris": "racing",
    "tower-defense": "strategy", "td": "strategy", "strateji": "strategy",
    "anime": "action", "aksiyon": "action", "action-rpg": "rpg", "mmorpg": "mmo",
    "survival": "adventure", "roleplay": "simulation", "battle-royale": "fps",
    "dovus": "fighting", "spor": "sport", "kart": "card-game", "bulmaca": "puzzle",
}
ELEMENTS = {
    "skin-shop": "store", "market": "store", "skin-market": "store",
    "fighter-select": "character", "select-character": "character", "character-select": "character",
    "karakter-secimi": "character", "game-menu": "main-menu", "health-bar": "in-game",
    "health": "in-game", "hp-bar": "in-game", "can": "in-game", "roster": "character",
    "menu": "main-menu", "ana-menu": "main-menu", "title": "main-menu",
    "start-screen": "main-menu", "start-game": "main-menu", "hud": "in-game",
    "can-bari": "in-game", "skill-bar": "in-game", "hotbar": "in-game",
    "ability-icons": "in-game", "skill-icons": "in-game", "cooldown": "in-game",
    "yetenek-ikonlari": "in-game", "ability-bar": "in-game", "ultimate": "in-game",
    "envanter": "inventory", "loadout": "inventory", "shop": "store", "magaza": "store",
    "item-shop": "store", "lobi": "lobby", "ayarlar": "settings", "harita": "map",
    "gorev": "quest", "karakter": "character", "yukleme": "loading", "yetenek-agaci": "skill-tree",
}
SCREENS = set(ELEMENTS.values()) | set("stats overlay scoreboard progress game-over level-selection dialogue tutorial credits".split())


def slug(value):
    value = unicodedata.normalize("NFKD", value.lower().replace("ı", "i"))
    return re.sub("[^a-z0-9]+", "-", value.encode("ascii", "ignore").decode()).strip("-")


def catalog():
    roots = [ROOT.parent] + [HOME / agent / "skills" for agent in (".codex", ".claude", ".gemini", ".agents")]
    for root in roots:
        path = root / "roblox-ui-ux-pro/data/interface_in_game_407.jsonl"
        if path.is_file():
            return [json.loads(line) for line in path.read_text(encoding="utf8").splitlines() if line.strip()]
    with (ROOT / "ref/game-links.tsv").open(encoding="utf8", newline="") as directory:
        result = []
        for row in csv.DictReader(directory, delimiter="\t"):
            for key in ("genres", "themes", "platforms"):
                row[key] = list(filter(None, row[key].split(",")))
            result.append(row)
        return result


def candidates(games, folders):
    for game in games:
        for image in game.get("local_images", []):
            path = Path(image)
            if path.is_file():
                yield path, game, "", game["url"]
    by_slug = {g["slug"]: g for g in games}
    for folder in folders:
        index = folder / "SOURCES.md"
        if not index.is_file():
            continue
        for line in index.read_text(encoding="utf8").splitlines():
            if not line.startswith("| https://interfaceingame.com/screenshots/"):
                continue
            url, pair, file, _ = map(str.strip, line.strip("|").split("|"))
            path = (folder / file).resolve()
            if not path.is_relative_to(folder.resolve()) or not path.is_file() or path.suffix.lower() == ".mp4":
                continue
            name = url.rstrip("/").split("/")[-1]
            key = max((s for s in by_slug if name.startswith(s + "-")), key=len, default="")
            if "=" in pair:
                filters = dict(entry.split("=", 1) for entry in pair.split(","))
            else:
                genre, _, element = pair.partition(":")
                filters = {"genres": genre, "elements": element}
            game = by_slug.get(key, {"slug": name, "title": name, "genres": [filters.get("genres")]})
            yield path, game, filters.get("elements", ""), url


def screen_of(path, game, hint):
    if path.stem.startswith("blazblue-centralfiction-item-shop-"):
        return "store"
    if path.stem.startswith("stick-fight-the-game-new-map-"):
        return "map"
    if path.stem.startswith("destruction-allstars-character-details-while-loading"):
        return "loading"
    if path.stem.startswith(("rumbleverse-in-game-kod", "ultra-street-fighter-iv-ko-")):
        return "game-over"
    # Reviewed in studies/fantasy-menu.md: this is an in-world overlay.
    if path.stem.startswith("rumbleverse-in-game-map-screen"):
        return "map"
    if path.stem.startswith(("black-desert-online-main-menu", "conquerors-blade-menu")):
        return "overlay"
    name = path.stem.removeprefix(game["slug"] + "-") if path.stem != game["slug"] else path.stem
    for term in sorted(SCREENS | set(ELEMENTS), key=lambda s: (-len(s), s)):
        if "-" + term + "-" in "-" + name + "-":
            return ELEMENTS.get(term, term)
    return hint


def sheet(rows):
    from PIL import Image, ImageDraw, ImageOps
    canvas = Image.new("RGB", (900, 282 * ((len(rows) + 1) // 2)), "#292522")
    draw = ImageDraw.Draw(canvas)
    for i, (_, path, game, _, _) in enumerate(rows):
        x, y = i % 2 * 450, i // 2 * 282
        with Image.open(path) as image:
            frame = ImageOps.contain(image.convert("RGB"), (444, 250))
            canvas.paste(frame, (x + (450 - frame.width) // 2, y + (252 - frame.height) // 2))
        draw.text((x + 8, y + 257), f"{i+1}  {game['slug'][:60]}", fill="#f6eed7")
    with tempfile.NamedTemporaryFile(prefix="izmarit-", suffix=".jpg", delete=False) as out:
        canvas.save(out, "JPEG", quality=92)
        print("Contact sheet:", out.name)


def lessons(args):
    db = STATE / "lessons.sqlite3"
    if args.project:
        db = STATE / "projects" / args.project / "lessons.sqlite3"
    if not args.learn and not db.exists():
        return
    db.parent.mkdir(parents=True, exist_ok=True)
    with sqlite3.connect(db) as conn:
        conn.execute("""CREATE TABLE IF NOT EXISTS lessons (
            genre TEXT, screen TEXT, theme TEXT, platform TEXT, evidence TEXT, note TEXT,
            UNIQUE(genre, screen, theme, platform, evidence, note))""")
        if args.learn:
            conn.execute("INSERT OR IGNORE INTO lessons VALUES (?,?,?,?,?,?)",
                         (args.genre, args.lesson_screen, args.theme, args.platform, args.evidence, args.learn.strip()))
        for evidence, note in conn.execute("""SELECT evidence,note FROM lessons
                WHERE genre=? AND screen=? AND theme IN ('',?) AND platform IN ('',?)
                ORDER BY rowid DESC LIMIT ?""", (args.genre, args.lesson_screen, args.theme, args.platform, 5 if args.full else 1)):
            print("Lesson",evidence,"-",note if args.full else note[:155])


def atlas(args):
    """Rank reviewed examples even without the external catalog."""
    choices = []
    for line in (ROOT / "studies/composition-atlas.md").read_text(encoding="utf8").splitlines():
        if "| https://interfaceingame.com/games/" not in line:
            continue
        title, genres, themes, screen, idea, url = map(str.strip, line.strip("|").split("|"))
        if screen != args.element:
            continue
        genre_fit = args.genre in genres.split(", ")
        theme_fit = bool(args.theme and args.theme in themes.split(", "))
        requested = bool(args.game and args.game in slug(title))
        choices.append((requested, genre_fit, theme_fit, title, idea, url))
    for _, _, _, title, idea, url in sorted(choices, key=lambda item: item[:3], reverse=True)[:args.limit]:
        print("Atlas:", title, "-", idea, url)


def motion_refs(args, folders):
    """Find one clip per game. Use the media filename since page and clip slugs can differ."""
    curated = {
        'diablo-iv-beta-in-game': 'compact skill row',
        'rumbleverse-in-game-hud-notifications': 'edge notifications',
        'valorant-ability': 'ability state',
        'the-elder-scrolls-online-fight': 'short combat row',
        'apex-legends-shield': 'directional feedback',
        'dragon-ball-fighterz-combo': 'combo and resource separation',
        'apex-legends-beast-of-the-hunt': 'active ultimate',
    }
    hits = []
    for folder in folders:
        src = folder / 'SOURCES.md'
        if not src.is_file():
            continue
        for line in src.read_text(encoding='utf8').splitlines():
            parts = [p.strip() for p in line.strip('|').split('|')]
            if len(parts)!=4 or not parts[2].endswith('.mp4'):
                continue
            url,pair,rel,_ = parts
            path = (folder/rel).resolve()
            if not path.is_relative_to(folder.resolve()) or not path.is_file():
                continue
            name=path.stem
            same = args.genre==pair.split(':')[0]
            priority = 0
            if args.element=='in-game' and name in curated:
                priority = 35-list(curated).index(name)
                if args.ability and name in ("diablo-iv-beta-in-game","valorant-ability","the-elder-scrolls-online-fight"): priority+=7
            elif args.element not in pair and screen_of(path,{'slug':''},'')!=args.element:
                continue
            score=priority+4*same+int(bool(re.search('fight|ability|skill|hud',name)))*3
            if args.game and args.game in name:
                score+=60
            if args.ability and not priority and not (args.game and args.game in name) and not re.search('fight|ability|skill|hud|combat|power|shield',name):
                continue
            hits.append((score,name,path,url))
    picks={}
    for _,name,path,url in sorted(hits,key=lambda h:(-h[0],h[1])):
        key='-'.join(name.split('-')[:2])
        if key in picks: continue
        picks[key]=path
        print("Clip:",url,curated.get(name,"inspect first"))
        if len(picks)>=min(args.limit,8): break
    if picks and not args.no_sheet:
        try:
            import runpy
            sample=runpy.run_path(str(ROOT/'tools/clip_sheet.py'))['sheet']
            print('Contact sheet:',sample(list(picks.values())))
        except (ImportError,OSError,ValueError,RuntimeError,subprocess.SubprocessError) as err:
            print("Clip preview unavailable:",str(err)[:100])
    return bool(picks)


def main():
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(errors="replace")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--genre", required=True, type=slug)
    parser.add_argument("--project",type=str.lower,help="recall reviewed UI for this project and exact element")
    parser.add_argument("--element", required=True, type=slug)
    parser.add_argument("--theme", default="", type=slug)
    parser.add_argument("--platform", default="", type=slug)
    parser.add_argument("--game", default="", type=slug, help="prioritize a partial game title or slug")
    parser.add_argument("--limit", default=2, type=int, choices=range(1, 19), metavar="1..18")
    parser.add_argument("--full",action="store_true",help="include directory, sources and study listings")
    parser.add_argument("--motion",action="store_true",help="prefer one clip sheet over static images")
    parser.add_argument("--no-sheet",action="store_true",help="links only")
    parser.add_argument("--youtube",action="store_true",help="provide a gameplay search for optional verification")
    parser.add_argument("--refs", type=Path)
    parser.add_argument("--learn")
    parser.add_argument("--evidence", choices=["feedback", "observation", "test"])
    args = parser.parse_args()
    if (args.learn is not None and not args.learn.strip()) or bool(args.learn) != bool(args.evidence):
        parser.error("pair --learn with --evidence")
    if not args.genre or not args.element:
        parser.error("genre and element must be nonempty")
    if args.project is not None and not re.fullmatch(r"[a-z0-9][a-z0-9_-]{0,63}",args.project):
        parser.error("use a project slug")
    original_screen = args.element
    if args.project and not args.learn:
        folder=STATE/"references"/args.project/args.element
        for file in sorted(folder.glob("*.json"), key=lambda p:p.stat().st_mtime, reverse=True):
            try:
                rows=json.loads(file.read_text(encoding="utf8"))["controls"]
                if not rows: continue
                print("Reviewed UI",file.stem,", ".join(r["name"] for r in rows[:8]))
                break
            except (OSError,ValueError,KeyError,TypeError):
                continue
    if args.genre in ("horror", "korku"):
        args.genre, args.theme = "any", args.theme or "horror"
    args.genre = GENRES.get(args.genre, args.genre)
    args.ability = args.element in ("ability-icons","skill-icons","skill-bar","hotbar","ability-bar","cooldown","ultimate","yetenek-ikonlari","yetenek-cubugu","yetenek-bari","skills")
    if args.ability: args.element="in-game"
    health = args.element in ("can", "can-bari", "hp-bar", "health", "health-bar")
    args.element = ELEMENTS.get(args.element, args.element)
    args.lesson_screen = original_screen if args.project else args.element
    args.platform = {"mobil": "mobile", "desktop": "pc"}.get(args.platform, args.platform)
    filters = {"genres": args.genre if args.genre != "any" else "", "elements": args.element,
               "themes": args.theme, "platforms": args.platform}
    print("Search: https://interfaceingame.com/screenshots/?" + urlencode({k:v for k,v in filters.items() if v}))
    if health and not args.learn:
        print("Health detail: https://interfaceingame.com/screenshots/control-health-bar/")
        print("Combat placement: https://interfaceingame.com/screenshots/hades-fight/")
    lessons(args)
    if args.learn:
        return
    if args.youtube:
        term = args.game or ("battlegrounds" if args.genre=="fighting" else args.genre)
        print("Gameplay search: https://www.youtube.com/results?"+urlencode({"search_query":f"Roblox {term} gameplay HUD {args.element} abilities"}))
    if args.full: atlas(args)
    folders = [ROOT / "refs", STATE / "refs"]
    folders = [args.refs] if args.refs else list(dict.fromkeys(folders))
    if args.motion:
        if motion_refs(args,folders): return
        if args.ability:
            print("Clip: https://interfaceingame.com/screenshots/diablo-iv-beta-in-game-4/")
            print("Clip: https://interfaceingame.com/screenshots/valorant-ability/")
    games = catalog()
    def requested(game):
        return bool(args.game and (args.game in game["slug"] or args.game in slug(game["title"])))

    def relevance(game):
        return (requested(game), args.genre in game["genres"], args.theme in game.get("themes", []),
                args.platform in game.get("platforms", []))

    matching = [g for g in games if requested(g) or (not args.game and
                (args.genre in g["genres"] or (args.genre == "any" and args.theme in g.get("themes", []))))]
    if args.full: print("Game directory matches:", len(matching), "(screen unverified)")
    for game in sorted(matching, key=relevance, reverse=True)[:args.limit]:
        if args.full: print("Game:", game["title"], game["url"])
    ranked = []
    for path, game, hint, url in candidates(games,folders):
        screen = screen_of(path, game, hint)
        if args.element=="in-game" and re.search(r"-(nookphone|passengers|victory|customize|downed|game-over|3rd-place|intro|loot|quit-game|apparel|stats|new-map|round-begin|combat-report|new-challenger|death|details|help|menu|continue|ko|victory-royale)-", path.stem) and not requested(game):
            continue
        same = args.genre in game["genres"]
        theme = args.theme and args.theme in game.get("themes", [])
        if screen != args.element and not (same or theme or requested(game)):
            continue
        score = 16 * (screen == args.element) + 8 * same + 5 * bool(theme)
        score += 32 * requested(game)
        if screen=="in-game":
            score+=10*bool(re.search(r"-(hud|fight|ability|battle|combat)-",path.stem))
            if args.ability:
                score+=8*bool(re.search(r"-(ability|skills|fight|powers|hud)-",path.stem))
                score+=11*bool(re.search(r"(hades-fight|albion-online-available-skills|valorant-ability)",path.stem))
        if health and screen == "in-game":
            score += 12 * any(word in path.stem for word in ("-hud-", "-health-bar-", "-fight-"))
        score += 2 * (args.platform in game.get("platforms", [])) + bool(hint)
        ranked.append((score, path, game, screen, url))
    selected = {}
    for row in sorted(ranked, key=lambda r: -r[0]):
        selected.setdefault(row[2]["slug"], row)
        if len(selected) == args.limit:
            break
    if args.full: print("Catalog:", len(games), "games")
    for i, (_, path, game, screen, url) in enumerate(selected.values(), 1):
        if not args.full:
            print("Frame" if screen==args.element else "Adjacent",i,url)
            continue
        print(i, "Match" if screen == args.element else "Adjacent", game["slug"],
              ",".join(filter(None, game["genres"])), screen or "unclassified", url, path.name)
    if selected and not args.no_sheet:
        try:
            sheet(list(selected.values()))
        except (ImportError, OSError) as error:
            print("Contact sheet unavailable:", error)
    if not args.full:
        if not selected:
            atlas(args)
            if matching: print("Game:",max(matching,key=relevance)["url"])
        return
    links = []
    for line in (ROOT / "ref/sources.md").read_text(encoding="utf8").splitlines():
        if "| https://interfaceingame.com/screenshots/" in line:
            genre, screen, url = map(str.strip, line.strip("|").split("|"))
            if screen == args.element or genre == args.genre:
                links.append((screen == args.element, genre == args.genre, genre, screen, url))
    for _, _, genre, screen, url in sorted(links, key=lambda item: item[:2], reverse=True)[:3]:
        print("Source:", genre, screen, url)
    for line in (ROOT / "studies/INDEX.md").read_text(encoding="utf8").splitlines():
        if ".md |" in line and (args.element in line.split("|")[2] or args.genre in line.split("|")[3].split()):
            print("Study:", line)


if __name__ == "__main__":
    main()
