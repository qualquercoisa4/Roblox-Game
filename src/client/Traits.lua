-- Menu state and descriptions are isolated from the lagoon's fixed-rate simulation.
local T={}
local rgb=Color3.fromHex
local ink,mint,muted,gold=rgb("eafffb"),rgb("73f4c1"),rgb("a4c1cc"),rgb("ffcf86")
local titles={"Adesão","Cooperação","Sinalização","Flagelo","Absorção","Digestão","Expansão","Cerco","Filtração","Fotossimbiose","Arrancada","Quimiotaxia"}
local en={"Adhesion","Cooperation","Signalling","Flagellum","Uptake","Digestion","Expansion","Encirclement","Filtration","Photosymbiosis","Burst","Chemotaxis"}
local stats={
    {0.93,.16," s", "Escape time","Tempo para escapar","-5.5% group speed","-5,5% de velocidade em grupo"},
    {100,10,"%","Food yield","Massa por alimento","+0.14 ATP/s per cell","+0,14 ATP/s por célula"},
    {215,15,"","Sharing range","Alcance da partilha","+0.12 ATP/s per cell","+0,12 ATP/s por célula"},
    {100,10,"%","Solo speed","Velocidade solo","+0.45 ATP/s at full thrust","+0,45 ATP/s em nado máximo"},
    {108,16,"","Base reach","Alcance base","+0.18 ATP/s per cell","+0,18 ATP/s por célula"},
    {100,18,"%","Prey yield","Rendimento de presas","+0.15 ATP/s per cell","+0,15 ATP/s por célula"},
    {6,2,"","Family limit","Limite de células","+0.08 ATP/s per cell","+0,08 ATP/s por célula"},
    {0,1,"","Hunters","Caçadoras","0.80 ATP/s per hunter","0,80 ATP/s por caçadora"},
    {0,1,"","Filter cells","Filtradoras","0.62 ATP/s per filter","0,62 ATP/s por filtradora"},
    {0,3," ATP/s","Light income","Ganho na luz","+0.38 ATP/s in shade","+0,38 ATP/s na sombra"},
    {100,65,"%","Burst speed","Pico de velocidade","7 ATP per burst","7 ATP por impulso"},
    {0,250,"","Detection range","Raio de detecção","+0.11 ATP/s per cell","+0,11 ATP/s por célula"},
}
local desc={
    "Stay near relatives to resist capture for longer.",
    "Nearby relatives gain more mass from shared meals.",
    "Kin can share food from farther away and swim faster.",
    "Leave your family to swim faster in open water.",
    "On your own, draw in golden food from farther away.",
    "Hunt alone to extract more mass from prey.",
    "Keep more daughters. Each level adds two places permanently.",
    "Nearby hunters flank prey. Each adds 32% of its mass to capture strength.",
    "Relatives spread to your sides and pull in food. Hunters take slots first.",
    "Algal partners supply energy in bright pools. You still need food to grow.",
    "Stop for 0.7 s, then swim to sprint for 0.33 s.",
    "Follow the blue glint toward the richest detected food patch.",
}
local br={
    "Fique perto da família para ganhar tempo de fuga durante uma captura.",
    "Em grupo, a família extrai mais massa de cada refeição compartilhada.",
    "Parentes nadam mais rápido e compartilham comida de mais longe.",
    "Afaste-se do grupo para atravessar o oceano mais rápido.",
    "Ao nadar só, atraia alimento dourado de mais longe.",
    "Cace a sós para extrair mais massa de cada presa.",
    "Mantenha mais filhas. Cada nível abre duas vagas permanentes.",
    "Caçadoras cercam a presa. Cada uma soma 32% da própria massa à captura.",
    "Filhas abrem um leque e atraem alimento. Caçadoras ocupam as vagas primeiro.",
    "Algas fornecem energia nas áreas iluminadas. Você ainda precisa comer para crescer.",
    "Pare por 0,7 s e volte a nadar para disparar por 0,33 s.",
    "Siga o brilho azul até a região mais rica em alimento detectada.",
}
function T.new(root,w,pt,button,onClose)
    local names=pt and titles or en
    local function tr(a,b) return pt and b or a end
    local function place(o,x,y,width,height)
        o.Position=UDim2.fromScale(x,y)
        o.Size=UDim2.fromScale(width,height)
        return o
    end
    local function box(parent,color,z)
        local o=Instance.new("Frame")
        o.BackgroundColor3=color
        o.BorderSizePixel=0
        o.ZIndex=z
        o.Parent=parent
        return o
    end
    local shade=place(box(root,rgb("010811"),30),0,0,1,1)
    shade.BackgroundTransparency=.19
    shade.Active=true
    shade.Visible=false
    local panel=box(shade,rgb("071d28"),31)
    Instance.new("UICorner").Parent=panel
    panel.AnchorPoint=Vector2.new(.5,.5)
    panel.Position=UDim2.fromScale(.5,.5)
    local function typeface(o,n,bold)
        o.TextScaled=true
        o.Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
        local c=Instance.new("UITextSizeConstraint")
        c.MaxTextSize=n
        c.MinTextSize=8
        c.Parent=o
        return o
    end
    local function label(x,y,width,height,size,color,bold)
        local o=place(Instance.new("TextLabel"),x,y,width,height)
        o.BackgroundTransparency=1
        o.TextColor3=color
        o.TextXAlignment=Enum.TextXAlignment.Left
        o.TextWrapped=true
        o.ZIndex=35
        o.Parent=panel
        return typeface(o,size,bold)
    end
    local heading=label(.045,.028,.74,.074,21,ink,true)
    local exit=place(typeface(button(panel,35),19,true),.835,.022,.13,.09)
    exit.Text="×"
    local tabs,rows={},{}
    local routes=pt and {"Colônia","Funções","Solo","Ambiente"} or {"Colony","Roles","Solo","Habitat"}
    local ids={{1,2,3},{7,8,9},{4,5,6},{10,11,12}}
    local page,slot=1,1
    local icon=place(Instance.new("ImageLabel"),.04,.405,.19,.18)
    icon.BackgroundTransparency=1
    icon.Image="rbxassetid://127137908886049"
    icon.ImageRectSize=Vector2.new(256,256)
    icon.ZIndex=34
    icon.ScaleType=Enum.ScaleType.Fit
    icon.Parent=panel
    local name=label(.25,.412,.71,.067,21,ink,true)
    local stat=label(.25,.485,.72,.076,17,mint,true)
    local text=label(.05,.58,.9,.112,16,ink,false)
    local fee=label(.05,.702,.9,.06,14,gold,false)
    local rule=label(.05,.775,.9,.06,13,muted,false)
    local buy=place(typeface(button(panel,35),16,true),.04,.855,.92,.115)
    local function refresh()
        local i=ids[page][slot]
        local level=w.genes[i]
        local a=stats[i]
        local function val(k)
            local v=a[1]+k*a[2]
            if i==12 and k>0 then v=v+500 end
            local value=string.format("%.2f",v):gsub("0+$",""):gsub("%.$","")
            if pt then value=value:gsub("%.",",") end
            return value..a[3]
        end
        heading.Text=tr("Evolution","Evolução").."    ·    "..w.points.." EP"
        for j,b in ipairs(tabs) do
            b.BackgroundColor3=j==page and rgb("215762") or rgb("0e303e")
            b.TextColor3=j==page and ink or muted
        end
        for j,b in ipairs(rows) do
            local id=ids[page][j]
            b.Text=names[id].."\n"..w.genes[id].." / 3"
            b.BackgroundColor3=j==slot and mint or rgb("113944")
            b.TextColor3=j==slot and rgb("07282b") or ink
        end
        icon.ImageRectOffset=Vector2.new((i-1)%4*256,math.floor((i-1)/4)*256)
        icon.ImageColor3=page<=2 and mint or rgb("96d6ff")
        name.Text=names[i]
        stat.Text=a[pt and 5 or 4].."   "..val(level)..(level==3 and "" or "  →  "..val(level+1))
        text.Text=pt and br[i] or desc[i]
        fee.Text=(i==11 and tr("Cost   ","Custo   ") or tr("Per level   ","Por nível   "))..a[pt and 7 or 6]
        local price=w.cost(i)
        local locked=w.colonial(i)~=w.group
        rule.Text=locked and (page<=2 and tr("Circle near kin to unlock.","Nade em círculos perto da família para liberar.") or tr("Swim away from kin to unlock.","Afaste-se da família para liberar.")) or tr("Inherited at the next division.","Entra em vigor na próxima divisão.")
        buy.Text=w.pending and (tr("Queued · ","Escolha feita · ")..names[w.pending]) or level==3 and tr("Max level","Nível máximo") or locked and (tr("Locked","Bloqueado").."   ·   "..price.." EP") or w.points<price and (tr("Need ","Faltam ")..(price-w.points).." EP") or tr("Select","Escolher").."   ·   "..price.." EP"
        local ok=not w.pending and not locked and level<3 and w.points>=price
        buy.BackgroundColor3=ok and mint or rgb("143642")
        buy.TextColor3=ok and rgb("052426") or muted
        buy.AutoButtonColor=ok
    end
    for j=1,4 do
        local b=place(typeface(button(panel,34),14,true),.04+(j-1)*.233,.137,.22,.092)
        b.Text=routes[j]
        tabs[j]=b
        b.Activated:Connect(function() page=j slot=1 refresh() end)
    end
    for j=1,3 do
        local b=place(typeface(button(panel,34),15,true),.04+(j-1)*.311,.252,.298,.128)
        rows[j]=b
        b.Activated:Connect(function() slot=j refresh() end)
    end
    local function close() shade.Visible=false onClose() end
    exit.Activated:Connect(close)
    buy.Activated:Connect(function() if w.select(ids[page][slot]) then close() end end)
    local function open()
        if shade.Visible then close() return end
        if w.divisions==0 or w.player.wait>0 then return end
        page=w.group and 2 or 4
        slot=1
        refresh()
        shade.Visible=true
    end
    return names,shade,open,function()
        panel.Size=UDim2.fromOffset(math.min(536,root.AbsoluteSize.X-18),math.min(504,root.AbsoluteSize.Y-16))
    end
end
return T
