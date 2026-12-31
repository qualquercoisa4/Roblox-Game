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
assert "5.55 or math.max(7.7,2.72/aspect)" in src
assert "wide and .09 or .19" in src
for w,h in [(320,568),(360,800),(844,390),(568,320),(480,320),(720,480),(768,1024),(1920,1080),(3440,1440),(640,360),(1024,600),(375,900)]:
    aspect=w/h
    wide=h<570 and aspect>=1.45
    height=5.55 if wide else max(7.7,2.72/aspect)
    pitch=math.atan((4.43-4.92)/6.5)-math.atan((.09 if wide else .19)*height/6.5)
    for y in (3.9,4.43,5.15):
        for dy in (-.75,1.10):
            for dz in (-.65,.65):
                tangent=math.tan(math.atan((y+dy-4.92)/(6.5-dz))-pitch)
                screen=.5-tangent*6.5/height
                assert 0<screen<(1 if wide else .511),(w,h,y,dy,dz,screen)
                depth=(6.5-dz)*math.cos(pitch)+(y+dy-4.92)*math.sin(pitch)
                for dx in (-.78,.78):
                    x=.5+(dx-(.28*aspect*height if wide else 0))*6.5/(depth*aspect*height)
                    assert 0<x<(.443 if wide else 1),(w,h,y,dy,dz,x)
    assert .46+1.073/max(3.27,1.81/aspect)<1-(max(19,h*.035)+max(4,h*.012)+4+max(32,h*.061))/h
print("head and profile clear of controls")
