import os, json, time, pathlib, uuid, urllib.request, urllib.error, math
from PIL import Image, ImageDraw, ImageFont

PLACE=106517157314333
UNIVERSE=10334791630
TITLE="THE FLOOR IS LAVA!"
BASE="https://apis.roblox.com"
KEY=os.environ["ROBLOX_API_KEY"].strip()
def call(path,method="GET",payload=None,filename=None):
    headers={"x-api-key":KEY,"Accept":"application/json"}
    data=None
    if payload is not None:
        boundary=uuid.uuid4().hex
        b=boundary.encode()
        data=b"--"+b+b'\r\nContent-Disposition: form-data; name="request"\r\nContent-Type: application/json\r\n\r\n'+json.dumps(payload).encode()+b"\r\n"
        if filename:
            f=pathlib.Path(filename)
            data+=b"--"+b+b'\r\nContent-Disposition: form-data; name="fileContent"; filename="'+f.name.encode()+b'"\r\nContent-Type: image/png\r\n\r\n'+f.read_bytes()+b"\r\n"
        data+=b"--"+b+b"--\r\n"
        headers["Content-Type"]="multipart/form-data; boundary="+boundary
    try:
        with urllib.request.urlopen(urllib.request.Request(BASE+path,data=data,headers=headers,method=method),timeout=35) as r:
            return json.loads(r.read())
    except urllib.error.HTTPError as e:
        err=e.read().decode("utf8","replace").replace(KEY,"[REDACTED]")
        raise RuntimeError(f"HTTP {e.code}: {err[:500]}") from None
def complete(obj):
    if not obj.get("path","").startswith("operations/"):
        return obj
    for _ in range(24):
        op=call("/assets/v1/"+obj["path"])
        if op.get("done"):
            if op.get("error"): raise RuntimeError(str(op["error"]).replace(KEY,"[REDACTED]"))
            return op.get("response",{})
        time.sleep(3)
    raise RuntimeError("Operation still processing")
# Render original retro block art from the existing Skyline City course geometry.
project=json.loads(pathlib.Path("default.project.json").read_text())
arena=project["tree"]["Workspace"]["Arenas"]["City"]
def render(w,h,out):
    im=Image.new("RGB",(w,h),(110,180,242))
    d=ImageDraw.Draw(im)
    for yy in range(h):
        t=yy/h
        d.line((0,yy,w,yy),fill=(int(105+85*t),int(174+48*t),int(237+13*t)))
    for cx,cy in [(w*.13,h*.22),(w*.77,h*.19),(w*.42,h*.35)]:
        for ox,oy,r in [(-.05,0,.045),(0,-.025,.06),(.055,0,.045)]:
            rad=r*w
            d.ellipse((cx+ox*w-rad,cy+oy*h-rad*.4,cx+ox*w+rad,cy+oy*h+rad*.4),fill=(239,247,255))
    scale=min(w/155,h/112)
    center=(w*.5,h*.66)
    def proj(x,y,z):return (center[0]+(x-z)*.82*scale,center[1]+(x+z)*.31*scale-y*scale)
    def shade(col,f):return tuple(max(0,min(255,int(v*f))) for v in col)
    def box(x,y,z,sx,sy,sz,col):
        x0,x1=x-sx/2,x+sx/2;y0,y1=y-sy/2,y+sy/2;z0,z1=z-sz/2,z+sz/2
        for pts,f in [([(x0,y0,z1),(x1,y0,z1),(x1,y1,z1),(x0,y1,z1)],.70), ([(x1,y0,z0),(x1,y0,z1),(x1,y1,z1),(x1,y1,z0)],.85), ([(x0,y1,z0),(x1,y1,z0),(x1,y1,z1),(x0,y1,z1)],1.12)]:
            d.polygon([proj(*p) for p in pts],fill=shade(col,f))
    box(0,9,0,113,10,113,(245,71,20))
    for x in range(-42,45,14):
        for z in range(-42,45,18):
            p=proj(x,14.2,z); q=proj(x+6,14.2,z)
            d.line((p,q),fill=(255,182,29),width=max(2,int(scale*.5)))
    boxes=[]
    def read(n):
        if n.get("$className")=="Part":
            a=n.get("$properties",{});p=a.get("CFrame",a.get("Position",[0,0,0]))[:3]
            if p[1]>14 and a.get("Size") and a.get("Color"):
                boxes.append((p[0]-400,p[1],p[2],*a["Size"],tuple(round(v*255) for v in a["Color"])))
        for k,v in n.items():
            if not k.startswith("$") and isinstance(v,dict):read(v)
    read(arena)
    # Small classic yellow/blue/green avatar on a high platform, built from colored blocks.
    boxes.extend([(-24,66,12,3.2,3.2,3.2,(245,205,48)),(-24,62.7,12,4,3.5,2,(13,105,172)),(-27,63,12,1.6,3.6,1.7,(245,205,48)),(-21,63,12,1.6,3.6,1.7,(245,205,48)),(-25,59.7,12,1.7,3.2,1.7,(75,151,75)),(-23,59.7,12,1.7,3.2,1.7,(75,151,75))])
    for args in sorted(boxes,key=lambda a:(a[0]+a[2])*.68+a[1]*.22):box(*args)
    fontpath="/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
    lines=["THE FLOOR","IS LAVA!"] if w==h else ["THE FLOOR IS LAVA!"]
    fs=int(w*(.114 if w==h else .074))
    font=ImageFont.truetype(fontpath,fs)
    for i,line in enumerate(lines):
        bounds=d.textbbox((0,0),line,font=font,stroke_width=3)
        while bounds[2]-bounds[0]>w*.94:
            fs-=2;font=ImageFont.truetype(fontpath,fs);bounds=d.textbbox((0,0),line,font=font,stroke_width=3)
        d.text((w*.5,h*.035+i*fs*1.05),line,font=font,anchor="mt",fill=(255,233,73) if i==len(lines)-1 else (255,255,255),stroke_width=max(2,w//110),stroke_fill=(47,28,24))
    im.save(out,optimize=True)
pathlib.Path("branding-output").mkdir(exist_ok=True)
render(512,512,"branding-output/icon.png")
render(1280,720,"branding-output/thumbnail.png")
errors=[]
def attempt(label,fn):
    try:
        result=fn();print(label+": SUCCESS",str(result)[:200],flush=True);return result
    except Exception as e:
        print(label+": FAILED",str(e).replace(KEY,"[REDACTED]")[:650],flush=True);errors.append(label);return None
attempt("TITLE",lambda: complete(call(f"/assets/v1/assets/{PLACE}?updateMask=displayName","PATCH",{"assetId":str(PLACE),"displayName":TITLE})).get("displayName"))
def owner():
    metadata=call(f"/assets/v1/assets/{PLACE}?readMask=creationContext,displayName")
    creator=metadata.get("creationContext",{}).get("creator",{})
    valid={k:str(creator[k]) for k in ("userId","groupId") if creator.get(k)}
    if len(valid)==1:
        return valid
    with urllib.request.urlopen(f"https://games.roblox.com/v1/games?universeIds={UNIVERSE}",timeout=25) as r:
        game=json.load(r)["data"][0]
    print("Universe root place:",game.get("rootPlaceId"),flush=True)
    if int(game["rootPlaceId"])!=PLACE:raise RuntimeError("Root place mismatch; owner cannot be confirmed from asset")
    creator=game["creator"]
    return {"groupId" if creator["type"]=="Group" else "userId":str(creator["id"])}
creator=attempt("OWNER",owner)
def upload(file,name):
    data=complete(call("/assets/v1/assets","POST",{"assetType":"Image","displayName":name,"description":"Original classic block art for The Floor Is Lava","creationContext":{"creator":creator,"assetPrivacy":"OpenUse"}},file))
    return {"id":str(data["assetId"]),"moderation":data.get("moderationResult",{}).get("moderationState","Unknown")}
if creator:
    icon=attempt("ICON UPLOAD",lambda:upload("branding-output/icon.png","Lava Classic Icon"))
    preview=attempt("THUMBNAIL UPLOAD",lambda:upload("branding-output/thumbnail.png","Lava Classic Thumbnail"))
    if icon:
        attempt("SET ICON",lambda:complete(call(f"/assets/v1/assets/{PLACE}?updateMask=icon","PATCH",{"assetId":str(PLACE),"icon":"assets/"+icon["id"]})).get("icon"))
    if preview:
        def set_preview():
            current=call(f"/assets/v1/assets/{PLACE}?readMask=previews").get("previews",[])
            entry={"asset":"assets/"+preview["id"],"altText":"Classic block city with rising lava"}
            existing=[{"asset":a["asset"],**({"altText":a["altText"]} if a.get("altText") else {})} for a in current if a.get("asset") and a["asset"]!=entry["asset"]]
            return complete(call(f"/assets/v1/assets/{PLACE}?updateMask=previews","PATCH",{"assetId":str(PLACE),"previews":[entry]+existing})).get("previews")
        attempt("SET THUMBNAIL",set_preview)
if errors: raise SystemExit("Incomplete branding: "+", ".join(errors))
