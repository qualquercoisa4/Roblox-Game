-- Local prototype. Positions wrap across a continuous water column.
local M={}
local sin,cos,sqrt,exp=math.sin,math.cos,math.sqrt,math.exp
local function wrap(x) return (x+1200)%2400-1200 end
M.wrap=wrap
local function delta(a,b)
    local x,y=wrap(b.x-a.x),wrap(b.y-a.y)
    return x,y,sqrt(x*x+y*y)+.00001
end
local function radius(a) return 39*sqrt(a.mass) end
M.radius=radius
function M.new()
    local seed=8213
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
    for i=1,34 do cells[i]={id=i} reset(cells[i]) end
    local p=cells[1]
    for i=2,34 do
        local a=cells[i]
        if select(3,delta(a,p))<440 then a.x=a.x+730 end
    end
    cells[2].x,cells[2].y,cells[2].mass=284,-96,.39
    cells[3].x,cells[3].y,cells[3].mass=-350,192,1.88
    local function scatter(f)
        f.x,f.y,f.wait=rand()*2400-1200,rand()*2400-1200,0
    end
    for i=1,224 do
        local f={id=i}
        scatter(f)
        if i<=8 then f.x,f.y=58+i*31,-22-i*7+sin(i)*22 end
        food[i]=f
    end
    local time,decision=0,0
    local s={cells=cells,food=food,player=p,meals=0,divisions=0}
    local function choose(a)
        local best,score,sign=nil,410,1
        for _,b in ipairs(cells) do
            if a~=b and b.wait<=0 then
                local _,_,d=delta(a,b)
                if b.mass>a.mass*1.38 and d<245 and b.guard<=0 then
                    if d-700<score then best,score,sign=b,d-700,-1 end
                elseif a.mass>b.mass*1.38 and d<310 and d*.45<score then
                    best,score=b,d*.45
                end
            end
        end
        for _,f in ipairs(food) do
            if f.wait<=0 then
                local _,_,d=delta(a,f)
                if d<score then best,score=f,d end
            end
        end
        a.target,a.sign=best,sign
    end
    local function eat(a,gain,energy)
        a.energy=math.min(100,a.energy+energy)
        a.mass=a.mass+gain
        a.pulse=1
        if a==p then s.meals=s.meals+1 end
        if a.mass>=2.75 then
            a.mass=a.mass*.5
            local child
            for i=2,#cells do
                if cells[i].wait>0 then child=cells[i] break end
            end
            if not child and #cells<46 then
                child={id=#cells+1}
                cells[#cells+1]=child
            end
            if child then
                reset(child)
                child.x,child.y=a.x-sin(a.angle)*85,a.y+cos(a.angle)*85
                child.mass,child.angle=a.mass,a.angle+1.5
            end
            a.guard=1.6
            if a==p then s.divisions=s.divisions+1 s.split=2 end
        end
    end
    local function bite(a,b,dx,dy,d,dt)
        if b.guard>0 or a.guard>0 or a.mass<b.mass*1.38 then return false end
        if dx*cos(a.angle)+dy*sin(a.angle)<.38*d then return false end
        if a.lock~=b then a.lock=b a.hold=0 end
        a.contact=true
        a.hold=a.hold+dt
        if a.hold>=.32 then
            b.wait=2.3
            a.lock,a.hold=nil,0
            eat(a,b.mass*.31,31)
        end
        return true
    end
    function s.step(dt,ix,iy)
        time=time+dt
        s.split=math.max(0,(s.split or 0)-dt)
        decision=decision-dt
        for _,a in ipairs(cells) do
            a.contact=false
            if a.wait>0 then
                a.wait=a.wait-dt
                if a.wait<=0 then
                    reset(a)
                    if a==p then s.meals,s.divisions=0,0 end
                end
            else
                local x,y=ix,iy
                if a~=p then
                    if decision<=0 then choose(a) end
                    x,y=cos(a.angle+dt),sin(a.angle+dt)
                    if a.target then
                        local u,v,d=delta(a,a.target)
                        local k=a.sign*(a.sign<0 and .93 or .77)/d
                        x,y=u*k,v*k
                    end
                end
                local thrust=math.min(1,sqrt(x*x+y*y))
                if thrust>.02 then
                    local diff=math.atan2(y,x)-a.angle
                    a.angle=a.angle+math.atan2(sin(diff),cos(diff))*(1-exp(-dt*14/sqrt(a.mass)))
                end
                local speed=thrust*257*a.mass^(-.16)*(.43+.57*math.min(1,a.energy/22))
                local drag=1-exp(-dt*7.8)
                a.vx=a.vx+(cos(a.angle)*speed-a.vx)*drag
                a.vy=a.vy+(sin(a.angle)*speed-a.vy)*drag
                a.x,a.y=wrap(a.x+a.vx*dt),wrap(a.y+a.vy*dt)
                a.energy=math.max(0,a.energy-dt*(.44*a.mass+1.9*thrust*thrust))
                if a.energy==0 then
                    a.mass=a.mass-.037*dt
                    if a.mass<.21 then a.wait=2.3 end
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
                f.x=wrap(f.x+dt*8*sin(time*.7+f.id))
                f.y=wrap(f.y+dt*6*cos(time*.5+f.id))
                for _,a in ipairs(cells) do
                    if a.wait<=0 then
                        local x,y=wrap(a.x-f.x),wrap(a.y-f.y)
                        local d=x*x+y*y
                        if d<8100*a.mass then
                            if d<1156*a.mass then
                                f.wait=4+rand()*4
                                eat(a,.048,9)
                                break
                            end
                            f.x,f.y=f.x+x*dt*2.5,f.y+y*dt*2.5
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
                    if d<r then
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
