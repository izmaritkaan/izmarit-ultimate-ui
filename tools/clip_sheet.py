"""Sample local study clips. Never include the generated contact sheet in a release."""
import argparse, io, re, subprocess, tempfile
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps
import imageio_ffmpeg

def sheet(paths):
    ff=imageio_ffmpeg.get_ffmpeg_exe()
    out=Image.new("RGB",(900,193*len(paths)),"#17171a")
    draw=ImageDraw.Draw(out)
    for y,path in enumerate(paths):
        report=subprocess.run([ff,"-i",str(path)],capture_output=True).stderr.decode(errors="ignore")
        match=re.search(r"Duration: (\d+):(\d+):([\d.]+)",report)
        if not match: raise ValueError("Unreadable clip: "+str(path))
        h,m,s=map(float,match.groups())
        for j,frac in enumerate((.09,.47,.87)):
            t=(h*3600+m*60+s)*frac
            raw=subprocess.check_output([ff,"-v","error","-ss",str(t),"-i",str(path),"-frames:v","1","-vf","scale=300:-2","-f","image2pipe","-vcodec","png","-"])
            with Image.open(io.BytesIO(raw)) as frame:
                out.paste(ImageOps.contain(frame.convert("RGB"),(298,168)),(300*j,y*193))
            draw.text((j*300+2,y*193+170),f"{path.stem[:35]}  {t:.2f}s",fill="#faf1dc")
    with tempfile.NamedTemporaryFile(prefix="hud-",suffix=".jpg",delete=False) as dest:
        out.save(dest,quality=94)
        return dest.name

if __name__=="__main__":
    a=argparse.ArgumentParser(description=__doc__)
    a.add_argument("clips",type=Path,nargs="+")
    args=a.parse_args()
    if len(args.clips)>8: a.error("Select at most eight clips per sheet")
    print(sheet(args.clips))
