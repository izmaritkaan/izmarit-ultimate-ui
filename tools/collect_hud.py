"""Opt-in local HUD research. Read direct public previews from Interface In Game. No redistribution."""
import hashlib, argparse, re, time, sys, urllib.error
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
from fetch_refs import get, Blocked, MAGIC

def main():
    a=argparse.ArgumentParser(description=__doc__)
    a.add_argument("--out",type=Path,required=True)
    a.add_argument("--videos",type=int,default=12)
    a.add_argument("--images",type=int,default=16)
    a.add_argument("--mb",type=int,default=120)
    a.add_argument("--pages",type=int,choices=range(1,5),default=2)
    a.add_argument("--start",type=int,default=1)
    args=a.parse_args()
    if not 1<=args.start<=args.pages: a.error("start must be in the requested page range")
    args.out.mkdir(parents=True,exist_ok=True)
    src=args.out/"SOURCES.md"
    if not src.exists():
        src.write_text("# Local research only. Art belongs to the games' creators.\n\n| page | filter | file | size |\n|---|---|---|---|\n",encoding="utf8")
    seen={x.name for x in args.out.rglob("*") if x.is_file()}
    digests={hashlib.sha256(x.read_bytes()).digest() for x in args.out.rglob("*") if x.is_file() and x.suffix.lower() in {".png",".mp4",".jpg",".webp",".jpeg"}}
    made=[0,0]
    budget=args.mb*1000000
    for page in range(args.start,args.pages+1):
        for genre in ("fighting","action","rpg","mmo","fps","adventure","sport"):
            if made[1]>=args.videos and made[0]>=args.images or budget<1024: return
            base="https://interfaceingame.com/screenshots/"+(f"page/{page}/" if page>1 else "")
            time.sleep(1)
            try:
                html=get(base+"?genres="+genre+"&elements=in-game")
            except urllib.error.HTTPError as e:
                if e.code==404: continue
                raise
            options=[]
            for item in html.split("<article")[1:]:
                item=item.split("</article>")[0]
                link=re.search(r'https://interfaceingame\.com/screenshots/[\w-]+/',item)
                files=re.findall(r'https://interfaceingame\.com/wp-content/uploads/[\w/-]+\.(?:mp4|jpg|jpeg|png|webp)',item)
                if not link or not files: continue
                videos=[f for f in files if f.endswith(".mp4")]
                url=(videos or files)[0]
                slug=link[0].rstrip("/").split("/")[-1]
                if re.search("inventory|headwear|crafting|quest-log|loadout|dialogue|world-map|cutscene|main-menu|new-map|inventory|character-creation",slug): continue
                score=3*bool(re.search("ability|skill|hud|power|cooldown|boss|fight|combat|ultimate|awakening|health|combo",slug))+int("in-game" in slug)
                options.append((-score,link[0],url))
            counts=[0,0]
            for _,link,url in sorted(options):
                video=int(url.endswith(".mp4"))
                name=url.rsplit("/",1)[1]
                if made[video]>=[args.images,args.videos][video] or counts[video]>=7 or name in seen: continue
                time.sleep(1)
                try:
                    data=get(url,binary=True,limit=min(12000000,budget))
                except (ValueError,urllib.error.HTTPError,TimeoutError): continue
                if not (data[4:8]==b"ftyp" if video else data.startswith(MAGIC)): continue
                digest=hashlib.sha256(data).digest()
                if digest in digests: continue
                digests.add(digest)
                sub=args.out/(genre+"-in-game")
                sub.mkdir(exist_ok=True)
                path=sub/name
                with path.open("xb") as target: target.write(data)
                with src.open("a",encoding="utf8") as log:
                    log.write(f"| {link} | {genre}:in-game | {path.relative_to(args.out).as_posix()} | {len(data)/1e6:.2f} MB |\n")
                budget-=len(data)
                seen.add(name)
                made[video]+=1
                counts[video]+=1
                print(*made,name,flush=True)
if __name__=="__main__":
    try: main()
    except Blocked as err: sys.exit(str(err))

