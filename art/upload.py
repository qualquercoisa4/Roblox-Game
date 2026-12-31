import json, pathlib, time, os, uuid, urllib.request, urllib.error, re
if os.environ["GITHUB_REF"]!="refs/heads/zavolution": raise SystemExit("Wrong branch")
key=os.environ['ROBLOX_API_KEY']
def api(path,data=None,mime=None):
    headers={'x-api-key':key}
    if mime: headers["Content-Type"]=mime
    req=urllib.request.Request("https://apis.roblox.com/"+path,data=data,headers=headers)
    with urllib.request.urlopen(req,timeout=60) as r: return json.load(r)
info=api("cloud/v2/universes/10328429479")
if info.get('user')!='users/1617762273': raise SystemExit("Unexpected creator")
ops={}
for name in (["fauna"] if os.environ.get("FAUNA")=="1" else ["reef"] if os.environ.get("REEF")=="1" else "fire galaxy pelagos cell halo star dust sun brine".split()):
    meta={"assetType":"Image","displayName":"Zavolution "+name.title(),"description":"Zavolution original cinematic texture","creationContext":{"creator":{"userId":"1617762273"}}}
    boundary=uuid.uuid4().hex
    data=(f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\n\r\n'+json.dumps(meta)+f'\r\n--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="{name}.png"\r\nContent-Type: image/png\r\n\r\n').encode()+pathlib.Path(name+'.png').read_bytes()+f'\r\n--{boundary}--\r\n'.encode()
    try:
        op=api('assets/v1/assets',data,"multipart/form-data; boundary="+boundary)
        path=op["path"]
        if not re.fullmatch('operations/[a-zA-Z0-9_-]+',path):raise ValueError('Invalid operation')
        ops[name]=path
        print(name,path,flush=True)
    except urllib.error.HTTPError as e:
        print(name,'upload failed',e.code,flush=True)
        if e.code in (403,401):break
    time.sleep(1)
for _ in range(22):
    if not ops: break
    time.sleep(2)
    for name,path in list(ops.items()):
        result=api('assets/v1/'+path)
        if result.get('done'):
            a=result.get('response',{})
            print('TEXTURE', name,a.get('assetType'),a.get('assetId'),a.get('moderationResult',{}).get('moderationState'),flush=True)
            del ops[name]
if ops: raise SystemExit("Waiting for Roblox processing")
