local players=game:GetService("Players")
local C,V=CFrame.new,Vector3.new
local specs={
    {"Lia Prado","bd805c",636977107,20418658,144076759,129458426,.96},
    {"Rui Alves","774531",62234425,31117267,855776103,855782781,1.05},
    {"Caio Luz","f0c095",376548738,23219981,855766176,855781078,1},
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
    return view,clone.Head
end
return function(room,i)
    local spec=specs[i]
    local d=Instance.new("HumanoidDescription")
    if not spec then return build(d) end
    d.HeightScale=spec[7]
    d.HairAccessory=tostring(spec[3])
    d.Face=spec[4]
    d.Shirt=spec[5] d.Pants=spec[6]
    for _,name in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
        d[name.."Color"]=Color3.fromHex(spec[2])
    end
    local ok,m=pcall(build,d)
    if not ok then
        d.Shirt=0 d.Pants=0
        ok,m=pcall(build,d)
        if not ok then
            d.Face=0
            ok,m=pcall(build,d)
            if not ok then d.HairAccessory="" m=build(d) end
        end
    end
    m.Name=spec[1]
    require(script.Parent.Wardrobe)(m,i)
    local pose=require(script.Parent.Rig)(m,i)
    m.Parent=room
    pose(C(12+4*i,0,-4)*CFrame.Angles(0,math.pi,0),0,0,0,0,0,0)
    local photo,copy=portrait(m)
    local function decal(head)
        local f=head:FindFirstChildOfClass("Decal") or Instance.new("Decal")
        f.Name="face" f.Face=Enum.NormalId.Front f.Parent=head
        return f
    end
    local live,still=decal(m.Head),decal(copy)
    local initial=live.Texture
    local faces=game:GetService("ReplicatedStorage"):WaitForChild("CaseFaces",5)
    local function express(scared)
        local normal=faces and faces:GetAttribute("Face"..i) or initial
        local texture=scared and faces and faces:GetAttribute("Face4") or normal
        if live.Texture~=texture then live.Texture=texture end
        if still.Texture~=normal then still.Texture=normal end
    end
    express(false)
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({m,photo}) end) end)
    return {model=m,pose=function(base,t,sit,walk,shock,study,talk)
        express(shock>.24)
        pose(base,t,sit,walk,shock,study,talk)
    end,photo=photo}
end
