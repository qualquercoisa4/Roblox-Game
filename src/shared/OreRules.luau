local Ore={}
Ore.Defs={fossil={hp=5,tier=1,min=1,max=2},manekita={hp=7,tier=2,min=2,max=2},ruby={hp=15,tier=3,min=2,max=4},abissalite={hp=12,tier=3,min=2,max=4},deep_gate={hp=24,tier=3,min=0,max=0},stone={hp=5,tier=1,min=1,max=3},coal={hp=7,tier=1,min=3,max=6},iron_ore={hp=10,tier=2,min=3,max=6}}
-- Opt-in for a future cave generation revision; never changes legacy rolls.
function Ore.manekitaKind(kind,roll) return if kind=="stone" and roll<14 then "manekita" else kind end
function Ore.kind(roll) return if roll<15 then "iron_ore" elseif roll<40 then "coal" else "stone" end
function Ore.has(state,cx,cz,i)
 local t=state[cx..":"..cz]
 if not t then return false end
 local j=math.floor(i/25)+1
 return bit32.band(t[j] or 0,bit32.lshift(1,i%25))~=0
end
function Ore.mark(state,cx,cz,i)
 if Ore.has(state,cx,cz,i) then return false end
 local k=cx..":"..cz
 local t=state[k] or {0,0}; state[k]=t
 local j=math.floor(i/25)+1
 for n=#t+1,j do t[n]=0 end
 t[j]=bit32.bor(t[j],bit32.lshift(1,i%25))
 return true
end
return Ore

