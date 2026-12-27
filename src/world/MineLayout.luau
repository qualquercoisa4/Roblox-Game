-- Coordinates in chunks except for the continuous track profile (studs).
local M={}
function M.plan(record,safe,biome)
 local routes=record.cavePlan.mines
 if routes then return routes,false end
 routes={}
 local b=record.layout.bounds
 local count=math.clamp(math.floor(record.width/4096)*3,3,12)
 local used={}
 local seed=record.seed%2147483647
 local function roll(n)
  seed=(seed*48271+1)%2147483647
  return seed%n
 end
 -- Prefer long inter-biome galleries. Retry shorter spans around legacy islands.
 for i=1,count do
  local best,score=nil,-1
  for _,length in ipairs({24,16,8,4}) do
   for attempt=1,96 do
    local z=b.minZ+1+roll(b.maxZ-b.minZ-1)
    local x=b.minX+1+roll(b.maxX-b.minX-length)
    local starter=record.cavePlan.starter
    if i==1 and starter and attempt<=48 then
     z=math.clamp(starter.cz+roll(7)-3,b.minZ+1,b.maxZ-1)
     x=math.clamp(starter.cx-4*roll(length/4),b.minX+1,b.maxX-length)
    end
    if used[z] then continue end
    local clear=true
    for j=x,x+length-1 do if not safe(j,z) then clear=false; break end end
    if not clear then continue end
    local kinds,n={},0
    for j=x,x+length-1,2 do
     local k=biome(j*64+32,z*64+32)
     if not kinds[k] then kinds[k]=true; n+=1 end
    end
    local value=n+(if i==1 and starter and attempt<=48 then 4 else 0)
    if value>score then best={x=x,z=z,n=length}; score=value end
    if n>=3 then break end
   end
   if best then break end
  end
  -- A fragmented old world may have only a few remaining legal strips.
  if not best then
   for z=b.minZ+1,b.maxZ-1 do
    if used[z] then continue end
    local run=0
    for x=b.minX+1,b.maxX-1 do
     run=if safe(x,z) then run+1 else 0
     if run==4 then best={x=x-3,z=z,n=4}; break end
    end
    if best then break end
   end
  end
  if not best then break end
  used[best.z]=true
  table.insert(routes,best)
 end
 record.cavePlan.mines=routes
 return routes,true
end
function M.station(r,j) return j%4==0 or j==r.n-1 end
local levels={-253,-253,-244,-253}
function M.y(r,x)
 local d=x-r.x*64
 local j=math.clamp(math.floor(d/64),0,r.n-1)
 local phase=math.min(1,(d-j*64)/64)
 if M.station(r,j) then phase=0 end
 return levels[j%4+1]+phase*(levels[(j+1)%4+1]-levels[j%4+1])
end
return M
