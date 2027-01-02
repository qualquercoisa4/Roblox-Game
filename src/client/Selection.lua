local career=require(script.Parent.Career)
local player=game:GetService("Players").LocalPlayer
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
    local header=label(screen,"",{.13,.102,.74,.067},24)
    local status=label(screen,L("Escolha um caso para investigar.","Choose a case to investigate."),{.05,.18,.90,.08},17,"deb275")
    local buttons={}
    local selecting=false

    local function refresh()
        local level=player:GetAttribute("RankLevel") or 1
        local xp=player:GetAttribute("XP") or 0
        local nextXP=career.thresholds[level+1]
        header.Text=L("Detetive • Nv. ","Detective • Lv. ")..level.."    "..xp..(nextXP and " / "..nextXP or "").." XP    •    "..(player:GetAttribute("Coins") or 0)..L(" moedas"," coins")
        if player:GetAttribute("SavePending") then header.Text=header.Text..L(" • Salvo só na sessão"," • Session only") end
        for i,b in ipairs(buttons) do
            local c=cases[i]
            local grade=player:GetAttribute("Best_"..c.id)
            b.locked=c.level>level
            b.marker.Text=c.tutorial and L("Treino","Practice") or b.locked and L("Exige Nv. ","Needs Lv. ")..c.level or grade and L("Melhor ","Best ")..grade or L("Disponível","Available")
            b.button.BackgroundColor3=Color3.fromHex(b.locked and "222e32" or "344e50")
            b.button.AutoButtonColor=not selecting and not b.locked
            b.button.Selectable=b.button.AutoButtonColor
        end
    end
    local difficulty={L("Fácil","Easy"),L("Médio","Medium"),L("Difícil","Hard"),L("Máximo","Expert")}
    for i,c in ipairs(cases) do
        local button=Instance.new("TextButton",screen)
        button.Text="" button.ZIndex=86 button.BorderSizePixel=0
        button.BackgroundColor3=Color3.fromHex("34474b")
        Instance.new("UICorner",button).CornerRadius=UDim.new(0,8)
        local title=label(button,c.title,{.035,.1,.645,.34},22)
        title.TextXAlignment=Enum.TextXAlignment.Left
        local sub=label(button,c.tutorial and c.subtitle or difficulty[c.level].." • "..c.subtitle..string.format("  |  S+ %d:%02d",math.floor(c.par/60),c.par%60),{.035,.55,.91,.30},15,"dfd4bf")
        sub.TextXAlignment=Enum.TextXAlignment.Left
        local marker=label(button,"",{.695,.1,.28,.32},12,"f6d487")
        buttons[i]={button=button,marker=marker}
        button.Activated:Connect(function()
            if selecting or buttons[i].locked or not screen.Visible then return end
            selecting=true refresh()
            status.Text=L("Preparando ","Preparing ")..c.title.."…"
            choose(i)
        end)
    end
    local self={}
    function self:show(caseId)

        selecting=false screen.Visible=true
        status.Text=L("S sem erros • S+ dentro do tempo • Repetir rende 35%","S with no mistakes • S+ within time • Replays earn 35%")
        refresh()
    end
    function self:result(text) status.Text=text end
    local conn=player.AttributeChanged:Connect(function() if screen.Visible then refresh() end end)
    screen.Destroying:Connect(function() conn:Disconnect() end)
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
                x=.06+((i-1)%2)*.455 y=.28+math.floor((i-1)/2)*.225 width=.425 height=.20
            else
                x=.06 y=.275+(i-1)*.116 width=.88 height=.103
            end
            b.button.Position=UDim2.fromScale(x,y)
            b.button.Size=UDim2.fromScale(width,height)
        end
    end
    return self
end
