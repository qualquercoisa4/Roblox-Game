local F={Cook=5,Burn=8,Eat=1.65,MaxHunger=20}
-- BPG7 0.9.9.35 normal survival.
function F.eatTime(def) return def and def.eatTime or F.Eat end
function F.normalize(value) return if type(value)=="number" and value==value then math.clamp(value,0,F.MaxHunger) else F.MaxHunger end
function F.drain(dt,moving,sprinting,swimming)
 return .4*dt*(1/72+(if moving then 1/145 else 0)+(if sprinting then 1/24 else 0)+(if swimming then 1/28 else 0))
end
function F.attackFactor(h) return if h<=0 then .55 elseif h<5 then .65 else 1 end
function F.moveFactor(h) return if h<=0 then .65 else 1 end
function F.canSprint(h) return h>=5 end
function F.starvationDamage(hp,maxHp) return math.min(1,math.max(0,hp-math.ceil(maxHp*.25))) end
function F.replace(items,inv,index,source,result)
 if not items.validIndex(index,inv) then return nil end
 local slot=inv.slots[index]; if not slot or slot.id~=source then return nil end
 local dest=if slot.n==1 then index else nil
 if not dest then
  for i,s in ipairs(inv.slots) do if s and s.id==result and s.n<items.Definitions[result].max then dest=i; break end end
  if not dest then for i=1,#inv.slots do if not inv.slots[i] then dest=i; break end end end
 end
 if not dest then return nil end
 slot.n-=1; if slot.n==0 then inv.slots[index]=false end
 local d=inv.slots[dest]; if d then d.n+=1 else inv.slots[dest]={id=result,n=1} end
 inv.revision+=1; return dest,inv.slots[dest]
end
function F.share(damage,count) return if count>0 then damage/count else 0 end
return F
