"""Reproducible pilot export from the Weapons LAB's documented boar/tree recipes.
Run: blender -b --python export_mesh_lab.py -- OUTPUT_DIR
Roblox coords (x,y,z) => Blender (x,-z,y). Each rigid boar joint is its own mesh.
The upload GLB uses centered geometry; the OBJ/FBX are assembled in rest pose.
"""
import bpy, bmesh, math, sys, pathlib, json, struct, collections, random, os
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
    def limb(self,a,b,r,col,n=16):
        a,b=V(a),V(b); d=(b-a).normalized(); u=d.cross(V((0,0,1))).normalized()
        if u.length<.1: u=d.cross(V((1,0,0))).normalized()
        w=d.cross(u).normalized()
        vs=[tuple(p+r*(cos(2*pi*j/n)*u+sin(2*pi*j/n)*w)) for p in (a,b) for j in range(n)]
        fs=[tuple(range(n)),tuple(range(n,2*n))]+[(j,(j+1)%n,(j+1)%n+n,j+n) for j in range(n)]
        self.poly(vs,fs,col)
    def bounds(self):
        lo=V(tuple(min(v[j] for v in self.verts) for j in range(3))); hi=V(tuple(max(v[j] for v in self.verts) for j in range(3)))
        return (lo+hi)/2,hi-lo
def make_boar(variant=.4, high=True):
    fur=mix(rgb("956747"),rgb("b18a62"),variant); mane=mix(fur,black,.35); nose=rgb("b68d76"); ivory=rgb("f3e6c6")
    d=(8,4) if high else (6,3); s=(6,3) if high else (5,3); t=(4,2)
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
        if high: E((side*.263,.067,-.22),(.025,.025,.025),rgb("fff4dc"),t)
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
def make_tree(variant=1,snow=False,far=False):
    palettes=[((91,68,45),(67,103,44),(91,130,54),(49,82,39)),((132,114,83),(104,133,53),(134,151,65),(76,108,44)),((75,59,45),(48,88,49),(72,111,54),(39,72,43)),((101,75,49),(54,94,49),(76,119,62),(39,72,42))]
    bark,leaf,light,dark=[tuple(x/255 for x in c) for c in palettes[variant-1]]
    wood=Group("BWTrunk"); leaves=Group("BWCanopy")
    pine=variant==4; top=29 if pine else 24 if variant==2 else 22
    lean=(2.3,top,-1.4) if variant==2 else (-1.2,top,1.1); a=(-5,21,2); b=(6,23,-2)
    limbs=[((0,-1.2,0),(0,12,0),1.25 if pine else 1.7),((0,10,0),lean,.85 if pine else 1.12),((0,-1.3,0),(0,2.1,0),1.65 if pine else 2.2)]
    if not pine: limbs += [((0,10,0),a,.77),((0,14,0),b,.66)]
    for u,v,r in limbs: wood.limb(u,v,r,bark,8 if far else 16)
    def crown(center,sx,sy,sz,yaw,shade,palette=None):
        l,lt,dk=palette or (leaf,light,dark)
        pose=tr(center)@rot(0,math.degrees(yaw),0)
        leaves.box((sx*.67,sy*.53,sz*.67),pose,mix(l,dk,shade))
        h=sy*.78
        for size,offset,angle,col in [
            ((sx*.94,h,sz*.50),(0,sy*.07,-sz*.25),0,l),
            ((sx*.94,h,sz*.50),(0,sy*.07,sz*.25),180,lt),
            ((sz*.94,h,sx*.50),(-sx*.25,sy*.07,0),90,mix(l,dk,.17)),
            ((sz*.94,h,sx*.50),(sx*.25,sy*.07,0),-90,mix(l,lt,.30))]:
            leaves.box(size,pose@tr(offset)@rot(0,angle,0),col,True)
    if pine:
        crown((0,16,0),20,13,19,.22,.18); crown((-.4,23,0),15,12,14,.62,.05); crown((-1,30,1),9,12,9,.1,0)
        if snow:
            white=tuple(tuple(x/255 for x in c) for c in [(231,242,247),(250,252,255),(177,203,217)])
            crown((0,20,0),17,8,16,.22,.06,white); crown((-.4,27,0),13,7,12,.62,.05,white); crown((-1,33.7,1),7.5,8,7.5,.1,0,white)
    else:
        broad=1.18 if variant==3 else .86 if variant==2 else 1
        crown((-7,24,2),19*broad,13,17*broad,.34,.16); crown((7,26,-2),18*broad,12,16*broad,-.44,0); crown((lean[0],lean[1]+8,lean[2]),17*broad,14,18*broad,.92,0)
    return [wood,leaves]
def make_penguin(variant,high):
    back=rgb("263847" if variant<.6 else "314452"); belly=rgb("eef3fb"); beak=rgb("f0ab46")
    d=(8,4) if high else (6,3); s=(6,3) if high else (4,2)
    body=Group("Body"); head=Group("Head",cf(0,.96,-.06)); groups=[body,head]
    E=body.ell; E((0,.52,0),(.72,1.02,.62),back,d); E((0,.45,-.13),(.52,.72,.33),belly,d); E((0,.08,.05),(.42,.16,.32),belly,s)
    E=head.ell; E((0,.03,0),(.45,.42,.42),back,d); E((0,-.04,-.11),(.26,.19,.18),belly,s); E((0,-.03,-.25),(.13,.10,.18),beak,s,10)
    for i,side in enumerate((-1,1),1):
        E((side*.11,.03,-.17),(.06,.07,.07),rgb("121a22"),s)
        if high: E((side*.12,.05,-.19),(.02,.02,.02),white,(4,2))
        wing=Group("Wing"+str(i),cf(side*.33,.53,-.02)); wing.ell((0,-.02,0),(.14,.52,.31),back,s,10,0,side*14)
        foot=Group("Foot"+str(i),cf(side*.13,.04,-.10)); foot.ell((0,0,0),(.12,.08,.23),beak,s); foot.ell((0,-.03,.10),(.18,.04,.18),mix(beak,white,.08),s)
        groups.extend((wing,foot))
    return groups
def make_hare(variant,high):
    fur=rgb("95704d" if variant<.65 else "786657"); pale=rgb("dfc9a6"); dark=mix(fur,black,.22)
    d=(8,4) if high else (6,3); s=(6,3) if high else (4,2)
    body=Group("Body"); head=Group("Head",cf(0,.47,-.22)); groups=[body,head]
    def E(g,at,size,col,detail,rx=0,ry=0,rz=0):
        # Native smooth solid volume in the original covers gaps only. Preserve
        # its exposed silhouette as a higher-resolution solid, unioned with facets.
        if high:
            g.ell(at,size,col,detail,rx,ry,rz)
            # Smaller rounded core may protrude at low side counts.
            if g.name!="Head": g.ell(at,tuple(q*.84 for q in size),col,(12,6),rx,ry,rz)
        else: g.ell(at,size,col,(12,6),rx,ry,rz)
    E(body,(0,.32,.08),(.40,.50,.68),fur,d,-12); E(body,(0,.25,-.12),(.30,.37,.42),pale,d); E(body,(0,.37,.40),(.20,.21,.22),pale,s)
    E(head,(0,.035,-.065),(.34,.32,.35),fur,d,-10); E(head,(0,-.035,-.22),(.24,.17,.25),pale,s); E(head,(0,.003,-.349),(.085,.066,.058),rgb("423031"),s)
    n=0
    for i,side in enumerate((-1,1),1):
        E(head,(side*.145,.07,-.15),(.072,.086,.078),rgb("231e1c"),s)
        if high: E(head,(side*.176,.095,-.17),(.024,.026,.026),rgb("fff4da"),(4,2))
        ear=Group("Ear"+str(i),head.rest@cf(side*.103,.27,.025,-13,0,side*-13))
        E(ear,(0,0,0),(.115,.46,.14),fur,s); E(ear,(0,.01,-.053),(.066,.34,.045),rgb("c79a92"),s)
        if high: E(ear,(0,.18,.005),(.097,.09,.12),dark,s)
        n+=1; rear=Group("Leg"+str(n),cf(side*.15,.27,.22)); E(rear,(0,-.015,0),(.21,.31,.33),fur,d,-22); E(rear,(0,-.19,-.035),(.13,.12,.28),dark,s)
        n+=1; front=Group("Leg"+str(n),cf(side*.10,.24,-.22)); E(front,(0,-.09,0),(.10,.21,.11),fur,s); E(front,(0,-.19,-.048),(.11,.10,.19),pale,s)
        groups.extend((ear,rear,front))
    return groups
def make_slime(variant,high):
    body=Group("Body"); body.ell((0,.39,0),(.94,.80,.94),mix(rgb("75a84b"),rgb("98bc5d"),variant*.65),(10,5) if high else (6,3))
    body.cols=[tuple(round(v*255) for v in mix(rgb("75a84b"),rgb("98bc5d"),variant*.65))]*len(body.faces)
    return [body]
def vegetation_variants():
    # Exact normalized source recipes from Jungle.luau, ForestV1.luau and BiomeCatalog.luau.
    # Procedural transforms remain in the world generator; the bank is a review candidate.
    greens=[tuple(x/255 for x in c) for c in [(29,90,47),(42,115,52),(65,140,60),(33,104,63)]]
    result={}
    for i,col in enumerate(greens[:3],1):
        g=Group("JungleCrown")
        g.box((6.8,5.5,6.8),I,col)
        for j in range(4):
            g.box((9.4,7.8,5),rot(0,j*90,0)@tr((0,.7,-2.5)),mix(col,greens[j],.28),True)
        result[f"jungleCrown{i}"]=[g]
    g=Group("JungleFern")
    for j in range(5):
        g.box((1.65,1.25,4.5),rot(0,j*72,0)@tr((0,1,-1.7))@rot(math.degrees(-.24),0,0),greens[j%4],True)
    result["jungleFern"]=[g]
    g=Group("JungleShrub")
    for j,col in enumerate((greens[1],greens[0])):
        g.box((4,3,4),tr((0,.8,0))@rot(0,j*180,0),col,True)
    result["jungleShrub"]=[g]
    green=tuple(x/255 for x in (68,120,68)); light=tuple(x/255 for x in (83,136,78))
    for n in (16,8):
        g=Group("Cactus")
        for a,b,r,c in [((0,0,0),(0,11.2,0),1.08,green),((0,3.8,0),(-2.6,4.3,0),.62,green),((-2.6,4.1,0),(-2.6,8.1,0),.59,light),((0,5.8,0),(2.36,6.25,0),.62,green),((2.36,6.1,0),(2.36,9.8,0),.55,light)]:
            a,b=V(a),V(b); d=(b-a).normalized()
            g.limb(a-d*r*.175,b+d*r*.175,r,c,n)
        result[f"cactus{n}"]=[g]
    berry=[tuple(x/255 for x in c) for c in [(62,112,52),(82,132,57),(49,91,43)]]
    for i,l in enumerate(berry,1):
        g=Group("BerryCrown")
        lt,dk=berry[1],berry[2]
        g.box((2.15*.67,1.8*.53,2.05*.67),I,mix(l,dk,.12))
        sx,sy,sz=2.15,1.8,2.05; h=sy*.78
        for size,offset,angle,col in [
            ((sx*.94,h,sz*.50),(0,sy*.07,-sz*.25),0,l),
            ((sx*.94,h,sz*.50),(0,sy*.07,sz*.25),180,lt),
            ((sz*.94,h,sx*.50),(-sx*.25,sy*.07,0),90,mix(l,dk,.17)),
            ((sz*.94,h,sx*.50),(sx*.25,sy*.07,0),-90,mix(l,lt,.30))]:
            g.box(size,tr(offset)@rot(0,angle,0),col,True)
        result[f"berryCrown{i}"]=[g]
    return result

# Each batch is a separate calibrated Model asset. Use stable names unique
# within the batch. Preserve variant colors and original joint coordinates.
family=sys.argv[sys.argv.index("--")+2] if "--" in sys.argv and len(sys.argv)>sys.argv.index("--")+2 else "boar"
variants={}
if family=="boar":
    for i,variant in enumerate((.15,.4,.8),1):
        for high in (True,False):
            variants[f"boar{i}{'H' if high else 'L'}"]=make_boar(variant,high)
elif family=="penguin":
    for i,variant in enumerate((.25,.8),1):
        for high in (True,False): variants[f"penguin{i}{'H' if high else 'L'}"]=make_penguin(variant,high)
elif family=="hare":
    for i,variant in enumerate((.25,.8),1):
        for high in (True,False): variants[f"hare{i}{'H' if high else 'L'}"]=make_hare(variant,high)
elif family=="tree":
    for i in range(1,6):
        variants[f"tree{i}"]=make_tree(min(i,4),i==5)
elif family=="vegetation":
    variants=vegetation_variants()
elif family=="slime":
    for high in (True,False):
        variants[f"slime{'H' if high else 'L'}"]=make_slime(.4,high)
else: raise ValueError(family)
all_groups=[g for gs in variants.values() for g in gs]
# Boolean-union the original closed convex solids, preserving each source face color.
# Rigid limbs remain separate for animation; shared exterior boundaries are not doubled.
all_colors=sorted({c for g in all_groups for c in g.cols})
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
        rng=random.Random(23*73+order+int(os.environ.get("BW_JITTER","0")))
        delta=V(tuple(rng.uniform(-.085,.085) for _ in range(3)))
        orient=rot(*[rng.uniform(-.4,.4) for _ in range(3)]).to_3x3()
        verts=[center+orient@((v-center)*1.012)+delta for v in verts]
    if family=="vegetation" and g.name in ("JungleCrown","BerryCrown","JungleFern"):
        center=sum(verts,V((0,0,0)))/len(verts)
        extent=max(max(p[j] for p in verts)-min(p[j] for p in verts) for j in range(3))
        rng=random.Random(137+order+int(os.environ.get("BW_VEG_JITTER","0")))
        delta=V(tuple(rng.uniform(-.008,.008)*extent for _ in range(3)))
        orient=rot(*[rng.uniform(-.65,.65) for _ in range(3)]).to_3x3()
        verts=[center+orient@((v-center)*1.005)+delta for v in verts]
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
    if family=="hare" and g.name!="Head" and len(root.data.polygons)>80:
        dec=root.modifiers.new("Mobile triangle budget","DECIMATE"); dec.decimate_type="COLLAPSE"; dec.ratio=.42 if len(root.data.polygons)>250 else .65
        bpy.ops.object.modifier_apply(modifier=dec.name)
    bm=bmesh.new(); bm.from_mesh(root.data)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=0.000005)
    bmesh.ops.dissolve_degenerate(bm,edges=list(bm.edges),dist=0.000001)
    # Repair microscopic boolean boundary loops before triangulation.
    if g.name=="BWCanopy" or family=="vegetation":
        boundary=[e for e in bm.edges if e.is_boundary]
        if boundary: bmesh.ops.holes_fill(bm,edges=boundary,sides=0)
    if family in ("tree","vegetation"):
        bmesh.ops.dissolve_limit(bm,angle_limit=math.radians(.45),verts=list(bm.verts),edges=list(bm.edges),delimit={'MATERIAL'})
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
groups=[]; variant_map={}; native_groups=[]; rejected={}
for key,gs in variants.items():
    if os.environ.get("BW_ONLY") and key!=os.environ["BW_ONLY"]: continue
    if family=="tree" and not os.environ.get("BW_ONLY"):
        os.environ["BW_JITTER"]={"tree1":"0","tree2":"0","tree3":"0","tree4":"67","tree5":os.environ.get("BW_SNOW_JITTER","0")}[key]
    try:
        meshes=[unionize(g) if len(g.solids)>1 else g for g in gs]
        if family=="tree":
            wood,canopy=meshes
            meshes=native_split(wood,"Wood","BWTrunk")+native_split(canopy,"LeafyGrass","BWLeaf")
        if family=="slime":
            for g in meshes: g.native="SmoothPlastic"; g.color=g.cols[0]
        variant_map[key]={}
        for g in meshes:
            original=g.name; g.name=f"BWMesh{len(groups)+1:03d}"
            variant_map[key][original]=g.name
            groups.append(g)
            if g.native: native_groups.append(g)
    except Exception as e:
        print("REJECTED",key,repr(e),flush=True); rejected[key]=str(e)
assert groups,"No eligible mesh variants"
# One padded, embedded palette means one material per joint and no material splits.
colors=sorted({c for g in (groups+all_groups if family=="vegetation" else groups) for c in g.cols}); cmap={c:i for i,c in enumerate(colors)}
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
for g in native_groups:
    m=bpy.data.materials.new(g.name+"_Native"); m.diffuse_color=(*[x/255 for x in g.color],1); m.use_nodes=True
    node=m.node_tree.nodes.get("Principled BSDF"); node.inputs["Base Color"].default_value=m.diffuse_color; node.inputs["Roughness"].default_value=.95
    native_mats[g.name]=m
def upload_pos(name,index):
    # Four non-collinear center locations recover importer rotation, scale and translation.
    anchors=[(0,0,0),(70,0,0),(0,70,0),(0,0,70)]
    return anchors[index] if index<4 else (70+60*(index%8),100+60*((index//8)%8),100+60*(index//64))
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
# Assembled OBJ/FBX of each accepted variant, plus separated upload GLB.
lookup={g.name:g for g in groups}
for key,ids in variant_map.items(): files(key,[lookup[x] for x in ids.values()])
clear()
for i,g in enumerate(groups): create(g,True,i)
bpy.ops.export_scene.gltf(filepath=str(out/"bank.glb"),export_format="GLB",export_yup=True,export_materials="EXPORT")
meta={}
for index,g in enumerate(groups):
    c,s=g.bounds()
    meta[g.name]={"center":list(c),"size":list(s),"triangles":len(g.faces),"upload":upload_pos(g.name,index),"native":g.native,"color":g.color, "verts":g.verts,"faces":g.faces,"rest":[list(row) for row in g.rest]}
report={"family":family,"variants":variant_map,"meshes":meta,"rejected":rejected}
(out/"manifest.json").write_text(json.dumps(report,separators=(",",":")))
print("BANK",family,len(groups),"meshes",sum(len(g.faces) for g in groups),"triangles",flush=True)
if family=="vegetation":
    # Import as one comparison exhibit in Studio: original on left, candidate
    # on right, no text/labels obscuring the geometry, each pair at true scale.
    clear()
    for row,(key,ids) in enumerate(variant_map.items()):
        for side,gs in [(0,variants[key]),(1,[lookup[x] for x in ids.values()])]:
            for g in gs:
                obj=create(g)
                obj.name=f"{key}_{'candidate' if side else 'source'}"
                obj.location+=bl(V((side*24,0,row*18)))
    bpy.ops.export_scene.gltf(filepath=str(out/"comparison.glb"),export_format="GLB",export_yup=True,export_materials="EXPORT")


