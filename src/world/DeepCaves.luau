local RS=game:GetService("ReplicatedStorage")
local D=require(RS:WaitForChild("DeepLayout"))
local Mixed=require(script.Parent:WaitForChild("MixedCaveLayout"))
local Layout=require(script.Parent:WaitForChild("WorldLayout"))
local Collection=game:GetService("CollectionService")
local M={}
local terrain=workspace.Terrain
local model,plan,folder,normal,travel,dirty,record
local entries,liveGates,sites,openedShafts={}, {}, {}, {}
local terrainRay=RaycastParams.new(); terrainRay.FilterType=Enum.RaycastFilterType.Include; terrainRay.FilterDescendantsInstances={terrain}; terrainRay.IgnoreWater=true
local MIN,MAX=D.MinY,D.MaxY
local NY=(MAX-MIN)/4
local function key(x,z) return x..":"..z end
local function part(parent,name,size,cf,color,mat,collision,class)
 local p=Instance.new(class or "Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=mat
 p.Anchored=true; p.CanCollide=collision==true; p.CanQuery=collision==true; p.CanTouch=false; p.CastShadow=false; p.Parent=parent
 return p
end
function M.init(r,caves,fn,onDirty)
 record=r; normal=caves; travel=fn; dirty=onDirty; model=Mixed.deep(r.seed,r.layout)
 local changed=not r.cavePlan.deep
 local newDeep=changed
 r.cavePlan.deep=r.cavePlan.deep or {version=1,opened={},blocked={}}
 plan=r.cavePlan.deep; assert(plan.version==1,"Unsupported deep cave version")
 plan.opened=plan.opened or {}; plan.blocked=plan.blocked or {}; plan.mined=plan.mined or {}
 -- Existing player buildings/benches are never overwritten by a newly introduced gate.
 if changed then
  for _,group in ipairs({r.buildings or {},r.benches or {}}) do
   for _,e in pairs(group) do
    local p=e.p
    if type(p)=="table" and type(p[2])=="number" and p[2]<-184 and p[2]>-320 then
     local cx,cz=math.floor(p[1]/64),math.floor(p[3]/64)
     if model:gate(cx,cz) then plan.blocked[key(cx,cz)]=true end
    end
   end
  end
 end
 -- Supplemental persisted entrance near the starter cave, including pre-deep saves.
 -- Never replace an existing gate or place a new one in an occupied/altered chunk.
 plan.extra=plan.extra or {}
 if not next(plan.extra) then
  local occupied={}
  local function protect(p)
   if type(p)=="table" and type(p[2])=="number" and p[2]<-184 then
    local x,z=math.floor(p[1]/64),math.floor(p[3]/64)
    for dx=-1,1 do for dz=-1,1 do occupied[key(x+dx,z+dz)]=true end end
   end
  end
  protect(r.position)
  for _,member in pairs(r.members or {}) do protect(member.position) end
  for _,group in ipairs({r.buildings or {},r.benches or {},r.drops or {}}) do
   for _,e in pairs(group) do protect(e.p) end
  end
  if newDeep then
   for k in pairs(occupied) do local a,b=k:match("^(-?%d+):(-?%d+)$"); if a and model:gate(tonumber(a),tonumber(b)) then plan.blocked[k]=true end end
  end
  local knownDeep=r.layout.generationHistory.layers.deep
  local starter=r.cavePlan.starter or {cx=0,cz=0}
  local candidates={}
  for dz=-8,8 do for dx=-8,8 do
   local cx,cz=starter.cx+dx,starter.cz+dz; local k=key(cx,cz)
   if model:valid(cx,cz) and not occupied[k] and not plan.blocked[k] and not plan.opened[k]
    and not r.cavePlan.sites[k] and not (r.minedOres or {})[k] and not plan.mined[k] and not model:gate(cx,cz)
    and not Layout.seen(knownDeep,cx,cz) then
    table.insert(candidates,{cx=cx,cz=cz,d=dx*dx+dz*dz})
   end
  end end
  table.sort(candidates,function(a,b) if a.d~=b.d then return a.d<b.d end; if a.cx~=b.cx then return a.cx<b.cx end; return a.cz<b.cz end)
  for _,c in ipairs(candidates) do
   local k=key(c.cx,c.cz)
   local x,y,z=normal.safeCenter(c.cx,c.cz)
   local _,h=normal.height(x+6,z); local _,h2=normal.height(x-6,z)
   if math.max(h,h2)>=16 then
    for _,offset in ipairs({{32,32},{20,20},{44,20},{20,44},{44,44}}) do
     local dx,dz=c.cx*64+offset[1],c.cz*64+offset[2]; local floor,clearance=model:sample(dx,dz)
     local safe=clearance>=32
     for _,dir in ipairs({{8,0},{-8,0},{0,8},{0,-8}}) do local _,room=model:sample(dx+dir[1],dz+dir[2]); if room<20 then safe=false end end
     if safe then plan.extra[k]={x=dx,z=dz}; changed=true; break end
    end
   end
   if next(plan.extra) then break end
  end
 end
 folder=Instance.new("Folder"); folder.Name="DeepCaveChunks"; folder.Parent=workspace
 return changed
end
function M.valid(x,z) return model:valid(x,z) end
function M.height(x,z) return model:sample(x,z) end
function M.has(x,z) return entries[key(x,z)]~=nil end
function M.entries() return entries end
function M.safeCenter(cx,cz)
 local n=model:node(math.floor(cx/4),math.floor(cz/4))
 if n then local y,h=M.height(n.x,n.z); if h>=20 then return n.x,y,n.z end end
 for radius=0,8 do
  for dx=-radius,radius do for dz=-radius,radius do
   if math.max(math.abs(dx),math.abs(dz))~=radius or not model:valid(cx+dx,cz+dz) then continue end
   local x,z=(cx+dx)*64+32,(cz+dz)*64+32; local y,h=M.height(x,z)
   if h>=24 then return x,y,z end
  end end
 end
 n=model:node(0,0); local y=M.height(n.x,n.z); return n.x,y,n.z
end
function M.site(cx,cz)
 local k=key(cx,cz); if plan.blocked[k] then return nil end
 local n=plan.extra[key(cx,cz)] or model:gate(cx,cz); if not n then return nil end
 if sites[k] then return sites[k] end
 local x,y,z=normal.safeCenter(cx,cz)
 -- Off-centre from the existing surface ladder and within the ore-free hub.
 local sx,sz=x+6,z
 local sy,h=normal.height(sx,sz)
 if h<12 then sx,sz=x-6,z; sy,h=normal.height(sx,sz) end
 if h<12 then return nil end
 local g={cx=cx,cz=cz,x=sx,y=sy,z=sz,rx=x-4,rz=z+4,dx=n.x,dz=n.z}
 sites[k]=g; return g
end
function M.isOpen(cx,cz) return plan.opened[key(cx,cz)]==true end
local function gatePrompt(parent,g,deep)
 local x,z=if deep then g.dx else g.x,if deep then g.dz else g.z
 local y=if deep then M.height(x,z) else g.y
 local a=part(parent,"DeepPassage",Vector3.new(.3,.3,.3),CFrame.new(x,y+3,z),Color3.new(),Enum.Material.SmoothPlastic,false); a.Transparency=1
 local p=Instance.new("ProximityPrompt"); p.ActionText=if deep then "Voltar às cavernas" else "Descer às cavernas profundas"; p.ObjectText="Passagem profunda"
 p.KeyboardKeyCode=Enum.KeyCode.F; p.GamepadKeyCode=Enum.KeyCode.ButtonX; p.MaxActivationDistance=10; p.RequiresLineOfSight=false; p.HoldDuration=.2; p.Enabled=M.isOpen(g.cx,g.cz); p.Parent=a
 p.Triggered:Connect(function(who) if M.isOpen(g.cx,g.cz) then travel(who,g,deep,a.Position) end end)
 return p,a
end
local function rim(parent,x,y,z,mask)
 local dark=Color3.fromRGB(31,43,57)
 if mask then local disk=part(parent,"DeepShaft",Vector3.new(.18,7,7),CFrame.new(x,y+.15,z)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(5,12,22),Enum.Material.SmoothPlastic,false); disk.Shape=Enum.PartType.Cylinder end
 for i=0,7 do local a=i*math.pi/4; part(parent,"StoneRim",Vector3.new(2.8,.65,1.5),CFrame.new(x+math.cos(a)*3.7,y+.35,z+math.sin(a)*3.7)*CFrame.Angles(0,-a,0),dark:Lerp(Color3.fromRGB(74,86,99),i%3*.12),Enum.Material.Slate,false,"WedgePart") end
end
-- Actual terrain opening, not a decal over the floor. Keep the excavation within
-- the normal cave chunk and leave a solid floor well above its -320 boundary.
local function openShaft(g,parent,prompt,anchor)
 local k=key(g.cx,g.cz)
 local old=openedShafts[k]
 if old and old.anchor==anchor and anchor.Parent then return end
 local gx,gz=g.x,g.z
 local bottom=math.max(-308,math.floor((g.y-13)/4)*4)
 local top=math.ceil((g.y+7)/4)*4
 local minX,minZ=g.cx*64,g.cz*64
 for x=math.floor((gx-8)/4)*4,math.floor((gx+8)/4)*4,4 do
  for z=math.floor((gz-8)/4)*4,math.floor((gz+8)/4)*4,4 do
   if x>=minX and x<minX+64 and z>=minZ and z<minZ+64 and (x+2-gx)^2+(z+2-gz)^2<=5.9^2 then
    terrain:FillRegion(Region3.new(Vector3.new(x,bottom,z),Vector3.new(x+4,top,z+4)),4,Enum.Material.Air)
   end
  end
 end
 local m=Instance.new("Model"); m.Name="OpenDeepShaft"; m.Parent=parent
 rim(m,gx,g.y,gz,false)
 -- Visible rough dark walls, a recessed darkness mask, and a climbable ladder.
 local height=g.y-bottom
 local disk=part(m,"ShaftDepth",Vector3.new(.2,8.4,8.4),CFrame.new(gx,bottom+.4,gz)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(5,12,22),Enum.Material.SmoothPlastic,false); disk.Shape=Enum.PartType.Cylinder
 -- A safety landing supports the player while the separate deep layer streams.
 part(m,"ShaftLanding",Vector3.new(8.6,.6,8.6),CFrame.new(gx,bottom-.15,gz),Color3.fromRGB(22,30,44),Enum.Material.Slate,true)
 for i=0,11 do
  local a=i*math.pi/6; local pos=Vector3.new(gx+math.cos(a)*5.2,bottom+height*.5,gz+math.sin(a)*5.2)
  part(m,"ShaftWall",Vector3.new(2.9,height,.65),CFrame.lookAt(pos,Vector3.new(gx,pos.Y,gz)),Color3.fromRGB(27+i%3*5,35+i%3*5,48+i%3*5),Enum.Material.Slate,false)
 end
 local ladder=Instance.new("TrussPart"); ladder.Name="DeepLadder"; ladder.Size=Vector3.new(2,math.max(8,height+2),2)
 ladder.CFrame=CFrame.new(gx,bottom+(height+2)*.5,gz-3.5); ladder.Anchored=true; ladder.CanCollide=true; ladder.CanTouch=false; ladder.Material=Enum.Material.Wood; ladder.Color=Color3.fromRGB(108,78,51); ladder.Parent=m
 anchor.Position=Vector3.new(gx,g.y-2,gz); prompt.MaxActivationDistance=13
 openedShafts[k]={anchor=anchor,g=g,bottom=bottom}
end
function M.autoGate(at)
 local k=key(math.floor(at.X/64),math.floor(at.Z/64)); local e=openedShafts[k]
 if not e then return end
 if not e.anchor:IsDescendantOf(workspace) then openedShafts[k]=nil; return end
 local g=e.g
 if at.Y<g.y-2.7 and at.Y>e.bottom-3 and (at.X-g.x)^2+(at.Z-g.z)^2<4.7^2 then return g,e.anchor.Position end
end
local function gateCrystals(m,cf)
 -- Small angular embedded mineral shards, rather than smooth spheres.
 local palette={Color3.fromRGB(81,191,255),Color3.fromRGB(139,102,255),Color3.fromRGB(63,232,206)}
 local bright
 for i=1,8 do
  local a=i*math.pi*2/8; local h=.85+(i%3)*.32; local r=.38+(i%2)*.09
  local c=palette[(i-1)%#palette+1]
  local pose=cf*CFrame.new(math.cos(a)*2.25,if i%3==0 then 1.9 else 1.1,math.sin(a)*2.25)*CFrame.Angles(math.sin(a)*.42,a,math.cos(a)*.42)*CFrame.Angles(0,math.pi/4,0)
  local body=part(m,"EmbeddedCrystal",Vector3.new(r*1.35,h,r*1.35),pose*CFrame.new(0,h*.2,0),c,Enum.Material.Neon,false)
  if not bright then bright=body end
  -- Four tapered faces, joined to the shard body.
  for j=0,3 do
   local yaw=j*math.pi/2
   part(m,"CrystalPoint",Vector3.new(r*1.35,h*.38,r*.675),pose*CFrame.new(0,h*.89,0)*CFrame.Angles(0,yaw,0)*CFrame.new(0,0,-r*.3375),c:Lerp(Color3.new(1,1,1),j*.08),Enum.Material.Neon,false,"WedgePart")
  end
 end
 if bright then
  local light=Instance.new("PointLight"); light.Color=palette[1]; light.Brightness=.65; light.Range=15; light.Shadows=false; light:SetAttribute("WildsBaseBrightness",.65); Collection:AddTag(light,"WildsManagedLight"); light.Parent=bright
 end
end
function M.decorateNormal(cx,cz,parent)
 local g=M.site(cx,cz); if not g then return end
 local k=key(cx,cz)
 local floor,h=normal.height(g.x,g.z)
 local hit=workspace:Raycast(Vector3.new(g.x,floor+math.min(h*.5,7),g.z),Vector3.new(0,-18,0),terrainRay)
 g.y=if hit and hit.Normal.Y>.3 then hit.Position.Y else floor
 local prompt,anchor=gatePrompt(parent,g,false)
 if M.isOpen(cx,cz) then openShaft(g,parent,prompt,anchor); return end
 local m=Instance.new("Model"); m.Name="DeepGate_"..cx.."_"..cz
 local cf=CFrame.new(g.x,g.y+2,g.z)
 local core=part(m,"Core",Vector3.new(6.5,4,6.5),cf,Color3.fromRGB(57,65,80),Enum.Material.Slate,true)
 for i=0,5 do
  local a=i*math.pi/3
  part(m,"RockFacet",Vector3.new(3.8,3.5+(i%2)*.55,3.4),cf*CFrame.new(math.cos(a)*1.75,.1,math.sin(a)*1.75)*CFrame.Angles(.24,a,.35),Color3.fromRGB(72+i*4,83+i*3,100+i*3),Enum.Material.Slate,true,"WedgePart")
 end
 gateCrystals(m,cf)
 m.PrimaryPart=core; m:SetAttribute("OreKind","deep_gate"); m:SetAttribute("HitsRemaining",24); m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m.Parent=parent
 liveGates[k]={model=m,prompt=prompt,anchor=anchor,parent=parent,g=g}
end
local decorateExit
function M.breakGate(m,power)
 local cx,cz=m:GetAttribute("CX"),m:GetAttribute("CZ"); local k=key(cx,cz)
 local e=liveGates[k]
 if not D.canBreak(power) or not e or e.model~=m or not m.Parent or M.isOpen(cx,cz) then return false end
 openShaft(e.g,e.parent,e.prompt,e.anchor)
 plan.opened[k]=true; e.prompt.Enabled=true; liveGates[k]=nil; m:Destroy()
 if entries[k] and decorateExit then decorateExit(entries[k].folder,e.g) end
 dirty(); return true
end
-- Exit landmarks are physical, illuminated and explicitly labelled.
decorateExit=function(parent,g)
 if parent:FindFirstChild("DeepExit") then return end
 local x,z=g.dx,g.dz; local floor,h=M.height(x,z)
 local hit=workspace:Raycast(Vector3.new(x,floor+math.min(h*.5,15),z),Vector3.new(0,-30,0),terrainRay)
 local y=if hit then hit.Position.Y else floor
 local m=Instance.new("Model"); m.Name="DeepExit"; m.Parent=parent
 local anchor=part(m,"ExitMarker",Vector3.new(2,.4,2),CFrame.new(x,y+.25,z),Color3.fromRGB(95,204,247),Enum.Material.Neon,false)
 -- Offset ladder from landing; keep the centre free for spawning.
 local ladder=Instance.new("TrussPart"); ladder.Name="ReturnLadder"; ladder.Size=Vector3.new(2,14,2); ladder.CFrame=CFrame.new(x,y+7,z-4); ladder.Anchored=true; ladder.Material=Enum.Material.Wood; ladder.Color=Color3.fromRGB(149,111,69); ladder.CanTouch=false; ladder.Parent=m
 for _,side in ipairs({-1,1}) do
  part(m,"ExitPost",Vector3.new(.65,9,.65),CFrame.new(x+side*2.8,y+4.5,z-4),Color3.fromRGB(87,69,49),Enum.Material.Wood,true)
  part(m,"ExitBeacon",Vector3.new(.7,1.5,.7),CFrame.new(x+side*2.8,y+9,z-4),Color3.fromRGB(92,224,255),Enum.Material.Neon,false)
 end
 part(m,"ExitHeader",Vector3.new(6,.7,.8),CFrame.new(x,y+9,z-4),Color3.fromRGB(101,78,53),Enum.Material.Wood,false)
 local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(106,212,255); light.Range=32; light.Brightness=1.2; light.Shadows=false; light:SetAttribute("WildsBaseBrightness",1.2); Collection:AddTag(light,"WildsManagedLight"); light.Parent=anchor
 local sign=Instance.new("BillboardGui"); sign.Name="ExitSign"; sign.Size=UDim2.fromOffset(170,44); sign.StudsOffsetWorldSpace=Vector3.new(0,10,0); sign.MaxDistance=125; sign.AlwaysOnTop=false; sign.Parent=anchor
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,1); label.BackgroundColor3=Color3.fromRGB(20,39,53); label.BackgroundTransparency=.15; label.Text="↑  Voltar às cavernas"; label.TextColor3=Color3.fromRGB(163,232,255); label.TextScaled=true; label.Font=Enum.Font.GothamBold; label.Parent=sign
 local prompt,pa=gatePrompt(m,g,true); pa.Position=Vector3.new(x,y+3,z); prompt.Enabled=true
end
function M.nearestExit(at)
 local best,dist=nil,math.huge
 for k,opened in pairs(plan.opened) do
  if opened then
   local cx,cz=k:match("^(-?%d+):(-?%d+)$")
   if cx then local g=M.site(tonumber(cx),tonumber(cz)); if g then local d=(at.X-g.dx)^2+(at.Z-g.dz)^2; if d<dist then best,dist=g,d end end end
  end
 end
 return best
end
local colors={Color3.fromRGB(56,175,255),Color3.fromRGB(132,105,255),Color3.fromRGB(48,224,194),Color3.fromRGB(236,112,208),Color3.fromRGB(130,211,255)}
local function crystal(parent,at,up,rng,cx,cz,site)
 local m=Instance.new("Model"); m.Name="Abissalite_"..cx.."_"..cz.."_"..site
 local color=colors[rng:NextInteger(1,#colors)]
 local main
 for i=1,rng:NextInteger(3,5) do
  local a=rng:NextNumber(0,math.pi*2); local axis=(up+Vector3.new(math.cos(a)*.36,0,math.sin(a)*.36)).Unit
  local h=rng:NextNumber(3,8)*(if i==1 then 1.4 else .8); local r=rng:NextNumber(.65,1.35)
  local origin=at+Vector3.new(math.cos(a)*1.2,0,math.sin(a)*1.2)
  local right=axis:Cross(if math.abs(axis.Z)<.9 then Vector3.zAxis else Vector3.xAxis).Unit
  local frame=CFrame.fromMatrix(origin,right,axis,right:Cross(axis))
  -- Square prism rotated 45 degrees, capped by four converging planar wedges.
  local body=part(m,"CrystalPrism",Vector3.new(r*1.5,h*.76,r*1.5),frame*CFrame.new(0,h*.38,0)*CFrame.Angles(0,math.pi/4,0),color,Enum.Material.Neon,false)
  if i==1 then main=body end
  for j=0,3 do
   local yaw=math.pi/4+j*math.pi/2
   part(m,"CrystalFacet",Vector3.new(r*1.5,h*.24,r*.75),frame*CFrame.new(0,h*.88,0)*CFrame.Angles(0,yaw,0)*CFrame.new(0,0,-r*.375),color:Lerp(Color3.new(1,1,1),j*.08),Enum.Material.Neon,false,"WedgePart")
  end
 end
 if main then
  m.PrimaryPart=main
  -- Stable site bits, independent of unload/reload and multiplayer.
  if bit32.band(plan.mined[key(cx,cz)] or 0,bit32.lshift(1,site-1))~=0 then m:Destroy(); return end
  m:SetAttribute("OreKind","abissalite"); m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m:SetAttribute("Site",site); m:SetAttribute("HitsRemaining",12)
  m:SetAttribute("CrystalFormation",true)
  for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanQuery=true end end
  m.Parent=parent
  local light=Instance.new("PointLight"); light.Color=color; light.Brightness=.85; light.Range=30; light.Shadows=false; light:SetAttribute("WildsBaseBrightness",.85); Collection:AddTag(light,"WildsManagedLight"); light.Parent=main
  Collection:AddTag(main,"WildsDeepCrystal")
 end
end
-- Separate deterministic sites (bits 7-10), never change existing Abissalite sites or geometry.
local function rubyDeposits(f,cx,cz,g)
 local rng=Random.new(bit32.band(bit32.bxor(record.seed,cx*73856093,cz*19349663,938217),0x7fffffff))
 local x0,z0=cx*64,cz*64
 if rng:NextNumber()>.48 then return end
 local made=0
 for attempt=1,40 do
  local x,z=x0+rng:NextNumber(8,56),z0+rng:NextNumber(8,56)
  local floor,h=M.height(x,z)
  if h<18 or (g and (x-g.dx)^2+(z-g.dz)^2<16^2) then continue end
  local y=floor+math.min(h-4,rng:NextNumber(5,math.max(6,h-5)))
  local dir=({Vector3.xAxis,-Vector3.xAxis,Vector3.zAxis,-Vector3.zAxis})[rng:NextInteger(1,4)]
  local length=math.min(14,if dir.X>0 then x0+62-x elseif dir.X<0 then x-x0-2 elseif dir.Z>0 then z0+62-z else z-z0-2)
  local start=Vector3.new(x,y,z); local hit=workspace:Raycast(start,dir*length,terrainRay)
  if not hit or math.abs(hit.Normal.Y)>.67 or hit.Distance<2 then continue end
  local at=hit.Position+hit.Normal*.65
  local clear=true
  for _,other in ipairs(f:GetChildren()) do if other:IsA("Model") and other.PrimaryPart and (other.PrimaryPart.Position-at).Magnitude<7 then clear=false; break end end
  if not clear then continue end
  made+=1; local site=6+made
  -- Site numbering is stable even when the deposit was mined.
  if bit32.band(plan.mined[key(cx,cz)] or 0,bit32.lshift(1,site-1))==0 then
   local m=Instance.new("Model"); m.Name="Ruby_"..cx.."_"..cz.."_"..site
   local cf=CFrame.lookAt(at,at+hit.Normal)
   local core=part(m,"RubyCore",Vector3.new(2.1,2.7,1.3),cf*CFrame.Angles(0,0,.30),Color3.fromRGB(186,20,54),Enum.Material.Glass,false)
   for j=1,5 do local a=j*math.pi*2/5; local size=rng:NextNumber(.65,1.15); local red=if j%2==0 then Color3.fromRGB(255,91,125) else Color3.fromRGB(219,35,68)
    part(m,"RubyFacet",Vector3.new(size,size*1.65,size*.72),cf*CFrame.new(math.cos(a)*1.3,math.sin(a)*1.25,-.4)*CFrame.Angles(.25,0,a),red,Enum.Material.Neon,false,"WedgePart")
   end
   m.PrimaryPart=core; m:SetAttribute("OreKind","ruby"); m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m:SetAttribute("Site",site); m:SetAttribute("HitsRemaining",15)
   for _,p in ipairs(m:GetChildren()) do if p:IsA("BasePart") then p.CanQuery=true end end
   local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(255,54,93); light.Range=15; light.Brightness=.65; light.Shadows=false; light.Parent=core
   m.Parent=f
  end
  -- One independently seeded deposit per successful chunk keeps mining bits stable.
  break
 end
end
function M.generate(cx,cz)
 if not M.valid(cx,cz) or M.has(cx,cz) then return end
 local x0,z0=cx*64,cz*64; local mats,occ={},{}
 for x=1,16 do
  local mx,ox={},{}; mats[x],occ[x]=mx,ox
  for y=1,NY do mx[y]={}; ox[y]={} end
  for z=1,16 do
   local floor,h=M.height(x0+(x-.5)*4,z0+(z-.5)*4); local roof=floor+h
   for y=1,NY do
    local bottom=MIN+(y-1)*4
    local solid=if h<1 then 1 else 1-math.clamp((math.min(roof,bottom+4)-math.max(floor,bottom))/4,0,1)
    mx[y][z]=if solid<=.01 then Enum.Material.Air else Enum.Material.Slate; ox[y][z]=solid
   end
  end
 end
 local region=Region3.new(Vector3.new(x0,MIN,z0),Vector3.new(x0+64,MAX,z0+64))
 terrain:WriteVoxels(region,4,mats,occ)
 local f=Instance.new("Folder"); f.Name=key(cx,cz); f.Parent=folder
 entries[key(cx,cz)]={x=cx,z=cz,folder=f}
 local g=M.site(cx,cz)
 if g and M.isOpen(cx,cz) then decorateExit(f,g) end
 local rng=Random.new(bit32.band(bit32.bxor(record.seed,cx*73856093,cz*19349663,61871),0x7fffffff))
 local made=0
 for i=1,6 do
  local x,z=x0+rng:NextNumber(5,59),z0+rng:NextNumber(5,59); local y,h=M.height(x,z)
  if h<12 or (g and (x-g.dx)^2+(z-g.dz)^2<12^2) then continue end
  if made>=2 then break end
  local ceiling=rng:NextNumber()<.30
  crystal(f,Vector3.new(x,if ceiling then y+h-.5 else y+.2,z),if ceiling then -Vector3.yAxis else Vector3.yAxis,rng,cx,cz,i); made+=1
 end
 rubyDeposits(f,cx,cz,g)
end
function M.mineCrystal(m,power)
 local kind=m:GetAttribute("OreKind"); if not D.canBreak(power) or (kind~="abissalite" and kind~="ruby") then return nil end
 local cx,cz,site=m:GetAttribute("CX"),m:GetAttribute("CZ"),m:GetAttribute("Site")
 if type(cx)~="number" or type(cz)~="number" or type(site)~="number" or site<1 or site>7 or (kind=="ruby" and site~=7) or (kind=="abissalite" and site>6) then return nil end
 local k=key(cx,cz); local e=entries[k]
 if not e or m.Parent~=e.folder or not m.PrimaryPart then return nil end
 local bit=bit32.lshift(1,site-1); local old=plan.mined[k] or 0
 if bit32.band(old,bit)~=0 then return nil end
 local at=m.PrimaryPart.Position; local floor=M.height(at.X,at.Z)
 local hit=workspace:Raycast(Vector3.new(at.X,floor+5,at.Z),Vector3.new(0,-12,0),terrainRay)
 local drop=Vector3.new(at.X,(if hit then hit.Position.Y else floor)+1,at.Z)
 plan.mined[k]=bit32.bor(old,bit); m:Destroy(); dirty(); return drop
end
function M.nearCrystal(at)
 local cx,cz=math.floor(at.X/64),math.floor(at.Z/64)
 for dx=-1,1 do for dz=-1,1 do local e=entries[key(cx+dx,cz+dz)]; if e then for _,m in ipairs(e.folder:GetChildren()) do if m:IsA("Model") and m:GetAttribute("CrystalFormation") and m.PrimaryPart and (m.PrimaryPart.Position-at).Magnitude<16 then return true end end end end end
 return false
end
function M.remove(cx,cz)
 local k=key(cx,cz); local e=entries[k]; if not e then return end
 terrain:FillBlock(CFrame.new(cx*64+32,(MIN+MAX)/2,cz*64+32),Vector3.new(64,MAX-MIN,64),Enum.Material.Air)
 e.folder:Destroy(); entries[k]=nil
end
return M
