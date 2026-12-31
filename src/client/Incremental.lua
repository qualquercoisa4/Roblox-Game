local Rep=game:GetService("ReplicatedStorage")
local E=require(Rep:WaitForChild("Economy"))
local Remote=Rep:WaitForChild("EvolutionAction")
local O=require(script.Parent.Optics)
local Input=game:GetService("UserInputService")
local pt=game:GetService("Players").LocalPlayer.LocaleId:sub(1,2)=="pt"
local function L(a,b) return pt and a or b end
local rgb=Color3.fromHex
local sin,cos,pi=math.sin,math.cos,math.pi
local white,mint,gold,ink=rgb("efffff"),rgb("7fffd3"),rgb("ffde77"),rgb("041c2a")
local colors={mint,rgb("98dbff"),rgb("e1b2ff"),mint,gold,rgb("66ceff"),rgb("e2b0ff")}
local forms=pt and {"Célula","Colônia","Organismo","Larva","Peixe","Raia","Predador abissal","Renascer"} or
    {"Cell","Colony","Organism","Larva","Fish","Ray","Abyssal predator","Rebirth"}
local function fmt(x)
    local n=1
    while x>=1000 and n<5 do x=x/1000 n=n+1 end
    local str=string.format(n==1 and "%.0f" or x>=100 and "%.0f" or "%.1f",x)
    if pt then str=str:gsub("%.",",") end
    return str..({"","K","M","B","T"})[n]
end
local scale,offset=UDim2.fromScale,UDim2.fromOffset
local function place(o,x,y,w,h)
    o.AnchorPoint=Vector2.new(.5,.5)
    o.Position=scale(x,y)
    o.Size=scale(w,h)
    return o
end
local function box(parent,z,col,button)
    local b=Instance.new(button and "TextButton" or "Frame")
    if button then b.Text="" end
    b.BackgroundColor3=col
    b.BorderSizePixel=0
    b.ZIndex=z
    b.Parent=parent
    local c=Instance.new("UICorner")
    c.CornerRadius=UDim.new(0,13)
    c.Parent=b
    return b
end
local function text(parent,z,size,col,value)
    local t=Instance.new("TextLabel")
    t.BackgroundTransparency=1
    t.TextColor3=col
    t.TextStrokeColor3=ink
    t.TextStrokeTransparency=.62
    t.Font=Enum.Font.GothamBold
    t.TextScaled=true
    t.Text=value or ""
    t.ZIndex=z
    local limit=Instance.new("UITextSizeConstraint")
    limit.MaxTextSize=size
    limit.Parent=t
    t.Parent=parent
    return t
end
local function outline(o,col)
    local edge=Instance.new("UIStroke")
    edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    edge.Color=col
    edge.Thickness=1.6
    edge.Parent=o
    return edge
end
local Game={}
function Game.new(parent)
    local root=O.root(parent,"Evolution",3)
    local state,stage,clock,hold,nextTap,nextSync=nil,1,0,nil,0,0
    local message,untilTime,bulk,flash,lastHit="",0,false,0,-1
    local function toast(t,d) message=t untilTime=clock+d end
    local feed=place(box(root,3,ink,true),.5,.5,1,1)
    feed.BackgroundTransparency=1
    feed.AutoButtonColor=false
    local field=O.root(root,"Sea",2)
    local glow=O.image(field,"halo",mint,1)
    local flare=O.image(field,"star",white,2)
    local bodies,food,pops={},{},{}
    for i=1,9 do bodies[i]=O.image(field,"reef",white,5) end
    for i=1,34 do
        local a=i*2.39996
        food[i]={a=a,r=.24+.43*((i*.618)%1),glow=O.image(field,"halo",gold,3),dot=O.image(field,"star",white,4)}
    end
    for i=1,12 do pops[i]={label=text(field,8,24,gold),time=-5} end
    local pearl=place(box(root,5,ink,true),.5,.5,1,1)
    pearl.Visible=false
    pearl.Size=offset(64,64)
    pearl.BackgroundTransparency=1
    local pearlGlow=O.image(pearl,"halo",gold,1)
    pearlGlow.ImageTransparency=.04
    pearlGlow.Size=scale(1.9,1.9)
    local jewel=O.image(pearl,"star",gold,2)
    jewel.ImageTransparency=0
    place(text(pearl,3,14,gold,"BONUS"),.5,.9,1,.32)
    local available=0
    pearl.Activated:Connect(function()
        if available>0 then Remote:FireServer("pearl") end
    end)
    local score=place(box(root,4,ink,false),.5,0,1,1)
    score.BackgroundTransparency=.19
    local value=place(text(score,2,31,white),.5,.24,.95,.36)
    local rate=place(text(score,2,15,mint),.5,.51,.97,.19)
    local target=place(text(score,2,14,white),.5,.735,.96,.18)
    local bar=place(box(score,2,rgb("244655")),.5,.91,.91,.061)
    local fill=box(bar,3,mint)
    local shop=O.root(root,"Upgrades",6)
    shop.AnchorPoint=Vector2.new(.5,1)
    shop.Position=UDim2.new(.5,0,1,-9)
    local names=pt and {"Absorção","Colônia","Metabolismo"} or {"Absorb","Colony","Metabolism"}
    local cards={}
    for i=1,3 do
        local color=({mint,rgb("88d7ff"),rgb("e4b0ff")})[i]
        local b=place(box(shop,2,ink,true),(i-.5)/3,.5,.317,1)
        cards[i]={b=b,color=color,edge=outline(b,color),
            title=place(text(b,2,17,color,names[i]),.5,.19,.94,.25),
            gain=place(text(b,2,15,white),.5,.485,.93,.22),
            price=place(text(b,2,17,gold),.5,.785,.94,.245)}
    end
    local mode=place(box(root,7,ink,true),.5,.5,1,1)
    mode.Size=offset(82,32)
    local modeText=place(text(mode,2,14,mint),.5,.5,.9,.78)
    local tip=place(text(root,5,17,white),.5,.5,.68,.06)
    local warning=place(text(root,9,13,gold),.5,.5,.85,.04)
    local reset=place(box(root,7,rgb("532d77"),true),.5,.5,.42,.09)
    outline(reset,rgb("ecbcff"))
    reset.Visible=false
    place(text(reset,2,18,white,L("RENASCER","REBIRTH")),.5,.5,.93,.8)
    local veil=place(box(root,12,ink),.5,.5,1,1)
    veil.Active=true
    veil.BackgroundTransparency=.18
    veil.Visible=false
    local modal=place(box(veil,2,rgb("0b293a")),.5,.5,1,1)
    outline(modal,mint)
    local question=place(text(modal,2,23,mint),.5,.19,.94,.23)
    local detail=place(text(modal,2,16,white,L("Reinicia a forma, a biomassa e as melhorias.\nO bônus de produção permanece.","Resets your form, biomass and upgrades.\nThe production bonus stays.")),.5,.47,.92,.26)
    detail.TextWrapped=true
    for i=1,2 do
        local b=place(box(modal,3,i==1 and ink or rgb("146a58"),true),.25+(i-1)*.5,.81,.44,.24)
        place(text(b,2,17,white,i==1 and L("Voltar","Back") or L("Renascer","Rebirth")),.5,.5,.9,.8)
        b.Activated:Connect(function()
            veil.Visible=false
            if i==2 then Remote:FireServer("rebirth") end
        end)
    end
    local function refresh()
        if not state then value.Text=L("Carregando…","Loading…") return end
        value.Text="◆ "..fmt(state.bank).."  "..L("biomassa","biomass")
        rate.Text="+"..fmt(E.power(state))..L(" / toque"," / tap").."     +"..fmt(E.rate(state)).." / s     DNA ×"..(state.rebirth+1)
        local lo,hi=E.threshold[stage],E.threshold[stage+1]
        target.Text=forms[stage].."  →  "..forms[stage+1].."    "..fmt(math.min(hi,state.total)).." / "..fmt(hi)
        fill.Size=scale(math.clamp((state.total-lo)/(hi-lo),0,1),1)
        fill.BackgroundColor3=colors[stage]
        reset.Visible=state.total>=E.limit
        modeText.Text=L("Comprar ","Buy ")..(bulk and "MAX" or "×1")
        for i,c in ipairs(cards) do
            local preview=table.clone(state)
            local cost=E.cost(state,i)
            local count=E.buy(preview,i,bulk)
            local level=E.level(state,i)
            local ready=count>0
            c.b.BackgroundColor3=ready and rgb("114051") or ink
            c.edge.Transparency=ready and .04 or .76
            c.title.Text=names[i].."  "..level
            if not ready then preview.bank=cost E.buy(preview,i,false) end
            local function amount(s)
                if i==1 then return fmt(E.power(s)) end
                if i==2 then return fmt(E.rate(s)) end
                return string.format("×%.1f",1.24^s.yieldLevel)
            end
            c.gain.Text=amount(state).." → "..amount(preview)..(i==2 and "/s" or i==1 and L("/toque","/tap") or "")
            c.price.Text=level>=45 and "MAX" or (count>1 and "+"..count.."  ·  " or "").."◆ "..fmt(ready and state.bank-preview.bank or cost)
            c.price.TextColor3=ready and gold or rgb("a4bccc")
        end
    end
    refresh()
    mode.Activated:Connect(function() bulk=not bulk refresh() end)
    reset.Activated:Connect(function()
        if state and not veil.Visible then
            hold=nil
            question.Text="DNA   ×"..(state.rebirth+1).."   →   ×"..(state.rebirth+2)
            veil.Visible=true
        end
    end)
    for i,c in ipairs(cards) do
        c.b.Activated:Connect(function()
            if not state or veil.Visible then return end
            if state.bank<E.cost(state,i) then
                toast(L("Faltam ","Need ")..fmt(E.cost(state,i)-state.bank)..L(" de biomassa"," biomass"),1.2)
            else Remote:FireServer("buy",i,bulk) end
        end)
    end
    local function tap()
        if state and not veil.Visible and clock>=nextTap then
            nextTap=clock+.18
            Remote:FireServer("tap")
        end
    end
    local cons={}
    local function on(signal,callback) cons[#cons+1]=signal:Connect(callback) end
    on(feed.InputBegan,function(obj)
        if obj.UserInputType==Enum.UserInputType.Touch or obj.UserInputType==Enum.UserInputType.MouseButton1 then hold=obj tap() end
    end)
    on(Input.InputBegan,function(obj,used)
        if not used and obj.KeyCode==Enum.KeyCode.Space then hold=obj tap() end
    end)
    on(Input.InputEnded,function(obj) if obj==hold or obj.UserInputType==Enum.UserInputType.MouseButton1 then hold=nil end end)
    on(Input.WindowFocusReleased,function() hold=nil end)
    root.Destroying:Connect(function() for _,c in ipairs(cons) do c:Disconnect() end end)
    local serial=0
    on(Remote.OnClientEvent,function(data,unsafe,n,offline,bonus)
        local caught=available>0 and bonus==0 and n>0
        available=bonus
        local old=state
        state=data
        warning.Text=unsafe and L("Progresso sem confirmação de salvamento","Saving unavailable or unconfirmed") or ""
        stage=E.stage(state)
        if old and E.stage(old)~=stage then
            flash=1
            toast((stage==1 and L("Nova linhagem","New lineage") or L("Evolução","Evolution")).."  ·  "..forms[stage],2)
        elseif offline>0 then toast("+"..fmt(offline).."  offline",4)
        elseif old and state.bank<old.bank then toast(L("Melhoria adquirida!","Upgraded!"),.9) end
        if caught then toast(L("Pérola dourada!  +","Golden pearl!  +")..fmt(n),1.5) end
        if n>0 then
            serial=serial+1
            lastHit=clock
            local f=food[serial*13%#food+1]
            f.time=clock
            local pop=pops[serial%#pops+1]
            pop.time=clock
            pop.x=.5+.09*sin(serial*2.4)
            pop.label.Text="+"..fmt(n)..(caught and "  ◆" or (state.streak==0 and "  ×5" or ""))
            pop.label.TextColor3=state.streak==0 and mint or gold
        end
        refresh()
    end)
    return function(dt)
        clock=clock+dt
        if not state and clock>=nextSync then nextSync=clock+1 Remote:FireServer("sync") end
        if hold then tap() end
        local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
        local compact=h<510
        local top=w<620 and 54 or 9
        local sh=compact and 66 or 91
        local bh=compact and 61 or 86
        score.Size=offset(math.min(w-24,compact and 306 or 370),sh)
        score.Position=UDim2.new(.5,0,0,top+sh/2)
        shop.Size=offset(math.min(710,w-12),bh)
        mode.Position=UDim2.new(.5,math.min(310,w*.5-54),1,-bh-32)
        modal.Size=offset(math.min(w-26,380),math.min(h-18,215))
        tip.Size=offset(math.min(510,w-110),compact and 17 or 25)
        tip.Position=UDim2.new(.5,w<660 and -41 or 0,1,-bh-32)
        warning.Position=UDim2.new(.5,0,0,top+sh+10)
        reset.Position=UDim2.new(.5,0,1,-bh-34)
        reset.Size=offset(math.min(222,w*.45),35)
        tip.Visible=not reset.Visible
        tip.Text=clock<untilTime and message or not state and "" or state.total<8 and L("Segure para comer","Hold to feed") or
            state.bite==0 and L("Compre Absorção ↓","Buy Absorb ↓") or state.auto==0 and L("Colônia coleta sozinha","Colony collects for you") or
            L("Bônus ×5  ·  ","Bonus ×5  ·  ")..state.streak.."/15"
        local cy=(top+sh+h-bh-48)*.5
        local d=math.max(52,math.min(w*.78,h-top-sh-bh-54,405))
        pearl.Visible=available>0 and not veil.Visible
        pearl.Position=offset(w*(.5+.33*sin(clock*.83)),cy+d*.23*cos(clock*1.23))
        jewel.Rotation=clock*68
        local pulse=math.max(0,1-(clock-lastHit)*6)
        flash=math.max(0,flash-dt*1.2)
        local r=d*(.67+.034*stage+.06*pulse+.11*flash)
        local x=w*.5+sin(clock*.85)*d*.068
        local y=cy+cos(clock*1.2)*d*.033
        local function sprite(o,u,v,size,angle,alpha)
            o.Position=offset(u,v)
            o.Size=offset(size,size)
            o.Rotation=angle
            o.ImageTransparency=1-alpha
        end
        glow.ImageColor3=colors[stage]
        sprite(glow,x,y,r*1.7,0,.31+flash*.35)
        sprite(flare,x,y,d*2,clock*20,flash)
        for i,f in ipairs(food) do
            local a=f.a+clock*(.08+.01*(i%5))
            local k=f.time and math.clamp((clock-f.time)*3,0,1) or 1
            local dist=f.r*(k<1 and 1-k or 1)
            local u=x+cos(a)*dist*math.max(d,w*.76)
            local v=y+sin(a)*dist*d
            local size=12+4*sin(clock*2+i)+d*.035
            sprite(f.glow,u,v,size*1.6,0,.64)
            sprite(f.dot,u,v,size,a*30,.95)
        end
        for i,o in ipairs(bodies) do
            o.Visible=i==1 or (stage==2 and i<=7)
            if o.Visible then
                local a=i*pi/3+clock*.29
                local ring=i>1 and d*.226 or 0
                local id=stage>=4 and stage-4 or (stage==3 and 13 or 5)
                local side=stage>=4 and 512 or 256
                o.Image=stage>=4 and O.id.fauna or O.id.reef
                o.ImageRectSize=Vector2.new(side,side)
                local cols=1024/side
                o.ImageRectOffset=Vector2.new(id%cols*side,math.floor(id/cols)*side)
                sprite(o,x+ring*cos(a),y+ring*sin(a),r*(stage==2 and .42 or 1)*(1+.035*sin(clock*3+i)),ring>0 and math.deg(a) or -9+sin(clock*1.8)*6,1)
            end
        end
        for _,q in ipairs(pops) do
            local t=(clock-q.time)*1.45
            q.label.Visible=t<1
            if t<1 then
                place(q.label,q.x,(y-d*(.12+.35*t))/h,.4,.08)
                q.label.TextTransparency=t*t
                q.label.TextStrokeTransparency=.52+t*.48
            end
        end
    end
end
return Game
