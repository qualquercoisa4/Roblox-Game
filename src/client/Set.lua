local S={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local rgb=Color3.fromHex
local mat=Enum.Material
local function part(parent,name,cf,size,color,material)
    local p=Instance.new("Part")
    p.Name=name
    p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
    p.Size=size p.CFrame=cf p.Color=rgb(color)
    p.Material=material or mat.SmoothPlastic
    p.Parent=parent
    return p
end
S.part=part
function S.oval(parent,cf,x,y,z,color,material)
    local p=part(parent,"Detail",cf*A(0,0,math.pi/2),V(y,x,z),color,material)
    p.Shape=Enum.PartType.Cylinder
    return p
end
function S.rod(parent,a,b,width,color,material)
    local p=part(parent,"Stem",CFrame.lookAt((a+b)/2,b)*A(0,math.pi/2,0),V((a-b).Magnitude,width,width),color,material)
    p.Shape=Enum.PartType.Cylinder
    return p
end
function S.ink(p,face,str,color,angle)
    local gui=Instance.new("SurfaceGui")
    gui.Face=face
    gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
    gui.CanvasSize=Vector2.new(600,150)
    gui.LightInfluence=.3
    gui.Parent=p
    local t=Instance.new("TextLabel")
    t.Text=str t.Font=Enum.Font.Code t.TextScaled=true
    t.BackgroundTransparency=1 t.TextColor3=rgb(color)
    t.Size=UDim2.fromScale(.96,.9) t.Position=UDim2.fromScale(.02,.05)
    t.Rotation=angle or 0 t.Parent=gui
    return t
end
function S.office(room,L)
    local function block(cf,x,y,z,color,m)
        return part(room,"Office",cf,V(x,y,z),color,m)
    end
    local function oval(cf,x,y,z,color,m) return S.oval(room,cf,x,y,z,color,m) end
    local function light(pos,col,str,range)
        local base=block(C(pos),.05,.05,.05,col)
        base.Transparency=1
        local l=Instance.new("PointLight")
        l.Color=rgb(col) l.Range=range l.Brightness=str l.Parent=base
        return l
    end
    local brass,wood,metal="b58a51",mat.Wood,mat.Metal
    local front,top=Enum.NormalId.Back,Enum.NormalId.Top
    block(C(0,-.16,0),22,.3,22,"362823",mat.WoodPlanks)
    block(C(0,11,0),22,.4,22,"19191b")
    for i=0,3 do
        local wall=A(0,i*math.pi/2,0)*C(0,0,-10)
        block(wall*C(0,5,0),20.4,11,.25,"263238",mat.Concrete)
        block(wall*C(0,1.4,.17),20.2,2.8,.16,"39291f",wood)
        block(wall*C(0,2.87,.29),20,.15,.27,"68513b",wood)
        for j=-9,9,2 do block(wall*C(j,1.4,.3),.1,2.8,.1,"5e4431",wood) end
    end
    -- Cool window and horizontal slats behind the chair.
    local window=C(-9.65,5.7,-1)*A(0,math.pi/2,0)
    block(window,8,5.4,.1,"335373",mat.Neon)
    for i=-9,9 do
        block(window*C(0,i*.29,.17)*A(.38,0,0),8.2,.16,.24,"121e29",wood)
    end
    for i=-1,1 do block(window*C(i*4,0,.26),.16,5.65,.18,"10191d",wood) end
    light(V(-6,5,-1),"83caff",2.5,11)
    light(V(1.8,6,2.6),"ffc589",1.75,9)
    light(V(-1,7.4,1),"ffdeb2",1.25,10)
    -- Steel drawers and evidence wall.
    for i=0,2 do
        local cf=C(-7.8,0,4.5+i*1.9)*A(0,math.pi/2,0)
        block(cf*C(0,2.9,0),1.86,5.8,2.25,"243031",metal)
        for j=1,4 do
            local f=cf*C(0,j*1.4-.65,1.16)
            block(f,1.69,1.29,.1,"3a4540",metal)
            block(f*C(0,.25,.07),.64,.23,.04,"ac9978")
            block(f*C(0,-.1,.11),.65,.09,.16,brass,metal)
        end
    end
    block(C(.5,5.6,-9.57),8.8,4.5,.3,"503826",wood)
    block(C(.5,5.6,-9.39),8.4,4.1,.1,"805735",mat.Fabric)
    local last
    for i=1,10 do
        local f=C(-2.84+(i-1)%5*1.63,4.63+math.floor((i-1)/5)*1.84+.23*math.sin(4*i),-9.27)*A(0,0,.22*math.sin(i))
        block(f,1.01,1.31,.04,"d6c4a5")
        block(f*C(0,.17,.03),.82,.74,.02,i%2==0 and "28343a" or "524641")
        local pin=(f*C(0,.56,.08)).Position
        if last then S.rod(room,last,pin,.032,"a12821") end
        block(C(pin),.1,.1,.09,"ab2725")
        last=pin
    end
    light(V(2,6,-7),"e5b470",.7,7)
    -- Desk, leather blotter, brass edging.
    local desk=C(0,2.83,-4.48)
    block(desk,9.4,.32,4.48,"673d26",wood)
    for _,x in ipairs({-3.65,3.65}) do block(C(x,1.34,-4.6),1.7,2.68,3.96,"352119",wood) end
    block(desk*C(0,0,2.25),9.4,.038,.035,brass,metal)
    block(desk*C(0,.18,0),6.25,.035,3.62,"151e20",mat.Fabric)
    for _,z in ipairs({-1.74,1.74}) do block(desk*C(0,.205,z),6.1,.012,.016,brass) end
    -- Banker's lamp with a green glass shade.
    local x,z=-3.51,-5.6
    oval(C(x,3.08,z),1.2,.16,1.2,brass,metal)
    oval(C(x,3.18,z),.77,.13,.77,"674328",metal)
    S.rod(room,V(x,3.2,z),V(x,5.34,z),.105,brass,metal)
    S.rod(room,V(x,5.32,z),V(x+.35,5.32,z+.65),.12,brass,metal)
    local lamp=C(x+.35,5.2,z+.65)*A(0,.28,0)
    for i=-4,4 do
        local a=i*.34
        block(lamp*C(0,.45*math.cos(a),.45*math.sin(a))*A(a,0,0),1.91,.06,.175,"126044",mat.Glass)
    end
    block(lamp*C(0,-.03,0),1.94,.06,.98,brass,metal)
    block(lamp*C(0,-.085,0),1.8,.055,.84,"ffedb0",mat.Neon)
    light(V(-2.64,4.84,-4.81),"ffd08a",3.1,8.6)
    S.rod(room,V(-4,5.1,-4.58),V(-4,4.46,-4.58),.026,brass)
    -- Stacked bound journals and coffee.
    for i=1,4 do
        local f=C(3.59,3+i*.21,-5.49)*A(0,.11*i,0)
        block(f,1.45,.2,1.81,i%2==0 and "572823" or "213438",wood)
        block(f*C(0,0,.04),1.41,.127,1.83,"b49c79")
    end
    oval(C(3.59,3.43,-3.55),.79,.86,.79,"bab29d")
    oval(C(3.59,3.866,-3.55),.69,.018,.69,"29150e")
    block(C(4.01,3.48,-3.55),.34,.41,.1,"bdb19b")
    local files={}
    for i=1,3 do
        local f=C((i-2)*1.91,3.07,-4.47+(i==2 and .22 or 0))*A(0,(i-2)*-.127,0)
        files[i]=f
        block(f,1.69,.042,2.39,"87552f")
        local labels={L("PERÍCIA","FORENSICS"),L("REGISTROS","RECORDS"),L("SUSPEITOS","SUSPECTS")}
        block(f*C(0,.1,0),1.7,.048,2.37,i==2 and "deb679" or "c69960")
        block(f*C(-.47,.099,-1.24),.75,.05,.22,"c69960")
        local function stamp(dx,dz,w,h,str,col,rotation)
            local b=block(f*C(dx,.132,dz)*A(0,rotation or 0,0),w,.009,h,"eedabb")
            S.ink(b,top,str,col)
        end
        stamp(0,-.69,1.37,.32,labels[i],"a22318",.065)
        stamp(-.12,.73,1.32,.26,"014   /   0"..i,"36261b")
        for j=1,4 do block(f*C(-.25,.137,-.23+j*.117),.88,.009,.018,"795637") end
        block(f*C(.53,.137,.23)*A(0,-.12,0),.49,.018,.67,"eee3cc")
        block(f*C(.53,.15,.19)*A(0,-.12,0),.416,.011,.49,"384045")
        block(f*C(.54,.166,.12),.155,.014,.162,"171e23").Shape=Enum.PartType.Ball
        block(f*C(.54,.166,.3),.32,.014,.17,"171e23")
        block(f*C(-.55,.152,-1.05),.044,.03,.41,"bbbdb6",metal)
    end
    return files
end
return S

