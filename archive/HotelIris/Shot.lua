local Shot={}
function Shot.ease(a,b,t)
    local v=math.max(0,math.min(1,(t-a)/(b-a)))
    return v*v*(3-2*v)
end
function Shot.sample(t,aspect)
    local pose=Shot.ease(.08,1.93,t)
    local orbit=Shot.ease(.25,2.95,t)
    local dive=Shot.ease(1.57,3.85,t)
    local portrait=Shot.ease(1.36,1.04,aspect)
    local angle=.17+orbit*1.40
    local distance=8.55+portrait*1.1
    local x=(1-dive)*math.cos(angle)*distance+3.3*math.sin(dive*math.pi)
    local z=(1-dive)*math.sin(angle)*distance-.78*dive
    local y=3.64+portrait*.93*dive+orbit*1.4+dive*2.59+math.sin(dive*math.pi)*2.4
    local targetY=(2.99+portrait*1.12)*(1-dive)+3.08*dive
    local targetZ=(1-portrait)*1.38*(1-orbit)-4.48*dive
    local fov=(44+portrait*9)*(1-dive)+dive*math.min(99,math.max(46,math.deg(2*math.atan(.55/aspect))))
    return x,y,z,targetY,targetZ,fov,pose
end
return Shot

