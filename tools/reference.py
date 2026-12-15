"""Local UI reference measurements. Run with -I. No network, no source media in memory."""
import argparse
import hashlib
import json
import math
import os
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import time

ROOT = Path(os.getenv("IZMARIT_UI_HOME", Path.home() / ".izmarit-ui")) / "references"
VIDEO = {".mp4", ".mov", ".webm", ".mkv", ".avi", ".gif", ".m4v"}
ROLES = {"button", "icon", "label", "panel", "bar", "key", "decoration"}
STATES = {"visible","idle","hover","pressed","focused","selected","disabled","cooldown","ready","loading","active"}

def key(s):
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_-]{0,63}", s):
        raise ValueError("Use a short ASCII project/screen slug or reference ID")
    return s.lower()

def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"), parse_constant=lambda x: fail(x))

def fail(msg):
    raise ValueError(msg)

def write(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, encoding="utf8", delete=False) as f:
        json.dump(obj, f, ensure_ascii=False, allow_nan=False, indent=2)
    os.replace(f.name, path)

def digest(path):
    with path.open("rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def box(b, w, h):
    if not isinstance(b, list) or len(b)!=4 or any(type(x)!=int for x in b):
        fail("Expected [x,y,width,height] as whole source pixels")
    x,y,a,d=b
    if min(x,y)<0 or min(a,d)<1 or x+a>w or y+d>h:
        fail(f"Outside {w}x{h}: {b}")
    return b

def crop(frame,b):
    x,y,w,h=b
    return frame[y:y+h,x:x+w]

def palette(frame):
    # Rank quantized bins, then return a real pixel near each cluster median.
    pix=frame.reshape(-1,3)
    pix=pix[::max(1,len(pix)//32000)].astype(np.int32)
    bins=(pix[:,0]//16)*256+(pix[:,1]//16)*16+pix[:,2]//16
    hist=np.bincount(bins,minlength=4096)
    out=[]
    for i in hist.argsort()[::-1][:5]:
        if hist[i]==0: break
        members=pix[bins==i]
        col=members[np.argmin(np.abs(members-np.median(members,axis=0)).sum(axis=1))]
        out.append("#%02X%02X%02X"%tuple(col[::-1]))
    return out

def candidates(frame):
    h,w=frame.shape[:2]
    edge=cv.Canny(frame,42,100)
    boxes=[]
    for contour in cv.findContours(edge,cv.RETR_LIST,cv.CHAIN_APPROX_SIMPLE)[0]:
        x,y,a,b=cv.boundingRect(contour)
        if min(a,b)<max(10,min(w,h)*.014) or a*b>w*h*.82: continue
        fill=abs(cv.contourArea(contour))/(a*b)
        if fill<.25: continue
        boxes.append((round(fill,2),[x,y,a,b]))
    out=[]
    ranked=sorted(boxes,key=lambda p:p[0]*math.sqrt(p[1][2]*p[1][3]),reverse=True)
    for f,b in ranked:
        if any(max(abs(i-j) for i,j in zip(b,r["box"]))<=3 for r in out): continue
        repeats=sum(abs(b[2]-a)<=3 and abs(b[3]-d)<=3 and
                    (abs(b[0]-x)>5 or abs(b[1]-y)>5) for _,(x,y,a,d) in ranked[:1000])
        out.append(dict(box=b,fill=f,repeated=bool(repeats),colors=palette(crop(frame,b))[:3]))
        if len(out)==24: break
    return out

def still(path):
    from PIL import Image, ImageOps
    with Image.open(path) as src:
        img=ImageOps.exif_transpose(src).convert("RGBA")
        rgba=np.asarray(img)
        rgb=rgba[:,:,2::-1]
        if np.all(rgba[:,:,3]==255): return np.ascontiguousarray(rgb)
        alpha=rgba[:,:,3:4].astype(np.float32)/255
        return (rgb*alpha+32*(1-alpha)).astype(np.uint8)

def frames(path,start,end,focus):
    if path.suffix.lower() not in VIDEO:
        img=still(path)
        if focus: box(focus,img.shape[1],img.shape[0])
        return [(None,img,0)],"still"
    cap=cv.VideoCapture(str(path))
    try:
        fps=cap.get(cv.CAP_PROP_FPS)
        count=int(cap.get(cv.CAP_PROP_FRAME_COUNT))
        if not cap.isOpened() or not 0<fps<10000 or count<=0: fail("No decodable indexed video")
        lo=max(0,round(start*fps))
        hi=min(count,math.ceil(end*fps)) if end is not None else count
        if lo>=hi: fail("Empty time window")
        points=np.unique(np.linspace(lo,hi-1,min(180,hi-lo),dtype=int))
        prev=None
        rows=[]
        for n in points:
            if int(cap.get(cv.CAP_PROP_POS_FRAMES))!=n and not cap.set(cv.CAP_PROP_POS_FRAMES,int(n)):
                fail("Video seek failed")
            ok,img=cap.read()
            if not ok: continue
            h,w=img.shape[:2]
            roi=crop(img,box(focus,w,h)) if focus else img
            gray=cv.resize(cv.cvtColor(roi,cv.COLOR_BGR2GRAY),(128,72),interpolation=cv.INTER_AREA)
            change=round(float(cv.absdiff(gray,prev).mean()),3) if prev is not None else 0
            prev=gray
            rows.append((int(n),cap.get(cv.CAP_PROP_POS_MSEC),change))
        if not rows: fail("No frames decoded")
        pts=all(b[1]>a[1] for a,b in zip(rows,rows[1:])) and (not lo or rows[0][1]>0)
        picks=set(np.linspace(0,len(rows)-1,min(len(rows),5),dtype=int))
        for i in sorted(range(len(rows)),key=lambda j:-rows[j][2]):
            if len(picks)>=9: break
            if all(abs(i-j)>=max(1,len(rows)//24) for j in picks): picks.add(i)
        out=[]
        for i in sorted(picks):
            n,t,delta=rows[i]
            cap.set(cv.CAP_PROP_POS_FRAMES,n)
            ok,img=cap.read()
            if not ok: fail("Cannot reread keyframe")
            out.append((round(t if pts else n*1000/fps,2),img,delta))
        return out,"decoder-ms" if pts else "estimated-ms"
    finally:
        cap.release()

def sheet(frames):
    # FFmpeg assembles one temporary diagnostic sheet, row-major. No media in the archive.
    import imageio_ffmpeg
    cols=1 if len(frames)==1 else (2 if len(frames)<=4 else 3)
    h,w=frames[0][1].shape[:2]
    cw=900//cols
    ch=max(2,round(min(1200/cols,cw*h/w)/2)*2)
    rows=math.ceil(len(frames)/cols)
    vf=f"scale={cw}:{ch}:force_original_aspect_ratio=decrease,pad={cw}:{ch}:(ow-iw)/2:(oh-ih)/2,tile={cols}x{rows}:nb_frames={len(frames)}"
    with tempfile.NamedTemporaryFile(prefix="izm-ui-",suffix=".png",delete=False) as f: dest=f.name
    cmd=[imageio_ffmpeg.get_ffmpeg_exe(),"-v","error","-y","-f","rawvideo","-s",f"{w}x{h}",
         "-pix_fmt","bgr24","-i","pipe:0","-vf",vf,"-frames:v","1",dest]
    with subprocess.Popen(cmd,stdin=subprocess.PIPE) as proc:
        for _,frame,_ in frames:
            if frame.shape!=(h,w,3): fail("Resolution changed, select one section")
            proc.stdin.write(frame.tobytes())
        proc.stdin.close()
        if proc.wait(): fail("Contact sheet failed")
    return dest

def scan(a,path):
    sig=digest(path)
    opt=[sig,a.start,a.end,a.focus]
    uid=hashlib.sha256(json.dumps(opt).encode()).hexdigest()[:16]
    target=a.folder/(uid+".json")
    rec=read(target) if target.exists() else None
    if a.cache and rec:
        print("Cached",uid,target)
        return
    samples,clock=frames(path,a.start,a.end,a.focus)
    h,w=samples[0][1].shape[:2]
    if rec is None:
        rows=[dict(ms=t,change=d,colors=palette(f),candidates=candidates(f)) for t,f,d in samples]
        rec=dict(id=uid,sha256=sig,size=[w,h],clock=clock,window=[a.start,a.end],focus=a.focus,
                 frames=rows,controls=[],updated=time.time())
        write(target,rec)
    print(uid, f"{w}x{h}",clock,[t for t,_,_ in samples],target)
    print("Candidates", [r["box"] for r in rec["frames"][0]["candidates"][:10]])
    if not a.no_sheet: print("Sheet",sheet(samples))

def outlines(frame,trace):
    """High contrast silhouettes only. Return outlines, including negative spaces."""
    level=trace["threshold"]
    if type(level)!=int or not 0<=level<=255: fail("Invalid trace threshold")
    gray=cv.cvtColor(frame,cv.COLOR_BGR2GRAY)
    _,mask=cv.threshold(gray,level,255,cv.THRESH_BINARY_INV if trace.get("dark") else cv.THRESH_BINARY)
    contours=cv.findContours(mask,cv.RETR_LIST,cv.CHAIN_APPROX_SIMPLE)[0]
    h,w=gray.shape
    paths=[]
    for c in sorted(contours,key=cv.contourArea,reverse=True)[:32]:
        if cv.contourArea(c)<2: continue
        epsilon=.6
        curve=cv.approxPolyDP(c,epsilon,True)
        while len(curve)>95:
            epsilon*=1.3
            curve=cv.approxPolyDP(c,epsilon,True)
        if len(curve)<3: continue
        pts=np.vstack((curve[:,0,:],curve[0,0,:]))
        paths.append(np.round(pts*100/[max(1,w-1),max(1,h-1)],2).ravel().tolist())
    if not paths: fail("Empty trace. Check icon crop and threshold")
    return paths

def controls(spec, samples, w, h):
    data=spec["controls"]
    if not isinstance(data,list) or not data: fail("Empty controls")
    out=[]
    names=set()
    for item in data:
        name=item["name"]
        if not re.fullmatch("[A-Za-z][A-Za-z0-9_]{0,47}",name) or name in names: fail("Duplicate or invalid name")
        names.add(name)
        role=item["role"]
        if role not in ROLES: fail("Unknown role "+role)
        parent=item.get("parent")
        if parent and parent not in names-{name}: fail("Parent must appear first")
        b=box(item["box"],w,h)
        x,y,bw,bh=b
        obs=item.get("states",[{"frame":0,"state":"visible"}])
        if not obs: fail("No observations")
        seen=[]
        for st in obs:
            i,s=st["frame"],st["state"]
            if type(i)!=int or not 0<=i<len(samples) or s not in STATES: fail("Invalid frame or state")
            if seen and i<=seen[-1]["frame"]: fail("Use chronological frames")
            t,img,_=samples[i]
            region=box(st.get("box",b),w,h)
            seen.append(dict(frame=i,ms=t,state=s,box=region,colors=palette(crop(img,region))))
        detail=item.get("detail","")
        if not isinstance(detail,str) or len(detail)>320: fail("Use a short visual description")
        # Optional traced centre lines in the icon's own 0..100 coordinate space.
        paths=item.get("paths",[])
        if "trace" in item:
            if paths or role!="icon": fail("Trace only icons without existing paths")
            first=seen[0]
            paths=outlines(crop(samples[first["frame"]][1],first["box"]),item["trace"])
        if not isinstance(paths,list) or len(paths)>32 or (paths and role!="icon"): fail("Invalid paths")
        for path in paths:
            if not 4<=len(path)<=192 or len(path)%2 or not all(type(v) in (float,int) and 0<=v<=100 for v in path):
                fail("Each path needs 2..96 x/y point pairs from 0 to 100")
        style=item.get("style",{})
        if not isinstance(style,dict): fail("Expected a style object")
        for k,v in style.items():
            if k in ("ink","fill","border"):
                if not re.fullmatch("#[a-fA-F0-9]{6}",v): fail("Expected #RRGGBB")
            elif k in ("radius","stroke","textSize"):
                if type(v) not in (int,float) or not 0<=v<=max(w,h): fail("Bad pixel measure")
            elif k=="transparency":
                if type(v) not in (int,float) or not 0<=v<=1: fail("Bad transparency")
            elif k=="text":
                if not isinstance(v,str) or len(v)>150: fail("Check text")
            else: fail("Unsupported style "+k)
        out.append(dict(name=name,role=role,box=b,parent=parent,detail=detail,style=style,
                        relative=[round(v,7) for v in [x/w,y/h,bw/w,bh/h]],states=seen,paths=paths))
    return out

def luau(x):
    if isinstance(x,list): return "{"+",".join(map(luau,x))+"}"
    if isinstance(x,dict): return "{"+",".join("["+luau(k)+"]="+luau(v) for k,v in x.items() if v is not None)+"}"
    if isinstance(x,str):
        return '"'+''.join("\\%03d"%ord(c) if ord(c)<32 or c in '"\\' else c for c in x)+'"'
    return json.dumps(x,allow_nan=False)

def audit(rec):
    """Review base boxes and simultaneous state overrides. Geometry only."""
    entries=rec["controls"]
    samples=sorted({s["frame"] for c in entries for s in c["states"]})
    warnings={}
    def intersect(a,b):
        return [max(0,min(a[i]+a[i+2],b[i]+b[i+2])-max(a[i],b[i])) for i in (0,1)]
    for idx in [None]+samples:
        boxes={c["name"]:next((s["box"] for s in c["states"] if s["frame"]==idx),c["box"]) for c in entries}
        def warn(msg):
            warnings.setdefault(msg,[]).append("base" if idx is None else str(idx))
        for n,c in enumerate(entries):
            name=c["name"]
            b=boxes[name]
            if c["parent"] and intersect(b,boxes[c["parent"]])!=b[2:]:
                warn(f"{name} extends beyond {c['parent']}")
            if c["role"] not in ("button","label","icon","key"): continue
            for other in entries[:n]:
                if c["parent"]!=other["parent"]: continue
                if c["role"]=="button":
                    if other["role"]!="button": continue
                elif other["role"] not in ("label","icon","key"): continue
                w,h=intersect(b,boxes[other["name"]])
                if w and h: warn(f"{name} overlaps {other['name']} by {w}x{h}px")
    for msg,frames in warnings.items():
        print("Review",msg,"at",", ".join(frames))
    print(len(entries),"controls,",len(warnings),"geometry findings")

def reviewed(a):
    target=a.folder/(a.id+".json")
    rec=read(target)
    if a.action=="learn":
        if digest(a.source)!=rec["sha256"]: fail("Wrong media for this reference")
        samples,clock=frames(a.source,*rec["window"],rec["focus"])
        if clock!=rec["clock"] or [s[0] for s in samples]!=[s["ms"] for s in rec["frames"]]:
            fail("Frame timeline changed")
        spec=read(a.spec)
        data=controls(spec,samples,*rec["size"])
        if rec["controls"] and rec["controls"]!=data and not a.replace: fail("Use --replace to correct an existing review")
        rec.update(controls=data,updated=time.time())
        write(target,rec)
        print("Reviewed",a.id,len(data),"controls")
    elif not rec["controls"]: fail("Review components first")
    elif a.action=="audit":
        audit(rec)
    elif a.action=="export":
        obj={k:rec[k] for k in ("size","clock","controls")}
        with a.output.open("x",encoding="utf8") as f:
            f.write("-- Reviewed UI geometry. Pass to ReferenceControls.mount\nreturn "+luau(obj)+"\n")
        print(a.output)
    elif a.action=="compare":
        if digest(a.source)!=rec["sha256"]: fail("Wrong reference")
        samples,_=frames(a.source,*rec["window"],rec["focus"])
        if not 0<=a.frame<len(samples): fail("Invalid reference frame")
        base=samples[a.frame][1]
        test=still(a.capture)
        w,h=rec["size"]
        if abs(test.shape[1]/test.shape[0]*h/w-1)>.01: fail("Use the same crop and aspect ratio")
        test=cv.resize(test,(w,h),interpolation=cv.INTER_AREA)
        for c in rec["controls"]:
            b=next((s["box"] for s in c["states"] if s["frame"]==a.frame),c["box"])
            l,r=crop(base,b),crop(test,b)
            print(c["name"], "mean RGB error /255",round(float(cv.absdiff(l,r).mean()),2))
        print("Sheet",sheet([(None,base,0),(None,test,0)]))

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("action",choices=("scan","learn","recall","audit","export","compare"))
    p.add_argument("--project",required=True,type=key)
    p.add_argument("--screen",required=True,type=key)
    p.add_argument("--id",type=key)
    p.add_argument("--source",type=Path)
    p.add_argument("--spec",type=Path)
    p.add_argument("--capture",type=Path)
    p.add_argument("--frame",type=int,default=0)
    p.add_argument("--output",type=Path)
    p.add_argument("--replace",action="store_true")
    p.add_argument("--cache",action="store_true")
    p.add_argument("--no-sheet",action="store_true")
    p.add_argument("--start",type=float,default=0.)
    p.add_argument("--end",type=float)
    p.add_argument("--focus",type=int,nargs=4)
    p.add_argument("media",nargs="*",type=Path)
    a=p.parse_intermixed_args()
    a.folder=ROOT/a.project/a.screen
    if a.action=="recall":
        paths=sorted(a.folder.glob("*.json"),key=lambda x:x.stat().st_mtime,reverse=True)
        for path in paths:
            if a.id and a.id!=path.stem: continue
            r=read(path)
            if a.id: print(json.dumps(r["controls"] or r["frames"],ensure_ascii=False))
            else: print(r["id"],r["size"],len(r["frames"]),"frames",", ".join(c["name"] for c in r["controls"]) or "unreviewed")
        return
    if a.action in ("scan","learn","compare"):
        global cv,np
        import cv2 as cv
        import numpy as np
    if a.action=="scan":
        if not a.media: p.error("Supply local UI media")
        if not 0<=a.start<math.inf or a.end is not None and not a.start<a.end<math.inf: fail("Invalid interval")
        errors=[]
        for path in a.media:
            try: scan(a,path)
            except (OSError,ValueError,cv.error,subprocess.SubprocessError) as e: errors.append(f"{path.name}: {e}")
        if errors: fail("\n".join(errors))
    else:
        if not a.id: p.error("Supply --id")
        for attr in {"learn":["source","spec"],"compare":["source","capture"],"export":["output"],"audit":[]}[a.action]:
            if not getattr(a,attr): p.error("Supply --"+attr)
        reviewed(a)

if __name__=="__main__":
    if hasattr(sys.stdout,"reconfigure"): sys.stdout.reconfigure(errors="replace")
    try: main()
    except (ValueError,TypeError,KeyError,OSError,ImportError) as err: sys.exit(str(err))
