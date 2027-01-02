local career={thresholds={0,60,180,300},grades={"C","B","A","A+","S","S+"}}
function career.level(xp)
    for i=4,1,-1 do if xp>=career.thresholds[i] then return i end end
    return 1
end
function career.score(c,seconds,misses,wrong,replay)
    local rank
    if wrong>0 then rank=wrong==1 and misses<=2 and 2 or 1
    elseif misses==0 then rank=seconds<=c.par and 6 or 5
    elseif misses==1 then rank=4
    elseif misses<=3 then rank=3
    elseif misses<=5 then rank=2 else rank=1 end
    local scale=(1+.25*(c.level-1))*(replay and .35 or 1)
    return rank,math.floor(({60,68,76,84,92,100})[rank]*scale),math.floor(({20,30,45,60,80,100})[rank]*scale)
end
return career
