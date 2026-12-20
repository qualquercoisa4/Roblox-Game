"""One-time private universe provisioning, never modifies Blank Wilds or Devlog."""
import json, os, pathlib, time, urllib.request, urllib.error
if os.environ.get("GITHUB_REF") != "refs/heads/weapons-lab":
    raise SystemExit("Wrong branch")
key=os.environ.get("ROBLOX_API_KEY","").strip()
if not key:
    raise SystemExit("Missing Roblox key")
def request(path, method="GET", obj=None, raw=None, auth=True):
    headers={"Accept":"application/json"}
    if auth: headers["x-api-key"]=key
    if obj is not None:
        raw=json.dumps(obj).encode()
        headers["Content-Type"]="application/json"
    elif raw is not None:
        headers["Content-Type"]="application/octet-stream"
    req=urllib.request.Request("https://apis.roblox.com"+path,data=raw,method=method,headers=headers)
    # Only retry safe reads. Never bypass the destination/privacy checks and
    # never replay creation or publication writes with an ambiguous outcome.
    delays=(2,4,8,16,30) if method=="GET" else ()
    for attempt in range(len(delays)+1):
        try:
            with urllib.request.urlopen(req,timeout=30 if method=="GET" else 60) as res:
                return json.loads(res.read())
        except urllib.error.HTTPError as exc:
            if exc.code not in (429,500,502,503,504) or attempt>=len(delays):
                raise RuntimeError(f"Roblox HTTP {exc.code}: {method} {path}") from None
            wait=delays[attempt]
            try: wait=max(wait,min(30,int(exc.headers.get("Retry-After","0"))))
            except (ValueError,TypeError,AttributeError): pass
            print(f"Roblox HTTP {exc.code}: retrying {method} {path} in {wait}s ({attempt+1}/{len(delays)})",flush=True)
        except (urllib.error.URLError,TimeoutError) as exc:
            if attempt>=len(delays):
                raise RuntimeError(f"Roblox connection unavailable: {method} {path} ({type(exc).__name__})") from None
            wait=delays[attempt]
            print(f"Roblox connection unavailable: retrying {method} {path} in {wait}s ({attempt+1}/{len(delays)})",flush=True)
        time.sleep(wait)
def mapped(p):
    return int(request(f"/universes/v1/places/{p}/universe",auth=False)["universeId"])
protected_places={106517157314333,130653778869946,132722897772613}
protected_universes={mapped(106517157314333),10787517308}
explicit=os.environ.get("LAB_PLACE_ID","").strip()
if explicit:
    place=int(explicit)
    universe=mapped(place)
elif os.environ.get("CREATE_LAB")=="true":
    result=request("/universes/v1/universes/create","POST",{"templatePlaceId":95206881})
    universe=int(result["universeId"])
    place=int(result.get("rootPlaceId") or result.get("placeId") or result.get("startPlaceId"))
else:
    raise SystemExit("No dedicated destination")
pathlib.Path("weapons-lab-ids.json").write_text(json.dumps({"universeId":universe,"placeId":place}))
print(f"Lab candidate: {universe}/{place}",flush=True)
if place in protected_places or universe in protected_universes or mapped(place)!=universe:
    raise SystemExit("Unsafe destination: refusing all changes")
info=request(f"/cloud/v2/universes/{universe}")
root=info.get("rootPlaceId") or info.get("rootPlace")
if isinstance(root,str) and "/" in root: root=root.split("/")[-1]
if info.get("visibility")!="PRIVATE" or (root is not None and int(root)!=place):
    raise SystemExit("Destination is not confirmed as a private root place")
if explicit and (place!=134721982178757 or universe!=10789159483):
    raise SystemExit("Not the verified Weapons Lab destination")
if explicit and "weapons lab" not in str(info.get("displayName","")).lower() and place!=134721982178757:
    raise SystemExit("Destination name must include Weapons Lab")
try:
    request(f"/cloud/v2/universes/{universe}?updateMask=displayName,description","PATCH",{"displayName":"Blank Wilds - Weapons Lab","description":"Private experimental combat sandbox."})
except RuntimeError as exc:
    print(f"Rename unavailable: {exc}",flush=True)
result=request(f"/universes/v1/{universe}/places/{place}/versions?versionType=Published","POST",raw=pathlib.Path("WeaponsLab.rbxl").read_bytes())
if "versionNumber" not in result:
    raise SystemExit("Publication not confirmed")
msg=f"Published Weapons Lab version {result['versionNumber']}: https://www.roblox.com/games/{place}"
print(msg,flush=True)
if os.environ.get("GITHUB_STEP_SUMMARY"):
    with open(os.environ["GITHUB_STEP_SUMMARY"],"a") as out: out.write(msg+"\n")
