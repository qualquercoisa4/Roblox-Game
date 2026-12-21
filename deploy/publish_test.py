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

# This function runs only for the explicitly marked private test commit.
def upload_shortcut_atlas():
    import time, uuid
    module=pathlib.Path("src/shared/ShortcutAtlas.luau")
    if int(module.read_text().strip().split()[-1])>0: return
    event=json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    if "[upload-shortcut-atlas]" not in (event.get("head_commit") or {}).get("message",""): return
    try:
        info=privacy()
        owner=info.get("group") or info.get("user")
        if not owner: raise RuntimeError("Private universe owner missing")
        field="groupId" if info.get("group") else "userId"
        creator_id=str(owner).rstrip("/").split("/")[-1]
        if not creator_id.isdecimal(): raise RuntimeError("Unexpected owner resource")
        metadata={"assetType":"Image","displayName":"Blank Wilds - Menu Icon Atlas","description":"Original Blank Wilds transparent interface sprites","creationContext":{"creator":{field:creator_id}}}
        boundary="Wilds"+uuid.uuid4().hex
        parts=(f"--{boundary}\r\nContent-Disposition: form-data; name=\"request\"\r\nContent-Type: application/json\r\n\r\n"+json.dumps(metadata)+f"\r\n--{boundary}\r\nContent-Disposition: form-data; name=\"fileContent\"; filename=\"shortcut-atlas.png\"\r\nContent-Type: image/png\r\n\r\n").encode()+pathlib.Path("assets/shortcut-atlas.png").read_bytes()+f"\r\n--{boundary}--\r\n".encode()
        req=urllib.request.Request("https://apis.roblox.com/assets/v1/assets",data=parts,headers={"x-api-key":KEY,"Content-Type":f"multipart/form-data; boundary={boundary}"},method="POST")
        with urllib.request.urlopen(req,timeout=30) as res: op=json.load(res)
        path=op["path"]
        if not path.startswith("operations/"): raise RuntimeError("Unexpected operation path")
        for _ in range(20):
            result=api("/assets/v1/"+path)
            if result.get("done"):
                obj=result.get("response") or {}
                if not obj.get("assetId"): raise RuntimeError("Asset operation did not return an ID")
                asset=int(obj["assetId"])
                if obj.get("assetType")!="Image" or asset<=0: raise RuntimeError("Invalid uploaded asset")
                module.write_text(f"-- Approved transparent shortcut sprite atlas.\nreturn {asset}\n")
                summary(f"Shortcut atlas uploaded; asset ID {asset}; moderation {obj.get('moderationResult',{}).get('moderationState','unknown')}")
                return
            time.sleep(2)
        raise RuntimeError("Asset upload operation is pending")
    except Exception as ex:
        summary(f"Shortcut atlas upload not confirmed ({type(ex).__name__}: {ex}); using bundled 2D sprite fallback")

def upload_world_menu_atlas():
    import time, uuid
    module=pathlib.Path("src/shared/WorldMenuAtlas.luau")
    if int(module.read_text().strip().split()[-1])>0: return
    event=json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    if "[upload-world-menu-atlas]" not in (event.get("head_commit") or {}).get("message",""): return
    try:
        info=privacy()
        owner=info.get("group") or info.get("user")
        if not owner: raise RuntimeError("Private universe owner missing")
        field="groupId" if info.get("group") else "userId"
        creator_id=str(owner).rstrip("/").split("/")[-1]
        if not creator_id.isdecimal(): raise RuntimeError("Unexpected owner resource")
        metadata={"assetType":"Image","displayName":"Blank Wilds - World Selection Art","description":"Original Blank Wilds world selection illustrations","creationContext":{"creator":{field:creator_id}}}
        boundary="Wilds"+uuid.uuid4().hex
        parts=(f"--{boundary}\r\nContent-Disposition: form-data; name=\"request\"\r\nContent-Type: application/json\r\n\r\n"+json.dumps(metadata)+f"\r\n--{boundary}\r\nContent-Disposition: form-data; name=\"fileContent\"; filename=\"world-menu-atlas.png\"\r\nContent-Type: image/png\r\n\r\n").encode()+pathlib.Path("assets/world-menu-atlas.png").read_bytes()+f"\r\n--{boundary}--\r\n".encode()
        req=urllib.request.Request("https://apis.roblox.com/assets/v1/assets",data=parts,headers={"x-api-key":KEY,"Content-Type":f"multipart/form-data; boundary={boundary}"},method="POST")
        with urllib.request.urlopen(req,timeout=30) as res: op=json.load(res)
        path=op["path"]
        if not path.startswith("operations/"): raise RuntimeError("Unexpected operation path")
        for _ in range(20):
            result=api("/assets/v1/"+path)
            if result.get("done"):
                obj=result.get("response") or {}
                if not obj.get("assetId"): raise RuntimeError("Asset operation did not return an ID")
                asset=int(obj["assetId"])
                if obj.get("assetType")!="Image" or asset<=0: raise RuntimeError("Invalid uploaded asset")
                module.write_text(f"-- Original transparent world selection illustrations.\nreturn {asset}\n")
                summary(f"World menu atlas uploaded; asset ID {asset}; moderation {obj.get('moderationResult',{}).get('moderationState','unknown')}")
                return
            time.sleep(2)
        raise RuntimeError("Asset upload operation is pending")
    except Exception as ex:
        summary(f"World menu atlas upload not confirmed ({type(ex).__name__}: {ex}); using existing shortcut image fallback")

def upload_vegetation_review():
    """Upload approved-for-review candidate files, not activate their runtime IDs."""
    import time, uuid
    if not os.environ.get("GITHUB_EVENT_PATH"): return
    event=json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    if "[upload-vegetation-review]" not in (event.get("head_commit") or {}).get("message",""): return
    if os.environ.get("GITHUB_RUN_ATTEMPT","1")!="1":
        summary("Vegetation import skipped on rerun; recover the original operation IDs."); return
    info=privacy()
    owner=info.get("group") or info.get("user")
    if not owner:
        summary("Vegetation import skipped: Devlog creator resource not confirmed."); return
    field="groupId" if info.get("group") else "userId"
    creator_id=str(owner).rstrip("/").split("/")[-1]
    if not creator_id.isdecimal():
        summary("Vegetation import skipped: unrecognized Devlog creator resource."); return
    root=pathlib.Path("assets/mesh-bank/vegetation")
    for filename,label in (("bank.glb","Calibrated Vegetation Review"),("comparison.glb","Vegetation Comparison")):
        try:
            metadata={"assetType":"Model","displayName":"Blank Wilds - "+label,
                      "description":"Original Blank Wilds geometry for private visual review; not an approved gameplay asset",
                      "creationContext":{"creator":{field:creator_id}}}
            boundary="Wilds"+uuid.uuid4().hex
            parts=(f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\nContent-Type: application/json\r\n\r\n'+json.dumps(metadata)+f'\r\n--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="{filename}"\r\nContent-Type: model/gltf-binary\r\n\r\n').encode()+(root/filename).read_bytes()+f"\r\n--{boundary}--\r\n".encode()
            req=urllib.request.Request("https://apis.roblox.com/assets/v1/assets",data=parts,headers={"x-api-key":KEY,"Content-Type":f"multipart/form-data; boundary={boundary}"},method="POST")
            with urllib.request.urlopen(req,timeout=30) as res: op=json.load(res)
            path=op["path"]
            if not path.startswith("operations/"): raise RuntimeError("Unexpected operation path")
            summary(f"Vegetation {filename} operation: {path}")
            for _ in range(25):
                result=api("/assets/v1/"+path)
                if result.get("done"):
                    obj=result.get("response") or {}
                    asset=int(obj.get("assetId") or 0)
                    if asset<=0 or obj.get("assetType","Model")!="Model": raise RuntimeError("No model ID returned")
                    summary(f"Vegetation {filename} asset ID {asset}; moderation {obj.get('moderationResult',{}).get('moderationState','unknown')}")
                    break
                time.sleep(2)
            else: summary(f"Vegetation {filename} pending; recover operation ID without re-upload.")
        except Exception as ex:
            summary(f"Vegetation {filename} import not confirmed: {type(ex).__name__}; no retry or runtime activation.")

def upload_king_cosmetic_review(compact=False):
    """Import audited candidates under the private creator, never publish a place."""
    import gzip, tempfile, time, uuid
    if os.environ.get("GITHUB_RUN_ATTEMPT","1")!="1":
        summary("King cosmetic review import skipped on rerun; recover original operation IDs.")
        return
    info=privacy(); owner=info.get("group") or info.get("user")
    field="groupId" if info.get("group") else "userId"
    creator=str(owner).rstrip("/").split("/")[-1]
    if not creator.isdecimal(): raise RuntimeError("Dev creator missing")
    for name in ("spectral","celestial"):
        root=pathlib.Path("assets/mesh-bank/king-cosmetics")/name
        with tempfile.TemporaryDirectory() as temp:
            manifest=pathlib.Path(temp)/"manifest.json"
            manifest.write_bytes(gzip.decompress((root/("compact-audit.json.gz" if compact else "audit-manifest.json.gz")).read_bytes()))
            subprocess.run(["python3","tests/check_mesh_bank.py",str(manifest)],check=True)
        metadata={"assetType":"Model","displayName":"Blank Wilds - Forest King "+name+(" compact review" if compact else " review"),
                  "description":"Private Dev cosmetic geometry review, not enabled in gameplay",
                  "creationContext":{"creator":{field:creator}}}
        upload_model(metadata,root/("compact.glb" if compact else "bank.glb"),"King cosmetic "+name)

def upload_model(metadata,file,label):
    import time, uuid
    boundary="Wilds"+uuid.uuid4().hex
    parts=(f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\nContent-Type: application/json\r\n\r\n'+json.dumps(metadata)+f'\r\n--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="bank.glb"\r\nContent-Type: model/gltf-binary\r\n\r\n').encode()+file.read_bytes()+f"\r\n--{boundary}--\r\n".encode()
    req=urllib.request.Request("https://apis.roblox.com/assets/v1/assets",data=parts,headers={"x-api-key":KEY,"Content-Type":f"multipart/form-data; boundary={boundary}"},method="POST")
    with urllib.request.urlopen(req,timeout=30) as res: op=json.load(res)
    path=op["path"]
    if not path.startswith("operations/"): raise RuntimeError("Unexpected operation path")
    summary(f"{label}: {path}")
    for _ in range(25):
        result=api("/assets/v1/"+path)
        if result.get("done"):
            obj=result.get("response") or {}; asset=int(obj.get("assetId") or 0)
            if asset<=0 or obj.get("assetType","Model")!="Model":
                summary(label+" import failed: "+json.dumps(result)); break
            summary(f"{label}: asset ID {asset}; moderation {obj.get('moderationResult',{}).get('moderationState','unknown')}")
            break
        time.sleep(2)
    else: summary(f"{label}: pending; recover operation without reupload.")
# Run mesh audit before any Roblox write, including on commits without upload marker.
subprocess.run(["python3","tests/check_vegetation_bank.py"],check=True)
# Audit the compact cosmetic banks used by gameplay before a Dev publication.
import gzip, tempfile
for skin in ("spectral","celestial"):
    with tempfile.TemporaryDirectory() as temp:
        manifest=pathlib.Path(temp)/"manifest.json"
        source=pathlib.Path("assets/mesh-bank/king-cosmetics")/skin/"compact-audit.json.gz"
        manifest.write_bytes(gzip.decompress(source.read_bytes()))
        subprocess.run(["python3","tests/check_mesh_bank.py",str(manifest)],check=True)
# Capture-only run, after the normal Luau regressions. No Roblox calls or writes.
if os.environ.get("GITHUB_EVENT_PATH"):
    event=json.loads(pathlib.Path(os.environ["GITHUB_EVENT_PATH"]).read_text())
    if "[import-construction]" in (event.get("head_commit") or {}).get("message",""):
        subprocess.run(["python3","tests/check_construction_bank.py"],check=True)
        if os.environ.get("GITHUB_RUN_ATTEMPT","1")!="1":
            raise SystemExit("Recover original operation instead of repeating import")
        info=privacy()
        field="groupId" if info.get("group") else "userId"
        owner=str(info.get("group") or info.get("user")).split("/")[-1]
        if not owner.isdecimal(): raise RuntimeError("Missing private creator")
        metadata={"assetType":"Model","displayName":"Blank Wilds - Construction 01",
                  "description":"Private Dev construction geometry",
                  "creationContext":{"creator":{field:owner}}}
        upload_model(metadata,pathlib.Path("assets/mesh-bank/construction/construction01/bank.glb"),"Construction")
        raise SystemExit(0)
    if "[recover-king-review]" in (event.get("head_commit") or {}).get("message",""):
        privacy()
        result=api("/assets/v1/operations/fab0d33c-1d62-4ba6-a274-f2f0431fcf4a")
        summary("King cosmetic spectral operation recovery: "+json.dumps(result))
        raise SystemExit(0)
    if "[upload-king-compact]" in (event.get("head_commit") or {}).get("message",""):
        upload_king_cosmetic_review(compact=True)
        raise SystemExit(0)
    if "[upload-king-review]" in (event.get("head_commit") or {}).get("message",""):
        upload_king_cosmetic_review()
        raise SystemExit(0)
    if "[stage-construction]" in (event.get("head_commit") or {}).get("message",""):
        # Reproducible offline review artifacts; no Roblox upload or place publication.
        subprocess.run(["/tmp/lune-bin/lune","run","deploy/capture_construction_catalog.luau"],check=True)
        subprocess.run(["python3","-m","pip","install","--quiet","numpy","Pillow","shapely>=2.1"],check=True)
        subprocess.run(["python3","deploy/export_construction_boxes.py","mesh-capture/construction.json","mesh-capture/construction-banks"],check=True)
        build("world.project.json","Survival.rbxl")
        build("default.project.json","Lobby.rbxl")
        summary("Construction candidate generation and builds complete; no place published.")
        raise SystemExit(0)
    if "[capture-construction]" in (event.get("head_commit") or {}).get("message",""):
        import gzip,base64
        subprocess.run(["/tmp/lune-bin/lune","run","deploy/capture_construction_catalog.luau"],check=True)
        raw=pathlib.Path("mesh-capture/construction.json").read_bytes()
        encoded=base64.b64encode(gzip.compress(raw)).decode()
        for i in range(0,len(encoded),12000):
            print("BW_CAPTURE_PART",i//12000,encoded[i:i+12000],flush=True)
        print("BW_CAPTURE_END",len(encoded),flush=True)
        raise SystemExit(0)
world=provision()
upload_vegetation_review()
upload_shortcut_atlas()
upload_world_menu_atlas()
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


