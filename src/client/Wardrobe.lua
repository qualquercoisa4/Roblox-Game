-- Tailored uniforms use the avatar's own mesh silhouette, with no catalog logos.
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local colors={
    [4]={"303335","252326","c99741"},
    {"633880","30263b","f4c974"},
    {"364763","202736","deb869"},
    {"9b522a","202b40","1e4444"},
}
local wardrobe={}
function wardrobe.describe(d,i,person)
    local c=person and person.palette or colors[i]
    d.TorsoColor=Color3.fromHex(c[1])
    d.LeftArmColor=d.TorsoColor d.RightArmColor=d.TorsoColor
    d.LeftLegColor=Color3.fromHex(c[2]) d.RightLegColor=d.LeftLegColor
end
function wardrobe.fit(m,i,person)
    local c=person and person.palette or colors[i]
    for _,o in ipairs(m:GetChildren()) do
        if o:IsA("Clothing") or o:IsA("ShirtGraphic") then o:Destroy() end
    end
    local body=m:FindFirstChildOfClass("BodyColors")
    if body then
        body.TorsoColor3=Color3.fromHex(c[1])
        body.LeftArmColor3=body.TorsoColor3 body.RightArmColor3=body.TorsoColor3
        body.LeftLegColor3=Color3.fromHex(c[2]) body.RightLegColor3=body.LeftLegColor3
    end
    wardrobe.trim(m,i,person)
    local upper=m.UpperTorso
    local w,h,d=upper.Size.X,upper.Size.Y,upper.Size.Z
    local function piece(name,x,y,b,a,col,roll,depth)
        local p=Instance.new("Part")
        p.Name=name p.Size=V(w*b,h*a,.055) p.CanCollide=false p.Massless=true
        p.Color=Color3.fromHex(col) p.Material=Enum.Material.SmoothPlastic
        local cf=C(x*w,y*h,-d*.49-(depth or 0))*A(0,0,roll or 0)
        p.CFrame=upper.CFrame*cf p.Parent=m
        local joint=Instance.new("Weld")
        joint.Part0=upper joint.Part1=p joint.C0=cf joint.Parent=p
    end
    local style=person and person.style or i
    if style==1 then
        piece("Silk",-.045,.20,.13,.48,"edb65c",-.48,.01)
        piece("Fold",.074,.28,.10,.39,"f0cb87",.54,.03)
        piece("Pin",.012,.12,.068,.11,c[3],.77,.061)
    elseif style==2 then
        piece("Placket",0,0,.038,.95,"16302a")
        piece("Pocket",.208,.045,.183,.25,"183a30")
        piece("Badge",.208,.127,.139,.065,c[3],0,.035)
        for j=1,3 do piece("Stud",0,.44-j*.21,.032,.052,c[3],0,.03) end
    elseif style==4 and person then
        piece("Apron",0,-.13,.79,.72,c[3],0,.013)
        piece("Apron neck",0,.25,.15,.31,c[3],0,.012)
        piece("Pocket",.13,-.27,.29,.17,c[2],0,.041)
    else
        for _,s in ipairs({-1,1}) do
            piece("Collar",s*.08,.34,.101,.31,"e2e5df",-s*.61,.015)
            piece("Lapel",s*.172,.136,.078,.62,"182f51",-s*.43)
        end
        piece("Bow",0,.25,.29,.103,c[3],0,.031)
        piece("Knot",0,.26,.091,.139,c[3],.78,.063)
        piece("Pocket square",.28,.08,.117,.046,"f4e8d1",.12,.018)
    end
end
function wardrobe.trim(m,i,person)
    local skin=not person and i==2 and Color3.fromHex("1d1e24") or m.Head.Color
    for _,side in ipairs({"Left","Right"}) do
        m[side.."Hand"].Color=skin
        m[side.."Foot"].Color=Color3.fromHex("241d20")
    end
end
return wardrobe
