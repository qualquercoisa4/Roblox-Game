local rgb,U=Color3.fromHex,UDim2.fromScale
return function(gui,L,db,widget,place)
    local book={open=false}
    local toggle=widget(true,0,0,1,1)
    toggle.Name="Notebook"
    local paper=Instance.new("Frame",gui)
    paper.Name="NotebookPage" paper.Visible=false paper.Active=true paper.ZIndex=50
    paper.BackgroundColor3=rgb("f7edd6") paper.BorderSizePixel=0
    Instance.new("UICorner",paper).CornerRadius=UDim.new(0,8)
    local function item(button,label)
        local o=widget(button,0,0,1,1)
        o.Parent=paper o.Visible=true o.Text=label o.ZIndex=52
        o.TextColor3=rgb("252c33") o.BackgroundColor3=rgb("e4d1aa")
        if not button then o.BackgroundTransparency=1 end
        return o
    end
    local tabs,section,index={},4,1
    local close=item(true,"×")
    local source=item(false,"")
    source.TextColor3=rgb("903b2d")
    local scroll=Instance.new("ScrollingFrame",paper)
    scroll.ClipsDescendants=true scroll.BackgroundTransparency=1 scroll.BorderSizePixel=0 scroll.ScrollBarThickness=4
    scroll.ScrollingDirection=Enum.ScrollingDirection.Y scroll.ZIndex=51
    scroll.CanvasSize=UDim2.fromOffset(0,0) scroll.AutomaticCanvasSize=Enum.AutomaticSize.Y
    local body=Instance.new("TextLabel",scroll)
    body.Size=UDim2.new(1,-10,0,0) body.AutomaticSize=Enum.AutomaticSize.Y
    body.BackgroundTransparency=1 body.TextColor3=rgb("2b3437") body.TextWrapped=true
    body.Font=Enum.Font.Gotham body.TextXAlignment=Enum.TextXAlignment.Left
    body.TextYAlignment=Enum.TextYAlignment.Top body.ZIndex=52
    local prev=item(true,"‹")
    local nextPage=item(true,"›")
    local count=item(false,"")
    local version,reading=-1,nil
    local function refresh()
        version=db.version
        local list=db.notes[section]
        local note=list[index]
        reading=note
        source.Text=note and note.title or L("Sem anotações","No notes")
        body.Text=note and note.body or L("Examine documentos e ouça os depoimentos.","Examine documents and listen to testimony.")
        if note and note.row and db.known[note.key.."+"] then
            body.Text=L("Versão desmentida","Disproved claim").."\n"..body.Text
        end
        count.Text=note and (index.." / "..#list) or ""
        prev.Visible=index>1 nextPage.Visible=index<#list
        if section==4 then
            local events={}
            for _,n in ipairs({1,3,4,2}) do
                local p=db.photos[n]
                for _,event in ipairs(list) do
                    if event.key==p.id then
                        events[#events+1]=event.title.."\n"..event.body
                    end
                end
            end
            source.Text=L("Linha do tempo","Timeline")
            body.Text=db:goal().."\n\n"..table.concat(events,"\n\n")
            prev.Visible=false nextPage.Visible=false
            count.Text=#events..L(" de 4 fotos"," of 4 photos")
            reading=nil
        end
        scroll.CanvasPosition=Vector2.new(0,0)
        for n,o in ipairs(tabs) do
            o.BackgroundColor3=rgb(section==n and "334b4b" or "e2cca1")
            o.TextColor3=rgb(section==n and "fff0cd" or "30291e")
        end
    end
    for n,label in ipairs({"Bia","Nilo","Davi",L("Caso","Case")}) do
        tabs[n]=item(true,label)
        tabs[n].Activated:Connect(function() section=n index=1 refresh() end)
    end
    prev.Activated:Connect(function() index=math.max(1,index-1) refresh() end)
    nextPage.Activated:Connect(function() index=math.min(index+1,#db.notes[section]) refresh() end)
    function book:close()
        self.open=false paper.Visible=false
        toggle.Text=L("Caderno","Notes")
    end
    local current
    local function flip()
        if book.open then book:close() return end
        if not toggle.Visible then return end
        section=current or 4 index=1
        db.consulted=true book.open=true paper.Visible=true toggle.Text=L("Fechar","Close")
        refresh()
    end
    book:close()
    close.Activated:Connect(function() book:close() end)
    toggle.Activated:Connect(flip)
    local input=game:GetService("UserInputService")
    local conn=input.InputBegan:Connect(function(key,used)
        if input:GetFocusedTextBox() then return end
        if book.open and (key.KeyCode==Enum.KeyCode.Backspace or key.KeyCode==Enum.KeyCode.ButtonB) then book:close()
        elseif not used and key.KeyCode==Enum.KeyCode.N then flip() end
    end)
    gui.Destroying:Connect(function() conn:Disconnect() end)
    local function fit(rect)
        local x,y,w,h=table.unpack(rect)
        paper.Position=UDim2.fromOffset(x,y) paper.Size=UDim2.fromOffset(w,h)
        local pad=6
        local btn=math.min(43,math.max(29,h*.122))
        local cw=(w-6*pad-btn)/4
        for n,o in ipairs(tabs) do place(o,{pad+(n-1)*(cw+pad),pad,cw,btn}) end
        place(close,{w-btn-pad,pad,btn,btn})
        local header=math.min(35,h*.134)
        place(source,{pad,btn+pad,w-2*pad,header})
        local sy=btn+pad+header
        scroll.Position=UDim2.fromOffset(14,sy) scroll.Size=UDim2.fromOffset(w-24,h-sy-btn-2*pad)
        body.TextSize=math.clamp(math.floor(w/22),14,18)
        place(prev,{pad,h-btn-pad,w*.22,btn})
        place(count,{w*.26,h-btn-pad,w*.48,btn})
        place(nextPage,{w*.78-pad,h-btn-pad,w*.22,btn})
    end
    local sound=Instance.new("Sound",gui)
    sound.SoundId="rbxassetid://9117286784" sound.Volume=.35
    local backup=Instance.new("Sound",gui)
    backup.SoundId="rbxassetid://9117277530" backup.Volume=.3
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({sound,backup}) end) end)
    local toast=widget(false,0,0,1,1,L("Caderno • Novas anotações","Notebook • New notes"))
    toast.BackgroundColor3=rgb("f3dfaf") toast.TextColor3=rgb("38291d") toast.ZIndex=45
    local tick,playing=0,nil
    function book:update(dt,enabled,who,layout,guide,urgent)
        current=who
        toggle.Visible=enabled
        if not enabled and self.open then self:close() end
        place(toggle,who and layout.notes or layout.deskNotes)
        if self.open then
            fit(who and layout.book or layout.read)
            if version~=db.version then
                -- A new statement must not replace the page being consulted.
                if reading then
                    for i,note in ipairs(db.notes[section]) do
                        if note==reading then index=i break end
                    end
                    version=db.version
                    count.Text=index.." / "..#db.notes[section]
                    prev.Visible=index>1 nextPage.Visible=index<#db.notes[section]
                else refresh() end
            end
        end
        tick=math.max(0,tick-dt)
        if tick==0 and #db.queue>0 then
            table.remove(db.queue,1)
            tick=1.65
            playing=(sound.IsLoaded or not backup.IsLoaded) and sound or backup
            playing:Stop() playing:Play()
        end
        if tick<.86 and playing then playing:Stop() playing=nil end
        local notify=tick>.06 and not urgent
        toast.Visible=notify or guide~=nil
        toast.Text=notify and L("Caderno • Novas anotações","Notebook • New notes") or guide or ""
        toast.TextColor3=rgb(notify and "38291d" or "fff2dd")
        toast.BackgroundColor3=rgb(notify and "f3dfaf" or urgent and "843e2c" or "172629")
        if toast.Visible then place(toast,layout.toast) end
    end
    return book
end
