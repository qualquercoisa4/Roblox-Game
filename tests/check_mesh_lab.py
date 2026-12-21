import collections,json,math,pathlib,struct
root=pathlib.Path(".")
m=json.loads((root/"src/lab/MeshLabData.luau").read_text().split("[==[",1)[1].split("]==]",1)[0])
groups=list(m.values())
assert len(m)==15 and len([d for d in groups if not d["native"]])==9
assert m["BWTrunk"]["native"]=="Wood"
leaves=[d for n,d in m.items() if n.startswith("BWLeaf")]
assert len(leaves)==5 and all(d["native"]=="LeafyGrass" for d in leaves)
assert len({tuple(d["color"]) for d in leaves})==5
for name,d in m.items():
    assert min(d["size"])>0.04,name
    assert len(d["faces"])==len(d["colors"])==d["triangles"]
    assert len({tuple(sorted(f)) for f in d["faces"]})==d["triangles"], name
    assert all(len(set(f))==3 for f in d["faces"]),name
def exterior(items):
    # Merge material patches by exact vertex coordinates before checking
    # topology. Shared boundary vertices are legal; duplicate surfaces are not.
    edges=collections.Counter(); faces=set()
    for d in items:
        v=list(map(tuple,d["verts"]))
        for f in d["faces"]:
            points=tuple(v[i] for i in f); key=tuple(sorted(points))
            assert key not in faces,"Coincident triangle"
            faces.add(key)
            for i in range(3): edges[tuple(sorted((points[i],points[(i+1)%3])))]+=1
    assert all(count==2 for count in edges.values()),"Exterior not closed"
for n,d in m.items():
    if not n.startswith("BWLeaf"): exterior([d])
exterior(leaves)
# The centered GLB nodes deliberately span all three axes, enough to
# solve importer orientation even when its rotation is baked into vertices.
glb=(root/"assets/mesh-lab/mesh_lab.glb").read_bytes()
length=struct.unpack_from("<I",glb,12)[0]; doc=json.loads(glb[20:20+length])
nodes={p["name"]:p for p in doc["nodes"]}
assert set(nodes)==set(m)
for n,d in m.items():
    assert nodes[n].get("translation",[0,0,0])==d["upload"],n
    assert len(doc["meshes"][nodes[n]["mesh"]]["primitives"])==1,n
    # Assert each upload geometry's AABB matches the source centered shape.
    p=doc["meshes"][nodes[n]["mesh"]]["primitives"][0]; acc=doc["accessors"][p["attributes"]["POSITION"]]
    assert all(abs(a+b)<.002 for a,b in zip(acc["min"],acc["max"])),n
    assert all(abs(b-a-size)<.002 for a,b,size in zip(acc["min"],acc["max"],d["size"])),n
print("15 centered calibrated GLB meshes; 9 closed boar shells and closed native-material tree; no duplicate triangles; per-node bounds match")
# Project near-parallel triangles onto their most stable plane. Reject
# overlapping projected areas when all points are within 0.012 studs.
# Shared edges have zero area and are legitimate. Check both normal signs.
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def cross(a,b): return tuple(a[(i+1)%3]*b[(i+2)%3]-a[(i+2)%3]*b[(i+1)%3] for i in range(3))
def cross2(a,b): return a[0]*b[1]-a[1]*b[0]
def signed(poly): return sum(cross2(poly[i],poly[(i+1)%len(poly)]) for i in range(len(poly)))
def intersect(poly,clip):
    poly=list(poly); clip=list(clip)
    if signed(clip)<0: clip.reverse()
    for a,b in zip(clip,clip[1:]+clip[:1]):
        if not poly: return 0
        prev=poly[-1]; delta=sub(b,a); pd=cross2(delta,sub(prev,a)); out=[]
        for c in poly:
            cd=cross2(delta,sub(c,a))
            if (cd>=-1e-10)!=(pd>=-1e-10):
                t=pd/(pd-cd); out.append(tuple(x+(y-x)*t for x,y in zip(prev,c)))
            if cd>=-1e-10: out.append(c)
            prev,pd=c,cd
        poly=out
    return abs(signed(poly))*.5 if len(poly)>=3 else 0
def check_near(items):
    tris=[]
    for name,d in items:
        r=d["rest"]
        v=[tuple(sum(r[j][k]*p[k] for k in range(3))+r[j][3] for j in range(3)) for p in d["verts"]]
        for f in d["faces"]:
            t=tuple(v[i] for i in f); normal=cross(sub(t[1],t[0]),sub(t[2],t[0]))
            length=math.sqrt(dot(normal,normal))
            if length<1e-12: continue
            normal=tuple(x/length for x in normal)
            lo=tuple(min(p[k] for p in t) for k in range(3)); hi=tuple(max(p[k] for p in t) for k in range(3))
            tris.append((lo,hi,normal,t,name))
    tris.sort(key=lambda q:q[0][0])
    for i,(lo,hi,n,t,name) in enumerate(tris):
        ax=max(range(3),key=lambda k:abs(n[k])); axes=[k for k in range(3) if k!=ax]
        p=[tuple(x[k] for k in axes) for x in t]
        for j in range(i+1,len(tris)):
            l,h,n2,t2,name2=tris[j]
            if l[0]>hi[0]+.012: break
            if any(l[k]>hi[k]+.012 or h[k]<lo[k]-.012 for k in (1,2)): continue
            if abs(dot(n,n2))<=.99998: continue
            if max(abs(dot(sub(x,t[0]),n)) for x in t2)>.012: continue
            q=[tuple(x[k] for k in axes) for x in t2]
            assert intersect(p,q)<=.0001, f"Near-coplanar overlapping faces: {name}/{name2}"
check_near([(k,d) for k,d in m.items() if not d["native"]])
check_near([(k,d) for k,d in m.items() if d["native"]])
print("Rest-pose surface audit: no overlapping parallel triangles within 0.012 studs above projected area tolerance")
