-- Pure chest transfers: 27 storage spaces, exact slot swaps, merging, splitting and quick move.
local C={}
function C.copy(slots)
 local out=table.create(27,false)
 if type(slots)~="table" then return out end
 for i=1,27 do local s=slots[i]; if type(s)=="table" and type(s.id)=="string" and type(s.n)=="number" then out[i]={id=s.id,n=s.n,favorite=s.favorite==true or nil} end end
 return out
end
-- Only include the chest slots touched by this gesture. The bag already
-- has a revision check, but another player can change the chest independently.
function C.request(slots,from,to,mode,half)
 local opt={from=from,to=to,deposit=mode=="deposit",internal=mode=="internal",half=half}
 if not opt.deposit then opt.seenFrom=if slots[from] then table.clone(slots[from]) else false end
 if to and (opt.deposit or opt.internal) then opt.seenTo=if slots[to] then table.clone(slots[to]) else false end
 return opt
end
local function matches(slot,seen)
 if seen==nil then return true end
 if not slot then return seen==false end
 return type(seen)=="table" and seen.id==slot.id and seen.n==slot.n
end
function C.transfer(items,bag,chest,opt)
 if type(opt)~="table" then return false end
 local from,to=opt.from,opt.to
 local deposit=opt.deposit==true
 local internal=opt.internal==true
 local origin=if internal then chest elseif deposit then bag.slots else chest
 local dest=if internal then chest elseif deposit then chest else bag.slots
 local limitFrom=if internal then 27 elseif deposit then #bag.slots else 27
 local limitTo=if internal then 27 elseif deposit then 27 else #bag.slots
 local function valid(i,n) return type(i)=="number" and i%1==0 and i>=1 and i<=n end
 if not valid(from,limitFrom) or (to~=nil and not valid(to,limitTo)) or (internal and (not to or from==to)) then return false end
 if not matches(origin[from],opt.seenFrom) or (to and not matches(dest[to],opt.seenTo)) then return false end
 local s=origin[from]; if not s or s.temporary or (to and dest[to] and dest[to].temporary) or not items.Definitions[s.id] then return false end
 local remaining=if opt.half==true then math.floor(s.n/2) else s.n
 local initial=remaining; if remaining<=0 then return false end
 if to and dest[to] and dest[to].id~=s.id then
  if remaining~=s.n then return false end
  origin[from],dest[to]=dest[to],s
  bag.revision+=1; return true
 end
 local function move(i)
  local d=dest[i]; if d and d.id~=s.id then return end
  local n=math.min(remaining,items.Definitions[s.id].max-(d and d.n or 0)); if n<=0 then return end
  if d then d.n+=n else dest[i]={id=s.id,n=n} end
  if not deposit and not internal and s.favorite then dest[i].favorite=true end
  remaining-=n; s.n-=n
 end
 if to then move(to) else
  for _,empty in ipairs({false,true}) do for i=1,limitTo do if remaining>0 and (not dest[i])==empty then move(i) end end end
 end
 if s.n==0 then origin[from]=false end
 if initial==remaining then return false end
 bag.revision+=1; return true
end
function C.sort(items,slots,first)
 local counts,ids={},{}
 for i=first,#slots do
  local s=slots[i]
  if s and not s.temporary and not s.favorite then
   if not counts[s.id] then table.insert(ids,s.id); counts[s.id]=0 end
   counts[s.id]+=s.n; slots[i]=false
  end
 end
 table.sort(ids,function(a,b)
  local x,y=items.Definitions[a],items.Definitions[b]
  if x.kind~=y.kind then return x.kind<y.kind end
  if x.name==y.name then return a<b end
  return x.name<y.name
 end)
 local i=first
 for _,id in ipairs(ids) do
  while counts[id]>0 do
   while slots[i] do i+=1 end
   local n=math.min(counts[id],items.Definitions[id].max)
   slots[i]={id=id,n=n}; counts[id]-=n; i+=1
  end
 end
end

function C.depositMatching(items,bag,slots)
 local present={}
 for _,s in ipairs(slots) do if s then present[s.id]=true end end
 local changed=false
 for i,s in ipairs(bag.slots) do
  if s and not s.temporary and not s.favorite and present[s.id] and C.transfer(items,bag,slots,{from=i,deposit=true}) then changed=true end
 end
 return changed
end

function C.withdraw(slots,needed)
 local changed=false
 for i,s in ipairs(slots) do
  if s and (needed[s.id] or 0)>0 then
   local n=math.min(needed[s.id],s.n)
   s.n-=n; needed[s.id]-=n; changed=true
   if s.n==0 then slots[i]=false end
  end
 end
 return changed
end
function C.contents(e,p)
 if not e.rewards then return e.slots end
 local slots=table.create(27,false)
 local value=e.rewards[tostring(p.UserId)]
 -- Old saves contain an unclaimed relic ID. After a swap only this player's
 -- displaced stack stays here until it is retrieved.
 if type(value)=="string" then slots[1]={id=value,n=1}
 elseif type(value)=="table" then slots[1]=table.clone(value) end
 return slots
end
function C.claim(items,bag,e,p,options)
 if type(options)~="table" or options.internal then return false end
 local uid=tostring(p.UserId)
 local value=e.rewards[uid]
 if not value then return false end
 local slots=C.contents(e,p)
 local deposit=options.deposit==true
 if deposit then
  -- A targeted reverse drag must actually exchange the prize, never
  -- accept a quick deposit into one of the other 26 invisible slots.
  if options.to~=1 or options.half then return false end
  local incoming=bag.slots[options.from]
  if not incoming or incoming.id==slots[1].id then return false end
 elseif options.from~=1 then return false end
 if not C.transfer(items,bag,slots,options) then return false end
 e.rewards[uid]=slots[1] or nil
 return true,type(value)=="string"
end
function C.natural(e)
 return e.kind=="chest" and (e.generated or e.camp or e.mine or e.ruin or e.variant or e.rewards)~=nil
end
function C.depleted(e)
 if not C.natural(e) then return false end
 if e.rewards then return next(e.rewards)==nil end
 if not e.slots then return false end
 for _,slot in pairs(e.slots) do if slot then return false end end
 return true
end
function C.cuts(variant,id,d)
 if not d or d.kind~="tool" then return false end
 if variant=="rooted" then return id:match("_axe$")~=nil and (d.power or 0)>=3 end
 return variant=="petrified" and id:match("_pickaxe$")~=nil
end
return C
