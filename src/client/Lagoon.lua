-- Local prototype. Positions wrap across a continuous water column.
local M={}
local sin,cos,sqrt,exp=math.sin,math.cos,math.sqrt,math.exp
local function wrap(x) return (x+1200)%2400-1200 end
M.wrap=wrap
local function delta(a,b)
    local x,y=wrap(b.x-a.x),wrap(b.y-a.y)
    return x,y,sqrt(x*x+y*y)+.00001
end
local function radius(a) return 39*sqrt(a.mass)*(a.family.scale or 1) end
M.radius=radius
function M.new(seed)
    seed=seed or 8213
    local function rand()
        seed=seed*16807%2147483647
        return seed/2147483647
    end
    local cells,food={},{}
    local function reset(a)
        a.x,a.y=rand()*2400-1200,rand()*2400-1200
        a.mass=.28+rand()^2*1.94
        a.angle=rand()*6.28
        if a.id==1 then a.x,a.y,a.mass,a.angle=0,0,1,-.244 end
        a.vx,a.vy,a.energy,a.pulse,a.guard,a.wait=0,0,83,0,1.6,0
        a.lock,a.target,a.hold=nil,nil,0
    end
    local deck={}
    for i=1,16 do
        local j=math.floor(rand()*i)+1
        deck[i]=deck[j]
        deck[j]=i
    end
    for i=1,15 do
        local shape=deck[i]
        local family={id=i,shape=shape,style=i==1 and 0 or math.ceil(shape/4),
            hue=rand(),stretch=.91+.18*rand(),count=1}
        local a={id=i,family=family}
        cells[i]=a
        reset(a)
        if i>1 then
            a.mass=family.style==3 and 1.45+rand()*.34 or .45+rand()*.65
            local t=i*2.4
            local r=865+rand()*265
            a.x,a.y=r*cos(t),r*sin(t)
        end
    end
    local p=cells[1]
    local kin=p.family
    local patches={}
    for i=1,7 do patches[i]={x=rand()*2400-1200,y=rand()*2400-1200} end
    local phase=1
    local function scatter(f)
        if f.id>12 and rand()<(phase==2 and .78 or .36) then
            local patch=patches[1+math.floor(rand()*#patches)]
            f.x,f.y,f.wait=wrap(patch.x+rand()*220-110),wrap(patch.y+rand()*220-110),0
            return
        end
        f.x,f.y,f.wait=rand()*2400-1200,rand()*2400-1200,0
    end
    for i=1,178 do
        local f={id=i}
        scatter(f)
        if i<=12 then
            f.x,f.y=62+i*44,-.22*(62+i*44)+12*sin(i*.53)
        elseif f.x*f.x+f.y*f.y<380^2 then f.y=f.y+820 end
        food[i]=f
    end
    local time,decision=0,0
    local s={safe=true,cells=cells,food=food,player=p,meals=0,divisions=0}
    -- Selection points are a UI currency, independent of metabolic energy.
    local function restart()
        s.points,s.generation,s.near,s.group,s.bias=0,1,0,false,0
        s.genes={0,0,0,0,0,0,0,0,0,0,0,0}
        s.capacity,s.light,s.charge,s.burst,s.boost=6,false,0,0,0
        kin.scale=1
        s.lights={}
        for i=1,9 do
            s.lights[i]={x=800*((i-1)%3-1)+rand()*300-150,y=800*(math.floor((i-1)/3)-1)+rand()*300-150}
        end
        s.pending,s.applied,s.notice=nil,nil,0
        s.season,s.remaining,s.flow=1,28,0
        s.goal,s.done,s.goals,s.reward=0,0,0,0
        phase=1
    end
    restart()
    function s.colonial(i) return i<=3 or (i>=7 and i<=9) end
    function s.cost(i) return 10+8*s.genes[i] end
    function s.select(i)
        if not s.genes[i] or s.pending or p.wait>0 or s.genes[i]>=3 or s.points<s.cost(i) then return false end
        if s.colonial(i)~=s.group or s.divisions==0 then return false end
        s.points=s.points-s.cost(i)
        s.pending=i
        return true
    end
    local targets={5,8,1}
    local function nextGoal()
        s.goal=(s.goal+math.floor(rand()*2))%3+1
        s.limit=targets[s.goal]
        s.done=0
        s.deadline=35
    end
    local function generation()
        if kin.count>=6 and s.goal==0 then nextGoal() end
        s.generation=s.generation+1
        s.applied=s.pending
        if s.pending then
            s.genes[s.pending]=s.genes[s.pending]+1
            s.pending=nil
        end
        s.capacity=6+2*s.genes[7]
        kin.scale=1+.026*math.min(7,s.generation-1)
        s.notice=2.2
        s.points=s.points+3
    end
    local function hunts(a)
        return a.family.style==3 or a==p or a.role=="hunter"
    end
    local function choose(a)
        local best,score,sign=nil,420,1
        local ally=a.family==kin
        local style=a.family.style
        local distance=select(3,delta(a,p))
        if ally and a.role=="hunter" and s.prey and s.prey.wait<=0 and distance<255 then
            a.target=s.prey a.sign=1 return
        end
        if ally and a.role=="filter" and s.group then a.target=p a.sign=1 return end
        if ally and distance>195 then a.target=p a.sign=1 return end
        for _,b in ipairs(cells) do
            if a.family~=b.family and b.wait<=0 then
                local _,_,d=delta(a,b)
                if b.mass>a.mass*1.35 and hunts(b) and d<235 and b.guard<=0 then
                    if d-700<score then best,score,sign=b,d-700,-1 end
                elseif hunts(a) and a.mass>b.mass*1.35 and d<310 and d*.36<score and b.guard<=0 then
                    best,score=b,d*.36
                end
            end
        end
        for _,f in ipairs(food) do
            if f.wait<=0 then
                local _,_,d=delta(a,f)
                if d<score and (not ally or select(3,delta(f,p))<220) then best,score=f,d end
            end
        end
        if ally and not best then best=p end
        a.target,a.sign=best,sign
    end
    local function divide(a)
        local fam=a.family
        if fam==kin and fam.count>=s.capacity then
            -- At carrying capacity daughters disperse out of the playable cohort.
            if a==p and s.pending==7 then
                s.capacity=s.capacity+2
            elseif a==p then
                for _,b in ipairs(cells) do
                    if b==p or (b.family==kin and b.wait<=0 and b.linked and b.mass>=1.6) then
                        b.mass=b.mass*.80
                        b.pulse=1
                    end
                end
                generation()
                return
            else return end
        end
        if fam~=kin and fam.count>=3 then return end
        local child
        for i=2,#cells do
            if cells[i].retired then child=cells[i] break end
        end
        if not child then child={id=#cells+1} cells[#cells+1]=child end
        reset(child)
        child.retired=false
        child.family=fam
        child.x,child.y=a.x-sin(a.angle)*48,a.y+cos(a.angle)*48
        child.mass,child.angle=0,a.angle+1.5
        fam.count=fam.count+1
        child.linked=fam==kin
        local function participant(b)
            return b.family==fam and b.wait<=0 and (fam~=kin or b==p or b.linked)
        end
        local total,n=0,0
        for _,b in ipairs(cells) do
            if participant(b) then total=total+b.mass n=n+1 end
        end
        for _,b in ipairs(cells) do
            if participant(b) then
                b.mass=total/n
                b.guard=2.6
                b.pulse=1
            end
        end
        if fam==kin then s.divisions=s.divisions+1 s.split=2.4 generation() end
    end
    local function eat(a,gain,energy)
        local fam=a.family
        local shared=fam~=kin or (a==p or a.linked)
        local count=fam.count
        if fam==kin then
            count=1
            if shared then
                for _,member in ipairs(cells) do
                    if member~=p and member.family==kin and member.wait<=0 and member.linked then count=count+1 end
                end
            end
        end
        if fam==kin then
            if s.group then gain=gain*(1+.10*s.genes[2]) end
            if a==p and not s.group and energy==31 then gain=gain*(1+.18*s.genes[6]) end
        end
        for _,b in ipairs(cells) do
            if b.family==fam and b.wait<=0 and (fam~=kin or b==a or (shared and (b==p or b.linked))) then
                b.mass=math.min(3,b.mass+gain/count)
                b.energy=math.min(100,b.energy+energy/count)
                b.pulse=b==a and 1 or .53
            end
        end
        if fam==kin and shared then
            s.points=s.points+(energy==31 and 4 or 1)
            if (s.goal==1 and s.group and a~=p) or (s.goal==2 and not s.group and a==p)
                or (s.goal==3 and a==p and energy==31) then
                s.done=s.done+1
                if s.done>=s.limit then
                    s.points=s.points+8
                    s.goals=s.goals+1
                    s.reward=2
                    nextGoal()
                end
            end
            s.meals=s.meals+1
            s.lastMeal=a
        end
        if fam==kin then
            if shared and p.mass>=2 then divide(p) end
        elseif a.mass>=2 then divide(a) end
    end
    local function lose(b)
        local fam=b.family
        if fam.count==1 then
            b.wait=2.3
            return
        end
        if b==p then
            for _,a in ipairs(cells) do
                if a~=p and a.family==kin and a.wait<=0 then
                    for _,key in ipairs({"x","y","vx","vy","mass","angle","energy"}) do p[key]=a[key] end
                    p.guard,p.lock,p.hold=4,nil,0
                    b=a
                    s.inherit=2
                    break
                end
            end
        end
        fam.count=fam.count-1
        b.retired,b.wait=true,math.huge
    end
    local function bite(a,b,dx,dy,d,dt)
        if s.safe and (a.family==kin or b.family==kin) then return false end
        local support=0
        if a.family==kin and s.group and s.prey==b then
            for _,h in ipairs(cells) do
                if h~=a and h.role=="hunter" and h.wait<=0 and select(3,delta(h,b))<118 then support=support+.32*h.mass end
            end
        end
        if a.family==kin and s.group and a==p then
            -- Only cells in physical contact with this prey can help immobilize it.
            for _,other in ipairs(cells) do
                if other~=p and other.family==kin and other.role~="hunter" and other.wait<=0 and other.linked and select(3,delta(other,b))<radius(other)+radius(b) then
                    support=support+.18*other.mass
                end
            end
        end
        if a.family==b.family or not hunts(a) or b.guard>0 or a.guard>0 or a.mass+support<b.mass*1.35 then return false end
        if dx*cos(a.angle)+dy*sin(a.angle)<.38*d then return false end
        if a.lock~=b then a.lock=b a.hold=0 end
        a.contact=true
        a.hold=a.hold+dt
        local resist=b.family==kin and s.group and (b==p or b.linked) and (.19+.16*s.genes[1]) or 0
        if a.hold>=(a==p and .20 or .74+resist) then
            local prey=b.mass
            lose(b)
            a.lock,a.hold=nil,0
            eat(a,prey*.52,31)
        end
        return true
    end
    function s.step(dt,ix,iy)
        time=time+dt
        s.reward=math.max(0,s.reward-dt)
        if s.goal>0 then
            s.deadline=s.deadline-dt
            if s.deadline<=0 then nextGoal() end
        end
        s.notice=math.max(0,s.notice-dt)
        s.remaining=s.remaining-dt
        if s.remaining<=0 then
            phase=(phase+math.floor(rand()*2))%3+1
            s.season,s.remaining,s.flow=phase,22+rand()*14,rand()*6.28
            for _,q in ipairs(patches) do q.x,q.y=rand()*2400-1200,rand()*2400-1200 end
            if phase==2 then
                for i=13,#food,3 do scatter(food[i]) end
            end
        end
        s.near=0
        for _,a in ipairs(cells) do
            if a.family==kin and a~=p and a.wait<=0 then
                a.linked=select(3,delta(a,p))<215+15*s.genes[3]
                if a.linked then s.near=s.near+1 end
            end
        end
        local together=s.near>=math.max(1,math.min(3,math.ceil((kin.count-1)*.5)))
        s.bias=math.max(0,math.min(1,s.bias+dt*(together and .8 or -.85)))
        if s.bias>.82 then s.group=true elseif s.bias<.18 then s.group=false end
        s.light=false
        for i,l in ipairs(s.lights) do
            l.x=wrap(l.x+dt*22*cos(i))
            l.y=wrap(l.y+dt*15*sin(i))
            if select(3,delta(p,l))<220 then s.light=true end
        end
        s.burst=math.max(0,s.burst-dt)
        if s.genes[11]>0 and not s.group and p.wait<=0 then
            if ix*ix+iy*iy<.04 then
                s.charge=math.min(1,s.charge+dt/.7)
            elseif s.charge>=1 and p.energy>7 then
                s.burst=.33 p.energy=p.energy-7 s.charge=0
            else s.charge=0 end
        else s.charge=0 end
        local slot=0
        for _,a in ipairs(cells) do
            a.role=nil
            if a.family==kin and a~=p and a.wait<=0 then
                slot=slot+1
                a.slot=slot
                if s.group and slot<=s.genes[8] then a.role="hunter"
                elseif s.group and slot<=s.genes[8]+s.genes[9] then a.role="filter"
                else a.role="scout" end
            end
        end
        if decision<=dt then
            s.prey=nil
            local nearest=295
            if s.group and s.genes[8]>0 and not s.safe then
                for _,a in ipairs(cells) do
                    if a.family~=kin and a.wait<=0 and a.mass<p.mass*(1+.28*s.genes[8]) then
                        local _,_,d=delta(p,a)
                        if d<nearest then nearest=d s.prey=a end
                    end
                end
            end
            local rich=0
            s.scent=nil
            if s.genes[12]>0 then
                for _,q in ipairs(patches) do
                    local n=0
                    for _,f in ipairs(food) do
                        if f.wait<=0 and select(3,delta(q,f))<160 then n=n+1 end
                    end
                    local d=select(3,delta(q,p))
                    if d>110 and d<500+250*s.genes[12] and n>rich then rich=n s.scent=q end
                end
            end
        end
        s.inherit=math.max(0,(s.inherit or 0)-dt)
        s.safe=time<17 or s.divisions==0
        if s.safe then
            for _,a in ipairs(cells) do
                if a.family~=kin and a.wait<=0 and not a.retired then
                    local x,y,d=delta(p,a)
                    local limit=math.max(390,870-time*36)
                    if d<limit then
                        a.x,a.y=wrap(p.x+x*limit/d),wrap(p.y+y*limit/d)
                        a.vx,a.vy=0,0
                    end
                end
            end
        end
        s.split=math.max(0,(s.split or 0)-dt)
        decision=decision-dt
        for _,a in ipairs(cells) do
            a.contact=false
            if a.wait>0 then
                a.wait=a.wait-dt
                if a.wait<=0 then
                    reset(a)
                    if a==p then s.meals,s.divisions,time=0,0,0 a.guard=8 restart() end
                end
            else
                local x,y=ix,iy
                if a~=p then
                    if decision<=0 then choose(a) end
                    x,y=cos(a.angle+dt),sin(a.angle+dt)
                    if a.target and a.target.wait<=0 then
                        local u,v,d=delta(a,a.target)
                        local pace=({.40,.76,.53,.34})[a.family.style] or .87
                        if a.family.style==4 and d<115 then pace=.06 end
                        if a.family.style==2 and d>135 then pace=.99 end
                        if a.sign<0 then pace=.94 end
                        if a.family==kin and a.target==p then
                            pace=math.max(0,math.min(1.34,(d-105)/95))
                        elseif a.family.style==3 and a.target.mass and a.sign>0 then
                            pace=d<155 and .96 or .48
                        end
                        if a.role=="filter" and a.target==p then
                            local angle=p.angle+((a.slot-s.genes[8])%2==0 and 1 or -1)*1.25
                            local r=(a.slot-s.genes[8])==3 and 209 or 117
                            u,v=u+r*cos(angle),v+r*sin(angle)
                            d=sqrt(u*u+v*v)+.00001
                            pace=math.min(1,d/50)
                        elseif a.role=="hunter" and a.target==s.prey then
                            local side=a.slot%2==0 and 1 or -1
                            local arc=side*math.min(1,math.max(0,d-65)/100)*.72
                            u,v=u*cos(arc)-v*sin(arc),u*sin(arc)+v*cos(arc)
                            pace=1
                        end
                        local k=a.sign*pace/d
                        x,y=u*k,v*k
                    end
                end
                local thrust=math.min(1,sqrt(x*x+y*y))
                if thrust>.02 then
                    local diff=math.atan2(y,x)-a.angle
                    a.angle=a.angle+math.atan2(sin(diff),cos(diff))*(1-exp(-dt*14/sqrt(a.mass)))
                end
                local speed=thrust*(a==p and 246 or (a.family==kin and 177+10*s.genes[3] or 211))*a.mass^(-.16)*(.43+.57*math.min(1,a.energy/22))
                local cost=.44*a.mass+1.9*thrust*thrust
                if a.family==kin then
                    if a==p and not s.group then speed=speed*(1+.10*s.genes[4]) end
                    if s.group then speed=speed*(1-.055*s.genes[1]) end
                    if a==p and s.burst>0 then speed=speed*(1+.65*s.genes[11]) end
                    if a.role=="hunter" then speed=speed*1.34 cost=cost+.8 end
                    if a.role=="filter" then cost=cost+.62 end
                    if a==p and s.genes[10]>0 then
                        cost=cost+(s.light and -3 or .38)*s.genes[10]
                    end
                    cost=cost+.08*s.genes[7]+.11*s.genes[12]+.14*s.genes[2]+.12*s.genes[3]+.18*s.genes[5]+.15*s.genes[6]+.45*thrust*thrust*s.genes[4]
                end
                local drag=1-exp(-dt*7.8)
                a.vx=a.vx+(cos(a.angle)*speed-a.vx)*drag
                a.vy=a.vy+(sin(a.angle)*speed-a.vy)*drag
                a.x,a.y=wrap(a.x+a.vx*dt),wrap(a.y+a.vy*dt)
                a.energy=math.min(100,math.max(0,a.energy-dt*cost))
                if a.energy==0 then
                    a.mass=a.mass-.037*dt
                    if a.mass<.21 then lose(a) end
                end
                a.pulse=math.max(0,a.pulse-dt*2.7)
                a.guard=math.max(0,a.guard-dt)
            end
        end
        if decision<=0 then decision=.16 end
        for _,f in ipairs(food) do
            if f.wait>0 then
                f.wait=f.wait-dt
                if f.wait<=0 then scatter(f) end
            else
                if f.id>12 or time>12 then
                if phase==3 then
                    f.x=wrap(f.x+dt*89*cos(s.flow))
                    f.y=wrap(f.y+dt*89*sin(s.flow))
                end
                f.x=wrap(f.x+dt*8*sin(time*.7+f.id))
                f.y=wrap(f.y+dt*6*cos(time*.5+f.id))
                end
                for _,a in ipairs(cells) do
                    if a.wait<=0 then
                        local x,y=wrap(a.x-f.x),wrap(a.y-f.y)
                        local d=x*x+y*y
                        local reach=a.family.style==4 and 148 or (a.family==kin and 108 or 78)
                        if a.role=="filter" then reach=174 end
                        if a==p and not s.group then reach=reach+16*s.genes[5] end
                        if d<reach*reach*a.mass then
                            if d<1156*a.mass then
                                f.wait=(phase==2 and 3 or 6)+rand()*4
                                eat(a,a.family==kin and .13 or .062,13)
                                break
                            end
                            f.x,f.y=f.x+x*dt*4.7,f.y+y*dt*4.7
                        end
                    end
                end
            end
        end
        for i,a in ipairs(cells) do
            for j=i+1,#cells do
                local b=cells[j]
                if a.wait<=0 and b.wait<=0 then
                    local x,y,d=delta(a,b)
                    local r=radius(a)+radius(b)
                    if d<r and not (s.safe and ((a.family==kin)~=(b.family==kin))) then
                        local grab=bite(a,b,x,y,d,dt) or bite(b,a,-x,-y,d,dt)
                        local k=math.max(0,r*(grab and .58 or .92)-d)*math.min(.45,dt*9)/d
                        a.x,a.y=a.x-x*k,a.y-y*k
                        b.x,b.y=b.x+x*k,b.y+y*k
                    end
                end
            end
            if not a.contact then a.lock,a.hold=nil,0 end
        end
    end
    return s
end
return M
