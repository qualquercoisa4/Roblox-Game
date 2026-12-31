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
local title=place(label(menu,2,"Zuspicious",serif,"f5e3be",110),.5,.37,1,.39)
local tag=place(label(menu,2,L("D I V I S Ã O   D E   C A S O S","C A S E   D I V I S I O N"),code,"dcac69",15),.5,.116,.88,.079)
place(node("Frame",menu,2,"b28c5d"),.5,.58,.84,.004)
local play=place(node("TextButton",menu,3,"e5bd7b"),.5,.796,.56,.227)
local cap=Instance.new("UISizeConstraint")
cap.MaxSize=Vector2.new(239,61) cap.MinSize=Vector2.new(140,43) cap.Parent=play
place(label(play,4,"P L A Y    ›",Enum.Font.GothamBold,"21190f",20),.5,.5,.86,.5)
play.MouseEnter:Connect(function() play.BackgroundColor3=rgb("ffe1a9") end)
play.MouseLeave:Connect(function() play.BackgroundColor3=rgb("e5bd7b") end)
local prompt=place(label(gui,5,L("ESCOLHA UM ARQUIVO","SELECT A FILE"),code,"ffe2ab",18),.5,.9,.8,.045)
prompt.TextStrokeTransparency=.32
prompt.Visible=false
local panel=node("Frame",gui,12,"e5d4b1")
panel.Position=UDim2.fromScale(.5,.5)
panel.Visible=false
panel.Active=true
local number=place(label(panel,13,"",code,"933730",18),.5,.14,.89,.09)
local heading=place(label(panel,13,"",serif,"231c19",42),.5,.32,.9,.19)
place(node("Frame",panel,13,"9e8666"),.5,.44,.84,.005)
local note=place(label(panel,13,"",code,"423328",20),.5,.605,.81,.26)
note.TextWrapped=true
local dismiss=place(node("TextButton",panel,14,"302925"),.5,.864,.56,.154)
place(label(dismiss,15,L("FECHAR","CLOSE"),code,"f4deb3",18),.5,.5,.9,.56)
dismiss.Activated:Connect(function() panel.Visible=false end)
local entries={
    {L("O desaparecimento","The disappearance"),L("Às 23h17, o vigia saiu da sala de arquivos. O livro de visitas desapareceu naquela mesma noite.","At 11:17 PM the guard left the archive. The visitors’ ledger vanished that night.")},
    {L("A testemunha","The witness"),L("A recepcionista afirma que o último visitante devolveu a chave antes das 23h. Ela se lembra de um casaco molhado.","The receptionist says the last visitor returned the key before 11 PM. She remembers a wet coat.")},
    {L("O registro","The log"),L("A fechadura registrou a entrada de uma chave reserva às 23h21. A chuva começou sete minutos depois.","A spare key opened the door at 11:21 PM. It started raining seven minutes later.")},
}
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
local files=S.office(room)
local buttons={}
local started=false
local time,t=0,0
for i=1,3 do
    local b=node("TextButton",gui,6)
    b.Visible=false
    b.Activated:Connect(function()
        if panel.Visible or t<3.85 then return end
        number.Text=L("CONFIDENCIAL","CONFIDENTIAL").."   /   00"..i
        heading.Text=entries[i][1]
        note.Text=entries[i][2]
        panel.Visible=true
    end)
    buttons[i]=b
end
local function spawnActor(model)
    local bin=Instance.new("Folder")
    local ok,pose=pcall(createActor,bin,model)
    if not ok then warn(pose) bin:Destroy() return end
    pose(time,0)
    bin.Parent=room
    return bin,pose
end
local bin,pose=spawnActor(nil)
local loaded=false
task.spawn(function()
    local ok,model=pcall(function() return Players:CreateHumanoidModelFromUserIdAsync(player.UserId) end)
    if ok and model then
        if started or not room.Parent then model:Destroy() return end
        local nextBin,nextPose=spawnActor(model)
        if nextBin then bin:Destroy() bin,pose=nextBin,nextPose end
    end
    loaded=true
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
    if pose then pose(time,k) end
    local portrait=w/h<1.19
    menu.Size=UDim2.fromOffset(math.min(portrait and w*.83 or w*.44,580),math.min(portrait and h*.26 or h*.54,340))
    menu.Position=UDim2.fromScale(portrait and .5 or .265,portrait and .182 or .5)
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
    play.Visible=loaded or time>2
    panel.Size=UDim2.fromOffset(math.min(440,w-32),math.min(330,h-32))
    local ready=t>=3.85 and not panel.Visible
    prompt.Visible=ready
    for i,b in ipairs(buttons) do
        b.Visible=ready
        if ready then
            local f=files[i]
            local q=camera:WorldToViewportPoint(f.Position+V(0,.13,0))
            local u=camera:WorldToViewportPoint(f.Position+V(.84,.13,0))
            local v=camera:WorldToViewportPoint(f.Position+V(0,.13,1.08))
            b.Position=UDim2.fromOffset(q.X,q.Y)
            b.Size=UDim2.fromOffset(math.abs(q.X-u.X)*2,math.abs(q.Y-v.Y)*2)
        end
    end
end)
gui.Destroying:Connect(function()
    connection:Disconnect()
    room:Destroy() tone:Destroy() bloom:Destroy()
end)
