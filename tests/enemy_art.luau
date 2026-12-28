local rb=require("@lune/roblox")
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local code=fs.readFile("src/world/CreatureArt.client.luau")
local fauna=code:match("(local function fauna.-)local function build%(state")
local smooth=code:match("(local function smooth.-)local function gait")
local frames=0
local world={BulkMoveTo=function(_,parts,poses)
 for i in ipairs(parts) do
  local v=poses[i].Position
  assert(v.Magnitude<30)
 end
 frames+=1
end}
local env={workspace=world,Enum=rb.Enum,Instance=rb.Instance,Vector3=rb.Vector3,CFrame=rb.CFrame,Color3=rb.Color3}
env.G=luau.load(fs.readFile("src/shared/FacetedGeometry.luau"),{environment=env})()
local factory=luau.load(smooth..fauna.."return fauna",{environment=env})()
for _,species in ipairs({"nicteris","mirmex","soliscorpius"}) do
 for _,detail in ipairs({false,true}) do
  local model=rb.Instance.new("Model")
  local rig=factory(model,species,detail)
  model:SetAttribute("StingAt",100)
  for i=0,63 do
   rig.draw({model=model,seed=1},rb.CFrame.identity,if species=="soliscorpius" then "sting" elseif species=="nicteris" then (if i<25 then "bank" else "dive") else "walk",100+i/60)
  end
 end
end
print("Fauna rig CFrames valid",frames)
local time=100
world.GetServerTimeNow=function() return time end
local parts={}
local function mock(class)
 local o={PivotTo=function(self,cf) assert(cf.Position.Magnitude<30) end}
 if class=="Part" then table.insert(parts,o) end
 return o
end
env.Instance={new=mock};env.UDim2=rb.UDim2
env.G={ellipsoid=function() end}
local art=fs.readFile("src/world/MummyArt.client.luau"):match("(local V,F,A,C=.-)local function register")
local build=luau.load(art.."return build",{environment=env})()
local m=rb.Instance.new("Model");m:SetAttribute("LinenAt",100);m:SetAttribute("LinenTip",rb.Vector3.new(0,-1,-25));m:SetAttribute("MaxHealth",825)
local rig=build(m,{CFrame=rb.CFrame.identity})
local first=#parts+1
for i=0,90 do
 time=100+i/60
 rig.draw()
 assert(#parts==first+9)
 for j=first,#parts do
  local part=parts[j]
  if i==54 then
   assert(part.Transparency==0 and part.Size.Z>2)
   if j==#parts then assert((part.CFrame.Position-m:GetAttribute("LinenTip")).Magnitude<1.3) end
  end
  if i>78 then assert(part.Transparency==1) end
 end
end
print("Mummy cloth extension, target alignment and retraction passed")
return true
