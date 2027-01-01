local S=require(script.Parent.Set)
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
return function(room,profiles)
    local function block(cf,x,y,z,color,mat)
        return S.part(room,"Annex",cf,V(x,y,z),color,mat)
    end
    local function wall(cf,w)
        block(cf*C(0,5,0),w,10,.22,"384549",Enum.Material.Concrete)
        block(cf*C(0,1.36,0),w,2.72,.3,"233134")
        block(cf*C(0,2.75,0),w,.09,.38,"ad8859")
    end
    local function door(frame)
        for s=-1,1,2 do
            wall(frame*C(6.3*s,0,0),7.4)
            block(frame*C(2.61*s,3.85,0),.18,7.7,.46,"191f23")
        end
        block(frame*C(0,8.8,0),5.3,2.5,.23,"384549")
        local panel=block(frame,5.06,7.5,.19,"603e2a",Enum.Material.Wood)
        local knob=block(frame,.22,.22,.6,"d9ac5e",Enum.Material.Metal)
        local inset=block(frame,3.7,1.46,.22,"20313a")
        return function(f)
            local cf=frame*C(-2.55,3.75,0)*A(0,1.52*f,0)*C(2.55,0,0)
            panel.CFrame=cf knob.CFrame=cf*C(2,-.36,0) inset.CFrame=cf*C(0,1.7,0)
        end
    end
    local enter=door(C(10,0,0)*A(0,-math.pi/2,0))
    local onward=door(C(20,0,10)*A(0,math.pi,0))
    wall(C(20,0,-10),20) wall(C(20,0,30),20)
    wall(C(30,0,10)*A(0,math.pi/2,0),40)
    wall(C(10,0,20)*A(0,math.pi/2,0),20)
    block(C(20,-.16,10),20,.3,40,"373538",Enum.Material.Slate)
    block(C(20,10,10),20,.25,40,"171f22")
    local function chair(cf)
        block(cf*C(0,1.39,.32),2.85,.26,1.44,"573e32")
        block(cf*C(0,2.62,1.02),2.8,2.3,.18,"724932")
        for x=-1,1,2 do
            for z=-1,1,2 do block(cf*C(x,.7,.32+.58*z),.14,1.4,.14,"242629") end
        end
    end
    local function light(pos,color,power,range)
        local p=block(C(pos),2.6,.1,.53,color,Enum.Material.Neon)
        local l=Instance.new("PointLight",p)
        l.Color=p.Color l.Brightness=power l.Range=range
        return l,p
    end
    for i=1,3 do
        local x=12+i*4
        chair(C(x,0,-4)*A(0,math.pi,0))
        local tag=block(C(x,5.7,-9.7),3.35,.84,.15,"e5d6b5")
        S.ink(tag,Enum.NormalId.Back,string.format("%02d   %s",i,profiles and profiles[i][1]:match("%S+$"):upper() or ({"REIS","CRUZ","MELO"})[i]),"221f1a")
        light(V(x,7.7,-1),i==2 and "ffda99" or "b4def2",1.15,11)
    end
    light(V(12,8,1),"ffc788",1.45,11)
    light(V(20,8,10),"a4c6e1",1.3,12)
    block(C(20,3,20),6,.23,3,"4b4640",Enum.Material.Wood)
    for i=-1,1,2 do block(C(20+i*2.6,1.5,20),.22,3,2.8,"252326") end
    chair(C(20,0,15.14)*A(0,math.pi,0))
    chair(C(20,0,24.86))
    block(C(20,5.5,29.7),10,4,.18,"142026",Enum.Material.Glass)
    S.rod(room,V(20,10,20),V(20,7.3,20),.07,"171818")
    S.oval(room,C(20,7.3,20),3,.43,3,"1c2327")
    local lamp,bulb=light(V(20,7,20),"ffe2aa",2.65,12)
    return function(a,b,on)
        enter(a) onward(-b) lamp.Enabled=on bulb.Transparency=on and 0 or 1
    end
end
