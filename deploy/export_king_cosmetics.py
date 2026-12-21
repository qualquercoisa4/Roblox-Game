"""Bake captured Forest King cosmetic geometry per rigid joint and native material.
Run each skin separately with BW_ONLY=skin_atelier2_12_5 (or 12_6) BW_JITTER=17:
  blender -b -P deploy/export_king_cosmetics.py -- OUTPUT mesh-capture/construction.json
Then run tests/check_mesh_bank.py OUTPUT/manifest.json before import.
The cherry blossom variant is rejected by the near-coplanar audit; do not import it.
"""
import os, json, sys, pathlib, collections, math
root=pathlib.Path(__file__).parent
# Reuse the proven geometry and calibrated GLB exporter implementation.
source=(root/"export_mesh_bank.py").read_text()
prefix=source[:source.index("def make_boar(")]
exec(prefix,globals())
out=pathlib.Path(sys.argv[sys.argv.index("--")+1]).resolve()
catalog=json.loads(pathlib.Path(sys.argv[sys.argv.index("--")+2]).read_text())["models"]
family="kingcosmetics"
def matcol(t):
    c=tuple(t["color"]); material=t["material"]
    palettes={"Wood":[(101,75,49),(91,68,45),(132,114,83),(65,47,34),(197,161,108),(194,161,118),(219,189,131)],"LeafyGrass":[(54,94,49),(76,119,62),(39,72,42),(146,213,160),(220,240,163),(241,239,186)]}
    
    return c,material
def group_name(model,path):
    p=path.split("/")[2:]
    if model.startswith("skin_"):
        if "JawHinge" in p: return "JawHinge"
        if "Crown" in p: return "Crown"
        for x in reversed(p):
            if x in {a+b for a in ("Shoulder","Elbow","Wrist") for b in ("Left","Right")}: return x
        return "Torso"
    if model=="ancestralTree":
        if "Crown" in p: return "Crown"
        if "Roots" in p: return "Roots"
        if "Trunk" in p: return "Trunk"
        return "ForestHeart"
    if model=="sacredTree": return p[0] if p else "Root"
    return "/".join(p) or "Root"
def add_triangle(g,t,colors):
    f=[]
    for p in t["vertices"]:
        k=tuple(round(v,5) for v in p)
        if k not in g.lookup: g.lookup[k]=len(g.verts); g.verts.append(k)
        f.append(g.lookup[k])
    if len(set(f))==3:
        c,mat=matcol(t); g.faces.append(tuple(f)); g.cols.append(c); colors[c]=mat
def add_closed_shells(g,ts,colors):
    # FacetedGeometry emits each closed ellipsoid/loft contiguously.
    # Detect closed boundaries, preserving separate solids for real unions.
    count=collections.Counter(); start=len(g.faces)
    for t in ts:
        prev=len(g.faces); add_triangle(g,t,colors)
        if len(g.faces)==prev: continue
        f=g.faces[-1]
        for j in range(3): count[tuple(sorted((f[j],f[(j+1)%3])))]+=1
        if len(count)>3 and all(n==2 for n in count.values()):
            g.solids.append((start,len(g.faces))); start=len(g.faces);count.clear()
    if start!=len(g.faces): raise RuntimeError("Open or damaged source shell: "+g.name)
def pose_from(data):
    x,y,z,*r=data
    return Matrix(((r[0],r[1],r[2],x),(r[3],r[4],r[5],y),(r[6],r[7],r[8],z),(0,0,0,1)))
def primitive(g,p,colors):
    c,mat=matcol(p); colors[c]=mat; col=tuple(x/255 for x in c)
    pose=pose_from(p["cf"]); size=p["size"]
    if p["class"]=="WedgePart":
        g.box(size,pose,col,True)
    elif p["class"]=="Part" and p["shape"]=="Block":
        g.box(size,pose,col)
    elif p["class"]=="Part" and p["shape"]=="Ball":
        # Match the original bounds; use 12x6 tessellation, no internal faces.
        start=len(g.faces)
        n,rings=12,6
        def v(j,i):
            lat=-pi/2+pi*j/rings; a=2*pi*i/n
            return pose@V((cos(lat)*cos(a)*size[0]/2,sin(lat)*size[1]/2,cos(lat)*sin(a)*size[2]/2))
        cen=pose.translation
        for j in range(rings):
            for i in range(n):
                a,b,c0,d=v(j,i),v(j,i+1),v(j+1,i),v(j+1,i+1)
                if j>0:g.face((a,b,c0),col,cen)
                if j<rings-1:g.face((b,d,c0),col,cen)
        g.solids.append((start,len(g.faces)))
    elif p["class"]=="Part" and p["shape"]=="Cylinder":
        n=16; x,y,z=(s/2 for s in size)
        vs=[(a*x,y*cos(2*pi*j/n),z*sin(2*pi*j/n)) for a in (-1,1) for j in range(n)]
        fs=[tuple(range(n)),tuple(range(n,2*n))]+[(j,(j+1)%n,(j+1)%n+n,j+n) for j in range(n)]
        g.poly(vs,fs,col,pose)
    else: raise RuntimeError("Unsupported primitive "+p["class"]+"/"+p["shape"])
def assemble(model):
    data=catalog[model]; grouped={}; colors={}
    if model=="build_anvil":
        # Source foot sits 0.01 stud above the wooden base (near-coplanar).
        # Extend its hidden underside by 0.012 to close the seam without
        # changing the visible upper face or collision geometry.
        for p in data["parts"]:
            if p["name"]=="Foot": p["cf"][1]-=.006; p["size"][1]+=.012
    def get(k): return grouped.setdefault(k,Group(k))
    tri=collections.defaultdict(list)
    for t in data["triangles"]:
        if t["transparency"]>=.95: continue
        tri[(group_name(model,t["group"]),t["group"])].append(t)
    for (g,path),ts in tri.items(): add_closed_shells(get(g),ts,colors)
    for p in data["parts"]:
        if p["transparency"]>=.95: continue
        # Preserve original animated/emissive attachments and other dynamic elements.
        if model=="ancestralTree" and group_name(model,p["group"])=="ForestHeart": continue
        if p["children"]>0 or p["transparency"]!=0: continue
        region=group_name(model,p["group"])
        if model=="sacredTree" and (region in ("SacredHalo","Root") or region.startswith("SacredCrown")): continue
        primitive(get(region),p,colors)
    return grouped,colors
models=sorted(k for k in catalog if k.startswith("skin_") and (not os.environ.get("BW_ONLY") or k==os.environ["BW_ONLY"]))
if os.environ.get("BW_ONLY") in ("build_anvil","build_campfire"):
    models=[os.environ["BW_ONLY"]]; family="construction_special"
variants={}; material_lookup={}
for m in models:
    try:
        gs,colors=assemble(m); variants[m]=list(gs.values()); material_lookup.update(colors)
    except Exception as e: print("ASSEMBLY REJECT",m,e,flush=True)
all_groups=[g for gg in variants.values() for g in gg]
all_colors=sorted({c for g in all_groups for c in g.cols})
color_index={c:i for i,c in enumerate(all_colors)}
boolean_mats=[]
for c in all_colors:
    mat=bpy.data.materials.new("cut_"+str(c)); mat.diffuse_color=(*[x/255 for x in c],1); boolean_mats.append(mat)
# proven boolean engine with deterministic tiny perturbation for groups of
# original overlapping wedges (coplanar leaf faces only).
piece_src=source[source.index("def mesh_for_solid("):source.index("def native_split(")]
piece_src=piece_src.replace('g.name=="BWCanopy"','("Crown" in g.name or g.name=="SacredRoots")')
piece_src=piece_src.replace("rng.uniform(-.085,.085)","rng.uniform(-.024,.024)").replace("rng.uniform(-.4,.4)","rng.uniform(-.18,.18)").replace("*1.012","*1.003")
# Repair source orientation before exact Boolean. Keep numerical tolerance.
piece_src=piece_src.replace("mesh.update()\n    obj=",'''mesh.update()
    bm=bmesh.new(); bm.from_mesh(mesh); bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces)); bm.to_mesh(mesh); bm.free()
    obj=''')
piece_src=piece_src.replace('family=="tree"','True')
exec(piece_src,globals())
groups=[]; native_groups=[]; variant_map={}; rejected={}
for key,gg in variants.items():
    try:
        baked=[unionize(g) if len(g.solids)>1 else g for g in gg]
        # Split an exterior only after the union, by native color/material.
        # This leaves no duplicated internal walls between material patches.
        region_map={}
        pieces=[]
        for g in baked:
            # Optional compact bank: combine same-material colors using the
            # embedded palette. Keep rigid joints separate and audit geometry.
            compact=os.environ.get("BW_COMPACT")=="1"
            labels=sorted(set(material_lookup[c] if compact else c for c in g.cols))
            for i,label in enumerate(labels,1):
                selected=[(f,c) for f,c in zip(g.faces,g.cols) if (material_lookup[c] if compact else c)==label]
                select=[f for f,c in selected]
                old=sorted({j for f in select for j in f}); idx={j:k for k,j in enumerate(old)}
                p=Group(g.name+"_"+str(i),g.rest)
                p.verts=[g.verts[j] for j in old]; p.faces=[tuple(idx[j] for j in f) for f in select]; p.cols=[c for f,c in selected]
                p.surface=label if compact else material_lookup[label]
                p.native=p.surface if len(set(p.cols))==1 else None
                p.color=p.cols[0] if p.native else None
                # One tiny material patch can have a near-zero axis. Avoid
                # importer clamping by rejecting the batch instead of guessing.
                if min(p.bounds()[1])<.01: raise RuntimeError("Too thin material patch "+p.name)
                pieces.append(p)
        for p in pieces:
            name=p.name;p.name=f"BWMesh{len(groups)+1:03d}";region_map[name]=p.name
            groups.append(p)
            if p.native: native_groups.append(p)
        variant_map[key]=region_map
    except Exception as e:
        print("REJECTED",key,repr(e),flush=True); rejected[key]=str(e)
assert groups,"No validated models"
# Reuse pilot's palette material and GLB/OBJ/FBX export functions.
suffix=source[source.index("# One padded"):]
suffix=suffix.replace('for key,ids in variant_map.items(): files(key,[lookup[x] for x in ids.values()])','')
suffix=suffix.replace('"native":g.native,"color":g.color','"native":g.native,"color":g.color,"surface":g.surface')
exec(suffix,globals())

