-- Rigid meshes are anchored and posed directly, rather than relying on
-- thousands of original wedge welds or importer-space transforms.
local Bank=require(script.Parent:WaitForChild("MeshBank"))
local R={}
local V=Vector3.new
local function cf(x,y,z,rx,ry,rz)
 return CFrame.new(V(x,y,z)*4)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
end
function R.key(kind,variant,high)
 local i
 if kind=="boar" then i=if variant<.275 then 1 elseif variant<.60 then 2 else 3
 elseif kind=="hare" then i=if variant<.65 then 1 else 2
 elseif kind=="penguin" then i=if variant<.6 then 1 else 2
 else return nil end
 return kind..i..(if high then "H" else "L")
end
function R.available(kind,variant,high)
 local key=R.key(kind,variant,high)
 return key~=nil and Bank.available(kind,key)
end
function R.make(model,kind,variant,high,part)
 local key=R.key(kind,variant,high)
 if not key or not Bank.available(kind,key) then return nil end
 local rig={baked=true,parts={},offsets={},owners={},frames={}}
 local function group(name,asset,offset)
  local root=part(model,name); root.CFrame=CFrame.identity
  local p,localPose=Bank.clone(kind,key,asset,CFrame.identity,root,false)
  if not p then error("Missing calibrated mesh "..asset) end
  table.insert(rig.parts,p); table.insert(rig.offsets,localPose); table.insert(rig.owners,root); table.insert(rig.frames,p.CFrame)
  return {root=root,offset=offset or CFrame.identity}
 end
 local ok,err=pcall(function()
  if kind=="boar" then
   rig.body=group("Body","BWBody"); rig.head=group("Head","BWHead",cf(0,.69,-.46))
   rig.ears={}; rig.legs={}
   for i,side in ipairs({-1,1}) do
    rig.ears[i]=group("Ear","BWEar"..i,cf(side*.19,.23,.025,-17,0,-side*22))
    for _,z in ipairs({-.34,.43}) do local n=#rig.legs+1; rig.legs[n]=group("Leg","BWLeg"..n,cf(side*.245,.46,z)) end
   end
   rig.tail=group("Tail","BWTail",cf(0,.73,.67))
  elseif kind=="penguin" then
   rig.body=group("Body","Body"); rig.head=group("Head","Head",cf(0,.96,-.06))
   rig.wings={}; rig.feet={}
   for i,side in ipairs({-1,1}) do
    rig.wings[i]=group("Wing","Wing"..i,cf(side*.33,.53,-.02))
    rig.feet[i]=group("Foot","Foot"..i,cf(side*.13,.04,-.10))
   end
  elseif kind=="hare" then
   rig.body=group("Body","Body"); rig.head=group("Head","Head",cf(0,.47,-.22))
   rig.ears={}; rig.legs={}
   for i,side in ipairs({-1,1}) do
    rig.ears[i]=group("Ear","Ear"..i,cf(side*.103,.27,.025,-13,0,side*-13))
    local n=#rig.legs+1
    rig.legs[n]=group("RearLeg","Leg"..n,cf(side*.15,.27,.22))
    rig.legs[n+1]=group("FrontLeg","Leg"..(n+1),cf(side*.10,.24,-.22))
   end
  end
 end)
 if not ok then
  -- No partial mesh or duplicate surface may be visible over an original.
  for _,p in ipairs(model:GetChildren()) do p:Destroy() end
  warn("Baked creature fallback",kind,err)
  return nil
 end
 return rig
end
function R.pose(rig)
 for i,offset in ipairs(rig.offsets) do rig.frames[i]=rig.owners[i].CFrame*offset end
 workspace:BulkMoveTo(rig.parts,rig.frames,Enum.BulkMoveMode.FireCFrameChanged)
end
return R
