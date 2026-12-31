"""Check the actual waypoint lists and dialogue framing without a Roblox renderer."""
import math,re,pathlib
src=pathlib.Path("src/client/Interview.lua").read_text()
def nodes(name,start):
    seq=src.split(name+"={{",1)[1].split("}}",1)[0].replace("12+chosen*4",str(start))
    return [(float(a),float(b)) for a,b in re.findall(r"V\(([0-9.-]+),0,([0-9.-]+)\)",seq)]
def clearance(rect,p):
    x,z,w,d=rect
    return math.hypot(max(0,abs(x-p[0])-w),max(0,abs(z-p[1])-d))
obstacles=[(20,20,3,1.5),(20,14.82,1.425,.72),(20,25.18,1.425,.72),(22.55,7.5,.22,2.5)]
for start in [16,20,24]:
    for name in ("selectedPath","escort"):
        path=nodes(name,start)
        assert len(path)>=5
        minimum=100
        for p,q in zip(path,path[1:]):
            for step in range(101):
                x,z=[a+(b-a)*step/100 for a,b in zip(p,q)]
                minimum=min(minimum,*[clearance(r,(x,z)) for r in obstacles])
                if abs(z-10)<.5: assert abs(x-20)<1
        print(name,start,round(minimum,2))
        assert minimum>1.04
assert '.621,.9,.127' in src
for w,h in [(360,800),(844,390),(768,1024),(1920,1080),(3440,1440)]:
    height=max(6.65,2.72*h/w)
    for y in (3.9,4.5,5.2):
        pitch=math.atan((y-4.92)/6.5)-math.atan(.19*height/6.5)
        for dy in (-.87,1.36):
            for dz in (-.72,.72):
                tangent=math.tan(math.atan((y+dy-4.92)/(6.5-dz))-pitch)
                screen=.5-tangent*6.5/height
                assert 0<screen<.621-.127/2,(w,h,y,dy,dz,screen)
print("head clear of controls")
