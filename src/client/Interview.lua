local S=require(script.Parent.Set)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi=math.pi
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function path(nodes,t)
    for n=2,#nodes do
        local a,b=nodes[n-1],nodes[n]
        if t<b[1] then
            local f=math.clamp((t-a[1])/(b[1]-a[1]),0,1)
            local delta=b[2]-a[2]
            local dir=delta.Unit
            local p=a[2]:Lerp(b[2],f)
            local facing=CFrame.lookAt(p,p+dir)
            if n>2 and f<.32 then
                local prior=(a[2]-nodes[n-2][2]).Unit
                facing=CFrame.lookAt(p,p+prior):Lerp(facing,ease(f/.32))
            end
            return facing,math.min(1,f*8,(1-f)*8)
        end
    end
    local last=nodes[#nodes][2]
    return CFrame.lookAt(last,last+(last-nodes[#nodes-1][2])),0
end
return function(gui,room,cast,L,db,openFolder)
    local wing=require(script.Parent.Wing)(room)
    local profiles=require(script.Parent.Case)(L)[3]
    local Delivery=require(script.Parent.Delivery)
    local layoutFor=require(script.Parent.Layout)
    local layout,vw,vh
    local function place(o,r)
        local x,y,w,h=table.unpack(r)
        o.Position=UDim2.fromOffset(x+w/2,y+h/2)
        o.Size=UDim2.fromOffset(w,h)
    end
    local state,elapsed,chosen="desk",0,1
    local profile,selectedPath
    local function widget(button,x,y,w,h,label)
        local b=Instance.new(button and "TextButton" or "TextLabel")
        b.AnchorPoint=Vector2.new(.5,.5)
        b.Size=UDim2.fromScale(w,h) b.Position=UDim2.fromScale(x,y)
        b.BackgroundColor3=Color3.fromHex(button and "e9c996" or "121c20")
        b.TextColor3=Color3.fromHex(button and "231e18" or "fbe9cf")
        b.ZIndex=5 b.Font=Enum.Font.GothamBold b.TextScaled=true b.TextWrapped=true
        b.BorderSizePixel=0 b.Visible=false b.Text=label or "" b.Parent=gui
        Instance.new("UICorner",b).CornerRadius=UDim.new(0,5)
        local pad=Instance.new("UIPadding",b)
        pad.PaddingLeft=UDim.new(.035,0) pad.PaddingRight=pad.PaddingLeft
        pad.PaddingTop=UDim.new(.09,0) pad.PaddingBottom=pad.PaddingTop
        Instance.new("UITextSizeConstraint",b).MaxTextSize=button and 18 or 22
        return b
    end
    local go=widget(true,.337,.906,.59,.074)
    local back=widget(true,.19,.906,.32,.074)
    local confirm=widget(true,.75,.906,.44,.074)
    local speech=widget(true,0,0,1,1)
    speech.BackgroundColor3=Color3.fromHex("121c20") speech.TextColor3=Color3.fromHex("fff1d4")
    speech.TextXAlignment=Enum.TextXAlignment.Left speech.Font=Enum.Font.GothamMedium
    speech.AutoButtonColor=false
    local speechPad=speech:FindFirstChildOfClass("UIPadding")
    speechPad.PaddingRight=UDim.new(0,33)
    local academy=require(script.Parent.Academy)(gui,cast,L,db,widget)
    local hits,questions={},{}
    local voice=require(script.Parent.Voice)(gui)
    local sigh=Instance.new("Sound",gui)
    sigh.SoundId="rbxassetid://9113585393" sigh.Volume=.26
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({sigh}) end) end)
    local line,skip,performance
    local function say(text,style)
         sigh:Stop()
        skip=false
        local prefix=profiles[chosen][1].."  •  "
        line=Delivery.start(text,style)
        line.prefix=utf8.len(prefix)
        speech.Text=prefix..text
        speech.MaxVisibleGraphemes=line.prefix
    end
    speech.Activated:Connect(function() if state=="talk" and line then skip=true end end)
    local notebook=require(script.Parent.Notebook)(gui,L,db,widget,place)
    local folderButtons={}
    for i,title in ipairs({L("Balcão","Desk photos"),L("Câmeras","Cameras"),L("Fichas","Profiles")}) do
        local b=widget(true,0,0,1,1,title)
        b.BackgroundColor3=Color3.fromHex("c8ded1")
        b.Activated:Connect(function()
            if state=="desk" and notebook.open then
                notebook:close()
                openFolder(i)
            end
        end)
        folderButtons[i]=b
    end
    local bang=widget(false,.937,.565,.061,.059,"!")
    bang.BackgroundColor3=Color3.fromHex("f1bb52") bang.TextColor3=Color3.fromHex("372311")
    bang.ZIndex=7
    local labels,choices={},{}
    local more=widget(true,.5,.906,.25,.074)
    local empty=widget(false,.5,.769,.87,.091)
    local pending,unlocked,challenging,reading=nil,false,nil,false
    local thumbnails={}
    local exhibit
    local function clearPaper()
        if exhibit then exhibit.part:Destroy() exhibit=nil end
    end
    local sourcePage,sources=0,{}
    local function proofAt(n)
        if sourcePage==0 then return db.photos[n] end
        return sources[(sourcePage-1)*4+n]
    end
    local function list()
        choices=db:options(chosen)
        sources=db:sources(challenging and challenging.row)
        if not challenging then sourcePage=0 end
        for n,q in ipairs(questions) do
            local opt=choices[n]
            local photo=proofAt(n)
            local visible
            if challenging then
                visible=photo and db.known[photo.id] and photo.id~=challenging.row.id and not db.tried[challenging.row.id..photo.id]
                q.Text=photo and photo.title or ""
            elseif opt then
                visible=not db.blocked[chosen] and (db.strain[chosen]<2 or opt.press)
                q.Text=opt.press and (L("Contrariar • ","Challenge • ")..opt.row.topic) or
                    ((#opt.row.needs>0 and "!  " or "")..opt.row.q)
            end
            q.Visible=state=="talk" and not pending and visible==true
            thumbnails[n].Visible=challenging~=nil and sourcePage==0
            q.TextTransparency=challenging and sourcePage==0 and 1 or 0
            q.BackgroundColor3=Color3.fromHex(challenging and "e9dbc1" or opt and opt.press and "e8a68a" or "e9c996")
        end
        more.Visible=state=="talk" and (pending~=nil or (challenging~=nil and #sources>0) or exhibit~=nil)
        more.Text=pending and L("Mostrar tudo","Show all") or exhibit and L("Guardar","Put away") or
            (sourcePage==math.ceil(#sources/4) and L("Fotos","Photos") or L("Anotações ","Notes ")..(sourcePage+1))
    end
    more.Activated:Connect(function()
        if pending then skip=true
        elseif exhibit then clearPaper() list()
        elseif challenging then sourcePage=(sourcePage+1)%(math.ceil(#sources/4)+1) list() end
    end)
    local function display(text)
        line=nil  sigh:Stop()
        if performance then performance.mouth=0 performance.breath=0 end
        speech.Text=text speech.MaxVisibleGraphemes=-1
    end
    local function switch(nextState)
        clearPaper()
        if profile then profile:Destroy() profile=nil end
        notebook:close()
        line=nil performance=nil sigh:Stop()
        state=nextState elapsed=0
        pending=nil unlocked=false challenging=nil
        if state=="wait" then
            for i,o in ipairs(labels) do
                local name=profiles[i][1]:match("^%S+")
                local fresh=false
                for _,opt in ipairs(db:options(i)) do
                    if not opt.press and #opt.row.needs>0 then fresh=true end
                end
                o.Text=name..(fresh and "  !" or "")
            end
        end
        
        if state=="file" then
            profile=S.part(room,"Profile",C(),V(1.56,2.145,.01),"f6efdb")
            profile.CastShadow=false
            require(script.Parent.Print)(profile,profiles[chosen],3,chosen,3,L,cast,true)
        elseif state=="escort" then
            selectedPath={{0,V(12+chosen*4,0,-2.55)},{1.4,V(20,0,1.8)},
                {3.65,V(20,0,11.3)},{4.65,V(23.6,0,13.3)},
                {5.58,V(23.6,0,16.94)},{6.5,V(20,0,16.94)}}
        elseif state=="talk" then
            db.blocked[chosen]=nil db.strain[chosen]=0
            list()
            say(({L("A cortina sobe em uma hora!","Curtain in one hour!"),L("Vamos aos fatos.","Just the facts."),L("Trouxe agulha e linha. Serve?","I brought a needle and thread. Will that do?")})[chosen],{emotion=({"cautious","firm","startled"})[chosen],turn="calm",at=.65})
        end
    end
    go.Activated:Connect(function()
        if state~="desk" or not go.Visible then return end
        local p=db:nextPhoto()
        notebook:close()
        if p then openFolder(p.folder,p.page)
        else switch("enter") end
    end)
    confirm.Activated:Connect(function()
        if state=="wait" and db:readyReport() and not db.solved then notebook:close() academy("report")
        elseif state=="file" then switch("escort")
        elseif state=="desk" and reading=="next" then openFolder("next") end
    end)
    back.Activated:Connect(function()
        if state=="desk" and reading then openFolder("close")
        elseif challenging then
            display(profiles[chosen][1].."  •  "..challenging.row.a)
            challenging=nil list()
        elseif state=="wait" then switch("desk")
        elseif state=="file" or state=="talk" then switch("wait") end
    end)
    for i=1,3 do
        local b=widget(true,.5,.5,.2,.5)
        local tag=widget(true,.5,.5,.2,.059,"")
        tag.BackgroundColor3=Color3.fromHex("182329") tag.ZIndex=6
        tag.TextColor3=Color3.fromHex("ffce6d") labels[i]=tag
        b.BackgroundTransparency=1 b.AutoButtonColor=false hits[i]=b
        local function selectActor()
            if state=="wait" then chosen=i switch("file") end
        end
        tag.Activated:Connect(selectActor)
        b.Activated:Connect(selectActor)
    end
    for n=1,4 do
        local q=widget(true,n%2==1 and .27 or .73,n<=2 and .733 or .817,.445,.076)
        questions[n]=q
        local preview=Instance.new("Frame",q)
        preview.BackgroundTransparency=1 preview.Size=UDim2.fromScale(1,1)
        thumbnails[n]=preview
        local crop=Instance.new("Frame",preview)
        crop.BorderSizePixel=0 crop.Size=UDim2.fromScale(.37,1)
        require(script.Parent.Photos)(crop,n)
        local caption=widget(false,.70,.5,.59,1,db.photos[n].title)
        caption.BackgroundTransparency=1 caption.TextColor3=Color3.fromHex("241e19")
        caption.Parent=preview caption.Visible=true
        q.Activated:Connect(function()
            if state~="talk" or pending or not q.Visible then return end
            notebook:close()
            clearPaper()
            unlocked=false
            local opt=challenging or choices[n]
            if not opt then return end
            if challenging then
                challenging=nil
                local proof=proofAt(n).id
                if not db:challenge(opt.row,proof) then
                    pending={reaction=true}
                    say(db:reply(opt.row,proof),{emotion="skeptical"})
                    list() return
                end
                opt.evidence=proof
            elseif opt.press then
                challenging=opt
                display(L("O que contradiz esta fala?  ","What contradicts this?  ").."“"..opt.row.a.."”")
                list() return
            end
            if opt.row.exhibit then
                exhibit=require(script.Parent.Exhibit)(room,cast[chosen],opt.row.exhibit,L)
            end
            pending=opt
            local style=opt.row.acting
            say(opt.press and opt.row.p or opt.row.a,opt.press and style.press or style.answer)
            list()
        end)
    end
    local function finish()
        local opt=pending
        pending=nil
        if opt.reaction then list() return end
        unlocked=db:answer(opt.row,opt.press,opt.evidence)
        if opt.row.id=="door" and not opt.press then
            academy("lesson",L("Nilo disse que a porta ficou fechada. Contrariar é mostrar uma prova incompatível com a fala. Toque em Contrariar e compare os horários das câmeras. Um palpite ruim pode irritá-lo.","Nilo says the door stayed shut. Challenge means presenting evidence that contradicts a claim. Tap Challenge and compare the two camera times. A bad guess may upset him."))
        end
        list()
    end
    local entry={{0,V(0,0,-1.45)},{1.1,V(4,0,0)},{2.1,V(8,0,0)},{3.55,V(13.5,0,0)}}
    local escort={{0,V(13.5,0,0)},{1.58,V(20,0,5.9)},{2.72,V(20,0,11.6)},{3.98,V(15.1,0,15.1)},
        {5.72,V(15.1,0,23.06)},{6.82,V(20,0,23.06)}}
    -- Both approach from the aisle in front of the seat. Turn in place,
    -- then back up as the knees fold. No translation through a chair back.
    local function settle(cf,step,t,arrival,sign)
        if t<arrival then return cf,step,0 end
        local turn=ease((t-arrival)/.42)
        local fold=ease((t-arrival-.42)/.86)
        local shift=ease((t-arrival-.54)/.74)
        local z=20+sign*(3.06+1.8*shift)
        local yaw=sign==1 and -pi*.5*(1-turn) or pi*.5*(1+turn)
        return C(20,0,z)*A(0,yaw,0),0,fold
    end
    return function(dt,cam,time,pose,busy)
        
        elapsed=elapsed+dt
        local w,h=cam.ViewportSize.X,cam.ViewportSize.Y
        if vw~=w or vh~=h then
            vw,vh=w,h layout=layoutFor(w,h)
            place(go,layout.go) place(confirm,layout.confirm)
            place(speech,layout.speech) place(more,layout.page) place(empty,layout.empty)
            local r=layout.speech
            place(bang,{r[1]+r[3]-29,r[2]+5,24,24})
            for i,o in ipairs(questions) do place(o,layout["q"..i]) end
            for i,o in ipairs(labels) do place(o,layout["tag"..i]) end
        end
        local e=elapsed
        local desk,enter,wait,file,walk,talk=state=="desk",state=="enter",state=="wait",state=="file",state=="escort",state=="talk"
        if desk and not busy then
            academy("intro",L("Primeiro plantão, agente? Sou Torres. Montei uma simulação no Teatro Aurora. O roteiro sumiu. Use Ver foto e depois Próxima. Eu cuido das anotações.","First shift, agent? I’m Torres. In this drill at Aurora Theatre, the script has vanished. Use View photo, then Next. I’ll take notes."))
            if not db:nextPhoto() then academy("notes",L("Guardou a última foto? Abra o Caderno. Caso organiza os horários. As outras abas guardam cada depoimento. Depois escolha Ver suspeitos e toque em Nilo.","Open Notes. Case shows the timeline. The other tabs store interviews. Choose View suspects and tap Nilo.")) end
        elseif wait and db:readyReport() then
            academy("final",L("Agora é com você. Toque em Acusar. Escolha quem levou o roteiro, por quê e como. Ao lado de cada resposta, indique a prova que a sustenta.","Your turn. Tap Accuse. Pick who took the script, why and how. Attach supporting evidence to each answer."))
        end
        reading=desk and busy
        local guide
        if not busy and (desk or wait) then guide=db:goal()
        elseif talk then
            if db.solved then guide=db:goal()
            elseif db.blocked[chosen] then guide=L("Entrevista encerrada. Volte à sala de espera.","Interview over. Return to the waiting room.")
            elseif db.strain[chosen]>=2 then guide=L("Apresente uma prova concreta ou volte mais tarde.","Show concrete evidence or return later.")
            elseif challenging then guide=L("Escolha uma prova ou cancele.","Choose evidence or cancel.")
            else guide=db:goal() end
        end
        notebook:update(dt,not busy and (desk or wait or talk),talk and chosen or nil,layout,guide,challenging~=nil or db.strain[chosen]>=2)
        local nextPhoto=db:nextPhoto()
        go.Text=nextPhoto and
            (L("Ver foto ","View photo ")..((nextPhoto.folder-1)*2+nextPhoto.page).." / 4  →") or L("Ver suspeitos  →","View suspects  →")
        go.Visible=desk and not busy
        for i,b in ipairs(folderButtons) do
            b.Visible=desk and notebook.open
            if b.Visible then place(b,layout["tag"..i]) end
        end
        place(back,talk and layout.returnBtn or layout.back)
        back.Visible=wait or file or talk or reading=="next" or reading=="last"
        back.Text=reading and L("Guardar","Put away") or challenging and L("Cancelar","Cancel") or
            wait and L("← Mesa","← Desk") or L("← Voltar","← Back")
        confirm.Visible=(file and e>.34) or reading=="next"
        confirm.Text=reading and L("Próxima  →","Next  →") or L("Interrogar  →","Interview  →")
        if wait and db:readyReport() and not db.solved then
            local r=layout.back
            place(back,{r[1],r[2],r[3]*.46,r[4]})
            place(confirm,{r[1]+r[3]*.49,r[2],r[3]*.51,r[4]})
            confirm.Visible=true confirm.Text=L("Acusar","Accuse")
        else place(confirm,layout.confirm) end
        if reading=="last" then
            local r=layout.back
            place(back,{r[1],r[2],layout.confirm[1]+layout.confirm[3]-r[1],r[4]})
        end
        if file and e>.34 then db:read(3,chosen) end
        speech.Visible=talk
        empty.Visible=talk and #choices==0 and not pending
        if empty.Visible then
            empty.Text=db:goal()
        end
        if not talk then
            more.Visible=false
            for _,q in ipairs(questions) do q.Visible=false end
        end
        bang.Visible=talk and unlocked
        for _,tag in ipairs(labels) do tag.Visible=wait end
        for _,h in ipairs(hits) do h.Visible=wait end
        wing(enter and ease((e-2.4)/.75)*(1-ease((e-4.8)/.85)) or 0,walk and ease((e-.94)/.72)*(1-ease((e-4.72)/1.08)) or 0,talk or (walk and e>=9.15))
        if desk then return false end
        local aspect=cam.ViewportSize.X/cam.ViewportSize.Y
        local function look(eye,focus,fov)
            cam.CFrame=CFrame.lookAt(eye,focus)
            cam.Focus=C(focus) cam.FieldOfView=fov
        end
        local base,sit,speed=C(19,0,0),0,0
        if enter then
            sit=1-ease((e-.14)/.71)
            base,speed=path(entry,e-.85)
            if e<.85 then base=C(0,0,-1.45*ease(e/.72)) end
            base=C(base.Position)*A(0,-pi/2*ease((e-.64)/.47)*(1-ease((e-4.35)/.6)),0)
            if e<2.55 then
                look(V(3+math.min(4,base.X),5.1,7),base.Position+V(1,2.8,0),math.min(95,math.max(48,45/aspect)))
            else
                look(V(18,5,8),V(16,2.7,-1.6),math.min(95,math.max(64,55/aspect)))
            end
        elseif wait or file then
            base=C(13.5,0,0)
            look(V(20,3.74,aspect<.6 and 9 or 7.45),V(20,2.1,-2.55),math.min(110,math.max(55,math.deg(2*math.atan(.78/aspect)))))
            for i,b in ipairs(hits) do
                local p=cam:WorldToViewportPoint(V(12+i*4,2.65,-2.55))
                local edge=cam:WorldToViewportPoint(V(13.86+i*4,2.65,-2.55))
                local w=math.abs(edge.X-p.X)*2
                local bottom=math.min(layout.tag1[2]-6,p.Y+w*.85)
                local top=math.max(0,p.Y-w*.85)
                b.Position=UDim2.fromOffset(p.X,(bottom+top)/2)
                b.Size=UDim2.fromOffset(w,math.max(1,bottom-top))
            end
            if file then
                local h=math.max(3.27,1.81/aspect)
                local dist=h/(2*math.tan(math.rad(cam.FieldOfView*.5)))
                profile.CFrame=cam.CFrame*C(0,-h*(1-ease(e/.34))+.04*h,-dist)*A(0,pi,0)
            end
        elseif walk then
            base,speed=path(escort,e-.52)
            base,speed,sit=settle(base,speed,e-.52,6.82,1)
            if e<.83 then
                local x=12+chosen*4
                look(V(x+.65,4.3,1.4),V(x,4.1,-2.55),math.max(42,math.min(85,37/aspect)))
            elseif e<3.5 then
                look(V(27,5.8,math.min(8,base.Z+3)),V(19,2.6,base.Z-2.8),math.min(100,math.max(60,52/aspect)))
            elseif e<8.96 then
                look(V(28,6.7,18),V(19,2.9,19.3),math.min(100,math.max(66,55/aspect)))
            end
        else base=C(20,0,24.86) sit=1 end
        if pose then pose(time,1,base,sit,speed) end
        if talk and line then
            performance=Delivery.advance(line,dt,skip)
            speech.MaxVisibleGraphemes=line.prefix+line.shown
            if performance.exhale then
                sigh.PlaybackSpeed=({1.13,.87,1})[chosen] sigh:Play()
            end
            for n=1,performance.voices do voice:emit(chosen) end
            if performance.breath==0 or skip then sigh:Stop() end
            if performance.done then
                line=nil
                if pending then finish() end
            end
        end
        for i,actor in ipairs(cast) do
            local pos
            local delay=e-3.23-i*.16
            local duration=({.85,1.01,.69})[i]
            local seated=enter and 1-ease((delay-.12)/duration) or 0
            local forward=enter and ease(delay/duration) or 1
            pos=C(12+i*4,0,-4+1.45*forward)*A(0,pi+.07*math.sin(time*.75+i)*forward,0)
            local shock=enter and math.exp(-((delay-.17)^2)/.041) or 0
            local step=0
            if chosen==i and walk then
                pos,step=path(selectedPath,e-.89)
                pos,step,seated=settle(pos,step,e-.89,6.5,-1)
                shock=math.exp(-((e-.24)^2)/.032)+math.exp(-((e-9.33)^2)/.043)
            elseif chosen==i and talk then pos=C(20,0,15.14)*A(0,pi,0) seated=1 end
            if performance and i==chosen then performance.show=exhibit~=nil end
            actor.pose(pos,time,seated,step,shock,0,chosen==i and performance or nil,dt)
        end
        if talk or (walk and e>=8.96) then
            -- Keep dialogue to the right on short landscape screens.
            local wide=layout.wide
            local height=wide and 5.55 or math.max(7.7,2.72/aspect)
            local fov=math.deg(2*math.atan(height/13))
            local x=wide and 20+.28*aspect*height or 20
            local eye=V(x,4.92,21.64)
            local pitch=math.atan((4.43-4.92)/6.5)-math.atan((wide and .09 or .19)*height/6.5)
            look(eye,V(x,4.92+6.5*math.tan(pitch),15.14),fov)
        end
        if exhibit and talk then exhibit.step(dt,cam,layout.wide) end
        if enter and e>5.8 then switch("wait")
        elseif walk and e>10.12 then switch("talk") end
        return true
    end
end
