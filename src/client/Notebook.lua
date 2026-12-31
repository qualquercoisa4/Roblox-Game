-- One sheet per source, newest first. Tabs never list undiscovered clues.
local rgb=Color3.fromHex
local U=UDim2.fromScale
return function(gui,L,db,widget)
    local book={open=false}
    local open=widget(true,.82,.939,.29,.074)
    open.Text=L("CADERNO","NOTES") open.Name="Notebook"
    local panel=Instance.new("TextButton",gui)
    panel.Text="" panel.Size=U(1,1) panel.Visible=false panel.ZIndex=50
    panel.BackgroundColor3=rgb("101417") panel.BackgroundTransparency=.23 panel.AutoButtonColor=false
    local paper=Instance.new("Frame",panel)
    paper.AnchorPoint=Vector2.new(.5,.5) paper.Position=U(.5,.5)
    paper.Size=U(.9,.83) paper.BackgroundColor3=rgb("f4e8cc") paper.BorderSizePixel=0
    Instance.new("UISizeConstraint",paper).MaxSize=Vector2.new(656,690)
    local function strip(x,y,w,h,col)
        local o=Instance.new("Frame",paper)
        o.Position=U(x,y) o.Size=U(w,h) o.BackgroundColor3=rgb(col) o.BorderSizePixel=0
    end
    strip(0,0,.026,1,"723d30") strip(.061,0,.003,1,"d19987")
    strip(.075,.289,.89,.003,"c9b793")
    local function item(isButton,x,y,w,h,label)
        local o=widget(isButton,x,y,w,h)
        o.Parent=paper o.Visible=true o.Text=label
        o.TextColor3=rgb("252c33") o.BackgroundColor3=rgb("e2cca1")
        if not isButton then o.BackgroundTransparency=1 end
        return o
    end
    local tabs,section,index={},4,1
    local heading=item(false,.455,.067,.75,.092,L("HOTEL ÍRIS   /   NOTAS","IRIS HOTEL   /   NOTES"))
    heading.Font=Enum.Font.Code heading.TextXAlignment=Enum.TextXAlignment.Left
    local close=item(true,.903,.067,.125,.09,"×")
    local source=item(false,.52,.353,.91,.1,"")
    source.TextColor3=rgb("903b2d")
    local body=item(false,.52,.605,.91,.416,"")
    body.Font=Enum.Font.Gotham body.TextXAlignment=Enum.TextXAlignment.Left
    body.TextYAlignment=Enum.TextYAlignment.Top
    local prev=item(true,.19,.903,.22,.115,"‹")
    local nextPage=item(true,.847,.903,.22,.115,"›")
    local count=item(false,.52,.903,.41,.11,"")
    local function refresh()
        local list=db.notes[section]
        local note=list[index]
        source.Text=note and note.title or L("Sem anotações","No notes")
        body.Text=note and note.body or L("Examine documentos e ouça os depoimentos.","Examine documents and listen to testimony.")
        count.Text=note and (index.." / "..#list) or ""
        prev.Visible=index>1 nextPage.Visible=index<#list
        for n,o in ipairs(tabs) do
            o.BackgroundColor3=rgb(section==n and "334b4b" or "e2cca1")
            o.TextColor3=rgb(section==n and "fff0cd" or "30291e")
        end
    end
    for n,label in ipairs({"Lia","Rui","Caio",L("Caso","Case")}) do
        local tab=item(true,.183+(n-1)*.224,.201,.213,.12,label)
        tabs[n]=tab
        tab.Activated:Connect(function() section=n index=1 refresh() end)
    end
    prev.Activated:Connect(function() index=math.max(1,index-1) refresh() end)
    nextPage.Activated:Connect(function() index=math.min(index+1,#db.notes[section]) refresh() end)
    close.Activated:Connect(function() book.open=false panel.Visible=false end)
    local current
    open.Activated:Connect(function()
        if not open.Visible then return end
        section=current or db.latest or section index=1 book.open=true panel.Visible=true refresh()
    end)
    local sound=Instance.new("Sound",gui)
    sound.Name="PenOnPaper" sound.SoundId="rbxassetid://9117286784" sound.Volume=.35
    local backup=Instance.new("Sound",gui)
    backup.SoundId="rbxassetid://9117277530" backup.Volume=.3
    task.spawn(function()
        pcall(function() game:GetService("ContentProvider"):PreloadAsync({sound,backup}) end)
    end)
    local toast=widget(false,.5,.94,.61,.075,L("Caderno • Novas anotações","Notebook • New notes"))
    toast.BackgroundColor3=rgb("f3dfaf") toast.TextColor3=rgb("38291d") toast.ZIndex=45
    local tick,playing=0,nil
    function book:update(dt,enabled,who,inTalk)
        current=who
        open.Visible=enabled and not self.open
        open.Position=U(inTalk and .83 or .824,.906)
        tick=math.max(0,tick-dt)
        if tick==0 and #db.queue>0 and not self.open then
            table.remove(db.queue,1)
            tick=1.65
            local clip=(sound.IsLoaded or not backup.IsLoaded) and sound or backup
            playing=clip clip:Stop() clip:Play()
        end
        if tick<.86 and playing then playing:Stop() playing=nil end
        toast.Visible=tick>.06 and not self.open
        if toast.Visible then
            -- Separate notification band, clear of page and dialogue controls.
            toast.Position=U(.5,.973)
            toast.Size=U(.62,.05)
        end
    end
    return book
end
