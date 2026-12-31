-- ZAVOLUTION / First light
local Players=game:GetService('Players')
local Run=game:GetService('RunService')
local Content=game:GetService('ContentProvider')
local Tween=game:GetService('TweenService')
local player=Players.LocalPlayer
local pg=player:WaitForChild('PlayerGui')
local O=require(script:WaitForChild('Optics'))
local Flight=require(script:WaitForChild('Flight'))
local Ocean=require(script:WaitForChild('Ocean'))
local Cosmos=require(script:WaitForChild('Cosmos'))
local rgb=Color3.fromHex
local white=rgb("ffffff")
local old=pg:FindFirstChild("Zavolution")
if old then old:Destroy() end
local gui=Instance.new("ScreenGui")
gui.IgnoreGuiInset=true
gui.ResetOnSpawn=false
gui.DisplayOrder=100
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.Name="Zavolution"
gui.Parent=pg
local root=O.root(gui,"Lens",1)
root.ClipsDescendants=true
local space=O.root(root,"Orbit",1)
local water=O.root(root,"Primordial",2)
local menu=O.root(root,"Title",3)
local blind=O.root(root,"Opening curtain",4)
blind.BackgroundColor3=Color3.new(0,0,0)
local function text(parent,value,y,width,height,font,tint,limit,layer)
    local s=Instance.new("TextLabel")
    s.AnchorPoint=Vector2.new(.5,.5)
    s.Position=UDim2.fromScale(.5,y)
    s.Size=UDim2.fromScale(width,height)
    s.BackgroundTransparency=1
    s.TextColor3=rgb(tint)
    s.Text=value
    s.TextScaled=true
    s.Font=font
    s.ZIndex=layer
    s.Parent=parent
    local c=Instance.new("UITextSizeConstraint")
    c.MaxTextSize=limit
    c.MinTextSize=9
    c.Parent=s
    return s
end
local title=text(menu,"ZAVOLUTION",.428,.8,.132,Enum.Font.GothamBlack,"ffffff",108,3)
local tint=Instance.new("UIGradient")
tint.Color=ColorSequence.new(rgb("ffffff"),rgb("86f9e2"))
tint.Rotation=86
tint.Parent=title
local titleShade=O.image(menu,"halo",rgb("001020"),1)
titleShade.Size=UDim2.fromScale(1.47,1.3)
titleShade.ImageTransparency=.05
local sheen=O.image(menu,"star",rgb("99fff0"),4)
sheen.Size=UDim2.fromScale(.14,.11)
local play=Instance.new("TextButton")
play.Name="Play"
play.Text="P L A Y"
play.TextColor3=rgb("d9fff5")
play.TextScaled=true
play.Font=Enum.Font.GothamBold
play.Position=UDim2.fromScale(.5,.619)
play.AnchorPoint=Vector2.new(.5,.5)
play.Size=UDim2.fromScale(.29,.095)
play.BackgroundTransparency=.26
play.BackgroundColor3=rgb("07313a")
play.AutoButtonColor=false
play.ZIndex=5
play.Parent=menu
local size=Instance.new('UISizeConstraint')
size.MinSize=Vector2.new(134,43)
size.MaxSize=Vector2.new(241,65)
size.Parent=play
local pad=Instance.new("UIPadding")
pad.PaddingTop=UDim.new(.29,0)
pad.PaddingBottom=UDim.new(.29,0)
pad.Parent=play
local curve=Instance.new("UICorner")
curve.CornerRadius=UDim.new(.5,0)
curve.Parent=play
local edge=Instance.new("UIStroke")
edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
edge.Color=rgb("68e6c6")
edge.Transparency=.26
edge.Thickness=1.5
edge.Parent=play
local function hover(on)
    Tween:Create(play,TweenInfo.new(.27),{BackgroundColor3=rgb(on and "24786f" or "07313a")}):Play()
end
play.MouseEnter:Connect(function() hover(true) end)
play.MouseLeave:Connect(function() hover(false) end)
local caption=text(root,"",.77,.84,.059,Enum.Font.GothamMedium,"fff9eb",34,6)
caption.TextTransparency=1
local skip=Instance.new("TextButton")
skip.Name="Skip"
skip.AnchorPoint=Vector2.new(1,1)
skip.Position=UDim2.new(1,-25,1,-19)
skip.Size=UDim2.fromOffset(84,44)
skip.Text="SKIP  ›"
skip.BackgroundTransparency=1
skip.TextColor3=white
skip.TextTransparency=.31
skip.Font=Enum.Font.GothamMedium
skip.TextSize=15
skip.Visible=false
skip.ZIndex=7
skip.Parent=root

local ocean=Ocean.new(water)
local state="Menu"
local function phase(nextState)
    state=nextState
    gui:SetAttribute("Phase",state)
    player:SetAttribute("ZavolutionClientPhase",state)
end
phase("Menu")
local elapsed,clock,travel=0,0,-1
local assetsReady=false
local cosmos=nil
local disposed=false
local function dispose()
    if cosmos then cosmos.dispose() cosmos=nil end
    space.Visible=false
end
local Swim=require(script:WaitForChild("Incremental"))
local swim
local function land()
    if not swim then swim=Swim.new(root) end
    phase("Primordial")
    skip.Visible=false
    caption.Visible=false
    menu.Visible=false
    blind.Visible=false
    dispose()
end
while not workspace.CurrentCamera or root.AbsoluteSize.Y<1 do Run.Heartbeat:Wait() end
local camera=workspace.CurrentCamera
camera.CameraType=Enum.CameraType.Scriptable
camera.CFrame=CFrame.new(-126/8,45/8,1530/8)
camera.Focus=CFrame.new(-126/8,45/8,-80/8)
space.Visible=false
local function paint(dt)
    local w,h=math.max(1,root.AbsoluteSize.X),math.max(1,root.AbsoluteSize.Y)
    elapsed=elapsed+dt
    if state=="Menu" or state=="Prelude" then
        ocean(Flight.sample(Flight.duration,w,h),elapsed,true)
        sheen.ImageTransparency=.4+.3*math.sin(elapsed*1.1)
        sheen.Position=UDim2.fromScale(.5+.24*math.sin(elapsed*.32),.493)
        if state=="Menu" then return end
        clock=clock+dt
        blind.BackgroundTransparency=1-O.step(0,.87,clock)
        if clock<.88 then return end
        menu.Visible=false
        local q=clock-1.15
        if q<3.45 then
            caption.Text="At first, there was nothing."
        else
            caption.Text="And then, there was light."
            q=q-3.45
        end
        caption.TextTransparency=1-O.step(0,.65,q)*(1-O.step(2.47,3.16,q))
        if clock<7.85 or not cosmos or not assetsReady then return end
        phase("Cinematic")
        travel=-1
        space.Visible=true
        blind.Visible=false
        caption.Visible=false
        -- Nothing conceals the flight from the first photon to the player.
    elseif state=="Cinematic" then
        travel=math.min(Flight.duration,travel+dt)
    end
    if state=="Cinematic" then
        local view=Flight.sample(travel,w,h)
        cosmos.render(view,travel)
        ocean(view,elapsed,false)
        local arrival=O.step(Flight.arrival,Flight.arrival+.72,travel)
            * (1-O.step(Flight.departure-.74,Flight.departure,travel))
        caption.Visible=arrival>0
        if caption.Visible then
            caption.Text="At last, life begins."
            caption.Position=UDim2.fromScale(.5,.886)
            caption.TextTransparency=1-arrival
            caption.TextStrokeTransparency=1-.73*arrival
        end
        skip.Visible=arrival==0
        if travel>=Flight.duration then land() end
    elseif state=="Primordial" then
        ocean(Flight.sample(Flight.duration,w,h),elapsed,false,true)
        swim(dt)
    end
end
local connection
local failed=false
connection=Run.RenderStepped:Connect(function(dt)
    if failed then return end
    local ok,err=pcall(paint,dt)
    if not ok then
        warn("[ZAVOLUTION] flight",err)
        if state=="Primordial" then failed=true else land() end
    end
end)
play.Activated:Connect(function()
    if state=="Menu" then phase("Prelude") skip.Visible=true end
end)
skip.Activated:Connect(function()
    if state=="Cinematic" or state=="Prelude" then land() end
end)
gui.Destroying:Connect(function()
    disposed=true
    connection:Disconnect()
    dispose()
end)
task.spawn(function()
    local keys={}
    for _,asset in pairs(O.id) do keys[#keys+1]=asset end
    local ok,err=pcall(function()
        Content:PreloadAsync(keys,function(asset,status)
            if status~=Enum.AssetFetchStatus.Success then warn("[ZAVOLUTION] texture",asset,status) end
        end)
    end)
    if not ok then warn("[ZAVOLUTION] preload",err) end
    assetsReady=true
end)
task.delay(13,function() assetsReady=true end)
task.spawn(function()
    local ok,result=pcall(Cosmos.new,space)
    if ok then
        cosmos=result
        if disposed or state=="Primordial" then dispose() end
    else
        warn("[ZAVOLUTION] set construction",result)
        land()
    end
end)
