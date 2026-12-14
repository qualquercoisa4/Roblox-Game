-- Private recording stage. No production systems, data stores or teleport calls.
local Players=game:GetService("Players")
Players.CharacterAutoLoads=false
local RS=game:GetService("ReplicatedStorage")
local templates=Instance.new("Folder");templates.Name="TrailerAvatarTemplates";templates.Parent=RS
-- Use real platform avatar descriptions, not hand-built body parts. The owner's
-- own avatar is the first explorer; two Roblox-owned profile avatars are the companions.
local function avatarDescription(id)
 local ok,d=pcall(function() return Players:GetHumanoidDescriptionFromUserIdAsync(id) end)
 if not ok or not d then d=Instance.new("HumanoidDescription") end
 -- Keep identity, clothes, body and facial assets. Limit hats/hair to avoid blocking shots.
 pcall(function()
  local allowed={}
  for _,a in ipairs(d:GetAccessories(true)) do
   if #allowed<3 and (a.AccessoryType==Enum.AccessoryType.Hair or a.AccessoryType==Enum.AccessoryType.Hat or a.AccessoryType==Enum.AccessoryType.Face) then
    table.insert(allowed,a)
   end
  end
  d:SetAccessories(allowed,true)
 end)
 d.HeightScale=1; d.WidthScale=1; d.DepthScale=1; d.HeadScale=1
 return d
end
local function prepareCast(owner)
 local colors={Color3.fromRGB(66,104,82),Color3.fromRGB(118,88,61),Color3.fromRGB(73,85,124)}
 for i,id in ipairs({owner.UserId,156,1}) do
  local d=avatarDescription(id)
  -- Real official dynamic heads, so companions can blink and emote.
  if i>1 then d.Head=if i==2 then 10638267973 else 10723855306;d.Face=0 end
  local ok,m=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) end)
  if ok and m and not m:FindFirstChildWhichIsA("FaceControls",true) then
   d.Head=10638267973;d.Face=0
   local faceOK,faceModel=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(d,Enum.HumanoidRigType.R15) end)
   if faceOK and faceModel then m:Destroy();m=faceModel end
  end
  if not ok or not m then
   local fallback=Instance.new("HumanoidDescription")
   fallback.TorsoColor=colors[i];fallback.LeftArmColor=Color3.fromRGB(218,168,117);fallback.RightArmColor=fallback.LeftArmColor
   fallback.LeftLegColor=Color3.fromRGB(57,62,69);fallback.RightLegColor=fallback.LeftLegColor
   fallback.HeadColor=fallback.LeftArmColor;fallback.Head=10638267973
   local fallbackOK,fallbackModel=pcall(function() return Players:CreateHumanoidModelFromDescriptionAsync(fallback,Enum.HumanoidRigType.R15) end)
   if fallbackOK and fallbackModel then m=fallbackModel else fallback.Head=0;m=Players:CreateHumanoidModelFromDescriptionAsync(fallback,Enum.HumanoidRigType.R15) end
   fallback:Destroy()
  end
  d:Destroy()
  m.Name="Explorer"..i
  for _,x in ipairs(m:GetDescendants()) do
   if x:IsA("BaseScript") then x:Destroy()
   elseif x:IsA("BasePart") then x.Anchored=x.Name=="HumanoidRootPart";x.CanCollide=false;x.CanTouch=false;x.CanQuery=false;x.Massless=true
   end
  end
  local humanoid=m:FindFirstChildOfClass("Humanoid")
  humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
  humanoid.AutoRotate=false
  m.Parent=templates
 end
 templates:SetAttribute("Ready",true)
end
task.spawn(function()
 local owner=Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
 prepareCast(owner)
end)
local terrain=workspace.Terrain
terrain:Clear()
local function smooth(t) t=math.clamp(t,0,1); return t*t*(3-2*t) end
local function mountain(x,z)
 local plateau=(1-smooth((math.abs(x)-23)/57))*smooth((z+32)/24)*(1-smooth((z-38)/75))
 local h=4+32*plateau
 local valley=smooth((math.abs(x)-27)/32)+smooth((-z-13)/30)
 return h+math.noise(x/67,z/59,3.2)*14*math.clamp(valley,0,1)+math.noise(x/27,z/34,8)*5*math.clamp(valley,0,1)
end
local function level(x,z)
 return 4+math.noise(x/35,z/48,2.3)*5*smooth((math.sqrt(x*x+z*z)-32)/30)
end
local function landscape(cx,width,heightFn,maxY)
 local step=4
 local x0=cx-width/2; local z0=-width/2; local y0=-16
 local nx=width/step; local ny=(maxY-y0)/step
 -- Write in narrow strips to bound memory.
 for ix=0,nx-1,8 do
  local n=math.min(8,nx-ix); local mats,occ={},{}
  for i=1,n do
   mats[i]={};occ[i]={}
   for j=1,ny do mats[i][j]={};occ[i][j]={} end
   for k=1,nx do
    local x=x0+(ix+i-.5)*step; local z=z0+(k-.5)*step
    local h=heightFn(x-cx,z)
    for j=1,ny do
     local bottom=y0+(j-1)*step; local fill=math.clamp((h-bottom)/step,0,1)
     occ[i][j][k]=fill
     mats[i][j][k]=if fill==0 then Enum.Material.Air elseif h-bottom<5 then Enum.Material.Grass elseif h-bottom<15 then Enum.Material.Ground else Enum.Material.Rock
    end
   end
  end
  terrain:WriteVoxels(Region3.new(Vector3.new(x0+ix*step,y0,z0),Vector3.new(x0+(ix+n)*step,maxY,z0+width)),step,mats,occ)
  task.wait()
 end
end
landscape(0,320,mountain,80)
landscape(360,192,level,32)
landscape(1440,192,level,32)
workspace:SetAttribute("TrailerReady",true)
