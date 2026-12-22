"""Reject unusable vegetation candidates before private publication."""
import collections,json,pathlib,struct,subprocess,sys
root=pathlib.Path("assets/mesh-bank/vegetation")
d=json.loads((root/"audit-manifest.json").read_text())
expected={"jungleCrown1","jungleCrown2","jungleCrown3","jungleFern","jungleShrub",
          "cactus16","cactus8","berryCrown1","berryCrown2","berryCrown3"}
assert not d["rejected"]
assert set(d["variants"])==expected
assert len(d["meshes"])==10
for name,m in d["meshes"].items():
    assert 0<m["triangles"]==len(m["faces"])<=400, name
    edges=collections.Counter((f[i],f[(i+1)%3]) for f in m["faces"] for i in range(3))
    assert all(n==edges[b,a]==1 for (a,b),n in edges.items()),name
    vol=0
    for f in m["faces"]:
        a,b,c=(m["verts"][i] for i in f)
        vol+=sum(a[i]*(b[(i+1)%3]*c[(i+2)%3]-b[(i+2)%3]*c[(i+1)%3]) for i in range(3))/6
    assert vol>0, name
for path in (root/"bank.glb",root/"comparison.glb"):
    b=path.read_bytes()
    magic,version,length=struct.unpack_from("<4sII",b)
    assert magic==b"glTF" and version==2 and length==len(b)
    jsonlen,kind=struct.unpack_from("<I4s",b,12)
    assert kind==b"JSON"
    gltf=json.loads(b[20:20+jsonlen])
    assert len(gltf["meshes"])==(10 if path.name=="bank.glb" else 20)
subprocess.run([sys.executable,"tests/check_mesh_bank.py",str(root/"audit-manifest.json")],check=True)
print("Vegetation bank: 10 closed outward-wound meshes, triangle budgets and 20-part comparison validated.")
