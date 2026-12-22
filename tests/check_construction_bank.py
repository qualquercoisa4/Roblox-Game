"""Check the exported float32 GLB, including geometry referenced by aliases."""
import json
import math
from pathlib import Path
import struct
import sys

root=Path(sys.argv[1] if len(sys.argv)>1 else 'assets/mesh-bank/construction')
report=json.loads((root/'report.json').read_text())
assert not report['rejected'] and len(report['accepted'])==239 and len(report['special'])==2
selected=set(report['selected'])
seen=set()
unique=0
for bank in sorted(root.glob('construction*')):
    data=json.loads((bank/'manifest.json').read_text())
    if len(sys.argv)==1:
        runtime=Path('src/shared/ConstructionBank.luau').read_text()
        assert data==json.loads(runtime.split('[==[')[1].split(']==]')[0])
    blob=(bank/'bank.glb').read_bytes()
    magic,version,length,n,kind=struct.unpack_from('<4sIII4s',blob)
    assert (magic,version,length,kind)==(b'glTF',2,len(blob),b'JSON')
    doc=json.loads(blob[20:20+n])
    def read(index):
        a=doc['accessors'][index]
        v=doc['bufferViews'][a['bufferView']]
        offset=28+n+v['byteOffset']
        return list(struct.iter_unpack('<fff',blob[offset:offset+v['byteLength']]))
    assert len(doc['meshes'])==len(data['meshes'])>=4
    unique+=len(doc['meshes'])
    for mesh in doc['meshes']:
        attr=mesh['primitives'][0]['attributes']
        meta=data['meshes'][mesh['name']]
        pos=read(attr['POSITION'])
        normals=read(attr['NORMAL'])
        assert len(pos)==len(normals)==3*meta['triangles']
        assert all(math.isclose(max(axis)-min(axis),size,abs_tol=1e-5)
                   for axis,size in zip(zip(*pos),meta['size']))
        faces=set()
        for i in range(0,len(pos),3):
            a,b,c=pos[i:i+3]
            face=tuple(sorted((a,b,c)))
            assert face not in faces
            faces.add(face)
            u=[x-y for x,y in zip(b,a)]
            v=[x-y for x,y in zip(c,a)]
            cross=[u[j-2]*v[j-1]-v[j-2]*u[j-1] for j in range(3)]
            assert math.hypot(*cross)>0
            for normal in normals[i:i+3]:
                assert sum(x*y for x,y in zip(normal,cross))>.9999*math.hypot(*cross)
    for key,groups in data['variants'].items():
        assert key not in seen
        seen.add(key)
        row=report['accepted'][key]
        assert len(groups)==row['meshes']<row['parts']
        assert sum(data['meshes'][g['name']]['triangles'] for g in groups.values())==row['triangles']<12*row['parts']
        for g in groups.values():
            assert bool(g['color'])==bool(data['meshes'][g['name']]['native'])
assert seen==selected
rows=[report['accepted'][key] for key in selected]
parts=sum(r['parts'] for r in rows)
meshes=sum(r['meshes'] for r in rows)
tri=sum(r['triangles'] for r in rows)
assert unique<meshes and sum(r['parts'] for r in report['accepted'].values())==4042
print(len(rows),'types',parts,'->',meshes,'visuals',unique,'unique',12*parts,'->',tri,'triangles')
print('Hybrid 239:',4042-parts+meshes,'visuals',48504-12*parts+tri,'triangles')
