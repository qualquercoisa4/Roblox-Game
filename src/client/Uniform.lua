-- Tailor a uniform to the local cinematic copy before its weld graph is built.
local palettes={
    {"674f40","403127","302e32","b78355"},
    {"465768","28394a","782d35","c3cfda"},
    {"303e48","192934","bd9449","e8be64"},
    {"242330","403446","813949","ffd573"}
}
return function(model,player)
    local torso=model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
    if not torso then return end
    local w,h,d=torso.Size.X,torso.Size.Y,torso.Size.Z
    local accents={}
    local function piece(name,x,y,width,height,angle,depth,color)
        local p=Instance.new("Part")
        p.Name=name p.CanCollide=false p.Massless=true
        p.Size=Vector3.new(w*width,h*height,.045)
        p.Material=Enum.Material.SmoothPlastic
        local cf=CFrame.new(w*x,h*y,-d*.50-depth)*CFrame.Angles(0,0,angle)
        p.CFrame=torso.CFrame*cf
        local joint=Instance.new("Weld")
        joint.Part0=torso joint.Part1=p joint.C0=cf joint.Parent=p
        p.Parent=model
        accents[p]=color
    end
    piece("Shirt",0,.11,.27,.70,0,.005,"f2eee3")
    for _,side in ipairs({-1,1}) do
        piece("Lapel",side*.147,.14,.082,.63,-side*.31,.036,2)
        piece("Collar",side*.069,.37,.105,.17,side*.47,.047,"fffaf0")
    end
    piece("Tie",0,.055,.074,.55,0,.061,3)
    piece("Knot",0,.30,.075,.102,.785,.078,3)
    piece("Pocket",.31,.048,.185,.045,0,.018,2)
    for i=1,4 do piece("Rank"..i,.31,.04+i*.047,.115,.026,0,.025,4) end
    for i=1,2 do piece("Button",0,-.19-i*.11,.028,.036,0,.025,4) end
    local body=model:FindFirstChildOfClass("BodyColors")
    local function dress()
        local level=player:GetAttribute("RankLevel") or 1
        local colors=palettes[level]
        local coat,sleeves,trousers=Color3.fromHex(colors[1]),Color3.fromHex("e6e4dc"),Color3.fromHex("24262e")
        if body then
            body.TorsoColor3=coat body.LeftArmColor3=sleeves body.RightArmColor3=sleeves
            body.LeftLegColor3=trousers body.RightLegColor3=trousers
        end
        for _,p in ipairs(model:GetChildren()) do
            if p:IsA("BasePart") then
                if p.Name:match("Torso$") then p.Color=coat
                elseif p.Name:match("Arm$") then p.Color=sleeves
                elseif p.Name:match("Leg$") or p.Name:match("Foot$") then p.Color=trousers end
            end
        end
        for p,index in pairs(accents) do
            p.Color=Color3.fromHex(colors[index] or index)
            local stripe=tonumber(p.Name:match("^Rank(%d)$"))
            if stripe then p.Transparency=stripe>level and 1 or 0 end
        end
    end
    dress()
    -- Keep opaque fabric underneath at all times, including on nonstandard rigs.
    if body and (model:FindFirstChild("LeftUpperLeg") or model:FindFirstChild("Left Leg")) then
        local garments={Shirt=true,Pants=true,Jacket=true,Sweater=true,TShirt=true,Shorts=true,DressSkirt=true}
        for _,o in ipairs(model:GetChildren()) do
            if o:IsA("Clothing") or o:IsA("ShirtGraphic") or (o:IsA("Accessory") and garments[o.AccessoryType.Name]) then o:Destroy() end
        end
    end
    local conn=player:GetAttributeChangedSignal("RankLevel"):Connect(dress)
    model.Destroying:Connect(function() conn:Disconnect() end)
end
