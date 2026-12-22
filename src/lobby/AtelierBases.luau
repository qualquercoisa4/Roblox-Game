-- Build fresh instances. No edits to live equipment, templates or NPCs.
local RS=game:GetService("ReplicatedStorage")
local Art=require(RS:WaitForChild("AtelierArt"))
local Items=require(RS:WaitForChild("ItemModels"))
local Kit=require(RS:WaitForChild("BuildModels"))
local Skins=require(RS:WaitForChild("CosmeticVisuals"))
local Armor=require(RS:WaitForChild("AtelierArmor"))
local Cosmetics=require(RS:WaitForChild("CreatureCosmetics"))
local C=require(RS:WaitForChild("CreatureModels"))
local King=require(RS:WaitForChild("ForestKingArt"))
local FX=require(RS:WaitForChild("AtelierFX"))
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local Bases={}
local sculpt=require(RS:WaitForChild("AtelierSculpt"))
local skeleton=require(RS:WaitForChild("SkeletonTemplate"))()

-- Viewports do not simulate welds. Bake each articulated group in its rest pose.
local function bake(g,parent)
 local cf=(parent or CFrame.identity)*g.offset
 for _,p in ipairs(g.root:GetChildren()) do
  if p:IsA("BasePart") then p.CFrame=cf*p.CFrame end
 end
 g.root.CFrame=cf
 return cf
end
local function creature(m,id,item)
 if id=="king" then local king=King.forestKing(); Cosmetics.paint(king,item); Cosmetics.decorate(king,item); king.Parent=m; return
 elseif id=="warrior" then local warrior=C.warrior(Vector3.zero); Cosmetics.paint(warrior,item); Cosmetics.decorate(warrior,item); warrior.Parent=m
 elseif id=="bee" or id=="bee_summon" then
  local bee,wings=C.bee(); Cosmetics.paint(bee,item); Cosmetics.decorate(bee,item)
  for s,w in pairs(wings) do w:PivotTo(F(s*.48,.57,-.46)*R(0,-s*.2,s*.48)) end
  bee.Parent=m; return
 elseif id=="hare" or id=="boar" then
  local r=(if id=="hare" then C.makeHare else C.makeBoar)(m,.4,true)
  Cosmetics.paint(m,item); Cosmetics.decorate(m,item,r)
  local body=bake(r.body)
  local head=bake(r.head,body)
  for _,g in ipairs(r.ears) do bake(g,head) end
  for _,g in ipairs(r.legs) do bake(g,body) end
  if r.tail then bake(r.tail,body) end
 elseif id=="skeleton" or id=="frozen_skeleton" then
  local r=C.makeSkeleton(m,id=="frozen_skeleton",skeleton)
  Cosmetics.paint(m,item); Cosmetics.decorate(m,item,r)
  for _,g in ipairs({r.torso,r.head,r.la,r.rl,r.ll}) do bake(g) end
  local arm=bake(r.ra)
  if r.sword then bake(r.sword,arm) end
 elseif id=="carnivore" then
  local r=C.makeCarnivore(m,true)
  Cosmetics.paint(m,item); Cosmetics.decorate(m,item,r)
  bake(r.head); bake(r.upper,F(0,.16,.85)*R(.32,0,0)); bake(r.lower,F(0,-.16,.85)*R(-.32,0,0))
  local last=V(0,8,0)
  for j,g in ipairs(r.stem) do
   local t=j/#r.stem
   local point=V(1.6*math.sin(t*pi),8-6.9*t,1.8*t)
   g.p.Size=V((point-last).Magnitude+.16,1.16-.52*t,1.16-.52*t)
   g.p.CFrame=CFrame.lookAt((last+point)/2,point,Vector3.zAxis)*R(0,pi/2,0)
   g.leaf.CFrame=F(point)*R(.45,j*2.4,.35)*F(0,0,-1.1)
   last=point
  end
 elseif id=="slime" then C.makeSlime(m,.4,true); Cosmetics.paint(m,item)
 else local rig=C.makeUndergroundSlime(m,id,if id=="cave_slime" then "coal" else nil); Cosmetics.paint(m,item); Cosmetics.decorate(m,item,rig) end
end

function Bases.mount(m,item)
 local c,i,id=item.category,item.index,item.base
 local a,b,e=Art.palette(item)
 local base,trim,accent=Color3.fromHex(a),Color3.fromHex(b),Color3.fromHex(e)
 local skin=m
 if c==1 then
  local piece=Kit.make(item.piece or id.."_wall",true); Skins.build(piece,item); piece.Parent=m; return
 elseif c==3 then
  local weapon=Items.make(id,false); Skins.weapon(weapon,item); weapon.Parent=m; return
 elseif c==2 then
  local rig=Armor.mannequin(); rig.Parent=m
  skin=Armor.fit(rig,id)
  if id=="iron" then
   Skins.armor(skin,item)
   for _,p in ipairs(m:GetDescendants()) do
    if p:IsA("Weld") then p:Destroy() elseif p:IsA("BasePart") then p.Anchored=true; p.CFrame=R(0,pi,0)*p.CFrame end
   end
   return
  end
 elseif c==4 then
  creature(m,id,item)
  for _,p in ipairs(m:GetDescendants()) do
   if p:IsA("Weld") then p:Destroy()
   elseif p:IsA("BasePart") then p.Anchored=true; p.CFrame=R(0,pi,0)*p.CFrame end
  end
  return
 else return FX.preview(m,item,accent) end
 for _,p in ipairs(skin:GetDescendants()) do
  if p:IsA("Weld") then p:Destroy()
  elseif p:IsA("BasePart") then
   p.Anchored=true
   if p.Transparency==1 then continue end
   if c==1 and i==7 then
    if p.Name=="Masonry" then
     p.Material=Enum.Material.Brick
     p.Color=base:Lerp(Color3.fromRGB(224,120,80),.18+.16*math.sin(p.Position.X*3+p.Position.Y*5+p.Position.Z))
     p.Size-=V(.045,.055,0)
     continue
    elseif p.Name=="MortarBacking" then
     p.Color=Color3.fromRGB(213,193,164); p.Material=Enum.Material.Concrete
     continue
    end
   end
   local old=p.Color
   local _,_,v=old:ToHSV()
   local n=p.Name
   local luminous=p.Material==Enum.Material.Neon
   local detail=n:find("Trim") or n:find("Guard") or n:find("Frame") or n=="Lintel" or n=="Sill" or n=="Brace"
   local col=if detail or v>.72 then trim else base
   if id=="abyss_slime" then
    if n=="CrystalFacet" or n=="CrystalTip" or n=="CoreInner" then col=accent
    elseif luminous then col=trim
    elseif n=="CoreCage" then col=base
    else col=base:Lerp(Color3.new(),.58) end
   elseif luminous then col=if n=="Blade" or n=="TCrystal" then base else accent
   elseif c==4 and v<.22 then col=old
   elseif id=="king" and old.G>old.R then col=trim
   elseif c==1 and n=="DoorBoard" then col=base:Lerp(trim,.45)
   elseif c==3 and n=="BladeEdge" then col=trim
   end
   p.Color=col:Lerp(Color3.new(),if luminous then 0 else .56*(1-v)):Lerp(old,.06)
  end
 end
 if item.remodel then sculpt(m,item,base,trim,accent) end
 -- Rotate about world up, independent of the first facet or an imported pivot.
 if c==2 or c==4 then
  local turn=R(0,pi,0)
  for _,p in ipairs(m:GetDescendants()) do
   if p:IsA("BasePart") then p.CFrame=turn*p.CFrame end
  end
 end
end
return Bases

