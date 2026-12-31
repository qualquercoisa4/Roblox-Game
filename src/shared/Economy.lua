-- Pure rules shared by the server and the shop preview.
local E={}
E.threshold={0,40,520,6500,85000,1250000,18000000,100000000}
E.limit=E.threshold[#E.threshold]
local keys={"bite","auto","yieldLevel"}
local costs={8,35,330}
local growth={1.65,1.76,2.7}
function E.new()
    return {bank=0,total=0,bite=0,auto=0,yieldLevel=0,rebirth=0,streak=0}
end
function E.stage(s)
    local i=1
    while i<7 and s.total>=E.threshold[i+1] do i=i+1 end
    return i
end
function E.level(s,i) return s[keys[i]] end
function E.cost(s,i)
    return math.floor(costs[i]*growth[i]^E.level(s,i)+.5)
end
function E.mult(s)
    return (1+s.rebirth)*1.24^s.yieldLevel*1.35^(E.stage(s)-1)
end
function E.power(s)
    return math.floor(E.mult(s)*(1.32^s.bite+s.bite)+.5)
end
function E.rate(s)
    if s.auto==0 then return 0 end
    return math.floor(3*E.mult(s)*1.37^(s.auto-1)+.5)
end
function E.credit(s,n)
    n=math.max(0,math.floor(n))
    s.bank=math.min(1e14,s.bank+n)
    s.total=math.min(1e14,s.total+n)
end
function E.tap(s)
    s.streak=(s.streak+1)%15
    local amount=E.power(s)*(s.streak==0 and 5 or 1)
    E.credit(s,amount)
    return amount
end
function E.buy(s,i,bulk)
    if not keys[i] then return 0 end
    local n=0
    repeat
        local cost=E.cost(s,i)
        if E.level(s,i)>=45 or s.bank<cost then break end
        s.bank=s.bank-cost
        s[keys[i]]=s[keys[i]]+1
        n=n+1
    until not bulk
    return n
end
function E.rebirth(s)
    if s.total<E.limit then return false end
    local r=s.rebirth+1
    for k,v in pairs(E.new()) do s[k]=v end
    s.rebirth=r
    return true
end
function E.offline(s,seconds)
    local n=math.floor(E.rate(s)*math.max(0,math.min(7200,seconds))*.25)
    E.credit(s,n)
    return n
end
return E
