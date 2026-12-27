local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local Models=require(RS:WaitForChild("ItemModels"))
local Shapes=require(RS:WaitForChild("BuildModels"))
local Placement=require(RS:WaitForChild("Placement"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Caves=require(script.Parent:WaitForChild("Caves"))
local Deep=require(script.Parent:WaitForChild("DeepCaves"))
local Layers=require(RS:WaitForChild("LayerRules"))
local B={}
local F=require(RS:WaitForChild("FurnaceRules"))
local lastTick
local records,folder,openPrompt
local live={}
function B.init(record,onOpen)
 openPrompt=onOpen
 records=record.benches or {}; record.benches=records
 lastTick=os.clock()
 folder=Instance.new("Folder"); folder.Name="PlacedBenches"; folder.Parent=workspace
end
local function cf(e) return CFrame.new(e.p[1],e.p[2],e.p[3])*CFrame.Angles(0,e.angle,0) end
local function flames(m,e)
 local active=e.state.remaining>0
 if m:GetAttribute("Burning")==active then return end
 local hearth=m:FindFirstChild("WildsFire")
 if not hearth then
  hearth=Instance.new("Part"); hearth.Name="WildsFire"; hearth.Size=Vector3.new(1.65,.34,1.1)
  hearth.Anchored=true; hearth.CanCollide=false; hearth.CanQuery=false; hearth.CanTouch=false
  hearth.CastShadow=false; hearth.CFrame=m:GetPivot()*CFrame.new(0,.85,-.6); hearth.Parent=m
  local fire=Instance.new("Fire"); fire.Name="Flame"; fire.Color=Color3.fromRGB(255,174,57); fire.SecondaryColor=Color3.fromRGB(240,64,12); fire.Size=3.1; fire.Heat=4; fire.Parent=hearth
  local light=Instance.new("PointLight"); light.Name="Glow"; light.Color=Color3.fromRGB(255,154,61); light.Range=19; light.Brightness=.85; light.Shadows=false; light:SetAttribute("WildsBaseBrightness",.85); game:GetService("CollectionService"):AddTag(light,"WildsManagedLight"); light.Parent=hearth
 end
 hearth.Material=if active then Enum.Material.Neon else Enum.Material.Slate
 hearth.Color=if active then Color3.fromRGB(255,101,22) else Color3.fromRGB(38,32,29)
 hearth.Flame.Enabled=active; hearth.Glow.Enabled=active
 m:SetAttribute("Burning",active)
end
local function spawn(id,e)
 local kind=e.kind or "bench"
 local m=Models.make(kind); m.Name=(if kind=="furnace" then "Furnace_" elseif kind=="anvil" then "Anvil_" elseif kind=="loom" then "Loom_" else "Bench_")..id; m:PivotTo(cf(e))
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=not p:GetAttribute("Decor"); p.CanQuery=not p:GetAttribute("Decor"); p.CastShadow=not p:GetAttribute("Decor") end end
 m.Parent=folder; live[id]=m
 if kind=="furnace" then
  m:SetAttribute("WildsFurnaceId",id)
  flames(m,e)
  local anchor=m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart",true)
  if anchor then local prompt=Instance.new("ProximityPrompt"); prompt.ActionText="Abrir"; prompt.ObjectText="Fornalha"; prompt.MaxActivationDistance=15; prompt.RequiresLineOfSight=true; prompt.Parent=anchor
   prompt.Triggered:Connect(function(who) if openPrompt then openPrompt(who,id) end end)
  end
 end
end
function B.near(pos,kind)
 for _,e in pairs(records) do if (e.kind or "bench")== (kind or "bench") and (cf(e).Position-pos).Magnitude<=15 then return true end end
 return false
end
function B.nearest(pos)
 local best,distance=nil,15
 for id,e in pairs(records) do
  if e.kind=="furnace" then
   local d=(cf(e).Position-pos).Magnitude
   if d<=distance then best,distance=id,d end
  end
 end
 return best,best and records[best].state or nil
end
function B.access(id,pos,layer)
 local e=type(id)=="string" and records[id]
 if e and e.kind=="furnace" and live[id] and live[id].Parent and Layers.fromY(cf(e).Position.Y)==layer and (cf(e).Position-pos).Magnitude<=15 then return e.state end
end
function B.tickAll(contexts)
 local now=os.clock(); local dt=math.clamp(now-lastTick,0,1); lastTick=now
 local changed=false
 for id,e in pairs(records) do
  if e.kind=="furnace" and F.advance(e.state,dt) then changed=true end
  local close=false
  for p in pairs(contexts) do local hr=p.Character and p.Character:FindFirstChild("HumanoidRootPart"); if hr and (cf(e).Position-hr.Position).Magnitude<=190 then close=true; break end end
  if close then if not live[id] then spawn(id,e) end; if e.kind=="furnace" then flames(live[id],e) end
  elseif live[id] then live[id]:Destroy(); live[id]=nil end
 end
 return changed
end
function B.place(player,point,turn,kind,candidate)
 if kind~="bench" and kind~="furnace" and kind~="anvil" and kind~="loom" then return false,"Estação inválida." end
 local at=if candidate then CFrame.new(candidate.p)*CFrame.Angles(0,candidate.angle,0) else Placement.candidate(player.Character,point,turn)
 if not at then return false,"Local inadequado para a bancada." end
 local pos=at.Position
 local cx,cz=math.floor(pos.X/64),math.floor(pos.Z/64)
 if Layers.underground(player:GetAttribute("WildsLayer")) then
  local gen=if player:GetAttribute("WildsLayer")=="deep" then Deep else Caves
  if not gen.has(cx,cz) then return false,"Chunk não carregado." end
  local f,h=gen.height(pos.X,pos.Z)
  if h<14 or (not candidate and math.abs(pos.Y-f)>4) or pos.Y+Shapes.sizes[kind].Y>f+h then return false,"Sem espaço na caverna." end
 else
  if not Chunk.land(cx,cz) or not Chunk.has(cx,cz) then return false,"Escolha terra firme." end
 end
 for _,e in pairs(records) do if (cf(e).Position-pos).Magnitude<5.5 then return false,"Há outra bancada neste local." end end
 local _,angle,_=at:ToOrientation()
 local id=Http:GenerateGUID(false)
 records[id]={p={pos.X,pos.Y,pos.Z},angle=angle,kind=kind}
 if kind=="furnace" then records[id].state=F.new() end
 require(script.Parent.MapSites).bench(id,records[id])
 spawn(id,records[id])
 return true,if kind=="furnace" then "Fornalha posicionada." elseif kind=="anvil" then "Bigorna posicionada." elseif kind=="loom" then "Tear posicionado." else "Bancada posicionada.",pos
end
function B.demolitionTarget(player,point,expected)
 if typeof(expected)~="Instance" or not expected:IsA("Model") or typeof(point)~="Vector3" or point.X~=point.X or point.Y~=point.Y or point.Z~=point.Z then return nil end
 local char=player.Character; local head=char and char:FindFirstChild("Head")
 if not head or (head.Position-point).Magnitude>26 then return nil end
 local delta=point-head.Position; if delta.Magnitude<.05 then return nil end
 local q=RaycastParams.new(); q.FilterType=Enum.RaycastFilterType.Exclude; q.FilterDescendantsInstances={char}
 local hit=workspace:Raycast(head.Position,delta.Unit*(delta.Magnitude+.7),q)
 if not hit or (hit.Position-point).Magnitude>2 then return nil end
 if not hit.Instance:IsDescendantOf(expected) then return nil end
 for id,m in pairs(live) do if expected==m then
  local e=records[id]; if not e then return nil end
  if Layers.fromY(cf(e).Position.Y)~=(player:GetAttribute("WildsLayer") or "surface") then return nil end
  return e.kind or "bench",id
 end end
end
function B.demolish(player,point,canDrop,expected)
 local kind,id=B.demolitionTarget(player,point,expected); if not id then return nil end
 local m,e=live[id],records[id]
 local loot={{id=kind,n=1}}
 do
  if kind=="furnace" then
   local s=e.state
   for _,v in ipairs({{F.input(s),s.ore+(if s.remaining>0 then 1 else 0)},{F.output(s),s.output},{"wood",s.wood},{"coal",s.coal},{"charcoal",s.charcoal}}) do if v[2]>0 then table.insert(loot,{id=v[1],n=v[2]}) end end
  end
  if not canDrop(#loot) then return nil end
  local p=cf(e).Position; m:Destroy(); live[id]=nil; records[id]=nil; require(script.Parent.MapSites).bench(id,nil)
  return loot,p+Vector3.new(0,1.4,0)
 end
end
return B
