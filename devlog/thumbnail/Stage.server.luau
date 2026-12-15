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
L.ClockTime=16.6;L.Brightness=2.2;L.Ambient=C(116,125,137);L.OutdoorAmbient=C(145,151,155)
L.GlobalShadows=true;L.ExposureCompensation=0;L.EnvironmentDiffuseScale=.6;L.EnvironmentSpecularScale=.25
local atm=Instance.new("Atmosphere");atm.Density=.23;atm.Offset=.15;atm.Color=C(207,222,232);atm.Decay=C(149,171,163);atm.Glare=.05;atm.Haze=.6;atm.Parent=L
workspace.Terrain:Clear()
workspace.Terrain:FillBlock(CFrame.new(0,-8,0),V(240,16,240),Enum.Material.Grass)
local function part(name,size,cf,color,material)
 local q=Instance.new("Part");q.Name=name;q.Size=size;q.CFrame=cf;q.Color=color;q.Material=material or Enum.Material.SmoothPlastic;q.Anchored=true;q.CanCollide=false;q.Parent=stage;return q
end
for x=-70,70,14 do
 for z=-72,-18,14 do
  if math.abs(x)>11 or z< -35 then
   local m=Forest.decorative(rng:NextInteger(1,4),V(x+rng:NextNumber(-3,3),0,z+rng:NextNumber(-3,3)),rng:NextNumber(.7,1.05),rng:NextNumber(0,6.28),false);m.Parent=stage
  end
 end
end
for _,side in ipairs({-1,1}) do
 for i=1,4 do
  local m=Forest.decorative(i,V(side*(17+i*5),0,5-i*6),.8,side*i,false);m.Parent=stage
 end
end
local function build(id,x,y,z,yaw)
 local m=Build.make(id);m:PivotTo(CFrame.new(x,y,z)*CFrame.Angles(0,yaw or 0,0));m.Parent=stage
end
build("campfire",-10,0,1,0)
build("wood_foundation",-19,0,-13,0)
build("wood_wall",-19,2.8,-19,0)
build("wood_wall",-25,2.8,-13,math.pi/2)
build("wood_roof",-19,14,-13,0)
-- Real Roblox rigs; basic clothing colors distinguish roles without invented class armor.
local roles={
 {"Warrior","abissalite_sword",-2.5,2,0,C(80,99,125),true,15},
 {"Assassin","iron_daggers",3.4,2,0,C(54,57,68),false,-12},
 {"Smasher","abissalite_maul",-7.0,2,-4,C(114,81,57),true,12},
 {"Ranger","wood_bow",7.6,2,-4,C(71,112,66),false,-17},
 {"Mage","ruby_staff",-2.7,2,-6.5,C(126,45,62),false,8},
 {"Summoner","bee_scroll",2.8,2,-6.5,C(172,136,69),false,-8},
}
local function setJoint(m,name,rx,ry,rz)
 for _,j in ipairs(m:GetDescendants()) do
  if j:IsA("Motor6D") and j.Name==name then j.C0=j.C0*CFrame.Angles(math.rad(rx),math.rad(ry),math.rad(rz));return end
 end
end
local function hold(m,id,left,tilt)
 local hand=m:FindFirstChild(if left then "LeftHand" else "RightHand")
 if not hand then return end
 local item=Models.make(id);item.Name="Held_"..id
 -- Native geometry, oriented for a still portrait rather than gameplay swing.
 item:PivotTo(CFrame.new(hand.Position)*CFrame.Angles(0,math.rad(180),math.rad(tilt or 0)))
 item.Parent=m
end
local function makeActor(r,i,owner)
 local d=Instance.new("HumanoidDescription")
 if i==1 and owner then
  local ok,actual=pcall(function() return P:GetHumanoidDescriptionFromUserIdAsync(owner.UserId) end)
  if ok and actual then d:Destroy();d=actual end
 else
  local skin=({C(223,177,132),C(159,108,74),C(237,192,143)})[(i-1)%3+1]
  d.HeadColor=skin;d.LeftArmColor=skin;d.RightArmColor=skin
  d.TorsoColor=r[6];d.LeftLegColor=C(52,56,61);d.RightLegColor=C(52,56,61)
 end
 local ok,m=pcall(function() return P:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) end)
 d:Destroy()
 if not ok or not m then
  local fallback=Instance.new("HumanoidDescription");fallback.TorsoColor=r[6]
  m=P:CreateHumanoidModelFromDescriptionAsync(fallback,Enum.HumanoidRigType.R15);fallback:Destroy()
 end
 m.Name=r[1];m.Parent=stage
 local h=m:FindFirstChildOfClass("Humanoid");h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.AutoRotate=false
 for _,v in ipairs(m:GetDescendants()) do
  if v:IsA("BaseScript") then v:Destroy()
  elseif v:IsA("BasePart") then v.Anchored=v.Name=="HumanoidRootPart";v.CanCollide=false;v.CanTouch=false;v.CanQuery=false end
 end
 local rise=if i>=3 then 1.6 else 0
 if rise>0 then
  local plinth=part("Grassy ledge",V(4.6,rise,4.2),CFrame.new(r[3],rise/2,r[5]),C(108,119,80),Enum.Material.Grass)
 end
 local pos=V(r[3],rise+h.HipHeight+m.HumanoidRootPart.Size.Y/2,r[5])
 m:PivotTo(CFrame.new(pos)*CFrame.Angles(0,math.rad(180+r[8]),0))
 if r[7] then Armor.apply(m,{head="iron_helmet",chest="iron_chestplate",legs="iron_leggings"}) end
 setJoint(m,"RightShoulder",if i==3 then -70 else -36,0,if i==3 then 22 else 15)
 setJoint(m,"RightElbow",-30,0,0)
 setJoint(m,"LeftShoulder",if i==2 or i==4 or i==6 then -55 else -15,0,-12)
 setJoint(m,"LeftElbow",-26,0,0)
 setJoint(m,"Waist",0,if i%2==0 then 8 else -8,0)
 task.wait(.15)
 if i==4 then hold(m,r[2],true,-10)
 elseif i==2 then hold(m,r[2],false,-35);hold(m,r[2],true,35)
 else hold(m,r[2],false,({-36,0,-20,0,12,-10})[i]) end
end
local folder=Instance.new("Folder");folder.Name="WildsBees";folder.Parent=workspace
local bee=Instance.new("Model");bee.Name="SummonedBee";bee.Parent=folder
local body=Instance.new("Part");body.Name="BeeBody";body.Size=V(.1,.1,.1);body.Transparency=1;body.Anchored=true;body.CanCollide=false;body.CFrame=CFrame.new(5.5,7.5,-6)*CFrame.Angles(0,math.pi,0);body.Parent=bee
local owner=P:GetPlayers()[1] or P.PlayerAdded:Wait()
for i,r in ipairs(roles) do
 local ok,err=pcall(makeActor,r,i,owner);if not ok then warn("Photo actor",r[1],err) end
end
workspace:SetAttribute("PhotoReady",true)
