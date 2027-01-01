return function(gui,cast,L,db,widget)
    local panel=Instance.new("Frame",gui)
    panel.Size=UDim2.fromScale(1,1) panel.BackgroundColor3=Color3.fromHex("111c23")
    panel.BackgroundTransparency=.08 panel.Active=true panel.ZIndex=80 panel.Visible=false
    local function item(button,x,y,w,h,t)
        local o=widget(button,x,y,w,h,t)
        o.Parent=panel o.Visible=true
        return o
    end
    local header=item(false,.5,.205,.91,.11,"")
    local story=item(false,.625,.49,.66,.38,"")
    local ok=item(true,.5,.84,.5,.13,L("Entendi","Got it"))
    local leave=item(true,.25,.90,.42,.105,L("Voltar","Back"))
    local send=item(true,.75,.90,.42,.105,L("Entregar","Submit"))
    local fields={L("Quem?","Who?"),L("Por quê?","Why?"),L("Como?","How?")}
    local options={{"Bia Reis","Nilo Cruz","Davi Melo"},{L("Ganhar tempo para o conserto","Buy time for repairs"),L("Vender o roteiro","Sell the script"),L("Trocar o elenco","Replace the cast")},{L("Pela rua","Through the street"),L("Com a chave 7 pela passagem","Through the passage with key 7"),L("Forçando a porta","Forcing the door")}}
    local proofs={{"late","CAM 02 • 23:21"},{"list",L("Registro de chaves","Key log")},{"watch",L("Bia • Vista da coxia","Bia • View from the wings")},{"key+",L("Davi • Uso da passagem","Davi • Using the passage")},{"sew",L("Davi • Traje rasgado","Davi • Torn costume")},{"before",L("Foto do balcão","Counter photo")}}
    local a,e,left,right={},{},{},{}
    local function refresh()
        for i=1,3 do
            left[i].Text=fields[i].."  ›  "..(options[i][a[i]] or L("Escolher","Choose"))
            right[i].Text=L("+ Prova","+ Evidence")
            for _,v in ipairs(proofs) do if v[1]==e[i] then right[i].Text=v[2] end end
        end
    end
    for i=1,3 do
        left[i]=item(true,.25,.23+i*.16,.45,.13,"")
        right[i]=item(true,.75,.23+i*.16,.45,.13,"")
        right[i].BackgroundColor3=Color3.fromHex("badbc9")
        left[i].Activated:Connect(function() a[i]=(a[i] or 0)%3+1 refresh() end)
        right[i].Activated:Connect(function()
            local pos=0
            for j,v in ipairs(proofs) do if v[1]==e[i] then pos=j end end
            for j=1,#proofs do
                local v=proofs[(pos+j-1)%#proofs+1]
                if db.known[v[1]] then e[i]=v[1] break end
            end
            refresh()
        end)
    end
    local function show(message)
        panel.Visible=true
        local report=not message
        header.Text=report and L("Acusação • Toque para alternar respostas e provas","Accusation • Tap to cycle answers and evidence") or L("DETETIVE TORRES   /   ACADEMIA","DETECTIVE TORRES   /   ACADEMY")
        story.Text=message or "" story.Visible=not report ok.Visible=not report
        if cast.mentor then
            local v=cast.mentor v.Parent=panel v.Position=UDim2.fromScale(.04,.32)
            v.Size=UDim2.fromScale(.23,.34) v.Visible=not report
            v.ZIndex=6
        end
        leave.Visible=report send.Visible=report
        for i=1,3 do left[i].Visible=report right[i].Visible=report end
        refresh()
    end
    local function hide() panel.Visible=false end
    ok.Activated:Connect(hide) leave.Activated:Connect(hide)
    send.Activated:Connect(function()
        for i=1,3 do if not a[i] or not e[i] then header.Text=L("Cada resposta precisa de uma prova. Preencha os seis campos.","Each answer needs evidence. Fill all six fields.") return end end
        if db:submit(a,e) then show(L("Muito bem, agente. Bia identificou Davi, o traje explica a pressa e ele confirmou o caminho. Treinamento concluído.","Good work, agent. Bia identified Davi, the costume explains the rush and he confirmed his route. Training complete."))
        else header.Text=L("Torres • Revise as ligações. Ter uma chave e usá-la são coisas diferentes.","Torres • Check your links. Holding a key and using it are different.") end
    end)
    local seen={}
    return function(k,msg)
        if k=="report" then show(nil)
        elseif k and not seen[k] then seen[k]=true show(msg) end
        return panel.Visible
    end
end
