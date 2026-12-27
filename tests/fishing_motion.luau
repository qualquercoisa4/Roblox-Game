-- Run the actual module selected by the survival build against articulated
-- shoulders, elbows and wrists. Compiling an unused copy cannot satisfy this.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local R=require("@lune/roblox")
local Items=require("../src/shared/Items")
local Fishing=require("../src/shared/FishingRules")
local Gait=require("../src/shared/CharacterGait")
local tree=require("@lune/serde").decode("json",fs.readFile("world.project.json")).tree
local motion=tree.StarterPlayer.StarterPlayerScripts.CharacterMotion
local function run(path,args,...)
 local code=fs.readFile(path)
 return luau.load("return function(Vector3,CFrame,Color3,Instance,Enum,"..args..")\n"..code.."\nend")()(R.Vector3,R.CFrame,R.Color3,R.Instance,R.Enum,...)
end
local Rig=run(tree.ReplicatedStorage.CharacterRig["$path"],"unused")
local C=R.CFrame.new
local function joint(x,y)
 return {Parent=true,Part0={},Part1={},Transform=C(),C0=C(x,y,0),C1=C(),IsA=function(_,name) return name=="Motor6D" end}
end
local j={arm=joint(.8,.6),ls=joint(-.8,.6),rw=joint(0,-1),lw=joint(0,-1),elbow=joint(0,-1),le=joint(0,-1),
 root=joint(0,0),waist=joint(0,0),neck=joint(0,0),run=0,idle=0}
local weld={C0=C(),C1=C(),Part0={},Parent=true}
local part={PivotOffset=C(),FindFirstChildWhichIsA=function() return weld end,IsA=function() return true end}
local function get(self,key) return self[key] end
local guide={Name="Guide",RodJoint=6,GetAttribute=get,IsA=part.IsA}
local tipWeld={C0=C(0,4.68,-.792),C1=C(),Part0=weld.Part0,Part1=guide,Parent=true}
guide.FindFirstChildWhichIsA=function() return tipWeld end
local held={PrimaryPart=part,GetAttribute=get,FindFirstChild=get,GetDescendants=function() return {part,guide} end}
local hr={CFrame=C(),Position=R.Vector3.zero}
local c={GetAttribute=get,FindFirstChild=get,HumanoidRootPart=hr,WildsHeld=held}
local player={Character=c}
local service={WaitForChild=get,LocalPlayer=player,CharacterRig=Rig,CharacterGait=Gait,Items=Items}
local now=100
local Actions=run(motion.Actions["$path"],"game,require,workspace",
 {GetService=function() return service end},function(m) return m end,{GetServerTimeNow=function() return now end})
local function pose(id,age)
 Rig.restore()
 held.Kind=id
 now=100+age
 Actions.apply(c,hr,j,false,0,false,.2,false)
 local elbow=j.elbow.Transform.UpVector
 local arm=j.arm.Transform.UpVector
 assert(arm.Magnitude>.99 and elbow.Magnitude>.99,id)
 return arm,elbow,weld.C0.UpVector
end
c.FishTarget=R.Vector3.new(0,0,-30)
c.FishCastAt=100
for id in pairs(Fishing.rods) do
 local back,_,tip=pose(id,.25)
 local release,_,forward=pose(id,.46)
 assert((back-release).Magnitude>.4 and (tip-forward).Magnitude>.35,id)
 c.FishPull=true
 local reel=pose(id,1.2)
 local tipAtRest=weld.C0:ToObjectSpace(tipWeld.C0)
 c.FishFight=true
 pose(id,1.2)
 assert((weld.C0:ToObjectSpace(tipWeld.C0).Position-tipAtRest.Position).Magnitude>.12,id)
 c.FishFight=nil
 c.FishLift=101.3
 local land=pose(id,1.6)
 assert((reel-land).Magnitude>.06,id)
 c.FishPull=nil; c.FishLift=nil
end
c.FishCastAt=nil
for id,d in pairs(Fishing.weapons) do
 c.WildsSwingItem=id; c.LocalSwordItem=id; c.LocalSwordStart=100; c.WildsSwingAt=100; c.WildsSwingKind="sword"
 c.WildsMaulAt=100; c.WildsMagicAt=100; c.WildsBowAt=100
 local right,left
 for _,age in ipairs({.03,.06,.13,.21,.38,.62,.97}) do
  local arm=pose(id,age)
  right=math.max(right or 0,(arm-R.Vector3.yAxis).Magnitude)
  left=math.max(left or 0,(j.ls.Transform.UpVector-R.Vector3.yAxis).Magnitude)
 end
 assert(math.max(right,left)>.35,id)
end
local armor=run(tree.ReplicatedStorage.ArmorModels["$path"],"game,require",{GetService=function() return service end},function(m) return m end)
for _,slot in ipairs({"head","chest","legs"}) do
 local model=armor.icon(Items.ArmorSets.fisher[slot])
 assert(model.PrimaryPart and #model:GetDescendants()>5)
end
print("Survival rig drew all rods and weapons, fisher armor geometry built")
-- Lune lacks Model:ScaleTo. Capture the requested scale before welding.
local artSource=fs.readFile("src/shared/FishingArt.luau"):gsub("m:ScaleTo%(s%)",'m:SetAttribute("Scale",s)')
local geo=run("src/shared/FacetedGeometry.luau","unused")
local art=luau.load("local G,Items,Rules,Vector3,CFrame,Color3,Instance,Enum,ColorSequence,NumberRange,NumberSequence,NumberSequenceKeypoint=...\n"..artSource:sub(artSource:find("local Art=",1,true),-1))(
 geo,Items,Fishing,R.Vector3,R.CFrame,R.Color3,R.Instance,R.Enum,R.ColorSequence,R.NumberRange,R.NumberSequence,R.NumberSequenceKeypoint)
local silhouettes={}
for _,zone in ipairs(Fishing.order) do
 for tier=1,4 do
  local id=Fishing.id(zone,tier)
  local raw=art.make(id,true)
  local signature={}
  for _,p in ipairs(raw:GetDescendants()) do
   if p:IsA("WedgePart") then table.insert(signature,tostring(p.CFrame.Position)) end
  end
  local shape=table.concat(signature,"/")
  assert(#signature>20 and not silhouettes[shape],id)
  silhouettes[shape]=true
  local cooked=Items.Definitions[id.."_cooked"]
  local roast=art.make(cooked.model,true)
  assert(art.scale(cooked)==art.scale(Items.Definitions[id]))
  if tier>1 then
   art.trophy(roast,cooked)
   assert(roast:GetAttribute("Scale")==art.scale(cooked) and roast.Spine.PalmR)
   assert(not roast.Spine:FindFirstChild("PearlDust"))
  end
 end
 local scale=1
 for tier=2,4 do
  local id=Fishing.id(zone,tier)
  local m=art.make(id,true)
  art.trophy(m,Items.Definitions[id])
  assert(m:GetAttribute("Scale")>scale,id)
  scale=m:GetAttribute("Scale")
  assert(m.Spine.PalmL.Position.X<0 and m.Spine.PalmR.Position.X>0)
  assert(m.Spine.PearlDust.Rate>0)
  assert((m.Spine:FindFirstChildWhichIsA("PointLight")~=nil)==(tier==4))
 end
end
print("21 trophy models, support anchors, size progression and lighting passed")
part.FindFirstChild=get
part.PalmR={CFrame=C(1,-.74,0)}
part.PalmL={CFrame=C(-1,-.74,0)}
held.FishRest=C(0,-.14,-1.54)
c.WildsCooking=true; c.WildsCookingAt=100
pose("fish_snow_4",.4)
assert(weld.C0.Y<-.5)
c.WildsCooking=nil; c.WildsEatingAt=100
pose("fish_snow_4_cooked",.38)
assert(weld.C0.Y>.4)
c.WildsEatingAt=nil
pose("fish_snow_4_cooked",2)
assert(weld.C0==held.FishRest)
print("Two-handed campfire, bite and return poses passed")
-- Compare both side projections before fitting the relief to its board.
local build=luau.load("local G,Items,Rules,Vector3,CFrame,Color3,Instance,Enum=...\n"..artSource:sub(artSource:find("local Art=",1,true),-1):gsub("return Art\n$","return fish\n"))(
 geo,Items,Fishing,R.Vector3,R.CFrame,R.Color3,R.Instance,R.Enum)
for _,v in ipairs(Fishing.plaques) do
 local half=R.Instance.new("Model")
 build(half,Items.Definitions[v.fish],true)
 local full=art.make(v.fish,true)
 local function profile(m)
  local lo,hi=math.huge,-math.huge
  for _,p in ipairs(m:GetDescendants()) do
   if p:IsA("BasePart") then
    if m==half then assert(p.CFrame.Z>=-.0001,v.id.." rear facet "..p.Name) end
    lo=math.min(lo,p.CFrame.X); hi=math.max(hi,p.CFrame.X)
   end
  end
  return lo,hi
 end
 local a,b=profile(full)
 local x,y=profile(half)
 assert(a==x and b==y and #half:GetDescendants()<#full:GetDescendants(),v.id)
end
print("28 forward halves retain head and tail")
