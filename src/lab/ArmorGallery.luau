-- Weapons Lab only: six snow displays plus the desert outfit showcase.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local ArmorModels=require(RS:WaitForChild("ArmorModels"))
local Items=require(RS:WaitForChild("Items"))
local G={}
local V=Vector3.new
local C=Color3.fromRGB
local function fallback()
 -- If Roblox avatar generation is unavailable, still show an anatomically
 -- segmented, correctly named R15 body rather than an R6 block avatar.
 local m=Instance.new("Model"); m.Name="R15Showcase"
 local dark=C(103,111,121)
 local function limb(name,size,offset)
  local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Color=dark; p.Material=Enum.Material.SmoothPlastic
  p.CFrame=CFrame.new(offset); p.Parent=m; return p
 end
 limb("HumanoidRootPart",V(2,2,1),V(0,0,0)).Transparency=1
 limb("LowerTorso",V(2,1,1),V(0,-.45,0))
 limb("UpperTorso",V(2,1.5,1),V(0,.70,0))
 limb("Head",V(1.15,1.15,1.15),V(0,2.14,0))
 for _,side in ipairs({-1,1}) do
  local prefix=if side==-1 then "Left" else "Right"
  limb(prefix.."UpperArm",V(.75,1,.75),V(side*1.40,.64,0))
  limb(prefix.."LowerArm",V(.70,1,.70),V(side*1.40,-.34,0))
  limb(prefix.."Hand",V(.70,.36,.70),V(side*1.40,-1.07,0))
  limb(prefix.."UpperLeg",V(.86,1.10,.86),V(side*.50,-1.56,0))
  limb(prefix.."LowerLeg",V(.80,1.10,.80),V(side*.50,-2.62,0))
  limb(prefix.."Foot",V(.80,.35,1.05),V(side*.50,-3.36,-.14))
 end
 m.PrimaryPart=m:FindFirstChild("HumanoidRootPart"); return m
end
function G.build(parent)
 local template
 local ok,avatar=pcall(function()
  local desc=Instance.new("HumanoidDescription")
  local rig=Players:CreateHumanoidModelFromDescriptionAsync(desc,Enum.HumanoidRigType.R15)
  desc:Destroy()
  return rig
 end)
 if ok and avatar then template=avatar; template.Archivable=true else template=fallback() end
 local gallery=Instance.new("Folder"); gallery.Name="ClassArmorShowcase"; gallery.Parent=parent
 for n,key in ipairs(Items.ArmorOrder) do
  local set=Items.ArmorSets[key]
  -- All six models sit directly on snow, facing the centre of the arena.
  local x=if key=="desert" then 22 else -43+(n-3.5)*4.7
  local statue=template:Clone(); statue.Name="R15_"..key
  for _,obj in ipairs(statue:GetDescendants()) do
   if obj:IsA("BasePart") then
    obj.Anchored=true; obj.CanCollide=false; obj.CanTouch=false; obj.CanQuery=false
    if obj.Name=="HumanoidRootPart" then obj.Transparency=1 end
   elseif obj:IsA("Script") or obj:IsA("LocalScript") then obj:Destroy() end
  end
  local hum=statue:FindFirstChildOfClass("Humanoid")
  if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None; hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff; hum.AutoRotate=false end
  statue:PivotTo(CFrame.new(x,5,if key=="desert" then -21 else 30))
  local bottom=math.huge
  for _,footName in ipairs({"LeftFoot","RightFoot"}) do
   local foot=statue:FindFirstChild(footName)
   if foot then bottom=math.min(bottom,foot.Position.Y-foot.Size.Y*.5) end
  end
  if bottom==math.huge then bottom=statue:GetPivot().Position.Y-3 end
  -- Lift the display above the snow so the full leg armor is visible.
  statue:PivotTo(statue:GetPivot()+V(0,2.8-bottom,0))
  statue.Parent=gallery
  local gear={head=set.head,chest=set.chest,legs=set.legs}
  local success,err=pcall(ArmorModels.apply,statue,gear)
  if key=="desert" then ArmorModels.applyBracelet(statue,true) end
  if not success then warn("Weapons Lab armor mannequin "..key..": "..tostring(err)) end
  -- Freeze the fitted shells too; no moving welds or collision work.
  for _,obj in ipairs(statue:GetDescendants()) do
   if obj:IsA("BasePart") then obj.Anchored=true; obj.CanCollide=false; obj.CanTouch=false; obj.CanQuery=false end
  end
 end
 template:Destroy()
end
return G