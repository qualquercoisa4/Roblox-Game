local RS=game:GetService("ReplicatedStorage")
local Ore=require(RS:WaitForChild("OreRules"))
local Minerals={}
local seed,exhausted
function Minerals.init(record) seed=record.seed; exhausted=record.minedOres or {}; record.minedOres=exhausted end
local ray=RaycastParams.new()
ray.FilterType=Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances={workspace.Terrain}
ray.IgnoreWater=true
-- Sample the actual voxel collision surface, rather than the mathematical floor.
local function footing(x,z,y,h)
 if h<8 then return nil end
 local origin=Vector3.new(x,y+h*.55,z)
 local hit=workspace:Raycast(origin,Vector3.new(0,-(h*.55+8),0),ray)
 if not hit or hit.Normal.Y<.35 then return nil end
 local ceiling=workspace:Raycast(hit.Position+Vector3.new(0,.2,0),Vector3.new(0,6,0),ray)
 if ceiling then return nil end
 return hit.Position.Y
end
local function rock(parent,kind,pos,cx,cz,i,rng,layer)
 local m=Instance.new("Model")
 m.Name=(if layer=="surface" then "OreSurface_" else "Ore_")..cx.."_"..cz.."_"..i
 local function piece(name,size,cf,color,material,shape)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=material
  p.Shape=shape or Enum.PartType.Block
  p.Anchored=true; p.CanCollide=name=="Core"; p.CanQuery=true; p.CanTouch=false; p.CastShadow=name=="Core"
  p.Parent=m; return p
 end
 local yaw=rng:NextNumber(0,6.28)
 local cf=CFrame.new(pos)*CFrame.Angles(0,yaw,0)
 local baseColor=if kind=="stone" then Color3.fromRGB(174,178,169) else Color3.fromRGB(143,151,148)
 local base=piece("Core",Vector3.new(4.1,3.6,3.8),cf*CFrame.new(0,1.68,0),baseColor,Enum.Material.Slate,Enum.PartType.Ball)
 for j=1,5 do
  local a=j*math.pi*2/5
  local size=Vector3.new(2.45,2.5+(j%2)*.7,2.35)
  piece("Facet",size,cf*CFrame.new(math.cos(a)*1.02,1.48+(j%2)*.35,math.sin(a)*1.02)*CFrame.Angles(.3,a,.42),baseColor:Lerp(Color3.fromRGB(218,219,203),j*.065),Enum.Material.Slate,Enum.PartType.CornerWedge)
 end
 if kind~="stone" then
  local color=if kind=="manekita" then Color3.fromRGB(83,137,161) elseif kind=="coal" then Color3.fromRGB(22,24,27) else Color3.fromRGB(200,112,58)
  local accent=if kind=="manekita" then Color3.fromRGB(130,190,213) elseif kind=="coal" then Color3.fromRGB(54,59,66) else Color3.fromRGB(241,158,87)
  for j=1,7 do
   local a=j*math.pi*2/7
   piece("Vein",Vector3.new(1.05,1.10,1.18),cf*CFrame.new(math.cos(a)*1.68,1.75+(j%3)*.35,math.sin(a)*1.58)*CFrame.Angles(.6,a,.55),if j%3==0 then accent else color,Enum.Material.SmoothPlastic)
  end
  for j=1,3 do
   local a=j*2.09
   piece("ExposedVein",Vector3.new(1.10,.85,1.22),cf*CFrame.new(math.cos(a)*.66,3.20,math.sin(a)*.66)*CFrame.Angles(.45,a,.3),color,Enum.Material.SmoothPlastic)
  end
 end
 if kind=="manekita" then
  local glow=piece("ManaFleck",Vector3.new(.40,.64,.36),cf*CFrame.new(.45,3.38,.37)*CFrame.Angles(.23,.6,.2),Color3.fromRGB(118,180,204),Enum.Material.Neon); local light=Instance.new("PointLight"); light.Color=Color3.fromRGB(101,166,198); light.Range=7; light.Brightness=.35; light.Shadows=false; light.Parent=glow
 end
 m.PrimaryPart=base; base.PivotOffset=base.CFrame:ToObjectSpace(CFrame.new(pos))
 m:SetAttribute("OreKind",kind); m:SetAttribute("Site",i); m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m:SetAttribute("Layer",layer)
 m:SetAttribute("HitsRemaining",Ore.Defs[kind].hp); m.Parent=parent; return m
end
function Minerals.manekita(parent,at,cx,cz,i,layer) return rock(parent,"manekita",at,cx,cz,i,Random.new(i+1931),layer) end
function Minerals.populate(cx,cz,parent,height,hub,hasGate,enableManekita)
 local rng=Random.new(bit32.band(bit32.bxor(seed,cx*73856093,cz*19349663),0x7fffffff))
 local wanted=rng:NextInteger(3,8); local offset=rng:NextInteger(0,48)
 local count=0; local sites={}
 for j=0,48 do
  local i=(offset+j*23)%49
  local x=cx*64+(1.7+i%7*2.1+rng:NextNumber(-.15,.15))*4
  local z=cz*64+(1.7+math.floor(i/7)*2.1+rng:NextNumber(-.15,.15))*4
  local y,h,_,wet=height(x,z)
  local clear=(x-hub.x*4)^2+(z-hub.z*4)^2>11.6^2
  if clear and not wet and h>11.6 and count<wanted then
   local good=true
   for _,d in ipairs({{-2,0},{2,0},{0,-2},{0,2}}) do
    local f,c,_,bank=height(x+d[1],z+d[2]); if bank or c<10 or math.abs(f-y)>2 then good=false end
   end
   if good then
    local kind=Ore.kind(rng:NextInteger(0,100)); count+=1
    table.insert(sites,{i=i,x=x,z=z,y=y,h=h,kind=kind})
   end
  end
 end
 -- Choose a fixed subset before querying physical terrain, including exhausted sites.
 -- Some chunks are empty; occasional rich chambers offer a small cluster.
 local roll=Random.new(bit32.band(bit32.bxor(seed,cx*17431,cz*91357,81691),0x7fffffff))
 local chance=roll:NextNumber()
 local quota=if chance<.22 then 0 elseif chance<.74 then roll:NextInteger(1,2) elseif chance<.95 then 3 else 4
 for j=1,math.min(quota,#sites) do
  local site=sites[j]
  if Ore.has(exhausted,cx,cz,site.i) then continue end
  local ground=footing(site.x,site.z,site.y,site.h) or site.y
  local kind=site.kind
  if enableManekita then local roll=Random.new(bit32.band(bit32.bxor(seed,cx*7187,cz*8011,site.i*1901),0x7fffffff)); kind=Ore.manekitaKind(kind,roll:NextInteger(0,99)) end
  rock(parent,kind,Vector3.new(site.x,ground+.08,site.z),cx,cz,site.i,Random.new(site.i+seed%100000),"cave")
 end
end
function Minerals.mine(m)
 local cx=m:GetAttribute("CX")
 if m:GetAttribute("Layer")=="surface" then cx="s"..cx end
 return Ore.mark(exhausted,cx,m:GetAttribute("CZ"),m:GetAttribute("Site"))
end

local function block(model,name,cf,size,color,material,solid)
 local p=Instance.new("Part")
 p.Name=name; p.Anchored=true; p.CanTouch=false; p.CanCollide=solid
 p.CFrame=cf; p.Size=size; p.Color=color; p.Material=material
 p.CastShadow=solid; p.Parent=model
 return p
end

local function fossil(parent,cx,cz,i,hit)
 local m=Instance.new("Model")
 m.Name="Ore_"..cx.."_"..cz.."_"..i
 local at=hit.Position+hit.Normal*.32
 local cf=CFrame.lookAt(at,at+hit.Normal)
 m.PrimaryPart=block(m,"Core",cf,Vector3.new(3.5,3,.95),Color3.fromRGB(136,77,48),Enum.Material.Sandstone,true)
 for j=0,10 do
  local a=j*.63; local r=1.16-j*.098
  block(m,"Shell",cf*CFrame.Angles(0,0,a)*CFrame.new(r,0,-.52),Vector3.new(.32,r*.65+.12,.24),Color3.fromRGB(247,215,162),Enum.Material.Limestone,false)
 end
 m:SetAttribute("OreKind","fossil"); m:SetAttribute("Layer","cave")
 m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m:SetAttribute("Site",i)
 m:SetAttribute("HitsRemaining",Ore.Defs.fossil.hp)
 m.Parent=parent
end

local function crusher(parent,at)
 local m=Instance.new("Model"); m.Name="Triturador"
 local base=CFrame.new(at)
 local metal=Color3.fromRGB(65,62,58)
 local brass=Color3.fromRGB(207,142,66)
 m.PrimaryPart=block(m,"Base",base*CFrame.new(0,.85,0),Vector3.new(5,2.5,4),metal,Enum.Material.DiamondPlate,true)
 for _,sign in ipairs({-1,1}) do
  local roller=block(m,"Roller",base*CFrame.new(0,2.7,sign*.86),Vector3.new(4.6,1.7,1.7),brass,Enum.Material.Metal,true)
  roller.Shape=Enum.PartType.Cylinder
  block(m,"Hopper",base*CFrame.new(0,3.36,sign*1.95)*CFrame.Angles(sign*.36,0,0),Vector3.new(4.8,2.6,.3),metal,Enum.Material.Metal,true)
  block(m,"Side",base*CFrame.new(sign*2.42,3,0),Vector3.new(.32,2.5,4.5),brass,Enum.Material.Metal,true)
  block(m,"Slot",base*CFrame.new(0,1.1,sign*2),Vector3.new(3,.68,.2),Color3.fromRGB(22,18,16),Enum.Material.Metal,false)
 end
 local click=Instance.new("ClickDetector"); click.MaxActivationDistance=12; click.Parent=m
 click.MouseClick:Connect(function(player)
  if Minerals.crush and m.Parent then Minerals.crush(player,m) end
 end)
 m.Parent=parent
end

function Minerals.sandstone(cx,cz,parent,height,hub,reserved)
 local rng=Random.new(bit32.bxor(seed,cx*17431,cz*91357,7253))
 local x0,z0=cx*64,cz*64
 local hx,hz=hub.x*4,hub.z*4
 if rng:NextNumber()<.28 and not reserved then
  local y,h,_,_,_,strata=height(hx,hz)
  local ground=strata and footing(hx,hz,y,h)
  if ground then crusher(parent,Vector3.new(hx,ground,hz)) end
 end
 -- Fixed ray IDs keep depleted seams stable regardless of the other hits.
 local sites={}
 for i=0,35 do
  local x,z=x0+7+i%6*10,z0+7+math.floor(i/6)*10
  local a=rng:NextNumber(0,math.pi*2)
  local y,h,_,_,_,strata=height(x,z)
  if not strata or h<10 then continue end
  for j=0,2 do
   local angle=a+j*2.0944
   local hit=workspace:Raycast(Vector3.new(x,y+3.4,z),Vector3.new(math.cos(angle)*14,0,math.sin(angle)*14),ray)
   if not hit or hit.Material~=Enum.Material.Sandstone or math.abs(hit.Normal.Y)>.65 then continue end
   local p=hit.Position
   if math.abs(p.X-x0-32)>29 or math.abs(p.Z-z0-32)>29 or (p.X-hx)^2+(p.Z-hz)^2<121 then continue end
   local _,_,_,_,_,wall=height(p.X,p.Z)
   if not wall then continue end
   local clear=true
   for _,q in ipairs(sites) do if (q-p).Magnitude<7 then clear=false; break end end
   if clear then
    table.insert(sites,p)
    if not Ore.has(exhausted,cx,cz,50+i) then fossil(parent,cx,cz,50+i,hit) end
    break
   end
  end
  if #sites>=9 then break end
 end
end
return Minerals
