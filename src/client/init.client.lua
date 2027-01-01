local player=game:GetService("Players").LocalPlayer
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local S=require(script:WaitForChild("Set"))
local createActor=require(script:WaitForChild("Detective"))
local Shot=require(script:WaitForChild("Shot"))
local pt=player.LocaleId:sub(1,2)=="pt"
local function L(a,b) return pt and a or b end
local V,C=Vector3.new,CFrame.new
local rgb=Color3.fromHex
local gui=Instance.new("ScreenGui")
gui.Name="Zuspicious"
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset=true gui.ResetOnSpawn=false gui.DisplayOrder=40
gui.Parent=player:WaitForChild("PlayerGui")
local function node(class,parent,z,bg)
    local o=Instance.new(class)
    o.AnchorPoint=Vector2.new(.5,.5)
    o.BorderSizePixel=0 o.ZIndex=z
    if bg then o.BackgroundColor3=rgb(bg) else o.BackgroundTransparency=1 end
    if class=="TextButton" then o.Text="" end
    o.Parent=parent
    return o
end
local function place(o,x,y,w,h)
    o.Position=UDim2.fromScale(x,y)
    o.Size=UDim2.fromScale(w,h)
    return o
end
local function label(parent,z,str,font,col,maxSize)
    local o=node("TextLabel",parent,z)
    o.Text=str o.Font=font o.TextColor3=rgb(col) o.TextScaled=true
    local limit=Instance.new("UITextSizeConstraint")
    limit.MaxTextSize=maxSize limit.Parent=o
    return o
end
local code,serif=Enum.Font.Code,Enum.Font.Garamond
local mask=place(node("Frame",gui,100,"070b0c"),.5,.5,1,1)
local dark=place(node("Frame",gui,1,"04090c"),.5,.5,1,1)
local grad=Instance.new("UIGradient")
grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.02),NumberSequenceKeypoint.new(.31,.2),NumberSequenceKeypoint.new(.62,1),NumberSequenceKeypoint.new(1,1)})
grad.Parent=dark
local menu=node("Frame",gui,3)
local title=place(node("Frame",menu,2),.5,.36,.92,.35)
local aspect=Instance.new("UIAspectRatioConstraint")
aspect.AspectRatio=5 aspect.Parent=title
place(label(title,3,"ZUSPICI",Enum.Font.GothamBlack,"ffedce",110),.314,.5,.628,.94)
place(label(title,3,"US",Enum.Font.GothamBlack,"ffedce",110),.891,.5,.218,.94)
local function disk(parent,z,col,size)
    local o=place(node("Frame",parent,z,col),.7,.5,size/5,size)
    Instance.new("UICorner",o).CornerRadius=UDim.new(1,0)
    return o
end
disk(title,3,"efb850",.7)
disk(title,4,"182931",.54)
place(node("Frame",title,5,"efb850"),.768,.84,.018,.47).Rotation=-42
place(node("Frame",title,5,"ffd78a"),.683,.39,.029,.034).Rotation=-37
place(node("Frame",title,5,"ca4933"),.314,.94,.62,.032).Rotation=-2
local tag=place(label(menu,2,L("TREINAMENTO   /   A ÚLTIMA CENA","TRAINING   /   THE FINAL SCENE"),code,"dcac69",15),.5,.116,.88,.079)
place(node("Frame",menu,2,"b28c5d"),.5,.58,.84,.004)
local play=place(node("TextButton",menu,3,"e5bd7b"),.5,.796,.56,.227)
local cap=Instance.new("UISizeConstraint")
cap.MaxSize=Vector2.new(239,61) cap.MinSize=Vector2.new(140,43) cap.Parent=play
play.Rotation=-2
place(node("Frame",play,4,"8b3227"),.045,.5,.09,1)
place(node("Frame",play,4,"493121"),.55,.1,.84,.025)
place(node("Frame",play,4,"493121"),.55,.9,.84,.025)
place(label(play,5,L("JOGAR   →","PLAY   →"),Enum.Font.GothamBlack,"25190f",24),.54,.5,.78,.55)
local zoom=Instance.new("UIScale",play)
local function hover(on)
    game:GetService("TweenService"):Create(zoom,TweenInfo.new(.16),{Scale=on and 1.07 or 1}):Play()
    play.BackgroundColor3=rgb(on and "ffe1a9" or "e5bd7b")
end
play.MouseEnter:Connect(function() hover(true) end)
play.MouseLeave:Connect(function() hover(false) end)
local lighting=game:GetService("Lighting")
lighting.ClockTime=1 lighting.Brightness=0 lighting.Ambient=rgb("24232b")
lighting.OutdoorAmbient=rgb("172135") lighting.GlobalShadows=true
lighting.ExposureCompensation=-.24
local tone=Instance.new("ColorCorrectionEffect")
tone.Contrast=.1 tone.Saturation=-.13 tone.Parent=lighting
local bloom=Instance.new("BloomEffect")
bloom.Intensity=.16 bloom.Size=24 bloom.Threshold=1.3 bloom.Parent=lighting
local room=Instance.new("Folder")
room.Name="Night shift" room.Parent=workspace
local files=S.office(room,L)
local started=false
local time,t=0,0
local cast={}
local portraits=require(script:WaitForChild("Portrait"))
local build=require(script:WaitForChild("Cast"))
local read,disconnect,busy,scene,pose,openFolder
local loaded=false
local alive=true
local loading=place(label(menu,4,L("PREPARANDO O CASO…","PREPARING THE CASE…"),code,"f4e0bd",18),.5,.79,.84,.15)
play.Visible=false
local function prepare(job)
    task.spawn(function()
        while alive do
            local ok,err=pcall(job)
            if ok then return end
            warn(err)
            task.wait(3)
        end
    end)
end
prepare(function()
    local ok,model=pcall(function() return Players:CreateHumanoidModelFromUserIdAsync(player.UserId) end)
    if not ok then model=build(room,0) end
    if not alive then model:Destroy() return end
    local okRig,actor=pcall(createActor,room,model)
    if not okRig then
        warn(actor)
        model:Destroy()
        actor=createActor(room,build(room,0))
    end
    pose=actor
end)
prepare(function() local m=build(room,4) cast.mentor=m.photo m.model:Destroy() end)
for i=1,3 do
    prepare(function() cast[i]=build(room,i) end)
end
task.spawn(function()
    while alive and not (pose and cast.mentor and cast[1] and cast[2] and cast[3]) do task.wait(.1) end
    if not alive then return end
    local db=require(script:WaitForChild("Investigation"))(L,require(script.Lines)(L),require(script.Case)(L))
    read,disconnect,busy,openFolder=require(script:WaitForChild("Archive"))(room,files,L,cast,db)
    scene=require(script:WaitForChild("Interview"))(gui,room,cast,L,db,openFolder)
    loading.Visible=false loaded=true
end)
play.Activated:Connect(function()
    if not started and play.Visible then started=true end
end)
local connection
connection=Run.RenderStepped:Connect(function(dt)
    local camera=workspace.CurrentCamera
    if not camera then return end
    local w,h=camera.ViewportSize.X,camera.ViewportSize.Y
    if w<=1 or h<=1 then return end
    time=time+dt
    if started then t=math.min(3.85,t+dt) end
    local x,y,z,ty,tz,fov,k=Shot.sample(t,w/h)
    local idle=1-Shot.ease(0,1.1,t)
    camera.CameraType=Enum.CameraType.Scriptable
    camera.FieldOfView=fov
    camera.CFrame=CFrame.lookAt(V(x,y+.04*idle*math.sin(time*.61),z),V(0,ty,tz))
    camera.Focus=C(0,ty,tz)
    local away=false
    if t>=3.85 and scene then
        away=scene(dt,camera,time,pose,busy())
        read(dt,not away and camera or nil)
        portraits()
    end
    if pose and not away then pose(time,k) end
    local portrait=w/h<1.19
    menu.Size=UDim2.fromOffset(math.min(portrait and w*.83 or w*.44,580),math.min(portrait and h*.21 or h*.54,340))
    menu.Position=UDim2.fromScale(portrait and .5 or .265,portrait and .154 or .5)
    grad.Rotation=portrait and 90 or 0
    menu.Visible=t<.36
    local out=Shot.ease(0,.36,t)
    dark.BackgroundTransparency=out
    menu.Position=menu.Position+UDim2.fromOffset(-w*.15*out,0)
    for _,o in ipairs(menu:GetDescendants()) do
        if o:IsA("TextLabel") then o.TextTransparency=out
        elseif o:IsA("TextButton") or o:IsA("Frame") then o.BackgroundTransparency=out end
    end
    mask.BackgroundTransparency=Shot.ease(.06,.61,time)
    mask.Visible=time<.61
    play.Visible=loaded

end)
gui.Destroying:Connect(function()
    alive=false
    if disconnect then disconnect() end
    connection:Disconnect()
    room:Destroy() tone:Destroy() bloom:Destroy()
end)

