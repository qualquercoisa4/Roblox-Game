"""Offline exact exterior of captured construction boxes. No Roblox CSG.
Reject mixed orientations/unsupported primitives; never silently drop geometry.
Run: python deploy/export_construction_boxes.py capture.json output-directory
Requires numpy and Pillow. GLB banks are calibration-compatible candidates.
"""
import sys,json,math,struct,io,pathlib,collections
import numpy as np
from PIL import Image
src=json.loads(pathlib.Path(sys.argv[1]).read_text())['models']
out=pathlib.Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=True)
DYNAMIC={'Canvas','Flame','Embers','Hearth','Fire','Glow'}
def bake(parts):
    if len(parts)==1 and parts[0]['class']=='WedgePart':
        p=parts[0]; x,y,z=np.array(p['size'])/2; r=np.array(p['cf'][3:]).reshape(3,3); c=np.array(p['cf'][:3])
        verts=[r@np.array(v)+c for v in [(-x,-y,-z),(x,-y,-z),(x,-y,z),(-x,-y,z),(-x,y,z),(x,y,z)]]
        mid=np.mean(verts,axis=0); ts=[]
        for f in [(0,1,2,3),(3,2,5,4),(0,3,4),(1,5,2),(0,4,5,1)]:
            for i in range(1,len(f)-1):
                a,b,d=(verts[j] for j in (f[0],f[i],f[i+1]))
                if np.dot(np.cross(b-a,d-a),(a+b+d)/3-mid)<0:b,d=d,b
                ts.append((a,b,d,tuple(p['color'])))
        return {p['material']:ts}
    r=np.array(parts[0]['cf'][3:]).reshape(3,3)
    pboxes=[]
    for p in parts:
        if p['class']!='Part' or p['shape']!='Block':raise ValueError('non-box')
        q=np.array(p['cf'][3:]).reshape(3,3)
        a=r.T@q
        if np.max(abs(abs(a).max(axis=0)-1))>1e-5 or np.max(abs(abs(a).max(axis=1)-1))>1e-5:raise ValueError('mixed axes')
        c=r.T@np.array(p['cf'][:3]);s=abs(a)@np.array(p['size'])
        pboxes.append((np.round(c-s/2,5),np.round(c+s/2,5),(p['material'],tuple(p['color']))))
    axes=[np.unique([b[i][j] for b in pboxes for i in (0,1)]) for j in range(3)]
    dims=tuple(len(a)-1 for a in axes)
    if math.prod(dims)>3_000_000:raise ValueError('grid budget')
    grid=np.zeros(dims,dtype=np.int32)
    for i,(lo,hi,_) in enumerate(pboxes,1):
        grid[tuple(slice(np.searchsorted(a,l),np.searchsorted(a,h)) for a,l,h in zip(axes,lo,hi))]=i
    labels=list(dict.fromkeys(b[2] for b in pboxes)); labelmap=np.array([0]+[labels.index(b[2])+1 for b in pboxes])
    result=collections.defaultdict(list)
    # Emit only the boundary between occupied and empty cells. Merge coplanar
    # rectangles with the same palette/material; no interior or duplicate faces.
    pad=np.pad(grid,1)
    for axis in range(3):
        u,v=(axis+1)%3,(axis+2)%3
        for sign in (-1,1):
            sl=[slice(1,-1)]*3;sl[axis]=slice(0,-2) if sign<0 else slice(2,None)
            mask=np.where(pad[tuple(sl)]==0,labelmap[grid],0)
            for i in range(dims[axis]):
                layer=np.moveaxis(mask,axis,0)[i]
                if (u,v)==(2,0):layer=layer.T
                layer=layer.copy()
                for a in range(layer.shape[0]):
                    for b in range(layer.shape[1]):
                        k=layer[a,b]
                        if k==0:continue
                        ae=a+1;be=b+1
                        while be<layer.shape[1] and layer[a,be]==k:be+=1
                        while ae<layer.shape[0] and np.all(layer[ae,b:be]==k):ae+=1
                        layer[a:ae,b:be]=0
                        pts=[]
                        for x,y in ((a,b),(ae,b),(ae,be),(a,be)):
                            xyz=np.zeros(3);xyz[axis]=axes[axis][i+(sign>0)];xyz[u]=axes[u][x];xyz[v]=axes[v][y]
                            pts.append(r@xyz)
                        if sign<0:pts.reverse()
                        mat,col=labels[k-1];result[mat]+=[(pts[0],pts[1],pts[2],col),(pts[0],pts[2],pts[3],col)]
    # Source exterior split by exact native material. Degenerate imported bounds
    # cannot be calibrated reliably: reject the entire model instead.
    for mat,ts in result.items():
        if np.min(np.ptp(np.array([p for t in ts for p in t[:3]]),axis=0))<.01:raise ValueError('thin material patch')
    return result
def glb(batch,index):
    palette=sorted({t[3] for _,_,_,ts in batch for t in ts})
    n=math.ceil(math.sqrt(len(palette)));tile=16
    im=Image.new('RGB',(n*tile,n*tile)); lookup={}
    for i,c in enumerate(palette):
        x,y=i%n,i//n;im.paste(c,(x*tile,y*tile,(x+1)*tile,(y+1)*tile));lookup[c]=((x+.5)/n,(y+.5)/n)
    png=io.BytesIO();im.save(png,format='PNG')
    buf=bytearray();views=[];acc=[];nodes=[];meshes=[];meta={};variants={}
    def view(data,target=None):
        while len(buf)%4:buf.append(0)
        v={'buffer':0,'byteOffset':len(buf),'byteLength':len(data)}
        if target:v['target']=target
        views.append(v);buf.extend(data);return len(views)-1
    def accessor(data):
        data=np.asarray(data,dtype='<f4');a={'bufferView':view(data.tobytes(),34962),'componentType':5126,'count':len(data),'type':'VEC'+str(data.shape[1]),'min':data.min(axis=0).tolist(),'max':data.max(axis=0).tolist()}
        acc.append(a);return len(acc)-1
    for i,(key,group,mat,ts) in enumerate(batch):
        pos=np.array([p for t in ts for p in t[:3]]);lo=pos.min(axis=0);hi=pos.max(axis=0);center=(lo+hi)/2
        norm=[];uv=[]
        for a,b,c,col in ts:
            no=np.cross(b-a,c-a);no/=np.linalg.norm(no);norm.extend([no]*3);uv.extend([lookup[col]]*3)
        name=f'BWMesh{i+1:03d}';offset=([0,0,0],[70,0,0],[0,70,0],[0,0,70])[i] if i<4 else [70+60*(i%8),100+60*((i//8)%8),100+60*(i//64)]
        cols=set(t[3] for t in ts); single=len(cols)==1
        meshes.append({'name':name,'primitives':[{'attributes':{'POSITION':accessor(pos-center),'NORMAL':accessor(norm),'TEXCOORD_0':accessor(uv)},'material':0}]})
        nodes.append({'name':name,'mesh':i,'translation':offset})
        variants.setdefault(key,{})[group+'_'+mat]=name
        meta[name]={'center':center.tolist(),'size':(hi-lo).tolist(),'triangles':len(ts),'upload':offset,'native':mat if single else None,'color':list(next(iter(cols))) if single else None,'surface':mat}
    image=view(png.getvalue())
    doc={'asset':{'version':'2.0','generator':'Blank Wilds exact box exterior'},'scene':0,'scenes':[{'nodes':list(range(len(nodes)))}],'nodes':nodes,'meshes':meshes,'buffers':[{'byteLength':len(buf)}],'bufferViews':views,'accessors':acc,'images':[{'bufferView':image,'mimeType':'image/png'}],'textures':[{'source':0,'sampler':0}],'samplers':[{'magFilter':9728,'minFilter':9728}],'materials':[{'pbrMetallicRoughness':{'baseColorTexture':{'index':0},'metallicFactor':0,'roughnessFactor':.92}}]}
    j=json.dumps(doc,separators=(',',':')).encode();j+=b' '*(-len(j)%4);buf+=b'\0'*(-len(buf)%4)
    path=out/f'construction{index:02d}';path.mkdir(exist_ok=True)
    (path/'bank.glb').write_bytes(struct.pack('<4sII',b'glTF',2,12+8+len(j)+8+len(buf))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(buf),b'BIN\0')+buf)
    (path/'manifest.json').write_text(json.dumps({'variants':variants,'meshes':meta},separators=(',',':')))
    return len(batch)
batch=[];idx=1;accepted={};rejected={}
for key,d in src.items():
    if not key.startswith('build_'):continue
    try:
        groups=collections.defaultdict(list)
        for p in d['parts']:
            if p['transparency']>=.95 or p['children'] or p['name'] in DYNAMIC or p['class']=='Seat':continue
            if p['transparency']!=0:raise ValueError('translucent source')
            group=p['group'].split('/')[2:];group='/'.join(group) or 'Root'
            groups[group].append(p)
        nodes={('/'.join(n['path'].split('/')[2:]) or 'Root'):n for n in d['nodes']}
        baked=[]
        for group,parts in groups.items():
            # Bank clone pose is the original rigid group pivot, not world origin.
            pivot=np.array(nodes[group]['pivot'][:3])
            adjusted=[dict(p,cf=[*(np.array(p['cf'][:3])-pivot),*p['cf'][3:]]) for p in parts]
            for mat,ts in bake(adjusted).items():baked.append((key,group,mat,ts))
        if not baked:raise ValueError('no static geometry')
        if len(batch)+len(baked)>64:
            glb(batch,idx);idx+=1;batch=[]
        batch.extend(baked);accepted[key]={'parts':sum(len(v) for v in groups.values()),'meshes':len(baked),'triangles':sum(len(t) for _,_,_,t in baked)}
    except Exception as e:rejected[key]=str(e)
if batch:glb(batch,idx)
(out/'report.json').write_text(json.dumps({'accepted':accepted,'rejected':rejected},indent=2))
print('Accepted:',len(accepted),'Rejected:',len(rejected),'Banks:',idx,'Source visible parts:',sum(x['parts'] for x in accepted.values()),'Meshes:',sum(x['meshes'] for x in accepted.values()))
print(collections.Counter(rejected.values()))
