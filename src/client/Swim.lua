local O=require(script.Parent.Optics)
local M=require(script.Parent.Lagoon)
local input=game:GetService("UserInputService")
local rgb=Color3.fromHex
local sin,cos,wrap=math.sin,math.cos,M.wrap
local Swim={}
function Swim.new(parent)
    local world=M.new(Random.new():NextInteger(1,1000000))
    local p=world.player
    local root=O.root(parent,"Lagoon",3)
    local mint,gold=rgb("97ffda"),rgb("ffdb69")
    local function draw(o,x,y,w,h,angle,a)
        o.Visible=a>.003
        if not o.Visible then return end
        o.Position=UDim2.new(.5,x,.5,y)
        o.Size=UDim2.fromOffset(w,h)
        o.Rotation=angle
        o.ImageTransparency=1-math.min(1,a)
    end
    local function label(y,size)
        local l=Instance.new("TextLabel")
        l.BackgroundTransparency=1
        l.TextColor3=rgb("dcfff5")
        l.TextStrokeTransparency=.43
        l.Font=Enum.Font.GothamMedium
        l.TextScaled=true
        l.Size=UDim2.new(.9,0,0,size)
        l.Position=UDim2.new(.05,0,1,y)
        l.ZIndex=20
        l.Parent=root
        local c=Instance.new("UITextSizeConstraint")
        c.MaxTextSize=size-2
        c.Parent=l
        return l
    end
    local hud,hint=label(-39,17),label(-69,20)
    local marker=label(0,15)
    marker.Text="▼"
    marker.AnchorPoint=Vector2.new(.5,.5)
    marker.Size=UDim2.fromOffset(24,19)
    local track=O.root(root,"Growth",21)
    track.AnchorPoint=Vector2.new(.5,1)
    track.Size=UDim2.fromOffset(176,5)
    track.Position=UDim2.new(.5,0,1,-15)
    track.BackgroundColor3=rgb("244952")
    track.BackgroundTransparency=.1
    local fill=O.root(track,"Shared biomass",1)
    fill.BackgroundColor3=mint
    fill.BackgroundTransparency=0
    Instance.new("UICorner").Parent=track
    Instance.new("UICorner").Parent=fill
    local sparks={}
    for i=1,24 do
        sparks[i]={o=O.image(root,"star",gold,16),age=2}
    end
    local last,division,burst,progress=0,0,0,0
    local touch,origin,point
    local connections={}
    local function listen(event,fn) table.insert(connections,event:Connect(fn)) end
    listen(input.TouchStarted,function(obj,used)
        if not used and not touch then touch=obj origin=obj.Position point=origin end
    end)
    listen(input.TouchMoved,function(obj) if obj==touch then point=obj.Position end end)
    listen(input.TouchEnded,function(obj) if obj==touch then touch=nil end end)
    listen(input.WindowFocusReleased,function() touch=nil end)
    root.Destroying:Connect(function() for _,c in ipairs(connections) do c:Disconnect() end end)
    local function axis(a,b)
        return (input:IsKeyDown(a) or input:IsKeyDown(b)) and 1 or 0
    end
    local function controls()
        if touch then
            local d=point-origin
            return d.X/57,d.Y/57
        end
        if input:GetFocusedTextBox() then return 0,0 end
        local k=Enum.KeyCode
        local x=axis(k.D,k.Right)-axis(k.A,k.Left)
        local y=axis(k.S,k.Down)-axis(k.W,k.Up)
        if x==0 and y==0 and input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            local d=input:GetMouseLocation()-root.AbsolutePosition-root.AbsoluteSize*.5
            return d.X/80,d.Y/80
        end
        return x,y
    end
    for _,f in ipairs(world.food) do
        f.glow=O.image(root,"halo",gold,3)
        f.seed=O.image(root,"star",rgb("fff6bb"),4)
    end
    local trail={}
    for i=1,19 do trail[i]=O.image(root,"halo",mint,6) end
    local clock,active,acc,zoom,leadX,leadY=0,0,0,1,0,0
    return function(dt)
        dt=math.min(.1,dt)
        clock=clock+dt
        local x,y=controls()
        if active>0 or x*x+y*y>.01 then
            active=active+dt
            acc=acc+dt
            while acc>=1/60 do world.step(1/60,x,y) acc=acc-1/60 end
        end
        local w,h=root.AbsoluteSize.X,root.AbsoluteSize.Y
        local k=1-math.exp(-dt*4)
        zoom=zoom+(1/(1+.38*math.sqrt(p.mass))-zoom)*k
        leadX=leadX+(p.vx*.13-leadX)*k
        leadY=leadY+(p.vy*.13-leadY)*k
        local scale=math.max(math.min(w,h)/640*zoom,math.max(w,h)/2270)
        local function pos(b)
            return (wrap(b.x-p.x)-leadX)*scale,(wrap(b.y-p.y)-leadY)*scale
        end
        local fade=math.min(1,clock*1.7)
        local family=p.family
        local px,py=pos(p)
        local split=world.divisions>division
        if world.meals>last and world.lastMeal then
            local a=world.lastMeal
            for j=1,split and 24 or 7 do
                burst=burst%24+1
                local q=sparks[burst]
                q.age,q.x,q.y,q.dir=0,a.x,a.y,j*2.4+clock
                q.share=a~=p and not split
                q.size=split and 118 or 61
                q.o.ImageColor3=split and mint or gold
            end
        end
        last,division=world.meals,world.divisions
        for _,q in ipairs(sparks) do
            if q.age<1 then
                q.age=math.min(1,q.age+dt*2)
                local t=q.age
                local r=q.size*(1-(1-t)^3)
                local u,v=pos(q)
                u,v=u+cos(q.dir)*r*scale,v+sin(q.dir)*r*scale
                if q.share then u,v=u+(px-u)*t*t,v+(py-v)*t*t end
                local size=math.max(13,scale*29)*(1-.48*t)
                draw(q.o,u,v,size,size,t*150,1-t*t)
            end
        end
        for _,f in ipairs(world.food) do
            local u,v=pos(f)
            if f.wait>0 or math.abs(u)>w*.5+30 or math.abs(v)>h*.5+30 then
                f.glow.Visible=false f.seed.Visible=false
            else
                local r=math.max(18,scale*30)*(1+.14*sin(clock*3+f.id))
                draw(f.glow,u,v,r*1.6,r*1.6,0,.94*fade)
                draw(f.seed,u,v,r,r,clock*24+f.id,fade)
            end
        end
        local danger=0
        for _,a in ipairs(world.cells) do
            local hero=a==p
            if not a.img then
                local z=hero and 12 or 8
                a.img=O.image(root,"cell",mint,z)
                a.glow=O.image(root,"halo",mint,z-2)
                a.tail={}
                for i=1,hero and 20 or 9 do a.tail[i]=O.image(root,"halo",mint,z-1) end
                if hero then a.img.Name="PlayerCell" end
            end
            local u,v=pos(a)
            local kin=a.family==family
            local fam=a.family
            local index=fam.shape-1
            if a.skin~=fam then
                a.skin=fam
                a.tint=kin and mint or Color3.fromHSV(.075+.75*fam.hue,.34+.22*(index%3),1)
                a.img.Image=O.id.reef
                a.img.ImageRectSize=Vector2.new(256,256)
                a.img.ImageRectOffset=Vector2.new(index%4*256,math.floor(index/4)*256)
            end
            a.drawMass=(a.drawMass or a.mass)+(a.mass-(a.drawMass or a.mass))*math.min(1,dt*9)
            local r=107*math.sqrt(a.drawMass)*scale
            local visible=a.wait<=0 and math.abs(u)<w*.5+r and math.abs(v)<h*.5+r
            if not visible then
                if a.img.Visible then
                    a.img.Visible=false a.glow.Visible=false
                    for _,o in ipairs(a.tail) do o.Visible=false end
                end
            else
                local tint=a.tint
                local hunting=not kin and fam.style==3 and a.target==p and a.sign==1 and a.mass>p.mass*1.35 and not world.safe
                if a.lock==p then danger=2 elseif hunting then danger=math.max(1,danger) end
                local speed=math.sqrt(a.vx^2+a.vy^2)/257
                local alpha=kin and 1 or fade*.92
                if not kin and world.safe then alpha=0 end
                if not kin then
                    a.reveal=math.min(1,(a.reveal or 0)+dt*(world.safe and 0 or .75))
                    alpha=alpha*a.reveal
                end
                local phase=clock*8+a.id
                local angle=a.angle+.024*sin(phase)
                local pulse=sin(a.pulse*math.pi)
                a.img.ImageColor3=(kin and rgb("c6fff2") or tint):Lerp(rgb("fffade"),pulse*.78)
                a.glow.ImageColor3=tint
                draw(a.glow,u,v,r*1.8,r*1.55,math.deg(angle),alpha*((hero and .45 or .19)+.42*pulse+a.hold))
                draw(a.img,u,v,r*fam.stretch*(1+.09*speed+.1*pulse),r/fam.stretch*(1+.2*pulse-.08*speed+.025*sin(phase)),math.deg(angle),alpha)
                if hero then
                    marker.Position=UDim2.new(.5,u,.5,v-r*.53-8+2*sin(clock*4))
                    marker.TextTransparency=active<4 and .02 or .28
                end
                local dir=angle-.03
                for i,o in ipairs(a.tail) do
                    local f=i/#a.tail
                    local l=-r*(.31*fam.stretch+(.24+.09*(index%4))*f)
                    local m=r*(.033+.041*speed)*sin(phase*1.8-f*7)*f
                    o.ImageColor3=tint
                    draw(o,u+l*cos(dir)-m*sin(dir),v+l*sin(dir)+m*cos(dir),r*1.9/#a.tail,math.max(2,r*.039),math.deg(dir),alpha*(.92-.48*f)*(fam.style==4 and .2 or 1))
                end
            end
        end
        for i,o in ipairs(trail) do
            if active>0 and p.wait<=0 and i==math.floor(active*28)%#trail+1 then
                o:SetAttribute("Born",active)
                o:SetAttribute("X",p.x-48*cos(p.angle))
                o:SetAttribute("Y",p.y-48*sin(p.angle))
            end
            local age=active-(o:GetAttribute("Born") or -1)
            if age<.65 and p.wait<=0 then
                local u,v=pos({x=o:GetAttribute("X"),y=o:GetAttribute("Y")})
                draw(o,u,v,scale*24,scale*24,0,(.65-age)*math.min(1,(math.abs(p.vx)+math.abs(p.vy))/200))
            else o.Visible=false end
        end
        marker.Visible=p.wait<=0
        local goal=family.count<6 and 2 or 3
        progress=progress+(math.clamp((p.mass-1)/(goal-1),0,1)-progress)*math.min(1,dt*11)
        fill.Size=UDim2.fromScale(progress,1)
        fill.BackgroundColor3=mint:Lerp(gold,p.pulse)
        track.Visible=p.wait<=0
        hud.Text=family.count==1 and "Grow to divide" or ("Family  ×  "..family.count)
        hint.TextColor3=danger>0 and gold or rgb("eefffa")
        hint.Text=p.wait>0 and "A new cell is forming…" or danger==2 and "Swim away!" or
            active==0 and (input.TouchEnabled and "Drag toward the golden food" or "Swim to the golden food  ·  WASD or hold mouse") or
            world.inherit>0 and "Your family lives on" or
            world.split>0 and "Family grew!  Food is shared" or
            danger==1 and "A hunter is chasing you" or
            p.energy<20 and "Low energy  ·  Find food" or
            p.lock and "Engulfing…" or ""
    end
end
return Swim
