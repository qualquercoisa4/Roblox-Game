local E=dofile('src/shared/Economy.lua')
local s=E.new()
assert(not E.rebirth(s) and E.buy(s,1)==0 and E.rate(s)==0)
for i=1,8 do E.tap(s) end
assert(E.buy(s,1)==1 and s.bank==0 and s.total==8)
local stage=1
for t=1,3600 do
    for i=1,5 do E.tap(s) end
    E.credit(s,E.rate(s))
    if E.stage(s)~=stage then stage=E.stage(s) print(t,stage,s.total) end
    if s.total>=E.limit then print("rebirth",t) break end
    if t%3==0 then
        for i=3,1,-1 do E.buy(s,i,true) end
    end
end
assert(E.offline(s,9000)==E.rate(s)*1800)
assert(E.rebirth(s) and E.power(s)==2 and s.total==0 and s.auto==0)
