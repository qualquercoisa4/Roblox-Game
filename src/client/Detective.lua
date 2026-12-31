local S=require(script.Parent.Set)
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi,sin,cos=math.pi,math.sin,math.cos
local function new(room,model)
    local function part(size,color)
        return S.part(room,"Costume",C(),size,color)
    end
    local function cyl(x,y,z,c)
        return S.oval(room,C(),x,y,z,c)
    end
    local skin="efb64e"
    local r15=false
    local extras={}
    if model then
        local hum=model:FindFirstChildOfClass("Humanoid")
        r15=hum and hum.RigType==Enum.HumanoidRigType.R15
        if hum then
            hum.RequiresNeck=false
            hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
            hum.EvaluateStateMachine=false
        end
        local old=model:FindFirstChild("Head")
        if old then skin=old.Color:ToHex() end
        -- Bind each accessory to the body part used by the original rig.
        for _,item in ipairs(model:GetChildren()) do
            if item:IsA("Accessory") then
                local handle=item:FindFirstChild("Handle")
                local weld=handle and handle:FindFirstChild("AccessoryWeld")
                local owner=weld and (weld.Part0==handle and weld.Part1 or weld.Part0)
                if not owner and handle then
                    local att=handle:FindFirstChildOfClass("Attachment")
                    for _,b in ipairs(model:GetChildren()) do
                        if att and b:IsA("BasePart") and b:FindFirstChild(att.Name) then owner=b break end
                    end
                end
                owner=owner or old
                for _,piece in ipairs(item:GetDescendants()) do
                    if owner and piece:IsA("BasePart") then
                        table.insert(extras,{piece,owner,owner.CFrame:ToObjectSpace(piece.CFrame)})
                    end
                end
            end
        end
        for _,v in ipairs(model:GetDescendants()) do
            if v:IsA("BasePart") then
                v.Anchored=true v.CanCollide=false v.CanQuery=false v.CanTouch=false
                if v.Name=="HumanoidRootPart" then v.Transparency=1 end
            elseif v:IsA("JointInstance") or v:IsA("WeldConstraint") or v:IsA("LuaSourceContainer") then v:Destroy() end
        end
        model.Parent=room
    end
    local function body(name,size,color)
        local b=model and model:FindFirstChild(name)
        if b and b:IsA("BasePart") then
            -- Preserve original mesh dimensions.
            return b
        end
        return part(size,color)
    end
    local torso=body(r15 and "UpperTorso" or "Torso",V(1.92,r15 and 1.52 or 2,.98),"ac8659")
    local pelvis=r15 and body("LowerTorso",V(1.85,.52,.94),"583d2b")
    local arms,legs={},{}
    for _,side in ipairs({-1,1}) do
        local key=side<0 and "Right" or "Left"
        arms[side]={
            body(r15 and key.."UpperArm" or key.." Arm",V(.8,1,.81),"b59063"),
            body(key.."LowerArm",V(.71,1,.74),"b59063"),
            body(key.."Hand",V(.57,.51,.59),skin)}
        legs[side]={
            body(r15 and key.."UpperLeg" or key.." Leg",V(.89,1,.91),"604c39"),
            body(key.."LowerLeg",V(.79,1,.79),"5b4735"),
            body(key.."Foot",V(.82,.43,1.06),"251e1c")}
        if model and not r15 then
            for j=2,3 do arms[side][j]:Destroy() legs[side][j]:Destroy() end
        elseif not r15 then
            arms[side][2].Color=arms[side][1].Color
            legs[side][2].Color=legs[side][1].Color
        end
    end
    local function group()
        local items={}
        local function mount(p,cf)
            items[#items+1]={p,cf}
            return p
        end
        local function pose(cf)
            for _,pair in ipairs(items) do pair[1].CFrame=cf*pair[2] end
        end
        return mount,pose
    end
    local head,moveHead=group()
    local original=model and model:FindFirstChild("Head")
    local eyes={}
    if original then head(original,C()) end
    local decal=original and original:FindFirstChild("face")
    local classic=decal and decal:IsA("Decal") and decal.Face==Enum.NormalId.Front
    local controls=original and original:FindFirstChildOfClass("FaceControls")
    if controls then
        pcall(function()
            controls.LeftBrowLowerer=.8
            controls.RightOuterBrowRaiser=.95
            controls.LeftEyeClosed=.25
            controls.RightLipCornerPuller=.3
        end)
    elseif classic or not model then
    local depth=.747
    if original then
        decal.Transparency=1
        depth=original.Size.Z*.5+.012
        local m=original:FindFirstChildOfClass("SpecialMesh")
        if m and m.MeshType==Enum.MeshType.Head then depth=original.Size.Z*m.Scale.Z*.5+.012 end
    else
        local h=head(part(V(1.28,1.22,1.28),skin),C())
        local mesh=Instance.new("SpecialMesh")
        mesh.MeshType=Enum.MeshType.Head mesh.Scale=V(1.16,1.09,1.16) mesh.Parent=h
    end
    local scale=original and original.Size.Y or 1
    local face=head(part(V(1.09*scale,.85*scale,.012),"251b16"),C(0,-.035,-depth))
    face.Transparency=1
    local gui=Instance.new("SurfaceGui")
    gui.Face=Enum.NormalId.Front gui.CanvasSize=Vector2.new(360,280) gui.LightInfluence=.12 gui.Parent=face
    local function mark(x,y,w,d,angle)
        local b=Instance.new("Frame")
        b.AnchorPoint=Vector2.new(.5,.5)
        b.Position=UDim2.fromOffset(x,y) b.Size=UDim2.fromOffset(w,d)
        b.Rotation=angle b.BorderSizePixel=0 b.BackgroundColor3=Color3.fromRGB(32,21,15)
        local c=Instance.new("UICorner") c.CornerRadius=UDim.new(1,0) c.Parent=b
        b.Parent=gui
        return b
    end
    for i=-1,1,2 do
        local x=180+84*i
        mark(x,64-i*10,105,15,-i*15)
        mark(x,96,88,10,-i*3)
        eyes[#eyes+1]=mark(x+7,114,31,41,0)
    end
    mark(188,218,117,11,-6) mark(244,220,23,9,39) mark(187,241,43,5,-4)
    end
    if not model then
    local hat=C(0,.55,.015)*A(-.065,0,.073)
    local function hatPart(cf,x,y,z,color)
        head(cyl(x,y,z,color),hat*cf*A(0,0,pi/2))
    end
    hatPart(C(),2.23,.095,2,"68452f")
    hatPart(C(0,.25,0),1.62,.53,1.55,"805438")
    hatPart(C(0,.54,0),1.49,.135,1.39,"785037")
    hatPart(C(0,.16,0),1.644,.186,1.573,"30211d")
    head(part(V(.22,.14,.035),"c29659"),hat*C(-.27,.16,-.75)*A(0,.3,0))
    end
    local chair,moveChair=group()
    chair(part(V(2.93,.34,2.31),"38201c"),C(0,1.35,.03))
    chair(part(V(2.65,2.85,.33),"472a20"),C(0,2.72,.82)*A(.1,0,0))
    for i=-1,1,2 do
        chair(part(V(.14,2.96,.38),"6b4833"),C(i*1.32,2.72,.82)*A(.1,0,0))
        for j=1,6 do chair(part(V(.07,.066,.06),"bc9156"),C(i*1.31,1.48+j*.41,.435+j*.041)) end
    end
    cyl(.31,1.2,.31,"413a32").CFrame=C(0,.63,0)*A(0,0,pi/2)
    cyl(1.9,.16,1.9,"2b2926").CFrame=C(0,.09,0)*A(0,0,pi/2)
    local book,moveBook=group()
    book(part(V(1.07,1.27,.105),"49261b"),C())
    book(part(V(.989,1.18,.11),"ecd8ac"),C(0,0,.083))
    for i=1,10 do
        book(part(V(.832,.012,.008),"94856a"),C(0,.55-i*.102,.144))
        book(part(V(.115,.031,.21),"31251e"),C(.495,.55-i*.102,.037))
    end
    book(part(V(.012,1,.008),"b67360"),C(-.326,0,.148))
    local pen,movePen=group()
    local function ink(y,w,len,color)
        pen(cyl(w,len,w,color),C(0,y,0)*A(0,0,pi/2))
    end
    ink(0,.092,1.01,"2153a8") ink(.49,.106,.23,"191e26") ink(.633,.06,.065,"cbb077")
    ink(-.47,.108,.235,"23262c") ink(-.624,.045,.098,"cda965")
    pen(part(V(.03,.31,.033),"d5ba85"),C(.051,.36,-.026))
    local detail,moveTorso=group()
    if not model then
        detail(part(V(.27,1.35,.053),"6a3024"),C(0,.11,-.505))
        detail(part(V(.29,.29,.058),"843a27"),C(0,.76,-.525)*A(0,0,pi/4))
        for _,i in ipairs({-1,1}) do
            detail(part(V(.32,1.36,.1),"d1ac7f"),C(.46*i,.35,-.56)*A(0,0,-i*.51))
            for j=1,2 do detail(part(V(.095,.095,.062),"4d3929"),C(i*.57,-.31*j,-.534)) end
        end
    end
    local function span(p,a,b)
        local d=b-a
        local v=p.Size
        local len=d.Magnitude+.18
        if not model and math.abs(v.Y-len)>.009 then p.Size=V(v.X,len,v.Z) end
        p.CFrame=CFrame.lookAt((a+b)*.5,b,V(0,0,1))*A(pi/2,0,0)
    end
    return function(t,k)
        local base=A(0,-pi*.5*(1-k),0)
        moveChair(base)
        local breath=.022*sin(2*t)
        local back=base*C(0,3.05+breath,-.12*(1-k))*A(-.135*(1-k),0,-.046*(1-k))
        torso.CFrame=back*C(0,r15 and .24 or 0,0)
        if pelvis then pelvis.CFrame=base*C(0,2.31,0) end
        moveTorso(back)
        local headCF=back*C(0,1.635,0)*A(-.125-.08*k,-.21*(1-k),.044*sin(t))
        moveHead(headCF)
        local blink=t%4.7
        for _,e in ipairs(eyes) do e.Size=UDim2.fromOffset(31,blink>4.56 and 5 or 41) end
        local tap=(.5+.5*cos(t*6.6))^3
        local nib=headCF*V(-.255,-.53,-.68-.135*(1-tap))
        local tip=nib:Lerp(base*V(-.68,3.45,-2.56),k)
        local penCF=C(tip)*base*A(.26-k*1.57,0,-.37+.14*tap*(1-k))
        movePen(penCF*C(0,-.665,0))
        local notebook=base*C(.87-.17*k,3.32-.21*k,-1.51-1.17*k)*A(-.46-1.11*k,-.27*(1-k),-.12)
        moveBook(notebook)
        for _,i in ipairs({-1,1}) do
            local arm=arms[i]
            local shoulder=back*V(1.23*i,.66,0)
            local elbow=base*V(i*(1.52-.22*k),2.86+.14*k,-.74-.5*k)
            local hand=i<0 and penCF*C(-.055,-.78,.145) or notebook*C(.47,-.24,.02)
            if model and not r15 then
                span(arm[1],shoulder,hand.Position)
            else
            span(arm[1],shoulder,elbow)
            span(arm[2],elbow,hand.Position)
            arm[3].CFrame=hand
            end
            local leg=legs[i]
            local cross=i==1 and (1-k) or 0
            local hip=base*V(.46*i,1.958,0)
            local knee=base*V(i*.61+cross*.31,1.73+cross*.86,-1.29)
            local foot=base*V(.62*i-1.42*cross,.34+cross*1.97,-1.42-.42*cross)
            if model and not r15 then
                span(leg[1],hip,foot)
            else
            span(leg[1],hip,knee)
            span(leg[2],knee,foot)
            leg[3].CFrame=C(foot)*base*A(0,cross*1.19,cross*1.22)*C(0,0,-.14)
            end
        end
        for _,link in ipairs(extras) do link[1].CFrame=link[2].CFrame*link[3] end
    end
end
return new

