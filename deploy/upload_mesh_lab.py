"""One-time import of the original Blank Wilds mesh pilot into its private LAB creator.
No credentials are written or printed. Never retries asset creation after an ambiguous write.
"""
import json, os, pathlib, time, urllib.request, urllib.error, uuid
MODULE = pathlib.Path("src/lab/MeshLabAsset.luau")
PLACE, UNIVERSE = 134721982178757, 10789159483

def note(s):
    print(s, flush=True)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as f:
            f.write(s+"\n")

def main():
    if os.environ.get("GITHUB_REF") != "refs/heads/weapons-lab":
        raise RuntimeError("Wrong branch")
    if int(MODULE.read_text().strip().split()[-1]) > 0:
        return
    event = json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    if "[mesh-pilot-upload]" not in (event.get("head_commit") or {}).get("message",""):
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
        raise RuntimeError("LAB privacy not confirmed")
    game = next(i for i in get(f"https://games.roblox.com/v1/games?universeIds={UNIVERSE}")["data"] if int(i["id"]) == UNIVERSE)
    creator = game["creator"]
    field = "groupId" if creator["type"].lower() == "group" else "userId"
    meta = {"assetType":"Model","displayName":"Blank Wilds - LAB Mesh Pilot","description":"Original rigid boar joints and forest tree mesh comparison","creationContext":{"creator":{field:str(creator["id"])}}}
    boundary = "BW"+uuid.uuid4().hex
    content = (f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\nContent-Type: application/json\r\n\r\n'+json.dumps(meta)+f'\r\n--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="mesh_lab.glb"\r\nContent-Type: model/gltf-binary\r\n\r\n').encode()+pathlib.Path("assets/mesh-lab/mesh_lab.glb").read_bytes()+f"\r\n--{boundary}--\r\n".encode()
    request = urllib.request.Request(root+"/assets/v1/assets", data=content, method="POST", headers={"x-api-key":key,"Content-Type":f"multipart/form-data; boundary={boundary}"})
    with urllib.request.urlopen(request, timeout=60) as res:
        op = json.load(res)
    path = op["path"]
    if not path.startswith("operations/"):
        raise RuntimeError("Unexpected operation path")
    pathlib.Path("mesh-lab-asset.json").write_text(json.dumps({"operation":path}))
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
            pathlib.Path("mesh-lab-asset.json").write_text(json.dumps({"assetId":asset,"moderation":moderation,"operation":path}))
            note(f"Mesh pilot asset ID {asset}; moderation {moderation}")
            return
        time.sleep(3)
    raise RuntimeError("Asset operation pending; recover ID from operation log")
try:
    main()
except urllib.error.HTTPError as e:
    note(f"Mesh import not confirmed: Roblox HTTP {e.code}. LAB will expose EditableMesh fallback if permitted.")
except Exception as e:
    note(f"Mesh import not confirmed: {type(e).__name__}: {str(e)[:240]}. LAB will expose EditableMesh fallback if permitted.")
