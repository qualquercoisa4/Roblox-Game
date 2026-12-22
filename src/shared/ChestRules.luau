-- Pure chest transfers: 27 storage spaces, exact slot swaps, merging, splitting and quick move.
local C={}
function C.copy(slots)
 local out=table.create(27,false)
 if type(slots)~="table" then return out end
 for i=1,27 do local s=slots[i]; if type(s)=="table" and type(s.id)=="string" and type(s.n)=="number" then out[i]={id=s.id,n=s.n} end end
 return out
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
 local s=origin[from]; if not s or not items.Definitions[s.id] then return false end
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
  remaining-=n; s.n-=n
 end
 if to then move(to) else
  for _,empty in ipairs({false,true}) do for i=1,limitTo do if remaining>0 and (not dest[i])==empty then move(i) end end end
 end
 if s.n==0 then origin[from]=false end
 if initial==remaining then return false end
 bag.revision+=1; return true
end
function C.contents(e,p)
 if not e.rewards then return e.slots end
 local slots=table.create(27,false)
 local id=e.rewards[tostring(p.UserId)]
 if id then slots[1]={id=id,n=1} end
 return slots
end
function C.claim(items,bag,e,p,options)
 if type(options)~="table" or options.deposit or options.internal or (options.to and bag.slots[options.to]) then return false end
 if not C.transfer(items,bag,C.contents(e,p),options) then return false end
 e.rewards[tostring(p.UserId)]=nil
 return true
end
return C
