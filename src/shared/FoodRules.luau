local F={Cook=5,Burn=8}
function F.replace(items,inv,index,source,result)
 if not items.validIndex(index) then return nil end
 local slot=inv.slots[index]; if not slot or slot.id~=source then return nil end
 local dest=if slot.n==1 then index else nil
 if not dest then
  for i,s in ipairs(inv.slots) do if s and s.id==result and s.n<items.Definitions[result].max then dest=i; break end end
  if not dest then for i=1,items.Slots do if not inv.slots[i] then dest=i; break end end end
 end
 if not dest then return nil end
 slot.n-=1; if slot.n==0 then inv.slots[index]=false end
 local d=inv.slots[dest]; if d then d.n+=1 else inv.slots[dest]={id=result,n=1} end
 inv.revision+=1; return dest,inv.slots[dest]
end
function F.share(damage,count) return if count>0 then damage/count else 0 end
return F
