local players=game:GetService("Players")
local C,V=CFrame.new,Vector3.new
local specs={
    {"Lia Prado","bd805c",144076759,129458426,.96},
    {"Rui Alves","774531",855776103,855782781,1.05},
    {"Caio Luz","f0c095",855766176,855781078,1},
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
    d.Shirt=spec[3] d.Pants=spec[4]
    for _,name in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
        d[name.."Color"]=Color3.fromHex(spec[2])
    end
    local ok,m=pcall(build,d)
    if not ok then
        d.Shirt=0 d.Pants=0
        m=build(d)
    end
    m.Name=spec[1]
    require(script.Parent.Wardrobe)(m,i)
    local pose=require(script.Parent.Rig)(m,i)
    m.Parent=room
    pose(C(12+4*i,0,-4)*CFrame.Angles(0,math.pi,0),0,0,0,0,0,0)
    local express=require(script.Parent.Expression)(m,i)
    express(0,0,0)
    local photo=portrait(m)
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({m,photo}) end) end)
    return {model=m,pose=function(base,t,sit,walk,shock,study,talk)
        pose(base,t,sit,walk,shock,study,talk)
        express(t,shock,talk)
    end,photo=photo}
end
