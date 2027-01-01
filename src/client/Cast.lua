local players=game:GetService("Players")
local C,V=CFrame.new,Vector3.new
-- Torso, right/left arm, right/left leg. Standard segmented avatar packages.
local woman={86499666,86499698,86499716,86499753,86499793}
local man={86500008,86500036,86500054,86500064,86500078}
-- Each dynamic head has its own matching rigged eyebrow accessory.
local specs={
    [4]={"Det. Torres","835135",man,9243992729,.96,.93,.2,10725826963,10725837187,.2},
    {"Bia Reis","e0a57b",woman,15824170930,.85,.84,.50,10725626210,10725634831,.27},
    {"Nilo Cruz","955738",man,376548738,.93,1.02,.05,10725826963,10725837187,.18},
    {"Davi Melo","ab704a",man,295456068,.89,.83,.62,11180212350,11180217534,.35},
}
local function build(desc)
    return players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15)
end
local function portrait(m)
    local view=Instance.new("ViewportFrame")
    view.BackgroundColor3=Color3.fromHex("516267")
    view.Ambient=Color3.fromRGB(181,169,155)
    view.LightColor=Color3.fromRGB(255,238,212)
    view.LightDirection=V(-1,-1,1)
    local world=Instance.new("WorldModel",view)
    local clone=m:Clone()
    clone.Parent=world
    local cam=Instance.new("Camera",view)
    local head=clone.Head.CFrame
    cam.CFrame=CFrame.lookAt(head:PointToWorldSpace(V(.1,0,-5.9)),head.Position-V(0,.56,0))
    cam.FieldOfView=35
    view.CurrentCamera=cam
    view.Visible=false
    return view
end
return function(room,i,basic,person)
    local spec=person and {person.name,person.skin,person.female and woman or man,person.hair,person.height,person.width,person.shape,person.female and 10725626210 or person.pose==3 and 11180212350 or 10725826963,person.female and 10725634831 or person.pose==3 and 11180217534 or 10725837187,.28} or specs[i]
    local d=Instance.new("HumanoidDescription")
    if not spec then return build(d) end
    d.HeightScale=spec[5]
    d.WidthScale=spec[6] d.DepthScale=spec[6]
    d.BodyTypeScale=spec[10] d.ProportionScale=spec[7] d.HeadScale=.96
    d.Head=basic and 0 or spec[8]
    if not basic then d.HairAccessory=tostring(spec[4]) end
    for n,key in ipairs({"Torso","RightArm","LeftArm","LeftLeg","RightLeg"}) do
        if not basic then d[key]=spec[3][n] end
    end
    for _,name in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
        d[name.."Color"]=Color3.fromHex(spec[2])
    end
    local wardrobe=require(script.Parent.Wardrobe)
    wardrobe.describe(d,i,person)
    local brows=not basic and pcall(function()
        d:SetAccessories({{AssetId=spec[9],AccessoryType=Enum.AccessoryType.Eyebrow,Order=1,IsLayered=true}},false)
    end)
    local ok,m=pcall(build,d)
    if not ok and brows then
        pcall(function() d:SetAccessories({},false) end)
        ok,m=pcall(build,d)
    end
    local function hasHair()
        for _,o in ipairs(m:GetChildren()) do
            if o:IsA("Accessory") and (o.AccessoryType==Enum.AccessoryType.Hair or o:FindFirstChild("HairAttachment",true)) and o:FindFirstChild("Handle") then return true end
        end
        return false
    end
    for _,hair in ipairs(basic and {} or (person and person.female or not person and i==1) and {6036042424,15824170930} or {376548738,9243992729}) do
        if ok and hasHair() then break end
        if ok then m:Destroy() end
        warn("Retrying hair",spec[1],hair)
        d.HairAccessory=tostring(hair)
        pcall(function() d:SetAccessories({},false) end)
        ok,m=pcall(build,d)
    end
    if not ok then
        d.Head=0
        ok,m=pcall(build,d)
        if not ok then d.HairAccessory="" m=build(d) end
    end
    m.Name=spec[1]
    wardrobe.fit(m,i,person)
    local style=person and person.pose or (i==4 and 2 or i)
    local pose=require(script.Parent.Rig)(m,style)
    m.Parent=room
    -- BodyColors can repaint the hands when the model enters Workspace.
    wardrobe.trim(m,i,person)
    task.defer(function() if m.Parent then wardrobe.trim(m,i,person) end end)
    pose(C(12+4*i,0,-4)*CFrame.Angles(0,math.pi,0),0,1,0,0,0,0)
    local express=require(script.Parent.Expression)(m,style,person and person.mood)
    express(0,0,nil,1)
    local photo=portrait(m)
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({m,photo}) end) end)
    return {model=m,pose=function(base,t,sit,walk,shock,study,performance,dt)
        local v=express(t,shock,performance,dt)
        pose(base,t,sit,walk,shock,study,v.mouth,v)
    end,photo=photo,voice=person and person.voice}
end
