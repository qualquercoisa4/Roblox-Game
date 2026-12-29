-- ZAVOLUTION | v0.1
-- Screen-space microscopic ecosystem and client-side cinematic. No asset IDs required.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local previous = playerGui:FindFirstChild("Zavolution")
if previous then previous:Destroy() end

local rng = Random.new(48105)
local gui = Instance.new("ScreenGui")
gui.Name = "Zavolution"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local function color(hex) return Color3.fromHex(hex) end
local function frame(parent, name, position, size, tint, transparency)
    local f = Instance.new("Frame")
    f.Name = name or "Layer"
    f.Position = position or UDim2.fromScale(0, 0)
    f.Size = size or UDim2.fromScale(1, 1)
    f.BackgroundColor3 = tint or Color3.new(0,0,0)
    f.BackgroundTransparency = transparency or 0
    f.BorderSizePixel = 0
    f.Parent = parent
    return f
end
local function round(f, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(radius or 0.5,0)
    corner.Parent = f
    return f
end
local function stroke(f, tint, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = tint
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = f
    return s
end
local function gradient(f, a, b, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(a,b)
    g.Rotation = rotation or 0
    g.Parent = f
    return g
end
local function label(parent, text, size, pos, tint, font)
    local l = Instance.new("TextLabel")
    l.Name = "Text"
    l.BackgroundTransparency = 1
    l.Size = size
    l.Position = pos
    l.Text = text
    l.Font = font or Enum.Font.GothamMedium
    l.TextColor3 = tint or Color3.new(1,1,1)
    l.TextScaled = true
    l.TextWrapped = true
    l.Parent = parent
    return l
end
local function button(parent, text, size, pos, dark)
    local b = Instance.new("TextButton")
    b.Name = text
    b.Size = size
    b.Position = pos
    b.AnchorPoint = Vector2.new(0.5,0.5)
    b.AutoButtonColor = false
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextScaled = true
    b.TextColor3 = dark and color("DBFFF2") or color("061D20")
    b.BackgroundColor3 = dark and color("0A202B") or color("80E6C4")
    b.BorderSizePixel = 0
    b.Parent = parent
    round(b,0.22)
    stroke(b,color("9BF4DC"),1.5,dark and 0.65 or 0.15)
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0.22,0)
    pad.PaddingBottom = UDim.new(0.22,0)
    pad.Parent = b
    return b
end
local function dot(parent, tint, x, y, size, transparency)
    local f = round(frame(parent,"Particle",UDim2.fromScale(x,y),UDim2.fromOffset(size,size),tint,transparency or 0),1)
    f.AnchorPoint = Vector2.new(0.5,0.5)
    return f
end
local function setCircle(f,x,y,r)
    f.Position = UDim2.fromScale(x,y)
    f.Size = UDim2.fromOffset(r,r)
end
local root = frame(gui,"Root",nil,nil,color("02090E"),0)
root.ClipsDescendants = true
local world = frame(root,"World",nil,nil,color("02090E"),0)
world.ClipsDescendants = true
local interface = frame(root,"Interface",nil,nil,Color3.new(0,0,0),1)
local blackout = frame(root,"Blackout",nil,nil,Color3.new(0,0,0),1)
blackout.ZIndex = 20
local captions = label(root,"",UDim2.fromScale(0.84,0.065),UDim2.fromScale(0.08,0.79),Color3.new(1,1,1),Enum.Font.GothamMedium)
captions.ZIndex = 21
captions.TextTransparency = 1
local captionConstraint = Instance.new("UITextSizeConstraint")
captionConstraint.MaxTextSize = 34
captionConstraint.MinTextSize = 14
captionConstraint.Parent = captions
local skip = button(root,"SKIP",UDim2.fromScale(0.105,0.06),UDim2.fromScale(0.925,0.91),true)
skip.ZIndex = 22
skip.Visible = false
local skipLimit = Instance.new("UITextSizeConstraint")
skipLimit.MaxTextSize = 20
skipLimit.Parent = skip
local state = "Menu"
local skipRequested = false
local microAnimation = nil
local function clearWorld()
    microAnimation = nil
    world:ClearAllChildren()
end
local function clearInterface()
    interface:ClearAllChildren()
end

-- Keep the Roblox camera parked, because the biological world is drawn locally in screen space.
local function lockCamera()
    local camera = workspace.CurrentCamera
    if camera then
        camera.CameraType = Enum.CameraType.Scriptable
        camera.CFrame = CFrame.lookAt(Vector3.new(0,1000,0),Vector3.new(0,1000,-1))
    end
end
lockCamera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(lockCamera)

local function tween(obj, seconds, props)
    local t = TweenService:Create(obj,TweenInfo.new(seconds,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),props)
    t:Play()
    return t
end
local function ease(t) return t*t*(3-2*t) end
local function animate(duration, callback)
    local elapsed = 0
    callback(0,0)
    while elapsed < duration do
        if skipRequested then return false end
        local dt = RunService.RenderStepped:Wait()
        elapsed = math.min(duration,elapsed+dt)
        callback(elapsed/duration,elapsed)
    end
    return true
end
local function waitScene(duration)
    return animate(duration,function() end)
end
local function fadeBlack(from,to,duration)
    return animate(duration,function(p)
        blackout.BackgroundTransparency = from+(to-from)*ease(p)
    end)
end
local function glow(parent, tint, x, y, radius)
    local holder = frame(parent,"Glow",UDim2.fromScale(x,y),UDim2.fromOffset(radius,radius),tint,1)
    holder.AnchorPoint = Vector2.new(0.5,0.5)
    for i = 8,1,-1 do
        local d = round(frame(holder,"Halo",UDim2.fromScale(0.5,0.5),UDim2.fromScale(i/8,i/8),tint,0.96-i*0.002),1)
        d.AnchorPoint = Vector2.new(0.5,0.5)
    end
    return holder
end
local function ring(parent,tint)
    local f = round(frame(parent,"Shockwave",UDim2.fromScale(0.5,0.5),UDim2.fromOffset(1,1),tint,1),1)
    f.AnchorPoint = Vector2.new(0.5,0.5)
    local s = stroke(f,tint,3,0)
    return f,s
end
local function bar(parent,tint,x,y,length,width,angle,transparency)
    local f = round(frame(parent,"Filament",UDim2.fromScale(x,y),UDim2.fromOffset(length,width),tint,transparency),0.5)
    f.AnchorPoint = Vector2.new(0.5,0.5)
    f.Rotation = angle
    return f
end

-- Transparent membrane, nucleoid, ribosomes, pili and a segmented flagellum.
local function bacterium(parent,tint,size,shape,isPlayer)
    local wrap = frame(parent,isPlayer and "PlayerCell" or "Microbe",UDim2.fromScale(0.5,0.5),UDim2.fromOffset(size,size),tint,1)
    wrap.AnchorPoint = Vector2.new(0.5,0.5)
    local bodyWidth = shape == "coccus" and 0.73 or 0.96
    local bodyHeight = shape == "coccus" and 0.73 or 0.50
    local membrane = round(frame(wrap,"Membrane",UDim2.fromScale(0.5,0.5),UDim2.fromScale(bodyWidth,bodyHeight),tint,0.35),1)
    membrane.AnchorPoint = Vector2.new(0.5,0.5)
    stroke(membrane,tint:Lerp(Color3.new(1,1,1),0.5),isPlayer and 2.5 or 1.3,0.08)
    gradient(membrane,tint:Lerp(color("02161C"),0.22),tint:Lerp(color("031117"),0.75),85)
    local inside = round(frame(membrane,"Cytoplasm",UDim2.fromScale(0.5,0.5),UDim2.fromScale(0.88,0.77),tint,0.77),1)
    inside.AnchorPoint = Vector2.new(0.5,0.5)
    stroke(inside,tint,1,0.45)
    local nuc = round(frame(inside,"Nucleoid",UDim2.fromScale(0.37,0.29),UDim2.fromScale(0.31,0.42),tint:Lerp(color("E8E2FF"),0.4),0.58),0.45)
    nuc.Rotation = -18
    for i=1,5 do
        local g = round(frame(nuc,"DNA",UDim2.fromScale(0.12,0.1+i*0.12),UDim2.fromScale(0.76,0.12),color("D0F2D9"),0.4),1)
        g.Rotation = math.sin(i*1.9)*28
    end
    for i=1,20 do
        local a = rng:NextNumber(0,math.pi*2)
        local r = math.sqrt(rng:NextNumber())*0.42
        local n = dot(inside,tint:Lerp(color("E7FFF0"),0.56),0.5+math.cos(a)*r,0.5+math.sin(a)*r,rng:NextNumber(2,6),rng:NextNumber(0.17,0.58))
        n.Name="Ribosome"
    end
    local cilia = {}
    for i=1,12 do
        local a = i*math.pi*2/12
        local f = bar(wrap,tint,0.5+math.cos(a)*bodyWidth*0.52,0.5+math.sin(a)*bodyHeight*0.52,size*0.11,1.6,math.deg(a),0.32)
        table.insert(cilia,{node=f,angle=math.deg(a)})
    end
    local tail = {}
    if shape ~= "coccus" or isPlayer then
        for i=1,9 do
            local f=bar(wrap,tint,0,0.5,size*0.15,math.max(1,3-i*0.2),0,0.34+i*0.035)
            table.insert(tail,f)
        end
    end
    return {node=wrap,body=membrane,tail=tail,cilia=cilia,size=size,phase=rng:NextNumber(0,6.28)}
end
local function wiggle(m,t)
    for i,f in ipairs(m.tail) do
        local y=0.5+math.sin(t*4-i*0.7+m.phase)*0.11*(i/9)
        f.Position=UDim2.fromScale(-0.02-i*0.105,y)
        f.Rotation=math.cos(t*4-i*0.7+m.phase)*27
    end
    for i,c in ipairs(m.cilia) do
        c.node.Rotation=c.angle+math.sin(t*5+i*0.8+m.phase)*13
    end
end
local palette = {color("42C6B2"),color("A0D47C"),color("5195D0"),color("B5A3DB"),color("C4CC71")}
local function microscopic(isMenu)
    clearWorld()
    world.BackgroundColor3=color("031B24")
    gradient(world,color("06101C"),color("0D4B49"),115)
    local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
    local scale=math.max(0.65,math.min(w,h)/720)
    local haze={}
    for i=1,9 do
        local f=glow(world,i%3==0 and color("588FC8") or color("35A68E"),rng:NextNumber(),rng:NextNumber(),rng:NextNumber(180,460)*scale)
        table.insert(haze,{node=f,x=rng:NextNumber(),y=rng:NextNumber(),speed=rng:NextNumber(0.006,0.018)})
    end
    local nutrients={}
    for i=1,120 do
        local f=dot(world,palette[(i%#palette)+1],rng:NextNumber(),rng:NextNumber(),rng:NextNumber(1.5,7)*scale,rng:NextNumber(0.36,0.80))
        table.insert(nutrients,{node=f,x=rng:NextNumber(),y=rng:NextNumber(),phase=rng:NextNumber(0,6.28),size=f.Size.X.Offset,speed=rng:NextNumber(0.006,0.025)})
    end
    local microbes={}
    for i=1,18 do
        local size=rng:NextNumber(80,190)*scale
        local m=bacterium(world,palette[(i%#palette)+1],size,i%4==0 and "coccus" or "rod",false)
        m.x=rng:NextNumber()
        m.y=rng:NextNumber()
        m.angle=rng:NextNumber(-180,180)
        m.speed=rng:NextNumber(0.014,0.045)
        table.insert(microbes,m)
    end
    -- Dark photographic vignette at the top and bottom.
    for _,v in ipairs({{y=0,r=90},{y=0.74,r=270}}) do
        local shade=frame(world,"Vignette",UDim2.fromScale(0,v.y),UDim2.fromScale(1,0.26),color("010B12"),0.04)
        local g=gradient(shade,color("010B12"),color("010B12"),v.r)
        g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(1,1)})
    end
    local hero=nil
    if not isMenu then
        local halo=glow(world,color("8FF7BA"),0.5,0.5,330*scale)
        halo.BackgroundTransparency=1
        hero=bacterium(world,color("8EF2B3"),170*scale,"rod",true)
        hero.node.Name="PlayerCell"
        hero.node.Position=UDim2.fromScale(0.5,0.5)
        hero.node.Rotation=-13
    end
    local elapsed=0
    microAnimation=function(dt)
        elapsed=elapsed+dt
        for _,n in ipairs(nutrients) do
            n.node.Position=UDim2.fromScale((n.x+elapsed*n.speed)%1,(n.y+math.sin(elapsed*0.4+n.phase)*0.018)%1)
            n.node.BackgroundTransparency=0.60+math.sin(elapsed*1.2+n.phase)*0.18
        end
        for _,n in ipairs(haze) do
            n.node.Position=UDim2.fromScale((n.x+elapsed*n.speed)%1,n.y+math.sin(elapsed*0.18+n.x*6)*0.06)
        end
        for _,m in ipairs(microbes) do
            local x=(m.x+elapsed*m.speed*math.cos(math.rad(m.angle))+0.16)%1.32-0.16
            local y=(m.y+elapsed*m.speed*math.sin(math.rad(m.angle))+0.16)%1.32-0.16
            m.node.Position=UDim2.fromScale(x,y)
            m.node.Rotation=m.angle+math.sin(elapsed*0.5+m.phase)*12
            wiggle(m,elapsed)
        end
        if hero then
            wiggle(hero,elapsed)
            hero.body.Size=UDim2.fromScale(0.96+math.sin(elapsed*2.0)*0.012,0.50+math.sin(elapsed*2.0)*0.015)
        end
    end
end
local microConnection=RunService.RenderStepped:Connect(function(dt)
    if microAnimation then microAnimation(dt) end
end)

local function showSoup()
    clearInterface()
    skip.Visible=false
    captions.TextTransparency=1
    blackout.BackgroundTransparency=1
    microscopic(false)
    state="Primordial"
    gui:SetAttribute("Phase","Primordial")
    player:SetAttribute("ZavolutionClientPhase","Primordial")
end

local function caption(text)
    captions.Text=text
    if not animate(0.55,function(p) captions.TextTransparency=1-p end) then return false end
    if not waitScene(1.75) then return false end
    return animate(0.45,function(p) captions.TextTransparency=p end)
end

local function explosion()
    clearWorld()
    world.BackgroundColor3=Color3.new(0,0,0)
    blackout.BackgroundTransparency=1
    local point=dot(world,Color3.new(1,1,1),0.5,0.5,5,0)
    local core=glow(world,color("DDE7FF"),0.5,0.5,42)
    if not animate(1,function(p)
        setCircle(point,0.5,0.5,4+4*p)
        core.Size=UDim2.fromOffset(30+40*p,30+40*p)
    end) then return false end
    point:Destroy()
    core:Destroy()
    local maxDim=math.max(root.AbsoluteSize.X,root.AbsoluteSize.Y)
    local aspect=root.AbsoluteSize.Y/math.max(root.AbsoluteSize.X,1)
    local center=glow(world,color("FFDBA5"),0.5,0.5,maxDim)
    local particles={}
    local colors={color("FFF7DA"),color("FFD39A"),color("FF943C"),color("D35B4F"),color("A5B8FF"),color("E9F5FF")}
    for i=1,270 do
        local a=rng:NextNumber(0,math.pi*2)
        local tint=colors[(i%#colors)+1]
        local n=dot(world,tint,0.5,0.5,rng:NextNumber(2,9),0)
        table.insert(particles,{node=n,a=a,v=rng:NextNumber(0.32,1.9),r=rng:NextNumber(2,9),twist=rng:NextNumber(-0.24,0.24)})
    end
    local rays={}
    for i=1,46 do
        local a=rng:NextNumber(0,math.pi*2)
        local f=bar(world,colors[(i%#colors)+1],0.5,0.5,1,rng:NextNumber(1,4),math.deg(a),0.2)
        table.insert(rays,{node=f,a=a,v=rng:NextNumber(0.4,1.3)})
    end
    local rings={}
    for i=1,4 do
        local f,s=ring(world,colors[i])
        table.insert(rings,{node=f,stroke=s})
    end
    local flash=frame(world,"WhiteFlash",nil,nil,Color3.new(1,1,1),0)
    flash.ZIndex=9
    return animate(4.7,function(p,t)
        local blast=1-math.exp(-t*1.6)
        flash.BackgroundTransparency=math.clamp(t*2.8,0,1)
        center.Size=UDim2.fromOffset(maxDim*(0.08+blast*1.9),maxDim*(0.08+blast*1.9))
        for _,g in ipairs(center:GetChildren()) do
            if g:IsA("Frame") then g.BackgroundTransparency=0.85+math.clamp(p*0.14,0,0.14) end
        end
        for _,n in ipairs(particles) do
            local dist=blast*n.v
            local a=n.a+math.sin(t*0.7)*n.twist
            n.node.Position=UDim2.fromScale(0.5+math.cos(a)*dist*aspect,0.5+math.sin(a)*dist)
            n.node.Size=UDim2.fromOffset(n.r*(1.5-p*0.85),n.r*(1.5-p*0.85))
            n.node.BackgroundTransparency=math.clamp(0.02+p*0.65,0,0.95)
        end
        for _,n in ipairs(rays) do
            local dist=blast*n.v
            local len=maxDim*(0.02+0.20*blast)*(1-p)
            n.node.Position=UDim2.fromScale(0.5+math.cos(n.a)*dist*aspect,0.5+math.sin(n.a)*dist)
            n.node.Size=UDim2.fromOffset(math.max(1,len),2)
            n.node.BackgroundTransparency=math.clamp(0.08+p,0,1)
        end
        for i,n in ipairs(rings) do
            local q=math.max(0,t-(i-1)*0.33)
            local radius=(1-math.exp(-q*1.2))*maxDim*(1.8+i*0.22)
            n.node.Size=UDim2.fromOffset(radius,radius)
            n.stroke.Transparency=math.clamp(q*0.36,0,1)
        end
    end)
end

local function galaxy()
    clearWorld()
    world.BackgroundColor3=color("050611")
    gradient(world,color("02030B"),color("170E2D"),130)
    local aspect=root.AbsoluteSize.Y/math.max(root.AbsoluteSize.X,1)
    local nebula={}
    for i=1,7 do
        local a=i*math.pi*2/7
        local g=glow(world,i%2==0 and color("7860AA") or color("355381"),0.5+math.cos(a)*0.16,0.5+math.sin(a)*0.17,330)
        table.insert(nebula,g)
    end
    local stars={}
    for i=1,120 do
        local n=dot(world,color("D6E8FF"),rng:NextNumber(),rng:NextNumber(),rng:NextNumber(1,3.5),rng:NextNumber(0.3,0.8))
        table.insert(stars,{node=n,x=rng:NextNumber(-0.5,0.5),y=rng:NextNumber(-0.5,0.5),z=rng:NextNumber(0.4,1.0)})
    end
    local spiral={}
    for i=1,280 do
        local r=math.sqrt(rng:NextNumber())*0.43
        local arm=i%4
        local a=arm*math.pi/2+r*8.6+rng:NextNumber(-0.48,0.48)
        local n=dot(world,i%5==0 and color("FFCF9A") or color("CEE7FF"),0.5,0.5,rng:NextNumber(1.4,5.5),rng:NextNumber(0.1,0.65))
        table.insert(spiral,{node=n,r=r,a=a})
    end
    local center=glow(world,color("FFE0BF"),0.5,0.5,250)
    local target=dot(world,color("FFFCDB"),0.64,0.54,7,0)
    return animate(5.3,function(p,t)
        local zoom=0.65+4.7*p*p*p
        local cx=0.5-0.14*ease(p)
        local cy=0.5-0.04*ease(p)
        for _,n in ipairs(stars) do
            local k=1+zoom*n.z*0.5
            n.node.Position=UDim2.fromScale(0.5+n.x*k,0.5+n.y*k)
        end
        for _,n in ipairs(spiral) do
            local a=n.a+t*0.10
            n.node.Position=UDim2.fromScale(cx+math.cos(a)*n.r*zoom*aspect,cy+math.sin(a)*n.r*zoom*0.7)
        end
        center.Position=UDim2.fromScale(cx,cy)
        center.Size=UDim2.fromOffset(170*zoom,170*zoom)
        target.Position=UDim2.fromScale(0.5+(0.14-0.14*ease(p))*zoom,0.5+(0.04-0.04*ease(p))*zoom)
        target.Size=UDim2.fromOffset(5+16*p,5+16*p)
        blackout.BackgroundTransparency=1-math.clamp((p-0.86)/0.14,0,1)*0.85
    end)
end

local function part(parent,name,diameter,tint,material)
    local obj=Instance.new("Part")
    obj.Name=name
    obj.Shape=Enum.PartType.Ball
    obj.Size=Vector3.new(diameter,diameter,diameter)
    obj.Color=tint
    obj.Material=material or Enum.Material.SmoothPlastic
    obj.Anchored=true
    obj.CanCollide=false
    obj.CanTouch=false
    obj.CanQuery=false
    obj.Parent=parent
    return obj
end
local function viewport()
    clearWorld()
    world.BackgroundColor3=color("02050C")
    local v=Instance.new("ViewportFrame")
    v.Size=UDim2.fromScale(1,1)
    v.BackgroundTransparency=1
    v.Ambient=color("395A75")
    v.LightColor=color("FFF2D4")
    v.LightDirection=Vector3.new(-0.7,-0.5,-0.8)
    v.Parent=world
    local model=Instance.new("WorldModel")
    model.Parent=v
    local cam=Instance.new("Camera")
    cam.FieldOfView=44
    cam.Parent=v
    v.CurrentCamera=cam
    return model,cam,v
end
local function solarSystem()
    local model,cam=viewport()
    local stars=frame(world,"Starfield",nil,nil,Color3.new(0,0,0),1)
    stars.ZIndex=1
    for _,child in ipairs(world:GetChildren()) do
        if child:IsA("ViewportFrame") then child.ZIndex=2 end
    end
    for i=1,95 do dot(stars,color("DDE7FF"),rng:NextNumber(),rng:NextNumber(),rng:NextNumber(1,3),rng:NextNumber(0.18,0.72)) end
    local sun=part(model,"Newborn star",5.5,color("FFD285"),Enum.Material.Neon)
    local planets={}
    local specs={{r=5.8,size=0.65,tint="AF9376",angle=2.1},{r=9.2,size=1.12,tint="CDAB7E",angle=0.9},{r=13.8,size=2.3,tint="168DA7",angle=-0.25},{r=19.4,size=1.4,tint="A25D44",angle=1.5},{r=28,size=4.5,tint="D8AE83",angle=2.9}}
    for i,s in ipairs(specs) do
        local p=part(model,"Planet "..i,s.size,color(s.tint))
        table.insert(planets,{node=p,spec=s})
    end
    local target=planets[3].node
    local current=Vector3.new(0,0,0)
    local ok=animate(4.7,function(p,t)
        for _,n in ipairs(planets) do
            local a=n.spec.angle+t*0.1/(n.spec.r/8)
            n.node.Position=Vector3.new(math.cos(a)*n.spec.r,0,math.sin(a)*n.spec.r)
        end
        current=target.Position
        local start=Vector3.new(3,34,45)
        local finish=current+Vector3.new(0,2.8,6.4)
        local q=ease(math.clamp((p-0.2)/0.8,0,1))
        cam.CFrame=CFrame.lookAt(start:Lerp(finish,q),Vector3.zero:Lerp(current,q))
        blackout.BackgroundTransparency=math.clamp(p*2.7,0,1)
    end)
    if not ok then return false end
    return true
end

local function planetOcean()
    local model,cam=viewport()
    local radius=4.0
    local body=part(model,"Primordial ocean planet",radius*2,color("168DA7"))
    local patches={}
    -- Flattened spheres on the globe form mineral islands, cloud bands and coastal shallows.
    local landColor={color("537473"),color("817C62"),color("769485"),color("B1A582")}
    local function surfacePatch(direction, size, tint, yOffset)
        local node=part(model,"Surface",size,tint)
        node.Size=Vector3.new(size,size*0.65,0.075)
        table.insert(patches,{node=node,direction=direction.Unit,offset=yOffset or 0.02})
    end
    for i=1,150 do
        local az=rng:NextNumber(0,math.pi*2)
        local y=rng:NextNumber(-1,1)
        local direction=Vector3.new(math.sqrt(1-y*y)*math.cos(az),y,math.sqrt(1-y*y)*math.sin(az))
        local noise=math.sin(az*2+y*4)+math.cos(az*5-y*3)+math.sin(y*8)*0.5
        if noise>0.65 then
            surfacePatch(direction,rng:NextNumber(0.20,0.78),landColor[(i%#landColor)+1],0.025)
        end
    end
    for i=1,39 do
        local az=rng:NextNumber(0,math.pi*2)
        local y=rng:NextNumber(-0.78,0.78)
        local dir=Vector3.new(math.sqrt(1-y*y)*math.cos(az),y,math.sqrt(1-y*y)*math.sin(az))
        surfacePatch(dir,rng:NextNumber(0.3,0.9),color("CEDBD0"),0.11)
        patches[#patches].node.Transparency=0.53
    end
    local atmosphere=part(model,"Atmosphere",radius*2.06,color("9EECEF"),Enum.Material.SmoothPlastic)
    atmosphere.Transparency=0.90
    local cameraStart=Vector3.new(0,1.1,12.7)
    local cameraEnd=Vector3.new(0,0.27,4.08)
    local ok=animate(4.0,function(p,t)
        local rotation=CFrame.Angles(0,t*0.24,0)
        for _,patch in ipairs(patches) do
            local v=rotation:VectorToWorldSpace(patch.direction)
            local pos=v*(radius+patch.offset)
            patch.node.CFrame=CFrame.lookAt(pos,pos+v)
        end
        body.CFrame=rotation
        local q=ease(math.clamp((p-0.19)/0.81,0,1))
        cam.CFrame=CFrame.lookAt(cameraStart:Lerp(cameraEnd,q),Vector3.new(0,0,0))
        cam.FieldOfView=44-13*q
        blackout.BackgroundTransparency=1
    end)
    if not ok then return false end
    clearWorld()
    world.BackgroundColor3=color("073A49")
    gradient(world,color("2C9BAE"),color("021921"),90)
    local bubbles={}
    for i=1,95 do
        local a=rng:NextNumber(0,math.pi*2)
        local r=rng:NextNumber(0.01,0.9)
        local f,s=ring(world,color("9AE7DF"))
        s.Thickness=1
        table.insert(bubbles,{node=f,stroke=s,a=a,r=r,size=rng:NextNumber(2,20)})
    end
    return animate(2.2,function(p,t)
        local aspect=root.AbsoluteSize.Y/math.max(root.AbsoluteSize.X,1)
        for _,b in ipairs(bubbles) do
            local r=b.r*(0.1+2.7*p)
            b.node.Position=UDim2.fromScale(0.5+math.cos(b.a)*r*aspect,0.5+math.sin(b.a)*r)
            b.node.Size=UDim2.fromOffset(b.size*(1+p*5),b.size*(1+p*5))
            b.stroke.Transparency=math.clamp(p*0.65,0,1)
        end
        blackout.BackgroundTransparency=1-math.clamp((p-0.73)/0.27,0,1)
    end)
end

local function cinematic()
    if state~="Menu" then return end
    state="Cinematic"
    gui:SetAttribute("Phase","Cinematic")
    skipRequested=false
    clearInterface()
    skip.Visible=true
    if not fadeBlack(1,0,0.9) then showSoup() return end
    clearWorld()
    world.BackgroundColor3=Color3.new(0,0,0)
    blackout.BackgroundTransparency=1
    if not caption("At first, there was nothing.") then showSoup() return end
    if not waitScene(0.5) then showSoup() return end
    if not caption("And then, there was light.") then showSoup() return end
    if not explosion() then showSoup() return end
    if not galaxy() then showSoup() return end
    if not solarSystem() then showSoup() return end
    if not planetOcean() then showSoup() return end
    showSoup()
    blackout.BackgroundTransparency=0
    fadeBlack(0,1,1.8)
end

local function menu()
    state="Menu"
    gui:SetAttribute("Phase","Menu")
    microscopic(true)
    local shade=frame(interface,"MenuShade",nil,nil,color("020A12"),0.37)
    gradient(shade,color("020C11"),color("071F28"),90)
    local logo=label(interface,"ZAVOLUTION",UDim2.fromScale(0.88,0.18),UDim2.fromScale(0.06,0.27),color("ECFFF1"),Enum.Font.GothamBlack)
    local titleGradient=gradient(logo,color("F0FFEC"),color("77DCC5"),90)
    local constraint=Instance.new("UITextSizeConstraint")
    constraint.MaxTextSize=110
    constraint.MinTextSize=24
    constraint.Parent=logo
    local line=round(frame(interface,"Accent",UDim2.fromScale(0.37,0.46),UDim2.fromScale(0.26,0.004),color("8DE9C9"),0.25),1)
    local play=button(interface,"PLAY",UDim2.fromScale(0.24,0.095),UDim2.fromScale(0.5,0.61),false)
    local playSize=Instance.new("UITextSizeConstraint")
    playSize.MaxTextSize=34
    playSize.Parent=play
    play.MouseEnter:Connect(function()
        tween(play,0.18,{BackgroundColor3=color("C2FFE5"),Size=UDim2.fromScale(0.252,0.101)})
    end)
    play.MouseLeave:Connect(function()
        tween(play,0.18,{BackgroundColor3=color("80E6C4"),Size=UDim2.fromScale(0.24,0.095)})
    end)
    play.Activated:Connect(function()
        if state~="Menu" then return end
        task.spawn(function()
            local ok,err=pcall(cinematic)
            if not ok then warn("[ZAVOLUTION intro]",err) showSoup() end
        end)
    end)
end
skip.Activated:Connect(function()
    if state=="Cinematic" then skipRequested=true end
end)
gui.Destroying:Connect(function()
    microConnection:Disconnect()
end)
menu()
