"""Reproducible pilot export from the Weapons LAB's documented boar/tree recipes.
Run: blender -b --python export_mesh_lab.py -- OUTPUT_DIR
Roblox coords (x,y,z) => Blender (x,-z,y). Each rigid boar joint is its own mesh.
The upload GLB uses centered geometry; the OBJ/FBX are assembled in rest pose.
"""
import bpy, bmesh, math, sys, pathlib, json, struct, collections, random
from mathutils import Matrix, Vector
from math import pi, sin, cos, radians
out=pathlib.Path(sys.argv[sys.argv.index("--")+1] if "--" in sys.argv else "mesh-lab").resolve()
out.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
V=Vector
I=Matrix.Identity(4)
def tr(p): return Matrix.Translation(V(p))
def rot(x=0,y=0,z=0): return Matrix.Rotation(radians(x),4,'X') @ Matrix.Rotation(radians(y),4,'Y') @ Matrix.Rotation(radians(z),4,'Z')
def rgb(h): return tuple(int(h[i:i+2],16)/255 for i in (0,2,4))
def mix(a,b,t): return tuple(x+(y-x)*t for x,y in zip(a,b))
white=(1,1,1); black=(0,0,0)
def mul(v,k=4): return V(v)*k
def cf(x,y,z,rx=0,ry=0,rz=0): return tr(mul((x,y,z)))@rot(rx,ry,rz)
def bl(v): return V((v[0],-v[2],v[1]))
B=Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
class Group:
    def __init__(self,name,rest=I):
        self.name=name; self.rest=rest.copy(); self.verts=[]; self.faces=[]; self.cols=[]; self.lookup={}; self.solids=[]; self.native=None; self.color=None
    def face(self,points,color,center):
        a,b,c=map(V,points)
        if (b-a).cross(c-a).length < 1e-8: return
        if (b-a).cross(c-a).dot((a+b+c)/3-V(center))<0: b,c=c,b
        f=[]
        for p in (a,b,c):
            k=tuple(round(v,6) for v in p)
            if k not in self.lookup: self.lookup[k]=len(self.verts); self.verts.append(k)
            f.append(self.lookup[k])
        self.faces.append(f); self.cols.append(tuple(round(c*255) for c in color))
    def ell(self,at,size,col,detail,rx=0,ry=0,rz=0):
        start=len(self.faces); p=mul(at); size=mul(size); pose=tr(p)@rot(rx,ry,rz)
        sides,rings=detail
        def vertex(j,i):
            lat=-pi/2+pi*j/rings; a=2*pi*i/sides
            return pose @ V((cos(lat)*cos(a)*size.x/2,sin(lat)*size.y/2,cos(lat)*sin(a)*size.z/2))
        for j in range(rings):
            for i in range(sides):
                a,b,c,d=vertex(j,i),vertex(j,i+1),vertex(j+1,i),vertex(j+1,i+1)
                co=mix(col,white,.035*((i+j)%3))
                if j>0: self.face((a,b,c),co,p)
                if j<rings-1: self.face((b,d,c),mix(co,black,.025),p)
        self.solids.append((start,len(self.faces)))
    def poly(self,verts,faces,col,pose=I):
        start=len(self.faces); points=[pose@V(p) for p in verts]; center=sum(points,V((0,0,0)))/len(points)
        for f in faces:
            for i in range(1,len(f)-1): self.face((points[f[0]],points[f[i]],points[f[i+1]]),col,center)
        self.solids.append((start,len(self.faces)))
    def box(self,size,pose,col,wedge=False):
        x,y,z=(s/2 for s in size)
        if wedge:
            vs=[(-x,-y,-z),(x,-y,-z),(x,-y,z),(-x,-y,z),(-x,y,z),(x,y,z)]
            fs=[(0,1,2,3),(3,2,5,4),(0,3,4),(1,5,2),(0,4,5,1)]
        else:
            vs=[(-x,-y,-z),(x,-y,-z),(x,-y,z),(-x,-y,z),(-x,y,-z),(x,y,-z),(x,y,z),(-x,y,z)]
            fs=[(0,1,2,3),(4,7,6,5),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]
        self.poly(vs,fs,col,pose)
    def limb(self,a,b,r,col):
        a,b=V(a),V(b); d=(b-a).normalized(); u=d.cross(V((0,0,1))).normalized()
        if u.length<.1: u=d.cross(V((1,0,0))).normalized()
        w=d.cross(u).normalized(); n=32
        vs=[tuple(p+r*(cos(2*pi*j/n)*u+sin(2*pi*j/n)*w)) for p in (a,b) for j in range(n)]
        fs=[tuple(range(n)),tuple(range(n,2*n))]+[(j,(j+1)%n,(j+1)%n+n,j+n) for j in range(n)]
        self.poly(vs,fs,col)
    def bounds(self):
        lo=V(tuple(min(v[j] for v in self.verts) for j in range(3))); hi=V(tuple(max(v[j] for v in self.verts) for j in range(3)))
        return (lo+hi)/2,hi-lo
def make_boar():
    fur=mix(rgb("956747"),rgb("b18a62"),.4); mane=mix(fur,black,.35); nose=rgb("b68d76"); ivory=rgb("f3e6c6")
    d=(8,4); s=(6,3); t=(4,2)
    body=Group("BWBody"); head=Group("BWHead",cf(0,.69,-.46)); groups=[body,head]
    E=body.ell
    E((0,.62,.11),(.78,.80,1.19),fur,d)
    E((0,.67,-.30),(.74,.85,.62),mix(fur,black,.08),d)
    E((0,.49,.16),(.59,.37,.88),mix(fur,white,.16),s)
    for i in range(5): E((0,1.01-.035*i,-.28+i*.16),(.18,.19-.017*i,.23),mane,s,-18)
    E=head.ell
    E((0,-.045,-.13),(.58,.52,.66),fur,d,-13)
    E((0,-.14,-.44),(.34,.25,.37),nose,s,-8)
    E((0,-.13,-.59),(.34,.22,.09),mix(nose,black,.16),s)
    n=0
    for i,side in enumerate((-1,1),1):
        E((side*.087,-.12,-.637),(.052,.052,.023),rgb("493327"),t)
        E((side*.236,.042,-.20),(.086,.09,.08),rgb("211e19"),s)
        E((side*.263,.067,-.22),(.025,.025,.025),rgb("fff4dc"),t)
        ear=Group("BWEar"+str(i),head.rest@cf(side*.19,.23,.025,-17,0,-side*22)); groups.append(ear)
        ear.ell((0,0,0),(.15,.28,.15),mix(fur,black,.15),s)
        ear.ell((0,.012,-.062),(.09,.17,.035),nose,t)
        E((side*.18,-.225,-.35),(.10,.14,.24),rgb("eee0ba"),s,32,side*-12,side*12)
        E((side*.20,-.15,-.43),(.085,.19,.09),ivory,s,-16,0,side*-14)
        for z in (-.34,.43):
            n+=1; leg=Group("BWLeg"+str(n),cf(side*.245,.46,z)); groups.append(leg)
            leg.ell((0,-.12,0),(.20,.35,.23),mix(fur,black,.07),s)
            leg.ell((0,-.32,-.02),(.13,.24,.14),mane,s)
            leg.ell((0,-.42,-.055),(.17,.12,.21),rgb("48372e"),s)
    tail=Group("BWTail",cf(0,.73,.67)); groups.append(tail)
    tail.ell((0,.10,.11),(.09,.27,.10),fur,s,45)
    tail.ell((0,.18,.22),(.12,.13,.13),mane,t)
    return groups
def make_tree():
    bark=(91/255,68/255,45/255); leaf=(67/255,103/255,44/255); light=(91/255,130/255,54/255); dark=(49/255,82/255,39/255)
    wood=Group("BWTrunk"); leaves=Group("BWCanopy")
    # ForestV1 treeTemplate variant 1, near-detail.
    lean=(-1.2,22,1.1); a=(-5,21,2); b=(6,23,-2)
    for u,v,r in [((0,-1.2,0),(0,12,0),1.7),((0,10,0),lean,1.12),((0,-1.3,0),(0,2.1,0),2.2),((0,10,0),a,.77),((0,14,0),b,.66)]: wood.limb(u,v,r,bark)
    def crown(center,sx,sy,sz,yaw,shade):
        pose=tr(center)@rot(0,math.degrees(yaw),0)
        leaves.box((sx*.67,sy*.53,sz*.67),pose,mix(leaf,dark,shade))
        h=sy*.78
        for size,offset,angle,col in [
            ((sx*.94,h,sz*.50),(0,sy*.07,-sz*.25),0,leaf),
            ((sx*.94,h,sz*.50),(0,sy*.07,sz*.25),180,light),
            ((sz*.94,h,sx*.50),(-sx*.25,sy*.07,0),90,mix(leaf,dark,.17)),
            ((sz*.94,h,sx*.50),(sx*.25,sy*.07,0),-90,mix(leaf,light,.30))]:
            leaves.box(size,pose@tr(offset)@rot(0,angle,0),col,True)
    crown((-7,24,2),19,13,17,.34,.16); crown((7,26,-2),18,12,16,-.44,0); crown((-1.2,30,1.1),17,14,18,.92,0)
    return [wood,leaves]
boar=make_boar(); tree=make_tree()
# Boolean-union the original closed convex solids, preserving each source face color.
# Rigid limbs remain separate for animation; shared exterior boundaries are not doubled.
all_colors=sorted({c for g in boar+tree for c in g.cols})
color_index={c:i for i,c in enumerate(all_colors)}
boolean_mats=[]
for c in all_colors:
    mat=bpy.data.materials.new("cut_"+"_".join(map(str,c)))
    mat.diffuse_color=(*[x/255 for x in c],1)
    boolean_mats.append(mat)
def mesh_for_solid(g,start,end,order):
    old=sorted({i for f in g.faces[start:end] for i in f})
    idx={o:i for i,o in enumerate(old)}
    mesh=bpy.data.meshes.new(g.name+"_solid")
    verts=[V(g.verts[i]) for i in old]
    if g.name=="BWCanopy":
        # Wedges in the original share coplanar bottom and vertical side faces.
        # Add a deterministic sub-stud offset/tilt and 1.2% expansion before
        # Boolean union. This closes touching slivers while preserving the
        # silhouette; the exported audit verifies no near-coplanar overlap.
        center=sum(verts,V((0,0,0)))/len(verts)
        rng=random.Random(23*73+order)
        delta=V(tuple(rng.uniform(-.085,.085) for _ in range(3)))
        orient=rot(*[rng.uniform(-.4,.4) for _ in range(3)]).to_3x3()
        verts=[center+orient@((v-center)*1.012)+delta for v in verts]
    mesh.from_pydata(verts,[],[[idx[i] for i in f] for f in g.faces[start:end]])
    for mat in boolean_mats: mesh.materials.append(mat)
    for f,c in zip(mesh.polygons,g.cols[start:end]): f.material_index=color_index[c]
    mesh.update()
    obj=bpy.data.objects.new(g.name+"_solid",mesh); bpy.context.collection.objects.link(obj)
    return obj
def unionize(g):
    solids=[mesh_for_solid(g,a,b,i) for i,(a,b) in enumerate(g.solids)]
    root=solids[0]; bpy.context.view_layer.objects.active=root
    for obj in solids[1:]:
        mod=root.modifiers.new("Exterior only","BOOLEAN"); mod.operation="UNION"; mod.solver="EXACT"; mod.object=obj
        if hasattr(mod,"material_mode"): mod.material_mode="INDEX"
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(obj,do_unlink=True)
    bm=bmesh.new(); bm.from_mesh(root.data)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=0.000005)
    bmesh.ops.dissolve_degenerate(bm,edges=list(bm.edges),dist=0.000001)
    # Repair microscopic boolean boundary loops before triangulation.
    if g.name=="BWCanopy":
        boundary=[e for e in bm.edges if e.is_boundary]
        if boundary: bmesh.ops.holes_fill(bm,edges=boundary,sides=0)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bm.to_mesh(root.data); bm.free(); root.data.update()
    outg=Group(g.name,g.rest)
    outg.verts=[tuple(round(v,7) for v in x.co) for x in root.data.vertices]
    seen=set()
    for poly in root.data.polygons:
        f=tuple(poly.vertices); key=tuple(sorted(f))
        if len(f)!=3 or key in seen: continue
        seen.add(key); outg.faces.append(f); outg.cols.append(all_colors[poly.material_index])
    # Count non-manifold edges before splitting native material patches.
    edges=collections.Counter(tuple(sorted((f[i],f[(i+1)%3]))) for f in outg.faces for i in range(3))
    bad=sum(v!=2 for v in edges.values())
    print("UNION",g.name,len(g.faces),"->",len(outg.faces),"triangles; irregular edges",bad,flush=True)
    oldc,olds=g.bounds(); newc,news=outg.bounds()
    print("BOUNDS",g.name,(oldc-newc).length,(olds-news).length,flush=True); assert (oldc-newc).length<.22 and (olds-news).length<.65, "Silhouette bounds changed for "+g.name
    assert bad==0, "Nonmanifold exterior "+g.name
    bpy.data.objects.remove(root,do_unlink=True)
    return outg
def native_split(g,material,prefix):
    groups=[]
    for i,c in enumerate(sorted(set(g.cols)),1):
        select=[f for f,col in zip(g.faces,g.cols) if col==c]
        old=sorted({j for f in select for j in f}); idx={j:k for k,j in enumerate(old)}
        p=Group(prefix+str(i) if prefix=="BWLeaf" else prefix,g.rest)
        p.verts=[g.verts[j] for j in old]; p.faces=[tuple(idx[j] for j in f) for f in select]; p.cols=[c]*len(select)
        p.native=material; p.color=c; groups.append(p)
    return groups
boar=[unionize(g) for g in boar]
wood,canopy=[unionize(g) for g in tree]
tree=native_split(wood,"Wood","BWTrunk")+native_split(canopy,"LeafyGrass","BWLeaf")
groups=boar+tree
# One padded, embedded palette means one material per joint and no material splits.
colors=sorted({c for g in groups for c in g.cols}); cmap={c:i for i,c in enumerate(colors)}
import math
n=math.ceil(math.sqrt(len(colors))); tile=16; dim=n*tile
img=bpy.data.images.new("BW_Palette",width=dim,height=dim,alpha=False)
pixels=[1.0]*(dim*dim*4)
for y in range(dim):
    for x in range(dim):
        idx=(y//tile)*n+x//tile; col=colors[min(idx,len(colors)-1)]
        off=4*(y*dim+x); pixels[off:off+4]=[v/255 for v in col]+[1]
img.pixels.foreach_set(pixels); img.filepath_raw=str(out/"palette.png"); img.file_format='PNG'; img.save(); img.pack()
mat=bpy.data.materials.new("BW_Palette"); mat.use_nodes=True
nodes=mat.node_tree.nodes; shader=nodes.get("Principled BSDF"); shader.inputs["Roughness"].default_value=.92
texture=nodes.new("ShaderNodeTexImage"); texture.image=img; texture.interpolation='Closest'; mat.node_tree.links.new(texture.outputs["Color"],shader.inputs["Base Color"])
native_mats={}
for g in tree:
    m=bpy.data.materials.new(g.name+"_Native"); m.diffuse_color=(*[x/255 for x in g.color],1); m.use_nodes=True
    node=m.node_tree.nodes.get("Principled BSDF"); node.inputs["Base Color"].default_value=m.diffuse_color; node.inputs["Roughness"].default_value=.95
    native_mats[g.name]=m
def upload_pos(name,index):
    # Four non-collinear center locations recover importer rotation, scale and translation.
    anchors={"BWBody":(0,0,0),"BWHead":(70,0,0),"BWEar1":(0,70,0),"BWEar2":(0,0,70)}
    return anchors.get(name,(70+60*(index%4),100+60*(index//4),100))
def create(g,upload=False,index=0):
    center,size=g.bounds(); vertices=[bl(V(v)-center if upload else V(v)) for v in g.verts]
    mesh=bpy.data.meshes.new(g.name); mesh.from_pydata(vertices,[],g.faces); mesh.materials.append(native_mats[g.name] if g.native else mat); mesh.update()
    uv=mesh.uv_layers.new(name="Color")
    for poly,c in zip(mesh.polygons,g.cols):
        idx=cmap[c]; p=((idx%n+.5)/n,(idx//n+.5)/n)
        for li in poly.loop_indices:
            if g.native:
                # Nondegenerate UV projection in world-scale studs for external editing.
                v=mesh.vertices[mesh.loops[li].vertex_index].co; nrm=poly.normal; ax=max(range(3),key=lambda i:abs(nrm[i])); a,b=[i for i in range(3) if i!=ax]; uv.data[li].uv=(v[a]/4,v[b]/4)
            else: uv.data[li].uv=p
        poly.use_smooth=False
    ob=bpy.data.objects.new(g.name,mesh); bpy.context.collection.objects.link(ob)
    if upload: ob.location=bl(V(upload_pos(g.name,index))) # calibration axes are actual mesh centers
    else: ob.matrix_world=B@g.rest@B.inverted()
    return ob
def clear():
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
def files(name,gg):
    clear()
    for g in gg: create(g)
    bpy.ops.wm.save_as_mainfile(filepath=str(out/(name+".blend")))
    bpy.ops.wm.obj_export(filepath=str(out/(name+".obj")),export_materials=True,forward_axis='NEGATIVE_Z',up_axis='Y')
    bpy.ops.export_scene.fbx(filepath=str(out/(name+".fbx")),axis_forward='-Z',axis_up='Y',apply_unit_scale=False,path_mode='COPY',embed_textures=True,add_leaf_bones=False)
files("boar",boar); files("tree",tree)
clear()
for i,g in enumerate(groups): create(g,True,i)
bpy.ops.export_scene.gltf(filepath=str(out/"mesh_lab.glb"),export_format="GLB",export_yup=True,export_materials="EXPORT")
meta={}
for index,g in enumerate(groups):
    c,s=g.bounds()
    meta[g.name]={"center":list(c),"size":list(s),"triangles":len(g.faces),"vertices":len(g.verts),"verts":g.verts,"faces":g.faces,"colors":g.cols,"upload":upload_pos(g.name,index),"native":g.native,"color":g.color,"rest":[list(row) for row in g.rest]}
(out/"mesh_data.json").write_text(json.dumps(meta,separators=(",",":")))
for key,gg in [("boar",boar),("tree",tree)]:
    print(key,len(gg),"meshes",sum(len(g.faces) for g in gg),"triangles")

