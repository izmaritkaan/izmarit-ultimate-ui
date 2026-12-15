"""Offline installation check. Never writes to the user's reference library."""
import argparse
import csv
import importlib
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]

def check():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--media", action="store_true", help="also require local image and video dependencies")
    args = ap.parse_args()
    if sys.version_info < (3,11):
        sys.exit("Use Python 3.11 or newer.")
    md = (ROOT/"SKILL.md").read_text(encoding="utf8")
    required = re.findall(r"\x60((?:ref|templates|studies)/[\w.-]+)\x60", md)
    required += ["tools/reference.py","tools/install.py","tools/iig_lookup.py","ref/game-links.tsv",
                 "studies/composition-atlas.md","requirements.txt"]
    for file in required:
        if not (ROOT/file).is_file():
            sys.exit("Missing file: "+file)
    with (ROOT/"ref/game-links.tsv").open(encoding="utf8") as f:
        games = {row["slug"] for row in csv.DictReader(f,delimiter="\t") if row["url"].startswith("https://")}
    if not games:
        sys.exit("Empty game directory")
    with tempfile.TemporaryDirectory() as d:
        env = dict(os.environ,IZMARIT_UI_HOME=d,PYTHONUTF8="1")
        def run(project,screen,*extra):
            return subprocess.check_output([sys.executable,"-I","tools/iig_lookup.py","--project",project,
                "--element",screen,"--genre","battlegrounds","--no-sheet","--refs",d,*extra],
                env=env,cwd=ROOT,encoding="utf8")
        note = "temporary-check-7591"
        run("one","skill-bar","--learn",note,"--evidence","test")
        first = run("one","skill-bar")
        if "genres=fighting&elements=in-game" not in first or note not in first:
            sys.exit("Reference lookup or lesson recall failed")
        if note in run("one","health-bar") or note in run("two","skill-bar"):
            sys.exit("Project or screen isolation failed")
    print(f"PASS   {len(games)} games, skill routes, search and private lesson storage")
    if args.media:
        try:
            for lib in ("PIL.Image","numpy","cv2","imageio_ffmpeg"):
                importlib.import_module(lib)
            import imageio_ffmpeg
            subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(),"-version"],check=True,stdout=subprocess.DEVNULL)
        except (ImportError,OSError,subprocess.SubprocessError) as e:
            sys.exit(f"{e}\nInstall optional dependencies with python -m pip install -r requirements.txt")
        print("PASS   Pillow, NumPy, OpenCV and FFmpeg")

if __name__ == "__main__":
    check()
