"""Read moderation states of the images referenced by the client, without uploading."""
import json, pathlib, re, os, urllib.request, urllib.error
if os.environ["GITHUB_REF"] != "refs/heads/zavolution":
    raise SystemExit("Wrong branch")
source = pathlib.Path("src/client/Optics.lua").read_text()
for name, asset in re.findall(r'(\w+) = "rbxassetid://(\d+)"', source):
    req = urllib.request.Request("https://apis.roblox.com/assets/v1/assets/"+asset,
        headers={"x-api-key": os.environ["ROBLOX_API_KEY"]})
    try:
        with urllib.request.urlopen(req, timeout=20) as res:
            data=json.load(res)
        print("TEXTURE",name,asset,data.get("moderationResult",{}).get("moderationState","unknown"))
    except urllib.error.HTTPError as exc:
        print("TEXTURE",name,asset,"HTTP",exc.code)
