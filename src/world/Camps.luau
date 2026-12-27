-- Additive, persistent expedition sites; never migrate existing terrain or player edits.
local Achievements=require(script.Parent:WaitForChild("Achievements"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local History=require(script.Parent:WaitForChild("GenerationHistory"))
local Buildings=require(script.Parent:WaitForChild("Buildings"))
local Creatures=require(script.Parent:WaitForChild("Creatures"))
local M={}
local sites,folder,dirty
local live={}
local lastTick=0
local V=Vector3.new
local function makeLoot(rng,first)
 local slots=table.create(27,false)
 slots[1]={id="treasure_map",n=1}; slots[2]={id="recipe_book",n=1}
 slots[3]={id="patches",n=if first then 6 else rng:NextInteger(3,6)}
 local pool={{"wood",8,16},{"stone",6,12},{"red_berry",3,6},{"torch",2,4},{"hare_cooked",1,3},{"fur",1,3},{"leather",1,3},{"coal",1,3}}
 for i=4,7 do local item=table.remove(pool,rng:NextInteger(1,#pool)); slots[i]={id=item[1],n=rng:NextInteger(item[2],item[3])} end
 if rng:NextNumber()<.18 then slots[8]={id=({"trail_boots","excavation_gloves","old_cloak"})[rng:NextInteger(1,3)],n=1} end
 return slots
end
function M.init(record,onDirty)
 dirty=onDirty; folder=Instance.new("Folder"); folder.Name="WildsCamps"; folder.Parent=workspace
 local layout=record.layout
 if layout.camps and layout.camps.version==1 then sites=layout.camps.sites or {}; return false end
 History.refresh(record); sites={}; layout.camps={version=1,sites=sites}
 local bounds=layout.bounds
 local rng=Random.new((record.seed+971321)%2147483647)
 local target=({Small=2,Medium=3,Large=5,Colossal=7})[record.size] or 2
 local candidates={}
 for cx=math.max(bounds.minX,-22),math.min(bounds.maxX,22) do for cz=math.max(bounds.minZ,-22),math.min(bounds.maxZ,22) do
  local radius=math.max(math.abs(cx),math.abs(cz))
  if radius>=2 and not Layout.seen(layout,cx,cz) and not Layout.seen(layout.generationHistory.layers.surface,cx,cz) and not (record.cavePlan.sites or {})[cx..":"..cz] then
   candidates[#candidates+1]={cx=cx,cz=cz,score=radius+rng:NextNumber()}
  end
 end end
 table.sort(candidates,function(a,b) return a.score<b.score end)
 for i,c in ipairs(candidates) do
  if #sites>=target then break end
  local cx,cz=c.cx,c.cz
  local far=true
  for _,s in ipairs(sites) do if (cx-s.cx)^2+(cz-s.cz)^2<25 then far=false; break end end
  local x,z=cx*64+43,cz*64+42
  if far and Chunk.biome(x,z)=="forest" then
   local lo,hi=math.huge,-math.huge; local valid=true
   for _,dx in ipairs({-14,-7,0,7,14}) do for _,dz in ipairs({-9,0,9}) do
    local biome,y,wet=Chunk.paintSample(x+dx,z+dz)
    if wet or biome~="forest" then valid=false end
    lo=math.min(lo,y); hi=math.max(hi,y)
   end end
   if valid and hi-lo<=2.8 then
    local id="camp:"..cx..":"..cz
    local s={id=id,cx=cx,cz=cz,x=x,z=z,y=hi+.15,variant=rng:NextInteger(1,3),triggered=false}
    local chest={kind="chest",p={x,s.y+.25,z-3.5},angle=math.pi,layer="surface",mount="floor",camp=id,slots=makeLoot(rng,#sites==0)}
    if rng:Clone():NextNumber()<.35 then chest.slots[9]={id="heart_necklace",n=1} end
    if Buildings.addGenerated(id..":chest",chest) then sites[#sites+1]=s; History.note(layout,"surface",cx,cz,0) end
   end
  end
  if i%128==0 then task.wait() end
 end
 return true
end
function M.sites() return sites or {} end
local function art(s)
 local m=Instance.new("Model"); m.Name=s.id; m.ModelStreamingMode=Enum.ModelStreamingMode.Atomic
 m:SetAttribute("CampCenter",V(s.x,s.y,s.z))
 local origin=CFrame.new(s.x,s.y,s.z)
 local cloth=({Color3.fromRGB(169,139,101),Color3.fromRGB(162,140,107),Color3.fromRGB(171,129,91)})[s.variant or 1]
 local dark=Color3.fromRGB(84,72,54); local wood=Color3.fromRGB(91,66,43); local stone=Color3.fromRGB(105,107,98)
 local function part(name,size,cf,color,mat,solid)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=origin*cf; p.Color=color; p.Material=mat; p.Anchored=true; p.CanCollide=solid==true; p.CanTouch=false; p.CanQuery=solid==true; p.CastShadow=solid==true; p.Parent=m
  return p
 end
 local function line(name,a,b,width,color,mat,solid)
  local d=b-a; return part(name,V(width,width,d.Magnitude),CFrame.lookAt((a+b)*.5,b),color,mat,solid)
 end
 local floor=part("OldFloor",V(13,.35,13),CFrame.new(0,.02,0),dark,Enum.Material.WoodPlanks,true); m.PrimaryPart=floor
 for _,side in ipairs({-1,1}) do
  local a,b=V(side*6.5,.20,0),V(0,8.4,0); local v=b-a
  local cf=CFrame.fromMatrix((a+b)*.5,v.Unit,Vector3.zAxis:Cross(v.Unit),Vector3.zAxis)
  part("WeatheredCanvas",V(v.Magnitude,.20,13.5),cf,cloth,Enum.Material.Fabric,true)
  line("Rope",V(side*6.55,.15,-6.7),V(0,8.4,-6.7),.15,wood,Enum.Material.Wood,false)
  line("Rope",V(side*6.55,.15,6.7),V(0,8.4,6.7),.15,wood,Enum.Material.Wood,false)
  for j=1,3 do local x=side*(2+j*.88); local y=8.4*(1-math.abs(x)/6.5)
   part("MendedCanvas",V(.65,.13,1.1),CFrame.new(x,y+.11,-2+j*1.6)*CFrame.Angles(0,0,-side*math.atan2(8.4,6.5)),dark,Enum.Material.Fabric,false)
  end
 end
 line("RidgePole",V(0,8.25,-6.7),V(0,8.25,6.7),.32,wood,Enum.Material.Wood,false)
 for i=0,9 do
  local y=.43+i*.83; local half=6.5*(1-y/8.4)
  if half>.15 then
   part("RearCanvas",V(half*2,.86,.17),CFrame.new(0,y,-6.48),cloth,Enum.Material.Fabric,true)
   if y>6.1 then part("FrontValance",V(half*2,.86,.16),CFrame.new(0,y,6.48),dark,Enum.Material.Fabric,true)
   elseif half>2.7 then for _,side in ipairs({-1,1}) do part("FrontFlap",V(half-2.7,.86,.16),CFrame.new(side*(half+2.7)*.5,y,6.48),cloth,Enum.Material.Fabric,true) end end
  end
 end
 for i=0,7 do
  local y=.43+i*.79
  local width=math.min(5.45,13*(1-y/8.4))
  local curtain=part("DarkCurtain",V(width,.82,.07),CFrame.new(0,y,6.50),Color3.fromRGB(15,14,13),Enum.Material.SmoothPlastic,false)
  curtain:SetAttribute("CampCurtain",true)
 end
 for _,side in ipairs({-1,1}) do
  local center=V(side*4.1,3.65,6.65); local ring={}
  for i=0,6 do local a=i*math.pi/12+math.pi*.5; ring[#ring+1]=center+V(side*math.cos(a)*1.65,math.sin(a)*1.65,0) end
  for _,b in ipairs(ring) do line("Web",center,b,.025,Color3.fromRGB(200,198,178),Enum.Material.SmoothPlastic,false) end
  for j=1,3 do for i=1,#ring-1 do line("Web",center:Lerp(ring[i],j/3),center:Lerp(ring[i+1],j/3),.025,Color3.fromRGB(200,198,178),Enum.Material.SmoothPlastic,false) end end
 end
 local fire=V(10.4,0,1.5)
 for i=0,8 do local a=i*math.pi*2/9; local p=fire+V(math.cos(a)*2.1,.26,math.sin(a)*2.1)
  part("FireStone",V(1.05,.62,.85),CFrame.new(p)*CFrame.Angles(.12,a,0),stone,Enum.Material.Slate,true)
 end
 part("Ash",V(2.9,.08,2.9),CFrame.new(fire+V(0,.07,0)),Color3.fromRGB(50,49,45),Enum.Material.Slate,false)
 for _,a in ipairs({.7,-.7}) do part("CharredLog",V(.55,.52,2.8),CFrame.new(fire+V(0,.31,0))*CFrame.Angles(0,a,0),Color3.fromRGB(43,34,26),Enum.Material.Wood,false) end
 -- A weathered signal mast rises above ordinary foliage. The tiny amber lamp
 -- is a visible emissive landmark even by day; its actual light stays weak.
 local top=if s.mining then 10 else 34
 local mast=V(-10,0,4)
 line("SignalMast",mast,mast+V(0,top,0),.36,wood,Enum.Material.Wood,true)
 line("MastBrace",mast+V(-1.8,.15,0),mast+V(0,3.3,0),.25,wood,Enum.Material.Wood,false)
 line("LampArm",mast+V(0,top-.2,0),mast+V(1.5,top-.2,0),.24,wood,Enum.Material.Wood,false)
 line("LampHook",mast+V(1.5,top-.2,0),mast+V(1.5,top-1,0),.12,wood,Enum.Material.Metal,false)
 local lampAt=mast+V(1.5,top-1.45,0)
 local amber=Color3.fromRGB(255,190,89)
 local lamp=part("CampSignalLantern",V(.68,.85,.68),CFrame.new(lampAt),amber,Enum.Material.Neon,false)
 for _,dy in ipairs({-.48,.48}) do part("LampCap",V(.9,.15,.9),CFrame.new(lampAt+V(0,dy,0)),dark,Enum.Material.Metal,false) end
 local glow=Instance.new("PointLight"); glow.Color=amber; glow.Brightness=.55; glow.Range=13; glow.Shadows=false; glow.Parent=lamp
 local flag=part("WeatheredFlag",V(2.5,1.55,.09),CFrame.new(mast+V(1.28,top-4.2,0)),Color3.fromRGB(181,124,69),Enum.Material.Fabric,false)
 -- A small world-occluded glow helps readability at distance without text or a HUD waypoint.
 local halo=Instance.new("BillboardGui"); halo.Name="SignalGlow"; halo.Adornee=lamp; halo.Size=UDim2.fromOffset(16,16); halo.MaxDistance=320; halo.AlwaysOnTop=false; halo.LightInfluence=0; halo.Parent=lamp
 local dot=Instance.new("Frame"); dot.Size=UDim2.fromScale(1,1); dot.BackgroundColor3=amber; dot.BackgroundTransparency=.72; dot.BorderSizePixel=0; dot.Parent=halo
 local round=Instance.new("UICorner"); round.CornerRadius=UDim.new(1,0); round.Parent=dot
 local core=Instance.new("Frame"); core.AnchorPoint=Vector2.new(.5,.5); core.Position=UDim2.fromScale(.5,.5); core.Size=UDim2.fromScale(.42,.42); core.BackgroundColor3=Color3.fromRGB(255,220,142); core.BorderSizePixel=0; core.Parent=dot
 local r=Instance.new("UICorner"); r.CornerRadius=UDim.new(1,0); r.Parent=core
 if s.mining then
  line("PickHandle",V(-8,.1,-1),V(-6,4,-1),.23,wood,Enum.Material.Wood,false)
  line("PickHead",V(-7.45,4.45,-1),V(-4.88,3.19,-1),.39,stone,Enum.Material.Metal,false)
  for i=1,5 do part("Ore",V(1.1,.95,1.25),CFrame.new(-8+i*.52,.32,-2+i%2)*CFrame.Angles(.3,i,.6),stone,Enum.Material.Slate,false) end
 end
 m.Parent=folder
 return m
end
M.mining=art
function M.tick(players)
 local now=os.clock(); if now-lastTick<.25 or not folder then return end; lastTick=now
 require(script.Parent.Frontier).tick(players)
 for _,s in ipairs(sites) do
  local near,trigger=false,false; local at=V(s.x,s.y,s.z)
  for p in pairs(players) do
   local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
   if root and p:GetAttribute("WildsSpawnReady") and p:GetAttribute("WildsLayer")=="surface" and not p:GetAttribute("WildsTransition") then
    local d=(root.Position-at).Magnitude
    if d<320 then near=true end
    if d<25 then Achievements.record(p,"camp_visit"); trigger=true end
   end
  end
  if near and Chunk.has(s.cx,s.cz) then
   if not live[s.id] then live[s.id]=art(s) end
   if trigger and not s.triggered then if Creatures.campSlime(at+V(0,0,3.2)) then s.triggered=true; dirty() end end
  elseif live[s.id] then live[s.id]:Destroy(); live[s.id]=nil end
 end
end
return M
