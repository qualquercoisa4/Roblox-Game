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
return function(gui,room,cast,L,db)
    local wing=require(script.Parent.Wing)(room)
    local profiles=require(script.Parent.Case)(L)[3]
    local state,elapsed,chosen="desk",0,1
    local profile,selectedPath
    local function widget(button,x,y,w,h)
        local b=Instance.new(button and "TextButton" or "TextLabel")
        b.AnchorPoint=Vector2.new(.5,.5)
        b.Size=UDim2.fromScale(w,h) b.Position=UDim2.fromScale(x,y)
        b.BackgroundColor3=Color3.fromHex(button and "e9c996" or "121c20")
        b.TextColor3=Color3.fromHex(button and "231e18" or "fbe9cf")
        b.Font=Enum.Font.GothamBold b.TextScaled=true b.TextWrapped=true
        b.BorderSizePixel=0 b.Visible=false b.Text="" b.Parent=gui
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
    local speech=widget(false,.5,.621,.9,.127)
    local hits,questions={},{}
    local voice=Instance.new("Sound",gui)
    voice.SoundId="rbxasset://sounds/electronicpingshort.wav"
    voice.Volume=.16
    local sentence,stamp,shown="",0,0
    local function say(text)
        text=profiles[chosen][1].."  •  "..text
        sentence=text stamp=elapsed shown=0 speech.Text=text speech.MaxVisibleGraphemes=0
    end
    local notebook=require(script.Parent.Notebook)(gui,L,db,widget)
    local bang=widget(false,.937,.565,.061,.059,"!")
    bang.BackgroundColor3=Color3.fromHex("f1bb52") bang.TextColor3=Color3.fromHex("372311")
    bang.ZIndex=7
    local labels,choices={},{}
    local more=widget(true,.5,.906,.25,.074)
    local empty=widget(false,.5,.769,.87,.091)
    local page,pending,unlocked=1,nil,false
    local function list()
        choices=db:options(chosen)
        page=math.min(page,math.max(1,math.ceil(#choices/4)))
        for n,q in ipairs(questions) do
            local opt=choices[(page-1)*4+n]
            q.Visible=state=="talk" and opt~=nil and not pending
            if opt then
                q.Text=(opt.press and L("Pressionar • ","Press • ") or #opt.row.needs>0 and "!  " or "")..opt.row.q
                q.BackgroundColor3=Color3.fromHex(opt.press and "c8ded1" or "e9c996")
            end
        end
        more.Visible=state=="talk" and #choices>4 and not pending
        more.Text=page.." / "..math.ceil(#choices/4).."  ›"
    end
    more.Activated:Connect(function()
        if notebook.open or pending or state~="talk" or #choices<=4 then return end
        page=page%math.ceil(#choices/4)+1 list()
    end)
    local function switch(nextState)
        if profile then profile:Destroy() profile=nil end
        state=nextState elapsed=0
        pending=nil unlocked=false page=1
        if state=="wait" then
            for i,o in ipairs(labels) do
                local name=profiles[i][1]:match("^%S+")
                o.Text=name..(#db:options(i)>0 and "  !" or "")
            end
        end
        voice:Stop()
        if state=="file" then
            profile=S.part(room,"Profile",C(),V(1.56,2.145,.01),"f6efdb")
            profile.CastShadow=false
            require(script.Parent.Print)(profile,profiles[chosen],3,chosen,3,L,cast,true)
        elseif state=="escort" then
            selectedPath={{0,V(12+chosen*4,0,-2.55)},{1.4,V(20,0,1.8)},
                {3.65,V(20,0,11.3)},{4.65,V(23.6,0,13.3)},
                {5.58,V(23.6,0,16.94)},{6.5,V(20,0,16.94)}}
        elseif state=="talk" then
            list()
            say(({L("Posso ir embora depois disso?","Can I leave after this?"),L("Vou contar o que vi.","I'll tell you what I saw."),L("Por que essa luz tão forte?","Why is that light so bright?")})[chosen])
        end
    end
    go.Text=L("VER SUSPEITOS   →","VIEW SUSPECTS   →")
    go.Activated:Connect(function() if state=="desk" and go.Visible then switch("enter") end end)
    confirm.Text=L("INTERROGAR   →","QUESTION   →")
    confirm.Activated:Connect(function() if state=="file" then switch("escort") end end)
    back.Activated:Connect(function()
        if notebook.open or pending then return end
        if state=="wait" then switch("desk")
        elseif state=="file" or state=="talk" then switch("wait") end
    end)
    for i=1,3 do
        local b=widget(true,.5,.5,.2,.5)
        local tag=widget(false,.5,.5,.2,.059,"")
        tag.TextColor3=Color3.fromHex("ffce6d") labels[i]=tag
        b.BackgroundTransparency=1 b.AutoButtonColor=false hits[i]=b
        b.Activated:Connect(function()
            if state=="wait" and not notebook.open then chosen=i switch("file") end
        end)
    end
    for n=1,4 do
        local q=widget(true,n%2==1 and .27 or .73,n<=2 and .733 or .817,.445,.076)
        questions[n]=q
        q.Activated:Connect(function()
            if state~="talk" or pending or notebook.open or not q.Visible then return end
            local opt=choices[(page-1)*4+n]
            if not opt then return end
            pending=opt unlocked=false
            say(opt.press and opt.row.p or opt.row.a)
            list()
        end)
    end
    local function finish()
        local opt=pending
        pending=nil
        unlocked=db:answer(opt.row,opt.press)
        page=1 list()
        if not opt.press and opt.row.p then
            -- Keep the just-heard answer within reach, even on long lists.
            for n,v in ipairs(choices) do
                if v.row==opt.row and v.press then page=math.ceil(n/4) break end
            end
            list()
        end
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
        if not notebook.open then elapsed=elapsed+dt end
        local e=elapsed
        local desk,enter,wait,file,walk,talk=state=="desk",state=="enter",state=="wait",state=="file",state=="escort",state=="talk"
        notebook:update(dt,not busy and (desk or wait or (talk and not pending)),talk and chosen or nil,talk)
        go.Visible=desk and not busy and not notebook.open
        back.Visible=wait or file or (talk and not pending)
        back.Text=wait and L("← MESA","← DESK") or L("← VOLTAR","← BACK")
        confirm.Visible=file and e>.34
        if file and e>.34 then db:read(3,chosen) end
        speech.Visible=talk
        empty.Visible=talk and #choices==0 and not pending
        if empty.Visible then
            empty.Text=db.known["end"] and L("Depoimento concluído. Consulte suas anotações.","Statement complete. Review your notes.") or L("Sem perguntas disponíveis. Consulte as pastas e os demais suspeitos.","No questions left here. Check the files and other suspects.")
        end
        if not talk then
            more.Visible=false
            for _,q in ipairs(questions) do q.Visible=false end
        end
        bang.Visible=talk and unlocked
        for _,tag in ipairs(labels) do tag.Visible=wait end
        for _,h in ipairs(hits) do h.Visible=wait end
        wing(desk and 0 or enter and ease((e-2.4)/.75) or 1,walk and ease((e-.94)/.72) or 0,talk or (walk and e>=9.15))
        if desk then return notebook.open end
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
            look(V(20,3.9,6),V(20,2.85,-2.55),math.min(110,math.max(55,math.deg(2*math.atan(.78/aspect)))))
            for i,b in ipairs(hits) do
                local p=cam:WorldToViewportPoint(V(12+i*4,2.65,-2.55))
                local edge=cam:WorldToViewportPoint(V(13.86+i*4,2.65,-2.55))
                local w=math.abs(edge.X-p.X)*2
                local y=math.min(p.Y+w*.67,cam.ViewportSize.Y*.817)
                labels[i].Position=UDim2.fromOffset(p.X,y)
                b.Position=UDim2.fromOffset(p.X,p.Y) b.Size=UDim2.fromOffset(w,math.max(w*1.61,(y-p.Y)*2+30))
            end
            if file then
                local h=math.max(3.04,1.81/aspect)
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
        local speaking=talk and not notebook.open and shown<(utf8.len(sentence) or 0)
        if speaking then
            local n=math.min(utf8.len(sentence),math.floor((e-stamp)*32))
            if math.floor(n/3)>math.floor(shown/3) then
                voice.PlaybackSpeed=({1.82,1.04,1.43})[chosen]+.09*math.sin(n)
                voice.TimePosition=0 voice:Play()
            end
            shown=n speech.MaxVisibleGraphemes=n
        else voice:Stop() end
        if pending and shown>=utf8.len(sentence) then finish() end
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
            actor.pose(pos,time,seated,step,shock,0,(chosen==i and speaking) and 1 or 0)
        end
        if talk or (walk and e>=8.96) then
            -- Frame the head at 31% of the viewport. Dialogue starts at 55.75%.
            local head=cast[chosen].model.Head.Position
            local h=math.max(6.65,2.72/aspect)
            local fov=math.deg(2*math.atan(h/13))
            local eye=V(20,4.92,21.64)
            local pitch=math.atan((head.Y-4.92)/6.5)-math.atan(.19*h/6.5)
            look(eye,V(20,4.92+6.5*math.tan(pitch),15.14),fov)
        end
        if enter and e>5.8 then switch("wait")
        elseif walk and e>10.12 then switch("talk") end
        return true
    end
end
