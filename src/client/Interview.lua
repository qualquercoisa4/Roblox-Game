local S=require(script.Parent.Set)
local C,V,A=CFrame.new,Vector3.new,CFrame.Angles
local pi=math.pi
local function ease(t)
    t=math.clamp(t,0,1)
    return t*t*(3-2*t)
end
local function reversed(nodes)
    local out={}
    local endTime=nodes[#nodes][1]
    for i=#nodes,1,-1 do out[#out+1]={endTime-nodes[i][1],nodes[i][2]} end
    return out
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
return function(gui,room,cast,L,db,openFolder,onComplete)
    db.cast=cast
    local profiles=(db.docs or require(script.Parent.Case)(L))[3]
    local config=db.config
    local tutorial=not config or config.tutorial
    local wing=require(script.Parent.Wing)(room,profiles)
    local Delivery=require(script.Parent.Delivery)
    local layoutFor=require(script.Parent.Layout)
    local layout,vw,vh
    local rects={}
    local function place(o,r)
        rects[o]=r
        local x,y,w,h=table.unpack(r)
        o.Position=UDim2.fromOffset(x+w/2,y+h/2)
        o.Size=UDim2.fromOffset(w,h)
    end
    local state,elapsed,chosen="desk",0,1
    local profile,selectedPath,returnPath
    local deskFromWait=false
    local startSeated={true,true,true}
    local allowed
    local reportMessage
    local function permitted(button) return button.Visible and (not tutorial or allowed==button or (state=="desk" and button==back)) end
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
    local reward=widget(false,.5,.695,.86,.145)
    local speech=widget(false,0,0,1,1)
    speech.BackgroundColor3=Color3.fromHex("121c20") speech.TextColor3=Color3.fromHex("fff1d4")
    speech.TextXAlignment=Enum.TextXAlignment.Left speech.Font=Enum.Font.GothamMedium
    local speechPad=speech:FindFirstChildOfClass("UIPadding")
    speechPad.PaddingRight=UDim.new(0,33)
    local academy=require(script.Parent.Academy)(gui,cast,L,db,widget)
    local questions={}
    local voice=require(script.Parent.Voice)(gui)
    local sigh=Instance.new("Sound",gui)
    sigh.SoundId="rbxassetid://9113585393" sigh.Volume=.26
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({sigh}) end) end)
    local line,skip,performance
    local function say(text,style)
         sigh:Stop()
        skip=false
        voice:beginLine()
        local prefix=profiles[chosen][1].."  •  "
        line=Delivery.start(text,style)
        line.prefix=utf8.len(prefix)
        speech.Text=prefix..text
        speech.MaxVisibleGraphemes=line.prefix
    end
    local notebook=require(script.Parent.Notebook)(gui,L,db,widget,place)
    notebook.canOpen=function() return permitted(notebook.toggle) end
    local labels,choices={},{}
    local more=widget(true,.5,.906,.25,.074)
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
    -- Optional lines have no evidence ID and cannot unlock a deduction.
    local details={
        bia=L("Como aquece a voz?|Canto baixinho nos bastidores. A acústica é ótima.","How do you warm up?|I sing backstage. Great acoustics."),
        nilo=L("O teatro é antigo?|Até as dobradiças têm mais tempo aqui do que eu.","Is the theatre old?|Even the hinges have been here longer than me."),
        davi=L("Quem escolhe os tecidos?|A diretora escolhe as cores. O resto é comigo.","Who chooses fabrics?|The director picks colors. I handle the rest."),
        lara=L("O que gosta de desenhar?|Os leitores. Ninguém percebe quando está lendo.","What do you sketch?|Readers. They never notice."),
        ivo=L("Como veio hoje?|De ônibus. A linha do centro para na esquina.","How did you get here?|By bus. It stops on the corner."),
        rosa=L("Qual seção dá mais trabalho?|Infantil. Sempre encontro livros de cabeça para baixo.","Which section is hardest?|Kids. The books always end up upside down."),
        joana=L("Quem lava a louça?|Normalmente eu. Até gosto do silêncio depois da final.","Who washes up?|Usually me. I like the quiet afterwards."),
        mirela=L("O que assou primeiro?|Pão de milho. Ficou duro feito pedra.","What did you first bake?|Cornbread. Hard as a rock."),
        celina=L("O que mais vende?|Bolo de laranja. Acaba antes do almoço.","What's your bestseller?|Orange cake. Gone before lunch."),
        lucas=L("Gosta do estágio?|Gosto das fitas. Já achei jingles da minha infância.","Like the internship?|I found old ads from my childhood on tape."),
        edgar=L("O estúdio é silencioso?|Dá para ouvir o ventilador até com fones.","Is the studio quiet?|I hear the fan through my headphones."),
        afonso=L("Sente falta do rádio?|Dos ouvintes, sim. Do despertador, nem um pouco.","Miss radio?|The listeners, yes. The alarm clock, no."),
        helena=L("Usa luvas para tudo?|Só quando o material exige. Papel pede mãos limpas.","Always wear gloves?|Depends on the material. Paper needs clean hands."),
        teresa=L("Recebem visitas escolares?|Toda terça. As crianças adoram a maquete.","Any school visits?|Every Tuesday. Kids love the scale model."),
        otavio=L("Como é a estrada?|Cheia de buracos. Até o café precisa de cinto.","How's the road?|Bumpy. Even my coffee needs a seat belt."),
        eva=L("Como estava o mar?|Calmo na entrada. Mais longe havia ondas.","How was the sea?|Quiet near shore. Rougher further out."),
        bento=L("Há quanto tempo é mecânico?|Desde que meu pai me deixou desmontar um motor.","How long in repairs?|Since Dad let me take an engine apart."),
        sol=L("Prefere o turno da noite?|De manhã tem sol no vidro da cabine. À noite vejo melhor.","Prefer nights?|Morning glare hits the glass. I see better at night.")
    }
    local function list()
        choices=db.blocked[chosen] and {} or db:options(chosen)
        local profile=profiles[chosen]
        local question,reply=(details[profile[2]] or L("Como chegou?|A pé.","How did you get here?|On foot.")):match("^([^|]+)|(.+)$")
        local extras={
            {question,reply},
            {L("Qual é sua função?","What's your role?"),profile[3]..". "..profile[5]},
            {L("O que disse à polícia?","What did you tell police?"),profile[4]},
            {L("Como prefere ser chamado?","What should I call you?"),profile[1]..". "..L("Pode usar só meu primeiro nome.","My first name is fine.")},
            {L("Precisa de uma pausa?","Need a break?"),({L("Um copo de água seria bom.","Some water would be nice."),L("Prefiro acabar logo.","I'd rather finish quickly."),L("Só um instante... pronto.","One second... okay.")})[chosen]},
        }
        for _,pair in ipairs(extras) do
            if #choices>=4 then break end
            choices[#choices+1]={casual=true,row={q=pair[1],a=pair[2],needs={},acting={answer={emotion="calm"}}}}
        end
        sources=db:sources(challenging and challenging.row)
        if not challenging then sourcePage=0 end
        for n,q in ipairs(questions) do
            local opt=choices[n]
            local photo=proofAt(n)
            if challenging then
                q.Text=photo and photo.title or ""
            elseif opt then
                q.Text=opt.press and (L("Contrariar • ","Challenge • ")..opt.row.topic) or
                    ((#opt.row.needs>0 and "!  " or "")..opt.row.q)
            end
            thumbnails[n].Visible=tutorial and challenging~=nil and sourcePage==0
            q.TextTransparency=tutorial and challenging and sourcePage==0 and 1 or 0
            q.BackgroundColor3=Color3.fromHex(challenging and "e9dbc1" or opt and opt.press and "e8a68a" or "e9c996")
        end
        more.Text=pending and L("Mostrar tudo","Show all") or exhibit and L("Guardar","Put away") or
            (sourcePage==math.ceil(#sources/4) and L("Fotos","Photos") or L("Anotações ","Notes ")..(sourcePage+1))
    end
    more.Activated:Connect(function()
        if not permitted(more) then return end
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
            require(script.Parent.Print)(profile,profiles[chosen],3,chosen,3,L,cast,true,config)
        elseif state=="escort" then
            selectedPath={{0,V(12+chosen*4,0,-2.55)},{1.4,V(20,0,1.8)},
                {3.65,V(20,0,11.3)},{4.65,V(23.6,0,13.3)},
                {5.58,V(23.6,0,16.94)},{6.5,V(20,0,16.94)}}
            returnPath=reversed(selectedPath)
        elseif state=="farewell" then
            say(config and config.people[chosen].bye or L("Obrigado. Vou aguardar lá fora.","Thank you. I will wait outside."),{emotion="calm"})
        elseif state=="talk" then
            if db.send then db.send("visit",chosen) end
            db.blocked[chosen]=nil db.strain[chosen]=0
            list()
            say(config and config.people[chosen].hello or ({L("A cortina sobe em uma hora!","Curtain in one hour!"),L("Vamos aos fatos.","Just the facts."),L("Trouxe agulha e linha. Serve?","I brought a needle and thread. Will that do?")})[chosen],{emotion=({"cautious","firm","startled"})[chosen],turn="calm",at=.65})
        end
    end
    go.Activated:Connect(function()
        if state~="desk" or not permitted(go) then return end
        local p=db:nextPhoto()
        notebook:close()
        if p then openFolder(p.folder,p.page)
        else switch("enter") end
    end)
    confirm.Activated:Connect(function()
        if not permitted(confirm) then return end
        if db.solved then
            if onComplete then onComplete() end
        elseif state=="wait" and db:readyReport() then
            notebook:close()
            if tutorial then db:closeCase() else switch("report") end
        elseif state=="file" then switch("escort")
        elseif state=="desk" and reading=="next" then openFolder("next") end
    end)
    back.Activated:Connect(function()
        if not permitted(back) then return end
        if state=="desk" and reading then openFolder("close")
        elseif challenging then
            display(profiles[chosen][1].."  •  "..challenging.row.a)
            challenging=nil list()
        elseif state=="wait" then switch("deskreturn")
        elseif state=="file" or state=="report" then switch("wait")
        elseif state=="talk" then switch("farewell") end
    end)
    for i=1,3 do
        local tag=widget(true,.5,.5,.2,.059,"")
        tag.BackgroundColor3=Color3.fromHex("182329") tag.ZIndex=6
        tag.TextColor3=Color3.fromHex("ffce6d") labels[i]=tag
        local function selectActor()
            if not permitted(tag) then return end
            if state=="wait" then reportMessage=nil chosen=i switch("file")
            elseif state=="report" then
                if not db:closeCase(i) then
                    reportMessage=L("As provas reunidas não sustentam essa acusação. Reveja os depoimentos.","The evidence does not support this accusation. Review the statements.")
                    switch("wait")
                end
            end
        end
        tag.Activated:Connect(selectActor)

    end
    for n=1,4 do
        local q=widget(true,n%2==1 and .27 or .73,n<=2 and .733 or .817,.445,.076)
        questions[n]=q
        local preview=Instance.new("Frame",q)
        preview.BackgroundTransparency=1 preview.Size=UDim2.fromScale(1,1)
        thumbnails[n]=preview
        local crop=Instance.new("Frame",preview)
        crop.BorderSizePixel=0 crop.Size=UDim2.fromScale(.37,1)
        if tutorial then require(script.Parent.Photos)(crop,n) end
        local caption=widget(false,.70,.5,.59,1,db.photos[n].title)
        caption.BackgroundTransparency=1 caption.TextColor3=Color3.fromHex("241e19")
        caption.Parent=preview caption.Visible=true
        q.Activated:Connect(function()
            if state~="talk" or pending or (not permitted(q) and not (tutorial and q.Visible and not challenging and choices[n] and choices[n].casual)) then return end
            notebook:close()
            clearPaper()
            unlocked=false
            local opt=challenging or choices[n]
            if not opt then return end
            if challenging then
                local p=proofAt(n)
                if not p or not db.known[p.id] then return end
                challenging=nil
                local proof=p.id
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
                exhibit=require(script.Parent.Exhibit)(room,cast[chosen],opt.row.exhibit,L,config)
            end
            if db.blocked[chosen] then
                pending={reaction=true}
                say(L("Já pedi uma pausa. Vamos encerrar.","I asked for a break. Let's stop."),{emotion="firm"})
                return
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
        if opt.reaction or opt.casual then list() return end
        unlocked=db:answer(opt.row,opt.press,opt.evidence)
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
            place(speech,layout.speech) place(more,layout.page)

        end
        local e=elapsed
        local desk,enter,wait,file,walk,talk=state=="desk",state=="enter",state=="wait",state=="file",state=="escort",state=="talk"
        local farewell,returning,report=state=="farewell",state=="return",state=="report"
        local deskreturn=state=="deskreturn"
        reading=desk and busy
        local k=db.known
        local readyToReport=wait and db:readyReport()
        -- In training, concluding is the mandatory next step. The notebook
        -- shares that slot in other states, so hide it before showing confirm.
        db.deskInput=desk and not notebook.open and not db.solved
        local notes=desk and not busy or wait and (not tutorial or not readyToReport) or talk and not pending and not line and not challenging and not exhibit
        local hint
        if desk and not notebook.open and not tutorial then
            hint=busy and L("↔ Trocar folha    •    ↕ Guardar","↔ Turn page    •    ↕ Put away") or L("Toque em qualquer pasta para abrir.","Tap any folder to open it.")
        end
        notebook:update(dt,notes==true,talk and chosen or nil,layout,hint,tutorial)
        speech.Visible=(talk or farewell) and (not exhibit or line~=nil)
        -- Restore the ordinary layout and labels every frame, even in training.
        place(go,layout.go) place(confirm,layout.confirm)
        place(back,(talk or farewell) and layout.returnBtn or layout.back)
        place(more,layout.page)
        -- In ordinary cases keep the notebook available beside the accusation
        -- action, with three separate hit rectangles instead of overlapping.
        if readyToReport and not tutorial then
            place(back,layout.waitBack)
            place(notebook.toggle,layout.waitNotes)
            place(confirm,layout.waitConfirm)
        end
        for i,q in ipairs(questions) do place(q,layout["q"..i]) end
        for i,o in ipairs(labels) do place(o,layout["tag"..i]) end
        local p=db:nextPhoto()
        go.Text=p and (tutorial and L("Ver foto ","View photo ") or L("Ver registro ","View record "))..((p.folder-1)*2+p.page).." / 4  →" or L("Ver suspeitos  →","View suspects  →")
        go.Visible=desk and not busy and not notebook.open
        back.Text=reading and L("Guardar","Put away") or challenging and L("Cancelar","Cancel") or talk and L("Encerrar","End interview") or wait and L("Mesa","Desk") or L("Voltar","Back")
        back.Visible=(reading=="next" or reading=="last" or wait or file or report or talk and not pending and not line) and not notebook.open
        confirm.Text=reading and L("Próxima  →","Next  →") or wait and (tutorial and L("Concluir simulação","Finish training") or L("Acusar","Accuse")) or L("Interrogar  →","Interview  →")
        confirm.Visible=(reading=="next" or file and e>.34 or readyToReport) and not notebook.open
        if reading=="last" then place(back,{layout.back[1],layout.back[2],layout.confirm[1]+layout.confirm[3]-layout.back[1],layout.back[4]}) end
        -- The waiting-room names and interview questions are actual reusable controls.
        for i,o in ipairs(labels) do
            o.Visible=(wait or report) and not notebook.open
            if report then o.Text=profiles[i][1] end
        end
        for n,q in ipairs(questions) do
            local proof=proofAt(n)
            q.Visible=talk and not line and not pending and not exhibit and not notebook.open and
                (challenging and proof and k[proof.id] or not challenging and choices[n]~=nil) and true or false
        end
        more.Visible=talk and not notebook.open and (pending~=nil and not tutorial or not line and not pending and (exhibit~=nil or challenging and #sources>0)) and true or false
        if pending and not tutorial then more.Text=L("Mostrar tudo","Show all") end
        local action,message,title,mode
        local function guide(b,m,t,style)
            action,message,title,mode=b,m,t,style or (talk and "talk" or nil)
        end
        if db.solved then
            reward.Visible=not tutorial and db.send~=nil
            reward.Text=db.result or L("Aguardando a avaliação do servidor…","Waiting for server evaluation…")
            confirm.Text=L("Seleção de casos  →","Case selection  →")
            confirm.Visible=onComplete~=nil
            go.Visible=false back.Visible=false notebook.toggle.Visible=false
            for _,o in ipairs(labels) do o.Visible=false end
            guide(confirm,(tutorial and L("Treinamento concluído! ","Training complete! ") or L("Caso resolvido! ","Case solved! "))..(config and config.summary or L("Bia viu Davi sair com o roteiro. O registro confirma a chave 7.","Bia saw Davi leave with the script. The log confirms key 7.")))
        elseif not tutorial then
            if report then guide(nil,L("Quem é responsável? Use as provas reunidas para escolher.","Who is responsible? Use the evidence you've gathered.")) 
            elseif wait and reportMessage then guide(nil,reportMessage) end
        
        elseif reading=="next" then
            if db.paperFolder==3 then
                guide(confirm,L("Cada ficha fica no caderno, na aba do suspeito.","Profiles are saved under the suspect's name in Notes."))
            elseif db.paperFolder==2 or not db.paperFolder and k.early then
                guide(confirm,L("23h19. A porta está fechada. Compare com a próxima foto.","23:19. The door is shut. Compare the next frame."),L("Ver 23h21","View 23:21"))
            elseif db.paperIndex==2 or not db.paperFolder and k.after then
                guide(confirm,L("O livro sumiu em seis minutos. Confira a passagem.","The book vanished in six minutes. Check the passage."),L("Ver câmera","View camera"))
            else
                guide(confirm,L("Ache o livro verde no balcão. Veja o que mudou.","Find the green book on the counter. See what changed."),L("Ver depois","View later photo"))
            end
        elseif reading=="last" then
            if db.paperFolder==3 then
                guide(back,L("Guarde a ficha para voltar à mesa.","Put the file away to return to the desk."))
            else guide(back,L("23h21. A porta abriu! Guarde a foto como prova.","23:21. The door opened! Save this as evidence."),L("Guardar foto","Save photo")) end
        elseif desk and not busy then
            if db:nextPhoto() and db.version>0 then
                guide(go,L("Ainda há fotos para examinar. Toque na pasta ou siga a seta.","Some photos remain. Tap a folder or follow the arrow."))
            elseif db:nextPhoto() then
                guide(go,L("Primeiro plantão, agente? Sou o detetive Torres. Nesta simulação, sumiu o roteiro do teatro. Comece pela foto da bilheteria.","First shift, agent? Detective Torres here. In this drill the theatre script is missing. Start with the box office photo."),L("Examinar foto","Examine photo"),"intro")
            elseif notebook.open then
                guide(notebook.toggle,L("Em Caso, use ‹ e › para rever fotos e horários. Depois feche o caderno.","Use ‹ and › in Case to review photos and times. Then close it."),L("Fechar caderno","Close notes"))
            elseif not db.consulted then
                guide(notebook.toggle,L("Suas descobertas ficam no caderno. Abra para conferir.","Your findings go in Notes. Open it to check."),L("Abrir caderno","Open notes"))
            else
                guide(go,L("Vamos descobrir quem abriu a porta. Vá à sala ao lado.","Who opened the door? Head next door."),L("Ver suspeitos","Visit suspects"),"wait")
            end
        elseif wait then
            if db:readyReport() then
                guide(confirm,L("Já temos autor, método e motivo. Aperte Concluir simulação.","We have a suspect, method and motive. Press Finish training."),L("Concluir simulação","Finish training"),"conclude")
            else
                local i=not k.list and 2 or not k.deadline and 1 or 3
                guide(labels[i],({L("Bia estava no palco. Veja a ficha dela.","Bia was on stage. Read her file."),L("Nilo guarda as chaves. Abra a ficha dele.","Nilo keeps the keys. Open his file."),L("Davi assinou o registro. Confira a ficha dele.","Davi signed the log. Read his file.")})[i],L("Ficha de ","File • ")..profiles[i][1],"wait")
            end
        elseif file and e>.34 then
            db:read(3,chosen)
            guide(confirm,L("Leia a ficha e chame o suspeito para conversar.","Read the file, then start the interview."),L("Interrogar ","Interview ")..profiles[chosen][1]:match("^%S+"))
        elseif talk and not line and not pending then
            local function ask(id,msg)
                for n,opt in ipairs(choices) do
                    if opt.row.id==id then guide(questions[n],msg) return end
                end
            end
            if exhibit then
                guide(more,L("Leia a assinatura da chave 7. O registro fica no caderno.","Read the signature for key 7. The log goes in Notes."),L("Guardar registro","Save log"))
            elseif challenging then
                if chosen==3 and sourcePage==0 then
                    guide(more,L("Uma fala também pode ser contestada com documentos.","Documents can contradict a statement too."),L("Ver anotações","View notes"))
                else
                    for n,q in ipairs(questions) do
                        local p=proofAt(n)
                        if p and p.id==challenging.row.proof then
                            guide(q,chosen==2 and L("Mostre a foto da porta aberta às 23h21.","Show the open door at 23:21.") or L("Mostre onde Davi assinou pela chave.","Show where Davi signed for the key."))
                        end
                    end
                end
            elseif chosen==2 and not k.door then ask("door",L("Toque na pergunta para ouvir a versão de Nilo.","Tap the question to hear Nilo’s account."))
            elseif chosen==2 and not k["door+"] then ask("door",L("Contrariar é mostrar uma prova que desmente a fala.","Challenge means showing evidence that disproves a claim."))
            elseif chosen==2 and not k.list then ask("list",L("O ! indica uma nova pergunta. Peça o registro.","! marks a new question. Ask for the log."))
            elseif chosen==1 and not k.watch then ask("watch",L("Pergunte o que Bia viu dos bastidores.","Ask what Bia saw backstage."))
            elseif chosen==1 and not k.deadline then ask("deadline",L("Por que levar o roteiro? Pergunte sobre o ensaio.","Why take the script? Ask about rehearsal."))
            elseif chosen==3 and not k.key then ask("key",L("Ouça Davi antes de mostrar o registro.","Hear Davi out before showing the log."))
            elseif chosen==3 and not k["key+"] then ask("key",L("Ele negou. Use Contrariar para apresentar uma prova.","He denied it. Challenge to present evidence."))
            elseif chosen==3 and not k.sew then ask("sew",L("Uma noite para quê? Descubra o motivo.","One night for what? Find the motive."))
            else guide(back,L("Depoimento anotado. Volte à sala de espera.","Statement saved. Return to the waiting room."),L("Voltar à sala","Return to lobby")) end
        end
        if file and e>.34 then db:read(3,chosen) end
        if tutorial then
            allowed=action
            -- In training the other real controls stay visible but cannot advance the lesson.
            for _,button in ipairs({go,back,confirm,more,notebook.toggle,table.unpack(labels)}) do
                button.AutoButtonColor=button==allowed
                button.TextTransparency=button==allowed and 0 or .36
            end
            for _,q in ipairs(questions) do
                q.AutoButtonColor=q==allowed
                if not (challenging and sourcePage==0) then q.TextTransparency=q==allowed and 0 or .36 end
            end
        else allowed=nil end
        academy(action,message,title,mode,action and rects[action],w,h,layout.wide)
        local firstDoor=enter and ease((e-2.4)/.75)*(1-ease((e-4.8)/.85)) or deskreturn and ease((e-.15)/.6)*(1-ease((e-3.8)/.85)) or 0
        local interrogationDoor=walk and ease((e-.94)/.72)*(1-ease((e-4.72)/1.08)) or returning and ease((e-2.8)/.8)*(1-ease((e-7.4)/.85)) or 0
        wing(firstDoor,interrogationDoor,talk or farewell or (walk and e>=9.15) or (returning and e<2.6))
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
        elseif deskreturn then
            base,speed=path(reversed(entry),math.max(0,e-.18))
            look(V(17-2*ease(e/4),5,8),base.Position+V(0,2.8,0),math.min(95,math.max(55,50/aspect)))
            if e>3.7 then
                local u=ease((e-3.7)/.85)
                base=C(0,0,-1.45*(1-u)) sit=u
            end
        elseif wait or file or report then
            base=C(13.5,0,0)
            look(V(20,3.74,aspect<.6 and 9 or 7.45),V(20,2.1,-2.55),math.min(110,math.max(55,math.deg(2*math.atan(.78/aspect)))))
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
        elseif returning then
            local t=e-1.45
            if t<1.12 then
                local unfold=ease(t/.85)
                base=C(20,0,24.86-1.8*unfold)*A(0,pi/2*ease((t-.67)/.45),0)
                sit=1-unfold
            else base,speed=path(reversed(escort),t-1.12) end
            if e<3.15 then
                look(V(28,6,20),V(21,3,18.5),math.min(100,math.max(60,55/aspect)))
            elseif e<6.25 then
                look(V(27,6,9),V(20,2.9,10),math.min(100,math.max(60,55/aspect)))
            else
                look(V(20,3.74,aspect<.6 and 9 or 7.45),V(20,2.1,-2.55),math.min(110,math.max(55,math.deg(2*math.atan(.78/aspect)))))
            end
        else base=C(20,0,24.86) sit=1 end
        if pose then pose(time,1,base,sit,speed) end
        if (talk or farewell) and line then
            performance=Delivery.advance(line,dt,skip)
            speech.MaxVisibleGraphemes=line.prefix+line.shown
            if performance.exhale then
                sigh.PlaybackSpeed=({1.13,.87,1})[chosen] sigh:Play()
            end
            local person=config and config.people[chosen]
            for n=1,performance.voices do
                voice:emit(chosen,person and person.voice,person and person.voiceEvery or (chosen==2 and 2 or 1))
            end
            if performance.breath==0 or skip then sigh:Stop() end
            if performance.done then
                line=nil
                if pending then finish() elseif farewell then switch("return") end
            end
        end
        for i,actor in ipairs(cast) do
            local pos
            local delay=e-3.23-i*.16
            local duration=({.85,1.01,.69})[i]
            local forward=1
            if enter then
                forward=ease(delay/duration)
            elseif walk then
                if i~=chosen then
                    forward=startSeated[i] and 0 or 1-ease((e-.14-i*.10)/.92)
                elseif startSeated[i] then forward=ease(e/.75) end
            elseif talk or farewell then forward=0
            elseif returning then
                if i~=chosen then forward=ease((e-5.35-i*.16)/duration) else forward=0 end
            elseif deskreturn then forward=startSeated[i] and 0 or 1-ease((e-.2-i*.13)/.92)
            elseif wait or file or report then forward=startSeated[i] and 0 or 1 end
            local seated=1-forward
            pos=C(12+i*4,0,-4+1.45*forward)*A(0,pi+.07*math.sin(time*.75+i)*forward,0)
            local shock=enter and math.exp(-((delay-.17)^2)/.041) or 0
            local step=0
            if chosen==i and walk then
                if e<.89 then
                    local stand=startSeated[i] and ease(e/.75) or 1
                    local start=C(12+i*4,0,-4+1.45*stand)*A(0,pi,0)
                    local direction=CFrame.lookAt(selectedPath[1][2],selectedPath[2][2])
                    pos=start:Lerp(direction,ease((e-.55)/.34))
                    seated=1-stand
                else
                    pos,step=path(selectedPath,e-.89)
                    pos,step,seated=settle(pos,step,e-.89,6.5,-1)
                end
                shock=math.exp(-((e-.24)^2)/.032)+math.exp(-((e-9.33)^2)/.043)
            elseif chosen==i and (talk or farewell) then
                pos=C(20,0,15.14)*A(0,pi,0) seated=1
            elseif chosen==i and returning then
                if e<1.12 then
                    local unfold=ease(e/.85)
                    pos=C(20,0,15.14+1.8*unfold)*A(0,pi+.5*pi*ease((e-.67)/.45),0)
                    seated=1-unfold
                elseif e<7.62 then
                    pos,step=path(returnPath,e-1.12) seated=0
                else
                    local fold=ease((e-8.05)/.85)
                    local turn=ease((e-7.62)/.43)
                    local x=12+i*4
                    local last=returnPath[#returnPath][2]
                    local prior=returnPath[#returnPath-1][2]
                    local facing=CFrame.lookAt(last,last+(last-prior))
                    pos=facing:Lerp(C(x,0,-2.55)*A(0,pi,0),turn)
                    if turn==1 then pos=C(x,0,-2.55-1.45*fold)*A(0,pi,0) end
                    seated=fold
                end
            end
            if performance and i==chosen then performance.show=exhibit~=nil end
            actor.pose(pos,time,seated,step,shock,0,chosen==i and performance or nil,dt)
        end
        if talk or farewell or (walk and e>=8.96) then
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
        if enter and e>5.8 then startSeated={false,false,false} switch("wait")
        elseif walk and e>10.12 then switch("talk")
        elseif returning and e>9.5 then
            startSeated={false,false,false} startSeated[chosen]=true
            switch("wait")
        elseif deskreturn and e>4.65 then
            startSeated={true,true,true} switch("desk")
        end
        return true
    end
end
