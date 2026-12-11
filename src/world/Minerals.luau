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
 local low,high=math.huge,-math.huge
 for _,d in ipairs({{0,0},{-1.65,0},{1.65,0},{0,-1.65},{0,1.65}}) do
  local origin=Vector3.new(x+d[1],y+math.min(7,h*.48),z+d[2])
  local hit=workspace:Raycast(origin,Vector3.new(0,-(math.min(7,h*.48)+8),0),ray)
  if not hit or hit.Normal.Y<.62 then return nil end
  low=math.min(low,hit.Position.Y); high=math.max(high,hit.Position.Y)
 end
 if high-low>2.6 then return nil end
 return high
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
  local color=if kind=="coal" then Color3.fromRGB(22,24,27) else Color3.fromRGB(200,112,58)
  local accent=if kind=="coal" then Color3.fromRGB(54,59,66) else Color3.fromRGB(241,158,87)
  for j=1,7 do
   local a=j*math.pi*2/7
   piece("Vein",Vector3.new(1.05,1.10,1.18),cf*CFrame.new(math.cos(a)*1.68,1.75+(j%3)*.35,math.sin(a)*1.58)*CFrame.Angles(.6,a,.55),if j%3==0 then accent else color,Enum.Material.SmoothPlastic)
  end
  for j=1,3 do
   local a=j*2.09
   piece("ExposedVein",Vector3.new(1.10,.85,1.22),cf*CFrame.new(math.cos(a)*.66,3.20,math.sin(a)*.66)*CFrame.Angles(.45,a,.3),color,Enum.Material.SmoothPlastic)
  end
 end
 m.PrimaryPart=base; base.PivotOffset=base.CFrame:ToObjectSpace(CFrame.new(pos))
 m:SetAttribute("OreKind",kind); m:SetAttribute("Site",i); m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m:SetAttribute("Layer",layer)
 m:SetAttribute("HitsRemaining",Ore.Defs[kind].hp); m.Parent=parent
end
function Minerals.populate(cx,cz,parent,height,hub)
 local rng=Random.new(bit32.band(bit32.bxor(seed,cx*73856093,cz*19349663),0x7fffffff))
 local wanted=rng:NextInteger(3,8); local count=0; local offset=rng:NextInteger(0,48)
 for j=0,48 do
  local i=(offset+j*23)%49
  local x=cx*64+(1.7+i%7*2.1+rng:NextNumber(-.15,.15))*4
  local z=cz*64+(1.7+math.floor(i/7)*2.1+rng:NextNumber(-.15,.15))*4
  local y,h=height(x,z)
  local clear=(x-hub.x*4)^2+(z-hub.z*4)^2>11.6^2
  if clear and h>11.6 and count<wanted then
   -- Avoid walls and steep ledges. Keep rolls independent of mining history.
   local good=true
   for _,d in ipairs({{-2,0},{2,0},{0,-2},{0,2}}) do
    local f,c=height(x+d[1],z+d[2]); if c<10 or math.abs(f-y)>2 then good=false end
   end
   if good then
    local kind=Ore.kind(rng:NextInteger(0,100))
    count+=1
    -- use independent RNG for visuals so depleted nodes don't move later deposits
    if not Ore.has(exhausted,cx,cz,i) then
     local ground=footing(x,z,y,h)
     if ground and y+h-ground>=6 then rock(parent,kind,Vector3.new(x,ground+.12,z),cx,cz,i,Random.new(i+seed%100000),"cave") end
    end
   end
  end
 end
end
function Minerals.surface(cx,cz,parent,height)
 -- Convert the existing deterministic decorative stones, preserving forest RNG.
 for _,p in ipairs(parent:GetChildren()) do
  if p:IsA("BasePart") and p.Name=="Stone" and p:GetAttribute("StoneSite") then
   local i=p:GetAttribute("StoneSite")
   local x,z=p.Position.X,p.Position.Z
   local ground=footing(x,z,height(x,z),20)
   p:Destroy()
   if ground and not Ore.has(exhausted,"s"..cx,cz,i) then
    rock(parent,"stone",Vector3.new(x,ground+.12,z),cx,cz,i,Random.new(seed%100000+i),"surface")
   end
  end
 end
end
function Minerals.mine(m)
 local cx=m:GetAttribute("CX")
 if m:GetAttribute("Layer")=="surface" then cx="s"..cx end
 return Ore.mark(exhausted,cx,m:GetAttribute("CZ"),m:GetAttribute("Site"))
end
return Minerals
