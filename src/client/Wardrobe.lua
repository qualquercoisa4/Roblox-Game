local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local colors={
    {"862e47","30263b","f8d997"},
    {"394858","202736","deb869"},
    {"20477a","252f44","a33532"},
}
return function(m,i)
    local c=colors[i]
    local upper=m.UpperTorso
    local body=m:FindFirstChildOfClass("BodyColors")
    if body then
        body.TorsoColor3=Color3.fromHex(c[1])
        body.LeftLegColor3=Color3.fromHex(c[2]) body.RightLegColor3=body.LeftLegColor3
    end
    -- Fitted costume details stay attached to the same joint in the photo.
    local function piece(owner,cf,size,color,name)
        local p=Instance.new("Part")
        p.Name=name p.Size=size p.CanCollide=false p.Massless=true
        p.Color=Color3.fromHex(color) p.Material=Enum.Material.SmoothPlastic
        p.CFrame=owner.CFrame*cf p.Parent=m
        local w=Instance.new("Weld")
        w.Part0=owner w.Part1=p w.C0=cf w.Parent=p
        return p
    end
    local z=-upper.Size.Z/2
    for _,side in ipairs({"Left","Right"}) do
        local arm=m[side.."UpperArm"]
        arm.Color=Color3.fromHex(c[1])
        local sign=side=="Left" and 1 or -1
        piece(upper,C(sign*.28,.46,z-.055)*A(0,0,sign*-.54),V(.26,.63,.09),i==1 and "f6c497" or "e2e5df","Collar")
        piece(arm,C(0,-arm.Size.Y*.36,0),V(arm.Size.X+.035,.13,arm.Size.Z+.035),i==2 and c[3] or c[1],"Cuff")
    end
    if i==1 then
        piece(upper,C(0,.36,z-.16)*A(0,0,.75),V(.28,.28,.15),c[3],"Brooch")
        piece(upper,C(.14,.02,z-.12)*A(0,0,.32),V(.29,.61,.12),"ce6476","Scarf")
    elseif i==2 then
        piece(upper,C(.53,.05,z-.08),V(.4,.47,.1),"252f40","Pocket")
        piece(upper,C(.53,.13,z-.15),V(.28,.22,.07),c[3],"Badge")
        for j=1,3 do piece(upper,C(0,.36-.29*j,z-.04),V(.08,.08,.07),c[3],"Button") end
    else
        piece(upper,C(0,.35,z-.18)*A(0,0,.785),V(.23,.23,.12),c[3],"Knot")
        piece(upper,C(0,-.1,z-.13),V(.23,.78,.12),c[3],"Tie")
        piece(upper,C(.52,.16,z-.045),V(.36,.095,.065),"faf6d8","Handkerchief")
    end
end
