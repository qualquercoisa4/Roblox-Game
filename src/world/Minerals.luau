local RS=game:GetService("ReplicatedStorage")
local Ore=require(RS:WaitForChild("OreRules"))
local Minerals={}
local seed,exhausted
function Minerals.init(record) seed=record.seed; exhausted=record.minedOres or {}; record.minedOres=exhausted end
local function rock(parent,kind,pos,cx,cz,i,rng)
 local m=Instance.new("Model"); m.Name="Ore_"..cx.."_"..cz.."_"..i
 local function piece(name,size,cf,color,material)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=material
  p.Anchored=true; p.CanCollide=true; p.Parent=m; return p
 end
 local base=piece("Core",Vector3.new(3.2,2.25,2.9),CFrame.new(pos+Vector3.new(0,1.08,0))*CFrame.Angles(0,rng:NextNumber(0,6.28),.16),Color3.fromRGB(102,108,104),Enum.Material.Slate)
 for j=1,4 do
  local a=j*1.57
  piece("Facet",Vector3.new(1.9,1.6,1.6),CFrame.new(pos+Vector3.new(math.cos(a)*1.12,.8,math.sin(a)*1.12))*CFrame.Angles(.3,a,.45),Color3.fromRGB(120+j*4,124+j*4,116+j*4),Enum.Material.Rock)
 end
 if kind~="stone" then
  local color=if kind=="coal" then Color3.fromRGB(26,28,29) else Color3.fromRGB(159,91,54)
  for j=1,6 do
   local a=j*1.047
   local q=piece("Vein",Vector3.new(.64,.65,.86),CFrame.new(pos+Vector3.new(math.cos(a)*1.55,1.6,math.sin(a)*1.55))*CFrame.Angles(.5,a,.7),color,Enum.Material.Slate)
   q.CanCollide=false
  end
 end
 m.PrimaryPart=base; base.PivotOffset=base.CFrame:ToObjectSpace(CFrame.new(pos))
 m:SetAttribute("OreKind",kind); m:SetAttribute("Site",i); m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz)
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
    if not Ore.has(exhausted,cx,cz,i) then rock(parent,kind,Vector3.new(x,y+.25,z),cx,cz,i,Random.new(i+seed%100000)) end
   end
  end
 end
end
function Minerals.mine(m)
 return Ore.mark(exhausted,m:GetAttribute("CX"),m:GetAttribute("CZ"),m:GetAttribute("Site"))
end
return Minerals
