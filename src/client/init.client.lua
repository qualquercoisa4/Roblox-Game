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
local playText=place(label(play,5,L("JOGAR   →","PLAY   →"),Enum.Font.GothamBlack,"25190f",24),.54,.5,.78,.55)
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
local caseGui,caseRoom,castRoot
local roster=require(script:WaitForChild("Catalog"))(L,require(script.Case)(L),require(script.Lines)(L))
local caseIndex=1
local selecting=false
local selection
local completedTutorial=false
local mentorRequested=false
local preparing,failed=false,false
local playerGui=gui.Parent
local startup=require(script:WaitForChild("Startup"))
local activeDb
local progress=game:GetService("ReplicatedStorage"):WaitForChild("ZuspiciousProgress",8)
if progress then
    progress.OnClientEvent:Connect(function(id,grade,xp,coins,elapsed,miss,wrong,replay)
        if id=="aurora" then return end
        local result=string.format(L("Nota %s   •   %d:%02d   •   +%d XP   •   +%d moedas","Grade %s   •   %d:%02d   •   +%d XP   •   +%d coins"),grade,math.floor(elapsed/60),elapsed%60,xp,coins)
        if replay then result=result..L(" (repetição)"," (replay)") end
        if activeDb and activeDb.config.id==id then
            activeDb.result=result.."\n"..string.format(L("Provas incorretas: %d   •   Acusações erradas: %d","Incorrect evidence: %d   •   Wrong accusations: %d"),miss,wrong)
        end
        if selecting then selection:result(result) end
    end)
end
local function clearCase()
    activeDb=nil
    if disconnect then disconnect() end
    if caseGui then caseGui:Destroy() caseGui=nil end
    if caseRoom then caseRoom:Destroy() caseRoom=nil end
    if castRoot then castRoot:Destroy() castRoot=nil end
    for _,actor in ipairs(cast) do if actor.photo then actor.photo:Destroy() end end
    if cast.mentor then cast.mentor:Destroy() end
    cast={}
    mentorRequested=false
    scene,read,disconnect,busy,openFolder=nil,nil,nil,nil,nil
    loaded=false failed=false started=false t=0
end
local function openSelection(completed)
    if completed=="aurora" then
        completedTutorial=true

    end
    clearCase()
    selecting=true
    selection:show(completed)
end
local function begin()
    if preparing or loaded or not alive then return end
    preparing=true failed=false
    loading.Text=L("PREPARANDO O CASO…","PREPARING THE CASE…")
    loading.Visible=true
    local config=roster[caseIndex]
    local currentCast=cast
    if not castRoot then
        castRoot=Instance.new("Folder") castRoot.Name="Case cast" castRoot.Parent=room
    end
    local jobs={}
    local function add(name,job,accept,optional)
        jobs[#jobs+1]={name=name,job=job,accept=accept,optional=optional}
    end
    if not pose then
        add("detetive",function(stage,basic)
            local model
            if basic then model=build(stage,0)
            else model=Players:CreateHumanoidModelFromUserIdAsync(player.UserId) end
            model.Parent=stage
            local fitted,reason=pcall(function() require(script.Uniform)(model,player) end)
            if not fitted then warn("Detective outfit",reason) end
            return createActor(stage,model)
        end,function(actor) pose=actor end)
    end
    for i=1,3 do
        if not cast[i] then
            add("suspeito "..i,function(stage,basic) return build(stage,i,basic,config.people[i]) end,
                function(actor) currentCast[i]=actor end)
        end
    end
    -- The mentor portrait is cosmetic. A failed catalog request cannot block Play.
    if config.tutorial and not mentorRequested then
        mentorRequested=true
        add("Torres",function(stage,basic)
            local m=build(stage,4,basic)
            m.model:Destroy()
            return m.photo
        end,function(photo) if cast==currentCast then currentCast.mentor=photo else photo:Destroy() end end,true)
    end
    startup(jobs,function()
        if not alive or cast~=currentCast then return end
        local stage=Instance.new("Folder")
        stage.Name="Case" stage.Parent=room
        local screen=Instance.new("ScreenGui")
        screen.Name="ZuspiciousCase"
        screen.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
        screen.IgnoreGuiInset=true screen.ResetOnSpawn=false screen.DisplayOrder=40
        local ok,err=xpcall(function()
            local db=require(script:WaitForChild("Investigation"))(L,config.rows,config.docs,config)
            activeDb=db
            if progress then db.send=function(...) progress:FireServer(...) end end
            read,disconnect,busy,openFolder=require(script:WaitForChild("Archive"))(stage,files,L,cast,db)
            scene=require(script:WaitForChild("Interview"))(screen,stage,cast,L,db,openFolder,function() openSelection(config.id) end)
        end,debug.traceback)
        preparing=false
        if ok then
            caseGui=screen caseRoom=stage
            screen.Parent=playerGui
            loading.Visible=false loaded=true
            playText.Text=L("JOGAR   →","PLAY   →")
            if selecting then
                selecting=false selection:hide() started=true
            end
        else
            warn("Zuspicious case initialization:",err)
            if disconnect then disconnect() end
            stage:Destroy() screen:Destroy()
            scene,read,disconnect,busy,openFolder=nil,nil,nil,nil,nil
            failed=true
            if selecting then selection:error() end
        end
    end,function(name,err)
        if not alive then return end
        warn("Zuspicious startup:",name,err)
        preparing=false failed=true
        if selecting then selection:error() end
    end,function(name)
        local stage=Instance.new("Folder")
        stage.Name=name stage.Parent=name=="detetive" and room or castRoot
        return stage
    end,function() return alive and cast==currentCast end)
end
selection=require(script:WaitForChild("Selection"))(gui,L,roster,function(i)
    if preparing then return end
    clearCase()
    caseIndex=i selecting=true
    begin()
end)
begin()
play.Activated:Connect(function()
    if started or not play.Visible then return end
    if loaded then
        if completedTutorial or player:GetAttribute("ZuspiciousTutorialDone")==true then openSelection("aurora") else started=true end
    elseif failed then begin() end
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
    menu.Visible=t<.36 and not selecting
    selection:update(w,h)
    local out=Shot.ease(0,.36,t)
    dark.BackgroundTransparency=out
    menu.Position=menu.Position+UDim2.fromOffset(-w*.15*out,0)
    for _,o in ipairs(menu:GetDescendants()) do
        if o:IsA("TextLabel") then o.TextTransparency=out
        elseif o:IsA("TextButton") or o:IsA("Frame") then o.BackgroundTransparency=out end
    end
    mask.BackgroundTransparency=Shot.ease(.06,.61,time)
    mask.Visible=time<.61
    play.Visible=loaded or failed
    if failed then
        playText.Text=L("TENTAR DE NOVO","TRY AGAIN")
        loading.Text=L("Não foi possível carregar o caso.","Could not load the case.")
        loading.Position=UDim2.fromScale(.5,.62)
        loading.Size=UDim2.fromScale(.88,.12)
    elseif preparing then
        loading.Position=UDim2.fromScale(.5,.79)
        loading.Size=UDim2.fromScale(.84,.15)
    end

end)
gui.Destroying:Connect(function()
    alive=false
    if disconnect then disconnect() end
    connection:Disconnect()
    clearCase()
    room:Destroy() tone:Destroy() bloom:Destroy()
end)

