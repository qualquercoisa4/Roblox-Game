-- Limit overlapping artificial illumination locally. Do not change saved placement or spawn rules.
local Collection=game:GetService("CollectionService")
local TAG="WildsManagedLight"
local CELL=12
local BUDGET=1.35
local player=game:GetService("Players").LocalPlayer
local dimmed={}
local tracked={}
local function track(light)
 if light:IsA("PointLight") then tracked[light]=true end
end
for _,light in ipairs(Collection:GetTagged(TAG)) do track(light) end
Collection:GetInstanceAddedSignal(TAG):Connect(track)
Collection:GetInstanceRemovedSignal(TAG):Connect(function(light)
 if dimmed[light] then light.Brightness=dimmed[light]; dimmed[light]=nil end
 tracked[light]=nil
end)
local function key(x,y,z) return x..":"..y..":"..z end
local function position(light)
 local p=light.Parent
 if p and p:IsA("BasePart") then return p.Position end
 if p and p:IsA("Attachment") then return p.WorldPosition end
end
local function update()
 local camera=workspace.CurrentCamera
 if not camera then return end
 local at=camera.CFrame.Position
 local grid,entries={},{}
 local radius=if player:GetAttribute("WildsLowBudget") then 112 else 164
 for light in pairs(tracked) do
  if not light:IsDescendantOf(workspace) or not light.Enabled then continue end
  local p=position(light)
  local base=light:GetAttribute("WildsBaseBrightness")
  if not p or type(base)~="number" then continue end
  local distance=(p-at).Magnitude
  if distance>radius+(if dimmed[light] then -10 else 10) then
   if not dimmed[light] then dimmed[light]=base; light.Brightness=0 end
   continue
  elseif dimmed[light] then
   dimmed[light]=nil; light.Brightness=base
  end
  if distance>100 then continue end
  local x,y,z=math.floor(p.X/CELL),math.floor(p.Y/CELL),math.floor(p.Z/CELL)
  local k=key(x,y,z); local cell=grid[k]
  if not cell then cell={sum=0,weighted=Vector3.zero}; grid[k]=cell end
  cell.sum+=base; cell.weighted+=p*base
  table.insert(entries,{light=light,p=p,base=base,x=x,y=y,z=z,k=k})
 end
 -- Aggregate by spatial cell, keeping the cost bounded even in a room with hundreds of torches.
 for _,e in ipairs(entries) do
  local total=0
  for dx=-3,3 do for dy=-3,3 do for dz=-3,3 do
   local cell=grid[key(e.x+dx,e.y+dy,e.z+dz)]
   if cell then
    local distance=(cell.weighted/cell.sum-e.p).Magnitude
    local weight=math.clamp((42-distance)/30,0,1)
    if dx==0 and dy==0 and dz==0 then weight=1 end
    total+=cell.sum*weight
   end
  end end end
  local target=e.base*math.min(1,BUDGET/math.max(e.base,total))
  -- Small transitions avoid flicker when a nearby source is placed or streamed.
  local old=e.light.Brightness
  if math.abs(old-target)>.015 then
   e.light.Brightness=if target<old then target else math.min(target,old+.15)
  end
 end
end
while true do update(); task.wait(.35) end
