-- Four case folders, including the tutorial replay. No gameplay controls are
-- replaced by this menu; it is shown only between investigations.
return function(gui,L,cases,choose)
    local screen=Instance.new("Frame",gui)
    screen.Name="CaseSelection" screen.Size=UDim2.fromScale(1,1)
    screen.BackgroundColor3=Color3.fromHex("111c20") screen.ZIndex=85 screen.Visible=false
    local function label(parent,text,rect,size,color)
        local t=Instance.new("TextLabel",parent)
        t.BackgroundTransparency=1 t.Text=text t.TextWrapped=true t.TextScaled=true
        t.Font=Enum.Font.GothamBold t.TextColor3=Color3.fromHex(color or "f4e0bd")
        t.Position=UDim2.fromScale(rect[1],rect[2]) t.Size=UDim2.fromScale(rect[3],rect[4])
        t.ZIndex=parent.ZIndex+1
        Instance.new("UITextSizeConstraint",t).MaxTextSize=size
        return t
    end
    label(screen,L("ARQUIVO DE INVESTIGAÇÕES","INVESTIGATION ARCHIVE"),{.05,.10,.90,.085},28)
    local status=label(screen,L("Escolha um caso para investigar.","Choose a case to investigate."),{.05,.19,.90,.065},17,"deb275")
    local buttons={}
    local selecting=false
    local completed={}
    local function refresh()
        for i,b in ipairs(buttons) do
            b.marker.Text=completed[cases[i].id] and L("Concluído","Completed") or i==1 and L("Treinamento","Training") or L("Disponível","Available")
            b.button.AutoButtonColor=not selecting
        end
    end
    for i,c in ipairs(cases) do
        local button=Instance.new("TextButton",screen)
        button.Text="" button.ZIndex=86 button.BorderSizePixel=0
        button.BackgroundColor3=Color3.fromHex("34474b")
        Instance.new("UICorner",button).CornerRadius=UDim.new(0,8)
        local title=label(button,c.title,{.035,.12,.75,.35},22)
        title.TextXAlignment=Enum.TextXAlignment.Left
        local sub=label(button,c.subtitle,{.035,.55,.91,.30},15,"dfd4bf")
        sub.TextXAlignment=Enum.TextXAlignment.Left
        local marker=label(button,"",{.74,.1,.23,.32},12,"f6d487")
        buttons[i]={button=button,marker=marker}
        button.Activated:Connect(function()
            if selecting or not screen.Visible then return end
            selecting=true refresh()
            status.Text=L("Preparando ","Preparing ")..c.title.."…"
            choose(i)
        end)
    end
    local self={}
    function self:show(caseId)
        if caseId then completed[caseId]=true end
        selecting=false screen.Visible=true
        status.Text=L("Escolha um caso para investigar.","Choose a case to investigate.")
        refresh()
    end
    function self:hide() screen.Visible=false selecting=false end
    function self:error()
        selecting=false screen.Visible=true
        status.Text=L("Não foi possível preparar o caso. Selecione novamente.","Could not prepare the case. Choose again.")
        refresh()
    end
    function self:update(w,h)
        if not screen.Visible then return end
        local wide=w/h>1.2
        for i,b in ipairs(buttons) do
            local x,y,width,height
            if wide then
                x=.06+((i-1)%2)*.455 y=.29+math.floor((i-1)/2)*.275 width=.425 height=.235
            else
                x=.06 y=.28+(i-1)*.158 width=.88 height=.137
            end
            b.button.Position=UDim2.fromScale(x,y)
            b.button.Size=UDim2.fromScale(width,height)
        end
    end
    return self
end
