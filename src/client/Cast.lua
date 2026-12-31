local players=game:GetService("Players")
local C,V= CFrame.new,Vector3.new
local specs={
    {"Lia Prado","bd805c",636977107,20418658,144076759,129458426,.96},
    {"Rui Alves","774531",62234425,31117267,855776103,855782781,1.05},
    {"Caio Luz","f0c095",376548738,23219981,855766176,855781078,1},
}
local function build(desc)
    return players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15)
end
local function portrait(model)
    local view=Instance.new("ViewportFrame")
    view.Size=UDim2.fromScale(1,1)
    view.BackgroundColor3=Color3.fromHex("526164")
    view.Ambient=Color3.fromRGB(183,171,155)
    view.LightColor=Color3.fromRGB(255,232,195)
    view.LightDirection=V(-1,-1,1)
    local world=Instance.new("WorldModel",view)
    local clone=model:Clone()
    clone.Parent=world
    clone:PivotTo(C())
    for _,p in ipairs(clone:GetDescendants()) do
        if p:IsA("BasePart") then p.Anchored=true end
    end
    local cam=Instance.new("Camera",view)
    local head=clone.Head.CFrame
    cam.CFrame=CFrame.lookAt(head:PointToWorldSpace(V(.22,0,-5)),head.Position-V(0,.28,0))
    cam.FieldOfView=34
    view.CurrentCamera=cam
    return view
end
return function(room,i)
    local spec=specs[i]
    local d=Instance.new("HumanoidDescription")
    if spec then
        d.HeightScale=spec[7]
        d.HairAccessory=tostring(spec[3])
        d.Face=spec[4] d.Shirt=spec[5] d.Pants=spec[6]
        for _,name in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
            d[name.."Color"]=Color3.fromHex(spec[2])
        end
    end
    local ok,m=pcall(build,d)
    if not ok then
        d.Shirt=0 d.Pants=0
        d.TorsoColor=Color3.fromHex(({"783831","373c42","254369"})[i] or "513f30")
        d.LeftLegColor=Color3.fromHex("212831") d.RightLegColor=d.LeftLegColor
        ok,m=pcall(build,d)
        if not ok then
            d.Face=0 d.HairAccessory=""
            m=build(d)
        end
    end
    if not spec then return m end
    m.Name=spec[1]
    local photo=portrait(m)
    local pose=require(script.Parent.Rig)(m,i)
    m.Parent=room
    pose(C(20,0,-4),0,1,0,0,0,0)
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({m,photo}) end) end)
    return {model=m,pose=pose,photo=photo}
end
