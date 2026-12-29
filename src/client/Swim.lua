local O=require(script.Parent.Optics)
local M=require(script.Parent.Lagoon)
local input=game:GetService("UserInputService")
local rgb=Color3.fromHex
local sin,cos,wrap=math.sin,math.cos,M.wrap
local Swim={}
function Swim.new(parent)
    local world=M.new()
    local p=world.player
    local root=O.root(parent,"Lagoon",3)
    local mint,gold,coral,blue=rgb("97ffda"),rgb("ffdb69"),rgb("ff645e"),rgb("60baff")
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
        for _,f in ipairs(world.food) do
            local u,v=pos(f)
            if f.wait>0 or math.abs(u)>w*.5+30 or math.abs(v)>h*.5+30 then
                f.glow.Visible=false f.seed.Visible=false
            else
                local r=math.max(12,scale*19)*(1+.14*sin(clock*3+f.id))
                draw(f.glow,u,v,r*1.8,r*1.8,0,.72*fade)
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
            local r=M.radius(a)*scale*3.45
            local visible=a.wait<=0 and math.abs(u)<w*.5+r and math.abs(v)<h*.5+r
            if not visible then
                if a.img.Visible then
                    a.img.Visible=false a.glow.Visible=false
                    for _,o in ipairs(a.tail) do o.Visible=false end
                end
            else
                local threat=a.mass>p.mass*1.38
                local tint=hero and mint or (threat and coral or (p.mass>a.mass*1.38 and gold or blue))
                if threat then danger=math.max(danger,a.lock==p and 2 or (u*u+v*v<(210*scale)^2 and 1 or 0)) end
                local speed=math.sqrt(a.vx^2+a.vy^2)/257
                local alpha=hero and 1 or fade*.93
                local phase=clock*8+a.id
                local angle=a.angle+.024*sin(phase)
                local pulse=sin(a.pulse*math.pi)
                a.img.ImageColor3=(hero and rgb("f2ffef") or tint):Lerp(rgb("fffade"),pulse*.78)
                a.glow.ImageColor3=tint
                draw(a.glow,u,v,r*1.8,r*1.55,math.deg(angle),alpha*(.31+.34*pulse+a.hold))
                draw(a.img,u,v,r*(1+.07*speed),r*(1+.12*pulse-.05*speed+.018*sin(phase)),math.deg(angle),alpha)
                local dir=angle-.13
                for i,o in ipairs(a.tail) do
                    local f=i/#a.tail
                    local l=-r*(.34+.51*f)
                    local m=r*(.033+.041*speed)*sin(phase*1.8-f*7)*f
                    o.ImageColor3=tint
                    draw(o,u+l*cos(dir)-m*sin(dir),v+l*sin(dir)+m*cos(dir),r*1.9/#a.tail,math.max(2,r*.039),math.deg(dir),alpha*(.92-.48*f))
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
        hud.Text=string.format("ATP  %d    ·    MASS  %.2f    ·    DIVISIONS  %d",math.ceil(p.energy),p.mass,world.divisions)
        hint.TextColor3=danger>0 and coral or mint
        hint.Text=p.wait>0 and "A new cell is forming…" or danger==2 and "Break away!" or
            active==0 and (input.TouchEnabled and "Drag to swim  ·  Collect golden nutrients" or "WASD or hold mouse to swim  ·  Collect golden nutrients") or
            danger==1 and "Larger cell nearby" or world.split>0 and "Cell division" or
            p.lock and "Engulfing…" or active<11 and "Approach smaller cells head-on  ·  Avoid red halos" or ""
    end
end
return Swim
