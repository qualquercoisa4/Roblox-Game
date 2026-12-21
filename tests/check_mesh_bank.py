import collections,json,math,pathlib,struct,sys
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

failed=False
for path in map(pathlib.Path,sys.argv[1:]):
 d=json.loads(path.read_text()); print(d["family"],flush=True)
 for key,ids in d["variants"].items():
  try:
   check_near([(i,d["meshes"][i]) for i in ids.values()])
   print("PASS",key,flush=True)
  except Exception as e: print("FAIL",key,e,flush=True); failed=True
if failed: raise SystemExit(1)

