"""Publication is restricted to the user-selected former backrooms experience."""
import time, json, os, pathlib, subprocess, urllib.request, urllib.error

UNIVERSE = 10328429479
PLACE = 89716374545148
BRANCH = "refs/heads/zavolution"
BLOCKED_PLACES = {106517157314333, 130653778869946, 132722897772613}
BLOCKED_UNIVERSES = {10787517308}
KEY = os.environ.get("ROBLOX_API_KEY", "").strip()
if os.environ.get("GITHUB_REF") != BRANCH:
    raise SystemExit("Refusing non-Zuspicious branch")
if PLACE in BLOCKED_PLACES or UNIVERSE in BLOCKED_UNIVERSES:
    raise SystemExit("Refusing Blank Wilds")
if not KEY:
    raise SystemExit("ROBLOX_API_KEY is not configured")

def api(path, method="GET", data=None, auth=True):
    headers = {"Accept": "application/json"}
    if auth:
        headers["x-api-key"] = KEY
    if data is not None:
        headers["Content-Type"] = "application/json" if method=="PATCH" else "application/octet-stream"
    request = urllib.request.Request("https://apis.roblox.com" + path, method=method, data=data, headers=headers)
    try:
        with urllib.request.urlopen(request, timeout=90) as response:
            return json.loads(response.read())
    except urllib.error.HTTPError as error:
        raise SystemExit(f"Roblox API rejected {method} {path}: HTTP {error.code}") from None

mapping = api(f"/universes/v1/places/{PLACE}/universe", auth=False)
if int(mapping["universeId"]) != UNIVERSE:
    raise SystemExit("Place-to-universe mapping mismatch; refusing to publish")
if "[voices]" in json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text()).get("head_commit",{}).get("message",""):
    ids=[95631466031294,116571498518941,139350361484407]
    for i in ids:
        print("Hotel voice",i,api(f"/assets/v1/assets/{i}").get("moderationResult"))
    grant={"subjectType":"Universe","subjectId":str(UNIVERSE),"action":"Use","requests":[{"assetId":i} for i in ids]}
    print("Hotel permission",api("/asset-permissions-api/v1/assets/permissions","PATCH",json.dumps(grant).encode()))
    raise SystemExit(0)
subprocess.run(["/tmp/rojo-bin/rojo", "build", "default.project.json", "-o", "Zuspicious.rbxl"], check=True)
if "[title-only]" not in json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text()).get("head_commit",{}).get("message",""):
    result = api(f"/universes/v1/{UNIVERSE}/places/{PLACE}/versions?versionType=Published", method="POST", data=pathlib.Path("Zuspicious.rbxl").read_bytes())
    if "versionNumber" not in result:
        raise SystemExit("Roblox did not confirm publication")
    message = f"Zuspicious published to place {PLACE}, universe {UNIVERSE}, version {result['versionNumber']}"
    print(message)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as summary:
            summary.write(message + "\n")
    
route=f"/cloud/v2/universes/{UNIVERSE}"
def title(path):
    obj=api(path)
    print("Universe name",path,{k:v for k,v in obj.items() if "name" in k.lower() or "title" in k.lower()})
    return obj
info=title(route)
placePath=route+f"/places/{PLACE}"
if info.get("displayName")!="Zuspicious":
    try:
        place=title(placePath)
        if place.get("displayName")!="Zuspicious":
            resp=api(placePath+"?updateMask=displayName",method="PATCH",data=json.dumps({"displayName":"Zuspicious"}).encode())
            print("Universe name place response",resp.get("displayName"))
    except SystemExit as e: print(e)
    time.sleep(2)
    if title(route).get("displayName")!="Zuspicious":
        try:
            resp=api(route,method="PATCH",data=json.dumps({"displayName":"Zuspicious"}).encode())
            print("Universe name response",resp.get("displayName"))
        except SystemExit as e: print(e)
    time.sleep(2)
title(route)
try:
    with urllib.request.urlopen(f"https://games.roblox.com/v1/games?universeIds={UNIVERSE}",timeout=12) as r:
        info=json.load(r)["data"][0]
        print("Verified public listing",info["name"],info.get("rootPlaceId"))
except Exception as exc:
    print("Listing unavailable",type(exc).__name__)
