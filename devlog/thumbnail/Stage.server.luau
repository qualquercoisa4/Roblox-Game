-- Private photo stage: actual production visual modules; no game state or data stores.
if game.PlaceId~=132722897772613 and not game:GetService("RunService"):IsStudio() then return end
local P=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local L=game:GetService("Lighting")
P.CharacterAutoLoads=false
local V=Vector3.new
local C=Color3.fromRGB
local Models=require(RS.ItemModels)
local Armor=require(RS.ArmorModels)
local Forest=require(RS.ForestV1)
local Build=require(RS.BuildModels)
local rng=Random.new(42)
local stage=Instance.new("Folder");stage.Name="PhotoStage";stage.Parent=workspace
L.ClockTime=15.4;L.Brightness=1.7;L.Ambient=C(103,111,119);L.OutdoorAmbient=C(156,161,155)
L.GlobalShadows=true;L.ExposureCompensation=-.22;L.EnvironmentDiffuseScale=.6;L.EnvironmentSpecularScale=.25
local atm=Instance.new("Atmosphere");atm.Density=.23;atm.Offset=.15;atm.Color=C(207,222,232);atm.Decay=C(149,171,163);atm.Glare=.05;atm.Haze=.6;atm.Parent=L
workspace.Terrain:Clear()
workspace.Terrain:FillBlock(CFrame.new(0,-8,0),V(240,16,240),Enum.Material.Grass)
local function part(name,size,cf,color,material)
 local q=Instance.new("Part");q.Name=name;q.Size=size;q.CFrame=cf;q.Color=color;q.Material=material or Enum.Material.SmoothPlastic;q.Anchored=true;q.CanCollide=false;q.Parent=stage;return q
end
for x=-70,70,18 do
 for z=-72,-28,18 do
  if math.abs(x)>16 or z< -42 then
   local m=Forest.decorative(rng:NextInteger(1,4),V(x+rng:NextNumber(-3,3),0,z+rng:NextNumber(-3,3)),rng:NextNumber(.55,.78),rng:NextNumber(0,6.28),false);m.Parent=stage
  end
 end
end
for _,side in ipairs({-1,1}) do
 for i=1,4 do
  local m=Forest.decorative(i,V(side*(24+i*5),0,5-i*6),.8,side*i,false);m.Parent=stage
 end
end
local function build(id,x,y,z,yaw)
 local m=Build.make(id);m:PivotTo(CFrame.new(x,y,z)*CFrame.Angles(0,yaw or 0,0));m.Parent=stage
end
build("campfire",-11,0,-3,0)
build("wood_foundation",-23,0,-18,0)
build("wood_wall",-23,2.8,-24,0)
build("wood_wall",-29,2.8,-18,math.pi/2)
build("wood_roof",-23,14,-18,0)
-- Real Roblox rigs; basic clothing colors distinguish roles without invented class armor.
local roles={
 -- role, weapon, x, elevation, z, palette, armor, facing, avatar source
 {"Warrior","abissalite_sword",0,0,2,C(80,99,125),true,-9,1},
 {"Assassin","iron_daggers",-6,0,1,C(54,57,68),false,20,156},
 {"Smasher","abissalite_maul",-9.0,2.1,-5,C(114,81,57),true,14,2},
 {"Ranger","wood_bow",6,0,1,C(71,112,66),false,-24,3},
 {"Mage","ruby_staff",-1,3.0,-7,C(126,45,62),false,9,4},
 {"Summoner","bee_scroll",9,2.1,-5,C(172,136,69),false,-12,5},
}
-- A static pose is solved explicitly from Motor6D bind frames. No physics,
-- animation playback or humanoid pivot assumptions affect the screenshot.
local angles={
 {RightShoulder={-68,0,27},RightElbow={-25,0,0},LeftShoulder={-18,0,-22},Waist={0,12,0},RightHip={-13,0,7},LeftHip={11,0,-8}},
 {RightShoulder={-40,0,47},LeftShoulder={-45,0,-45},RightElbow={-28,0,0},LeftElbow={-27,0,0},Waist={17,-12,0},RightHip={-27,0,13},LeftHip={-12,0,-12},RightKnee={36,0,0},LeftKnee={32,0,0}},
 {RightShoulder={-95,0,25},RightElbow={-30,0,0},LeftShoulder={-50,0,-23},LeftElbow={-45,0,0},RightHip={-12,0,10},LeftHip={12,0,-10}},
 {LeftShoulder={-80,0,-18},LeftElbow={-12,0,0},RightShoulder={-75,0,32},RightElbow={-80,0,0},Waist={0,-20,0},RightHip={-8,0,9},LeftHip={8,0,-9}},
 {RightShoulder={-61,0,32},RightElbow={-48,0,0},LeftShoulder={-30,0,-45},LeftElbow={-18,0,0},RightHip={-9,0,9},LeftHip={9,0,-9}},
 {RightShoulder={-58,0,15},RightElbow={-66,0,0},LeftShoulder={-65,0,-28},LeftElbow={-38,0,0},Waist={0,-9,0}},
}
local function hold(m,id,left,direction,depth)
 local hand=m:FindFirstChild(if left then "LeftHand" else "RightHand")
 if not hand then return end
 local item=Models.make(id);item.Name="Held_"..id
 local pos=hand.Position+V(0,0,depth or .12)
 local up=direction.Unit
 local right=up:Cross(V(0,0,1)).Unit
 item:PivotTo(CFrame.fromMatrix(pos,right,up,right:Cross(up)))
 item.Parent=m
end
local function makeActor(r,i,owner)
 local d
 local ok,result=pcall(function() return P:GetHumanoidDescriptionFromUserIdAsync(r[9]) end)
 if ok and result then d=result else d=Instance.new("HumanoidDescription") end
 -- Standard-size body, genuine Roblox clothes/hair when available.
 d.Head=0;d.Torso=0;d.LeftArm=0;d.RightArm=0;d.LeftLeg=0;d.RightLeg=0
 d.HeightScale=1;d.WidthScale=1;d.DepthScale=1;d.HeadScale=1;d.BodyTypeScale=0;d.ProportionScale=0
 pcall(function()
  local allowed={}
  for _,a in ipairs(d:GetAccessories(true)) do
   if #allowed<2 and (a.AccessoryType==Enum.AccessoryType.Hair or a.AccessoryType==Enum.AccessoryType.Hat) then table.insert(allowed,a) end
  end
  d:SetAccessories(allowed,true)
 end)
 local skin=({C(223,177,132),C(159,108,74),C(237,192,143)})[(i-1)%3+1]
 d.HeadColor=skin;d.LeftArmColor=skin;d.RightArmColor=skin;d.TorsoColor=r[6];d.LeftLegColor=C(52,56,61);d.RightLegColor=C(52,56,61)
 local good,m=pcall(function() return P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) end)
 d:Destroy()
 if not good or not m then
  local fallback=Instance.new("HumanoidDescription");fallback.TorsoColor=r[6]
  m=P:CreateHumanoidModelFromDescriptionAsync(fallback,Enum.HumanoidRigType.R15);fallback:Destroy()
 end
 m.Name=r[1]
 local h=m:FindFirstChildOfClass("Humanoid");h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.AutoRotate=false
 local motors,accessories={},{}
 for _,v in ipairs(m:GetDescendants()) do
  if v:IsA("BaseScript") then v:Destroy()
  elseif v:IsA("BasePart") then v.Anchored=true;v.CanCollide=false;v.CanTouch=false;v.CanQuery=false
  elseif v:IsA("Motor6D") then table.insert(motors,v)
  elseif v:IsA("Weld") and v.Name=="AccessoryWeld" then table.insert(accessories,v) end
 end
 local root=m:FindFirstChild("HumanoidRootPart")
 root.CFrame=CFrame.new(r[3],0,r[5])*CFrame.Angles(0,math.rad(180+r[8]),0)
 local seen={[root]=true}
 for _=1,20 do
  for _,j in ipairs(motors) do
   if j.Part0 and j.Part1 and seen[j.Part0] and not seen[j.Part1] then
    local a=angles[i][j.Name] or {0,0,0}
    j.Part1.CFrame=j.Part0.CFrame*j.C0*CFrame.Angles(math.rad(a[1]),math.rad(a[2]),math.rad(a[3]))*j.C1:Inverse()
    seen[j.Part1]=true
   end
  end
 end
 for _,j in ipairs(accessories) do
  if j.Part0 and j.Part1 then
   if seen[j.Part0] then j.Part1.CFrame=j.Part0.CFrame*j.C0*j.C1:Inverse()
   elseif seen[j.Part1] then j.Part0.CFrame=j.Part1.CFrame*j.C1*j.C0:Inverse() end
  end
 end
 local bottom=math.huge
 for _,name in ipairs({"LeftFoot","RightFoot","LeftLowerLeg","RightLowerLeg"}) do
  local q=m:FindFirstChild(name)
  if q then
   local f=q.CFrame;local s=q.Size
   local half=(math.abs(f.RightVector.Y)*s.X+math.abs(f.UpVector.Y)*s.Y+math.abs(f.LookVector.Y)*s.Z)/2
   bottom=math.min(bottom,q.Position.Y-half)
  end
 end
 if bottom==math.huge then bottom=select(1,m:GetBoundingBox()).Position.Y-2.5 end
 local rise=r[4]
 if rise>0 then part("Raised grassy bank",V(5.4,rise,5.5),CFrame.new(r[3],rise/2,r[5]),C(94,113,68),Enum.Material.Grass) end
 local shift=V(0,rise-bottom+.06,0)
 for _,q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then q.CFrame+=shift end end
 m.Parent=stage
 if r[7] then Armor.apply(m,{head="iron_helmet",chest="iron_chestplate",legs="iron_leggings"}) end
 for _,q in ipairs(m:GetDescendants()) do if q:IsA("BasePart") then q.Anchored=true end end
 if i==1 then hold(m,r[2],false,V(.8,.6,0))
 elseif i==2 then hold(m,r[2],false,V(-.8,-.6,0));hold(m,r[2],true,V(.8,.6,0))
 elseif i==3 then hold(m,r[2],false,V(-.45,.89,0))
 elseif i==4 then hold(m,r[2],true,V(0,1,0))
 elseif i==5 then hold(m,r[2],false,V(-.2,.98,0))
 else hold(m,r[2],false,V(0,1,.45),.35) end
end
local folder=Instance.new("Folder");folder.Name="WildsBees";folder.Parent=workspace
local bee=Instance.new("Model");bee.Name="SummonedBee";bee.Parent=folder
local body=Instance.new("Part");body.Name="BeeBody";body.Size=V(.1,.1,.1);body.Transparency=1;body.Anchored=true;body.CanCollide=false;body.CFrame=CFrame.new(11,9,-5)*CFrame.Angles(0,math.pi,0);body.Parent=bee
local owner=P:GetPlayers()[1] or P.PlayerAdded:Wait()
for i,r in ipairs(roles) do
 local ok,err=pcall(makeActor,r,i,owner);if not ok then warn("Photo actor",r[1],err) end
end
workspace:SetAttribute("PhotoReady",true)
