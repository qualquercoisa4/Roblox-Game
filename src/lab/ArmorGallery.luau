-- Weapons Lab only: six static R15 armor showcases using the actual equipment meshes.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local ArmorModels=require(RS:WaitForChild("ArmorModels"))
local Items=require(RS:WaitForChild("Items"))
local G={}
local V=Vector3.new
local C=Color3.fromRGB
local colors={iron=C(171,194,202),heavy=C(115,154,207),rogue=C(184,144,105),mage=C(171,127,224),hunter=C(117,186,130),necro=C(185,197,164)}
local function block(parent,name,pos,size,color,material)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos; p.Anchored=true; p.CanCollide=true; p.CanTouch=false; p.CanQuery=true
 p.Color=color; p.Material=material or Enum.Material.SmoothPlastic; p.Parent=parent; return p
end
local function label(part,title,bonus)
 local gui=Instance.new("SurfaceGui"); gui.Name="ClassLabel"; gui.Face=Enum.NormalId.Front; gui.CanvasSize=Vector2.new(540,170); gui.LightInfluence=0; gui.Parent=part
 local name=Instance.new("TextLabel"); name.BackgroundTransparency=1; name.Size=UDim2.new(1,-16,.56,0); name.Position=UDim2.fromOffset(8,5); name.Text=title
 name.TextColor3=C(240,244,235); name.TextScaled=true; name.Font=Enum.Font.GothamBold; name.Parent=gui
 local bonusLabel=Instance.new("TextLabel"); bonusLabel.BackgroundTransparency=1; bonusLabel.Size=UDim2.new(1,-22,.34,0); bonusLabel.Position=UDim2.new(0,11,.60,0)
 bonusLabel.Text=bonus; bonusLabel.TextColor3=C(190,206,194); bonusLabel.TextScaled=true; bonusLabel.TextWrapped=true; bonusLabel.Font=Enum.Font.Gotham; bonusLabel.Parent=gui
end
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
 block(gallery,"GalleryWalkway",V(0,.06,38),V(102,.35,14),C(46,53,61),Enum.Material.Slate)
 for n,key in ipairs(Items.ArmorOrder) do
  local set=Items.ArmorSets[key]; local x=(n-3.5)*16
  local stand=Instance.new("Model"); stand.Name="Showcase_"..key; stand.Parent=gallery
  local accent=colors[key] or C(190,190,190)
  block(stand,"Pedestal",V(x,.64,37),V(11.4,1.0,8.7),C(54,60,67),Enum.Material.Slate)
  block(stand,"FrontTrim",V(x,1.10,32.61),V(11.2,.12,.18),accent,Enum.Material.Neon)
  block(stand,"BackWall",V(x,5.65,41.5),V(11.4,9,.65),C(42,50,58),Enum.Material.Slate)
  block(stand,"BackLightStrip",V(x,8.7,41.08),V(10.2,.13,.18),accent,Enum.Material.Neon)
  local pedestalLabel=block(stand,"Nameplate",V(x,.93,32.20),V(9.9,1.5,.20),C(25,30,38),Enum.Material.Metal)
  pedestalLabel.CanCollide=false; label(pedestalLabel,set.name,set.bonus)
  local statue=template:Clone(); statue.Name="R15_"..key; statue.Parent=stand
  for _,obj in ipairs(statue:GetDescendants()) do
   if obj:IsA("BasePart") then
    obj.Anchored=true; obj.CanCollide=false; obj.CanTouch=false; obj.CanQuery=false
    if obj.Name=="HumanoidRootPart" then obj.Transparency=1 end
   elseif obj:IsA("Script") or obj:IsA("LocalScript") then obj:Destroy() end
  end
  local hum=statue:FindFirstChildOfClass("Humanoid")
  if hum then hum.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None; hum.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff; hum.AutoRotate=false end
  statue:PivotTo(CFrame.new(x,4.68,37))
  local gear={head=set.head,chest=set.chest,legs=set.legs}
  local success,err=pcall(ArmorModels.apply,statue,gear)
  if not success then warn("Weapons Lab armor mannequin "..key..": "..tostring(err)) end
  local lamp=block(stand,"DisplayLight",V(x,9.50,35.5),V(.45,.3,.45),accent,Enum.Material.Neon); lamp.CanCollide=false
  local spot=Instance.new("SpotLight"); spot.Face=Enum.NormalId.Bottom; spot.Angle=70; spot.Brightness=1.6; spot.Range=16; spot.Color=accent; spot.Shadows=false; spot.Parent=lamp
 end
 template:Destroy()
end
return G