"""Publish the full lobby + survival game ONLY into the private Devlog universe."""
import json, os, pathlib, subprocess, urllib.request, urllib.error

ROOT=132722897772613
UNIVERSE=10787517308
PROD_ROOT=106517157314333
PROD_WORLD=130653778869946
NAME="Blank Wilds - Test Survival"
KEY=os.environ.get("ROBLOX_API_KEY","").strip()
if os.environ.get("GITHUB_REF")!="refs/heads/devlog-private":
    raise SystemExit("Test publisher requires devlog-private")
if not KEY:
    raise SystemExit("Missing ROBLOX_API_KEY")

def request(url,method="GET",obj=None,raw=None,auth=True):
    headers={"Accept":"application/json"}
    if auth: headers["x-api-key"]=KEY
    data=raw
    if obj is not None:
        data=json.dumps(obj).encode()
        headers["Content-Type"]="application/json"
    elif raw is not None: headers["Content-Type"]="application/octet-stream"
    req=urllib.request.Request(url,headers=headers,data=data,method=method)
    try:
        with urllib.request.urlopen(req,timeout=60) as res:
            b=res.read()
            return json.loads(b) if b else {}
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"HTTP {e.code} on {method} {url}") from None

def api(path,**kw):
    return request("https://apis.roblox.com"+path,**kw)

def mapped(place):
    return int(api(f"/universes/v1/places/{place}/universe",auth=False)["universeId"])

def privacy():
    if ROOT in (PROD_ROOT,PROD_WORLD) or UNIVERSE==mapped(PROD_ROOT) or mapped(ROOT)!=UNIVERSE:
        raise RuntimeError("Refusing incorrect or production universe")
    info=api(f"/cloud/v2/universes/{UNIVERSE}")
    if info.get("visibility")!="PRIVATE":
        raise RuntimeError("Devlog is not confirmed private")
    return info

def safe(place):
    if place in (PROD_ROOT,PROD_WORLD) or mapped(place)!=UNIVERSE:
        raise RuntimeError(f"Refusing unsafe place {place}")

def summary(msg):
    print(msg,flush=True)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"],"a") as out: out.write(msg+"\n\n")

def provision():
    privacy()
    url=f"https://develop.roblox.com/v1/universes/{UNIVERSE}/places?limit=100&sortOrder=Asc"
    places=request(url,auth=False)
    if places.get("nextPageCursor"): raise RuntimeError("Unexpected paginated place list")
    children=[p for p in places["data"] if int(p["id"])!=ROOT]
    matches=[p for p in children if p.get("name")==NAME or p.get("displayName")==NAME]
    if len(matches)==1:
        world=int(matches[0]["id"])
    elif len(children)==1:
        # Devlog is dedicated to testing; reuse its only non-root place.
        world=int(children[0]["id"])
    elif children:
        raise RuntimeError("Multiple unidentified Devlog children; refusing ambiguous destination")
    else:
        world=int(api(f"/universes/v1/user/universes/{UNIVERSE}/places",method="POST",obj={"templatePlaceId":95206881})["placeId"])
    if world==ROOT: raise RuntimeError("Child must differ from lobby")
    safe(world)
    try:
        api(f"/cloud/v2/universes/{UNIVERSE}/places/{world}?updateMask=displayName",method="PATCH",obj={"displayName":NAME})
    except RuntimeError as e:
        summary(f"Child rename unavailable; reusing verified child {world}: {e}")
    pathlib.Path("world-place-id.txt").write_text(str(world))
    summary(f"Private universe {UNIVERSE}; lobby {ROOT}; survival {world}")
    return world

def replace_exact(path,old,new):
    p=pathlib.Path(path)
    source=p.read_text()
    if source.count(old)!=1:
        raise RuntimeError(f"Expected exactly one target in {path}")
    p.write_text(source.replace(old,new))

def build(project,out):
    subprocess.run(["/tmp/rojo-bin/rojo","build",project,"-o",out],check=True)

def publish(place,file):
    privacy()
    safe(place)
    result=api(f"/universes/v1/{UNIVERSE}/places/{place}/versions?versionType=Published",method="POST",raw=pathlib.Path(file).read_bytes())
    if "versionNumber" not in result:
        raise RuntimeError(f"Publication not confirmed for {place}")
    summary(f"Published private place {place}; version {result['versionNumber']}")

world=provision()
# Inject only into temporary Actions checkout. The branch gameplay source is
# identical to production and will promote cleanly without test IDs or perks.
replace_exact("src/world/World.server.luau",f"local LOBBY={PROD_ROOT}",f"local LOBBY={ROOT}")
pathlib.Path("src/shared/Config.luau").write_text(f"return {{ WorldPlaceId = {world} }}\n")
# Private testers can exercise Free Mode without buying the production pass.
# No production purchase prompts in the testing experience.
replace_exact("src/shared/FreePass.luau","local P={Id=2121694597}","local P={Id=0}")
replace_exact("src/shared/FreePass.luau",'if game:GetService("RunService"):IsStudio() then return true end',f'if game.GameId=={UNIVERSE} or game:GetService("RunService"):IsStudio() then return true end')
build("world.project.json","Survival.rbxl")
build("default.project.json","Lobby.rbxl")
publish(world,"Survival.rbxl")
publish(ROOT,"Lobby.rbxl")
privacy()
summary(f"Complete private test experience: https://www.roblox.com/games/{ROOT}")
