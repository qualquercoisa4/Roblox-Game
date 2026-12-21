"""One-time import of the original Blank Wilds mesh pilot into its private test universe creator.
No credentials are written or printed. Never retries asset creation after an ambiguous write.
"""
import json, os, pathlib, time, urllib.request, urllib.error, uuid
import sys
FAMILY=sys.argv[1]
MODULE = pathlib.Path("mesh-bank-"+FAMILY+".luau")
PLACE, UNIVERSE = 132722897772613, 10787517308

def note(s):
    print(s, flush=True)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as f:
            f.write(s+"\n")

def main():
    if os.environ.get("GITHUB_REF") != "refs/heads/mesh-bank-dev":
        raise RuntimeError("Wrong branch")
    if MODULE.exists() and int(MODULE.read_text().strip().split()[-1]) > 0:
        return
    event = json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    if "[mesh-bank-upload]" not in (event.get("head_commit") or {}).get("message",""):
        return
    # Reruns must not create duplicate assets.
    if os.environ.get("GITHUB_RUN_ATTEMPT", "1") != "1":
        note("Mesh upload skipped on rerun; recover original upload ID first."); return
    key = os.environ["ROBLOX_API_KEY"].strip()
    def get(url, auth=False):
        req = urllib.request.Request(url, headers={"x-api-key":key} if auth else {})
        with urllib.request.urlopen(req, timeout=18) as res:
            return json.load(res)
    root = "https://apis.roblox.com"
    if int(get(f"{root}/universes/v1/places/{PLACE}/universe")["universeId"]) != UNIVERSE:
        raise RuntimeError("Unexpected LAB universe")
    info = get(f"{root}/cloud/v2/universes/{UNIVERSE}", True)
    if info.get("visibility") != "PRIVATE":
        raise RuntimeError("Test privacy not confirmed")
    # Private universes may be omitted from the unauthenticated games list.
    # Only use creator metadata explicitly tied to this exact LAB or root place.
    candidates = [info.get("creator"), info.get("owner"), info.get("creationContext",{}).get("creator")]
    lookups = [
        (f"https://games.roblox.com/v1/games?universeIds={UNIVERSE}", False, "games"),
        (f"https://economy.roblox.com/v2/assets/{PLACE}/details", False, "place"),
        (f"{root}/assets/v1/assets/{PLACE}", True, "asset"),
        (f"{root}/legacy-develop/v1/universes/{UNIVERSE}", True, "universe"),
    ]
    for url, auth, kind in lookups:
        try:
            obj = get(url, auth)
            if kind == "games":
                hit = next((i for i in obj["data"] if int(i["id"]) == UNIVERSE), {})
                candidates.append(hit.get("creator"))
            elif kind == "place":
                if int(obj.get("AssetId",0)) == PLACE:
                    candidates.append(obj.get("Creator"))
            elif kind == "asset":
                if int(obj.get("assetId",0)) == PLACE:
                    candidates.extend([obj.get("creator"),obj.get("creationContext",{}).get("creator")])
            elif int(obj.get("id",obj.get("universeId",0))) == UNIVERSE:
                candidates.extend([obj.get("creator"), {"type":obj.get("creatorType"),"id":obj.get("creatorId")}])
        except (urllib.error.HTTPError, urllib.error.URLError, TimeoutError, ValueError, KeyError, TypeError):
            continue
    owner = None
    for creator in candidates:
        if isinstance(creator,str):
            bits=creator.split("/")
            if len(bits)==2 and bits[0] in ("users","groups") and bits[1].isdigit():
                owner=("groupId" if bits[0]=="groups" else "userId",int(bits[1])); break
        elif isinstance(creator,dict):
            uid,gid=creator.get("userId"),creator.get("groupId")
            if uid or gid:
                owner=("groupId",int(gid)) if gid else ("userId",int(uid)); break
            typ=str(creator.get("type",creator.get("CreatorType",""))).lower()
            cid=creator.get("id",creator.get("Id",creator.get("CreatorTargetId")))
            if typ in ("user","group") and cid:
                owner=("groupId" if typ=="group" else "userId",int(cid)); break
    if not owner or owner[1]<=0:
        note("No verified creator metadata returned for the private test universe. Upload not attempted.")
        return
    field,creator_id=owner
    meta = {"assetType":"Model","displayName":"Blank Wilds - Mesh Bank "+FAMILY,"description":"Calibrated source model exteriors for "+FAMILY,"creationContext":{"creator":{field:str(creator_id)}}}
    boundary = "BW"+uuid.uuid4().hex
    content = (f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\nContent-Type: application/json\r\n\r\n'+json.dumps(meta)+f'\r\n--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="mesh_lab.glb"\r\nContent-Type: model/gltf-binary\r\n\r\n').encode()+(pathlib.Path("assets/mesh-bank")/FAMILY/"bank.glb").read_bytes()+f"\r\n--{boundary}--\r\n".encode()
    request = urllib.request.Request(root+"/assets/v1/assets", data=content, method="POST", headers={"x-api-key":key,"Content-Type":f"multipart/form-data; boundary={boundary}"})
    with urllib.request.urlopen(request, timeout=60) as res:
        op = json.load(res)
    path = op["path"]
    if not path.startswith("operations/"):
        raise RuntimeError("Unexpected operation path")
    pathlib.Path("mesh-bank-"+FAMILY+".json").write_text(json.dumps({"operation":path}))
    note("Mesh asset operation: "+path)
    for _ in range(30):
        result = get(root+"/assets/v1/"+path, True)
        if result.get("done"):
            obj = result.get("response") or {}
            asset = int(obj.get("assetId") or 0)
            if asset <= 0 or obj.get("assetType","Model") != "Model":
                err = result.get("error", {})
                raise RuntimeError("Asset operation did not return Model ID: "+str(err.get("message","unknown"))[:240])
            MODULE.write_text(f"-- Imported original Blank Wilds mesh pilot.\nreturn {asset}\n")
            moderation=obj.get("moderationResult",{}).get("moderationState","unknown")
            pathlib.Path("mesh-bank-"+FAMILY+".json").write_text(json.dumps({"assetId":asset,"moderation":moderation,"operation":path}))
            note(f"MESH_BANK_ID {FAMILY} {asset}; moderation {moderation}")
            return
        time.sleep(3)
    raise RuntimeError("Asset operation pending; recover ID from operation log")
try:
    main()
except urllib.error.HTTPError as e:
    note(f"Mesh import not confirmed: Roblox HTTP {e.code}. Original art remains enabled.")
except Exception as e:
    note(f"Mesh import not confirmed: {type(e).__name__}: {str(e)[:240]}. Original art remains enabled.")


