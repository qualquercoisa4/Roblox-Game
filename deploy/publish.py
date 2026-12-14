import json, os, pathlib, subprocess, time, urllib.request, urllib.error, uuid

ROOT=106517157314333
NAME="Blank Wilds - Survival"
KEY=os.environ.get("ROBLOX_API_KEY","").strip()
if not KEY:
    raise SystemExit("Missing ROBLOX_API_KEY")
def request(url, method="GET", payload=None, content_type=None, auth=False):
    h={"Accept":"application/json"}
    if auth: h["x-api-key"]=KEY
    if content_type: h["Content-Type"]=content_type
    req=urllib.request.Request(url, data=payload, headers=h, method=method)
    try:
        with urllib.request.urlopen(req,timeout=45) as res:
            raw=res.read()
            return json.loads(raw) if raw else {}
    except urllib.error.HTTPError as e:
        raise RuntimeError(f"HTTP {e.code} on {method} {url}") from None
def api(path,method="GET",obj=None):
    return request("https://apis.roblox.com"+path,method,json.dumps(obj).encode() if obj is not None else None,"application/json" if obj is not None else None,True)
def build(project,out):
    subprocess.run(["/tmp/rojo-bin/rojo","build",project,"-o",out],check=True)
def publish(place,filename):
    boundary=uuid.uuid4().hex
    b=boundary.encode()
    payload=json.dumps({"assetId":place,"assetType":"Place","published":True}).encode()
    file=pathlib.Path(filename).read_bytes()
    body=b"--"+b+b'\r\nContent-Disposition: form-data; name="request"\r\n\r\n'+payload+b"\r\n--"+b+b'\r\nContent-Disposition: form-data; name="fileContent"; filename="'+filename.encode()+b'"\r\nContent-Type: application/octet-stream\r\n\r\n'+file+b"\r\n--"+b+b"--\r\n"
    result=request(f"https://apis.roblox.com/assets/v1/assets/{place}","PATCH",body,"multipart/form-data; boundary="+boundary,True)
    path=result.get("path","")
    if not path.startswith("operations/") or "/" in path[len("operations/"):]:
        raise RuntimeError("Invalid operation identifier")
    for _ in range(35):
        op=api("/assets/v1/"+path)
        if op.get("done"):
            if op.get("error"):
                error=op["error"]
                if isinstance(error,dict):
                    raise RuntimeError(f"Roblox rejected publication of {place}: code={error.get('code')}, message={str(error.get('message',''))[:500]}")
                raise RuntimeError(f"Roblox rejected publication of {place}")
            if op.get("response",{}).get("isPublished") is not True:
                response=op.get("response",{})
                raise RuntimeError(f"Roblox did not confirm publication of {place}; revision={response.get('revisionId')}, isPublished={response.get('isPublished')}")
            print(f"Published place {place}; revision {op['response'].get('revisionId')}",flush=True)
            return
        time.sleep(5)
    raise RuntimeError("Publishing operation timed out")
def summary(message):
    print(message,flush=True)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"],"a") as f: f.write(message+"\n\n")
def provision():
    universe=int(request(f"https://apis.roblox.com/universes/v1/places/{ROOT}/universe")["universeId"])
    # Verify all children before any mutation; never overwrite an unidentified place.
    places=request(f"https://develop.roblox.com/v1/universes/{universe}/places?limit=100&sortOrder=Asc")
    if places.get("nextPageCursor"):
        raise RuntimeError("Place listing paginated; configure WORLD_PLACE_ID explicitly after review")
    entries=places["data"]
    children=[p for p in entries if int(p["id"])!=ROOT]
    explicit=os.environ.get("WORLD_PLACE_ID","").strip() or "130653778869946"
    if explicit:
        place=int(explicit)
        if not any(int(p["id"])==place for p in children):
            raise RuntimeError("Configured world ID is not a child of the target experience")
        return place
    matches=[p for p in children if p.get("name")==NAME or p.get("displayName")==NAME]
    if len(matches)==1:
        return int(matches[0]["id"])
    if children:
        raise RuntimeError("Unidentified child place exists; set WORLD_PLACE_ID to the intended child instead of creating duplicates")
    result=api(f"/universes/v1/user/universes/{universe}/places","POST",{"templatePlaceId":95206881})
    place=int(result["placeId"])
    if place==ROOT: raise RuntimeError("Invalid child ID")
    pathlib.Path("world-place-id.txt").write_text(str(place))
    summary(f"Created child place {place}. If needed, set repository variable WORLD_PLACE_ID to this ID.")
    try:
        api(f"/cloud/v2/universes/{universe}/places/{place}","PATCH",{"displayName":NAME})
    except Exception as exc:
        summary(f"Child created; could not rename it: {exc}")
    return place
world_id=0
build("world.project.json","Survival.rbxl")
try:
    candidate=provision()
    if os.environ.get("PUBLISH_WORLD_ONLY","").lower()=="true" and candidate!=130653778869946:
        raise RuntimeError("Survival-only release requires the existing published lobby destination")
    pathlib.Path("world-place-id.txt").write_text(str(candidate))
    publish(candidate,"Survival.rbxl")
    world_id=candidate
except Exception as exc:
    raise SystemExit(f"Survival publish failed; existing lobby left intact: {exc}")
if os.environ.get("PUBLISH_WORLD_ONLY","").lower()=="true":
    # Only valid for an existing survival place with the existing lobby routing.
    # The caller explicitly chooses a survival-only release; do not claim lobby was republished.
    summary(f"Survival published: {world_id}. Lobby intentionally unchanged.")
else:
    pathlib.Path("src/shared/Config.luau").write_text(f"return {{ WorldPlaceId = {world_id} }}\n")
    build("default.project.json","Lobby.rbxl")
    publish(ROOT,"Lobby.rbxl")
    summary(f"Lobby published. Connected survival place: {world_id or 'not configured'}")
