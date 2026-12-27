-- Pure, persistent Forest King reward policy. IDs are stable across reloading.
local R={}
R.Revision=1
local function valid(catalog,id)
 local d=type(id)=="string" and catalog.Definitions[id]
 if not d or d.kind~="weapon" then return false end
 for _,weapon in pairs(catalog.RewardWeapons) do if weapon==id then return true end end
 return false
end
function R.weapon(catalog,id)
 return if valid(catalog,id) then id else "ancestral_sword"
end
function R.personal(catalog,contributors,personalDamage,groupDamage)
 local out={}
 for uid,damage in pairs(contributors or {}) do
  if type(uid)=="string" and tonumber(uid) and tonumber(uid)>0 and type(damage)=="number" and damage>0 then
   local ledger=(personalDamage or {})[uid]
   -- Old in-progress encounters have only a group class ledger.
   out[uid]=R.weapon(catalog,catalog.rewardWeapon(ledger or groupDamage))
  end
 end
 return out
end
function R.migrate(catalog,rec)
 local changed=false
 local weapon=R.weapon(catalog,rec.weapon)
 if rec.weapon~=weapon then rec.weapon=weapon; changed=true end
 if rec.rewardRevision==nil then
  rec.rewardRevision=R.Revision
  if rec.felled then rec.restorePending=true end
  changed=true
 end
 return changed
end
function R.restore(rec,safe,born,p)
 if not rec.restorePending or not rec.felled or not safe then return false end
 rec.felled=nil; rec.restorePending=nil; rec.born=born; rec.p=p or rec.p
 -- Keep the historical fruit state: no extra accessory unlock for a prior harvest.
 return true
end
function R.plan(catalog,rec,ripe)
 local rows={{key="wood",item="ancestral_wood",n=24}}
 local users={}
 for uid in pairs(rec.rewards or {}) do
  if type(uid)=="string" and tonumber(uid) and tonumber(uid)>0 then table.insert(users,uid) end
 end
 table.sort(users,function(a,b) return tonumber(a)<tonumber(b) end)
 if #users==0 then
  table.insert(rows,{key="heart",item="forest_heart",n=1})
  table.insert(rows,{key="weapon",item=R.weapon(catalog,rec.weapon),n=1})
 else
  for _,uid in ipairs(users) do
   table.insert(rows,{key="heart_"..uid,item="forest_heart",n=1,owner=tonumber(uid)})
   -- Felling before ripening must not destroy an offline contributor's share.
   if not rec.fruitTaken and not (rec.fruitClaims or {})[uid] then
    table.insert(rows,{key="fruit_"..uid,item="sacred_fruit",n=1,owner=tonumber(uid)})
   end
   table.insert(rows,{key="weapon_"..uid,item=R.weapon(catalog,rec.rewards[uid]),n=1,owner=tonumber(uid)})
  end
 end
 if ripe and #users==0 then table.insert(rows,{key="fruit",item="sacred_fruit",n=1}) end
 return rows
end
function R.siteFree(p,buildings,benches,plants)
 local function near(q,r)
  return type(q)=="table" and type(q[1])=="number" and type(q[2])=="number" and type(q[3])=="number"
   and q[2]>-184 and math.abs(q[2]-p[2])<26 and (q[1]-p[1])^2+(q[3]-p[3])^2<r*r
 end
 for _,group in ipairs({buildings or {},benches or {}}) do
  for _,v in pairs(group) do if type(v)=="table" and near(v.p,14) then return false end end
 end
 for _,bucket in pairs(plants or {}) do
  for _,v in pairs(bucket) do if type(v)=="table" and near(v.pos,9) then return false end end
 end
 return true
end
return R
