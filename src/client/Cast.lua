local players=game:GetService("Players")
local C,V=CFrame.new,Vector3.new
-- Torso, right/left arm, right/left leg. Standard segmented avatar packages.
local woman={86499666,86499698,86499716,86499753,86499793}
local man={86500008,86500036,86500054,86500064,86500078}
local specs={
    {"Lia Prado","bd805c",woman,15824170930,.99,.87,.68},
    {"Rui Alves","774531",man,295456068,1.05,1,.12},
    {"Caio Luz","f0c095",man,376548738,1.02,.89,.73},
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
    cam.CFrame=CFrame.lookAt(head:PointToWorldSpace(V(.18,0,-5.7)),head.Position-V(0,.39,0))
    cam.FieldOfView=35
    view.CurrentCamera=cam
    view.Visible=false
    return view
end
return function(room,i)
    local spec=specs[i]
    local d=Instance.new("HumanoidDescription")
    if not spec then return build(d) end
    d.HeightScale=spec[5]
    d.WidthScale=spec[6] d.DepthScale=spec[6]
    d.BodyTypeScale=.82 d.ProportionScale=spec[7] d.HeadScale=.96
    d.Head=10638267973
    d.HairAccessory=tostring(spec[4])
    for n,key in ipairs({"Torso","RightArm","LeftArm","LeftLeg","RightLeg"}) do
        d[key]=spec[3][n]
    end
    for _,name in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
        d[name.."Color"]=Color3.fromHex(spec[2])
    end
    local wardrobe=require(script.Parent.Wardrobe)
    wardrobe.describe(d,i)
    local ok,m=pcall(build,d)
    if ok and not m:FindFirstChildOfClass("Accessory") then
        m:Destroy()
        ok,m=false,"Missing hair"
    end
    if not ok then
        warn("Retrying case avatar with standard hair",spec[1],m)
        d.HairAccessory=i==1 and "636977107" or "376548738"
        ok,m=pcall(build,d)
        if not ok then
            d.Head=0
            ok,m=pcall(build,d)
            if not ok then
                d.HairAccessory=""
                m=build(d)
            end
        end
    end
    m.Name=spec[1]
    wardrobe.fit(m,i)
    local pose=require(script.Parent.Rig)(m,i)
    m.Parent=room
    pose(C(12+4*i,0,-4)*CFrame.Angles(0,math.pi,0),0,0,0,0,0,0)
    local express=require(script.Parent.Expression)(m,i)
    express(0,0,nil,1)
    local photo=portrait(m)
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({m,photo}) end) end)
    return {model=m,pose=function(base,t,sit,walk,shock,study,performance,dt)
        local v=express(t,shock,performance,dt)
        pose(base,t,sit,walk,shock,study,v.mouth,v)
    end,photo=photo}
end
