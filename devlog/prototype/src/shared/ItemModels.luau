local Models={}
local function part(m,name,size,cf,color,mat,shape)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf
 p.Color=color; p.Material=mat; p.Shape=shape or Enum.PartType.Block
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
 p.Massless=true; p.CastShadow=false; p.Parent=m
 return p
end
local wood=Color3.fromRGB(112,77,49)
local steel=Color3.fromRGB(149,157,154)
local dark=Color3.fromRGB(75,83,83)
local function wedge(m,name,size,cf,color,mat)
 local p=Instance.new("WedgePart"); p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color; p.Material=mat
 p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false; p.Massless=true; p.CastShadow=false; p.Parent=m
 return p
end
function Models.make(kind)
 local m=Instance.new("Model"); m.Name=kind
 local function p(name,size,x,y,z,color,mat,shape)
  return part(m,name,size,CFrame.new(x,y,z),color,mat,shape)
 end
 local root
 if kind=="wood" then
  root=p("Log",Vector3.new(2.1,.62,.62),0,0,0,wood,Enum.Material.Wood,Enum.PartType.Cylinder)
  for _,x in ipairs({-1.06,1.06}) do p("End",Vector3.new(.04,.55,.55),x,0,0,Color3.fromRGB(192,155,99),Enum.Material.Wood,Enum.PartType.Cylinder) end
 elseif kind=="backpack" then
  root=p("Bag",Vector3.new(1.75,2.15,.82),0,0,0,Color3.fromRGB(92,106,72),Enum.Material.Fabric)
  p("Flap",Vector3.new(1.83,.68,.93),0,.78,.03,Color3.fromRGB(118,126,83),Enum.Material.Fabric)
  p("Pocket",Vector3.new(1.24,.74,.25),0,-.42,.52,Color3.fromRGB(114,87,60),Enum.Material.Fabric)
  for _,x in ipairs({-.57,.57}) do
   p("Strap",Vector3.new(.17,2.05,.12),x,0,.51,wood,Enum.Material.Fabric)
   p("Buckle",Vector3.new(.22,.24,.14),x,.32,.6,steel,Enum.Material.Metal)
  end
 else
  -- Deliberately primitive placeholders for this retrospective variant.
  local gray=Color3.fromRGB(135,135,135)
  local brown=Color3.fromRGB(115,79,45)
  if kind=="sword" then
   root=p("Handle",Vector3.new(.32,1.05,.32),0,.3,0,brown,Enum.Material.SmoothPlastic)
   p("Guard",Vector3.new(1,.24,.35),0,.9,0,gray,Enum.Material.SmoothPlastic)
   p("Blade",Vector3.new(.45,2.5,.28),0,2.15,0,gray,Enum.Material.SmoothPlastic)
  else
   root=p("Handle",Vector3.new(.3,2.75,.3),0,.8,0,brown,Enum.Material.SmoothPlastic)
   if kind=="axe" then
    p("Head",Vector3.new(1.25,.85,.38),.48,1.8,0,gray,Enum.Material.SmoothPlastic)
   else
    p("Head",Vector3.new(1.9,.32,.32),0,1.95,0,gray,Enum.Material.SmoothPlastic)
   end
  end
 end
 m.PrimaryPart=root
 root.PivotOffset=root.CFrame:ToObjectSpace(CFrame.new())
 return m
end
function Models.attach(kind,limb,offset,name)
 local m=Models.make(kind); m.Name=name
 m:PivotTo(limb.CFrame*offset)
 for _,p in ipairs(m:GetChildren()) do
  if p:IsA("BasePart") then
   local weld=Instance.new("WeldConstraint"); weld.Part0=limb; weld.Part1=p; weld.Parent=p
   p.Anchored=false
  end
 end
 m.Parent=limb.Parent
 return m
end
return Models
