-- Creator Store geometry only. Untrusted scripts, constraints, tools, remotes and audio are never parented.
local M={}
local RS=game:GetService("ReplicatedStorage")
local AS=game:GetService("AssetService")
local IS=game:GetService("InsertService")
local cache={}
local ids={Lamp=383275076,Bench=290896920,Car=14215126016,Crown=16334354390,Ship=15013458019,Cannon=116444116,Sword=6509118781,Barrel=90696735,Chest=4938391341}
local allowed={SpecialMesh=true,BlockMesh=true,CylinderMesh=true,SurfaceAppearance=true,Decal=true,Texture=true}
local function sanitize(source)
 local out=Instance.new("Model")
 local list=source:GetDescendants()
 if source:IsA("BasePart") then table.insert(list,source) end
 local count=0
 for _,p in ipairs(list) do
  if p:IsA("BasePart") then
   local ok,copy=pcall(function() return p:Clone() end)
   if ok and copy then
    for _,child in ipairs(copy:GetDescendants()) do if child.Parent and not allowed[child.ClassName] then child:Destroy() end end
    copy.Anchored=true;copy.CanCollide=false;copy.CanTouch=false;copy.CanQuery=false;copy.Massless=true
    copy.Parent=out;count+=1
    if count>500 then out:Destroy();return nil end
   end
  end
 end
 if count==0 then out:Destroy();return nil end
 return out
end
local function load(key)
 if cache[key] then return cache[key] end
 local templates=RS:FindFirstChild("WorldAssetTemplates")
 local baked=templates and templates:FindFirstChild(key)
 if baked then cache[key]=sanitize(baked);return cache[key] end
 local id=ids[key];if not id then return end
 local ok,asset=pcall(function() return AS:LoadAssetAsync(id) end)
 if not ok or not asset then ok,asset=pcall(function() return IS:LoadAsset(id) end) end
 if not ok or not asset then warn("Creator Store asset unavailable:",key,id);return end
 local success,model=pcall(sanitize,asset);asset:Destroy()
 if success and model then cache[key]=model;print("Creator Store asset loaded:",key,id);return model end
end
local function create(key,size)
 local src=cache[key]
 if not src then return nil end
 local m=src:Clone()
 local cf,extent=m:GetBoundingBox()
 local max=math.max(extent.X,extent.Y,extent.Z)
 if max<.01 then m:Destroy();return nil end
 -- Normalize the pivot at the actual model center before scale/placement.
 m.WorldPivot=CFrame.new(cf.Position)
 m:ScaleTo(size/max)
 return m
end
function M.crown(parent,pos,root)
 local model=create("Crown",2.6);if not model then return nil end
 model.Name="GoldenCrown";model:PivotTo(CFrame.new(pos))
 local anchor=Instance.new("Part");anchor.Name="CrownAnchor";anchor.Size=Vector3.one*.15;anchor.Transparency=1;anchor.CFrame=CFrame.new(pos);anchor.Anchored=not root;anchor.Massless=true;anchor.CanCollide=false;anchor.CanTouch=false;anchor.CanQuery=false;anchor.Parent=model
 model.PrimaryPart=anchor
 if root then
  for _,p in ipairs(model:GetChildren()) do
   if p:IsA("BasePart") then p.Anchored=false;local weld=Instance.new("WeldConstraint");weld.Part0=root;weld.Part1=p;weld.Parent=p end
  end
 end
 model.Parent=parent;return model
end
local function place(key,parent,pos,size,angle,name)
 local m=create(key,size);if not m then return nil end
 local _,ext=m:GetBoundingBox()
 m:PivotTo(CFrame.new(pos+Vector3.new(0,ext.Y/2,0))*CFrame.Angles(0,angle or 0,0))
 m.Name=name or ("Imported"..key);m.Parent=parent
 return m
end
local function hide(p) if p and p:IsA("BasePart") then p.Transparency=1 end end
function M.start()
 local lobby=workspace:WaitForChild("Lobby")
 local maps=workspace:WaitForChild("Arenas")
 local city=maps.City;local pirates=maps.Pirates
 local function install(key)
  if not load(key) then return end
  if key=="Lamp" then
   for _,part in ipairs(city.CityDecor:GetChildren()) do
    if part:IsA("BasePart") and part.Name:match("^StreetLight_") then
     if place(key,city.CityDecor,part.Position-Vector3.new(0,part.Size.Y/2,0),10,0,"Imported"..part.Name) then
      hide(part);hide(city.CityDecor:FindFirstChild(part.Name:gsub("StreetLight","StreetLamp")))
     end
    end
   end
   for _,part in ipairs(lobby.Fountains:GetChildren()) do
    if part:IsA("BasePart") and part.Name:match("^ParkLamp_") then
     if place(key,lobby.Fountains,part.Position-Vector3.new(0,part.Size.Y/2,0),9,0,"Imported"..part.Name) then
      hide(part);local n=tonumber(part.Name:match("%d+$"));hide(lobby.Fountains:FindFirstChild("LampHead_"..(n+1)))
     end
    end
   end
  elseif key=="Car" then
   for i=0,7 do
    local old=city.CityDecor:FindFirstChild("Car_"..i)
    if old and place(key,city.CityDecor,old.Position-Vector3.new(0,old.Size.Y/2,0),8,math.pi/2,"ImportedCar_"..i) then
     hide(old);hide(city.CityDecor:FindFirstChild("Cab_"..i))
     for _,p in ipairs(city.CityDecor:GetChildren()) do if p.Name:match("^Wheel_"..i.."_") then hide(p) end end
    end
   end
  elseif key=="Bench" then
   for _,old in ipairs(lobby.ParkDetails:GetChildren()) do
    if old:IsA("BasePart") and old.Name:match("^StoneSeat_") then
     if place(key,lobby.ParkDetails,old.Position-Vector3.new(0,old.Size.Y/2,0),7,math.pi/2,"Imported"..old.Name) then
      hide(old);local n=tonumber(old.Name:match("%d+$"));hide(lobby.ParkDetails:FindFirstChild("SeatTop_"..(n+1)))
     end
    end
   end
  elseif key=="Ship" then
   place(key,pirates,Vector3.new(1305,5.5,62),47,0,"ImportedShip")
  elseif key=="Barrel" then
   for i=0,4 do
    if place(key,pirates,Vector3.new(1380+i*8,5.5,24),3,0,"ImportedBarrel"..i) then
     local d=pirates:FindFirstChild("PirateDecor")
     if d then hide(d:FindFirstChild("Barrel_"..i));for _,b in ipairs(d:GetChildren()) do if b.Name:match("^BarrelBand_"..i.."_") then hide(b) end end end
    end
   end
  elseif key=="Chest" then
   if place(key,pirates,Vector3.new(1400,150,5),4,0,"ImportedTreasureChest") then
    local d=pirates:FindFirstChild("PirateDecor");if d then for _,b in ipairs(d:GetChildren()) do if b.Name:match("^Chest") then hide(b) end end end
   end
  elseif key=="Cannon" then
   for _,rig in ipairs(pirates.PirateMotion.Cannons:GetChildren()) do
    local muzzle=rig:FindFirstChild("Muzzle");local aim=rig:FindFirstChild("Aim")
    if muzzle and aim then
     local dir=(aim.Position-muzzle.Position).Unit
     local m=place(key,rig,muzzle.Position-dir*2-Vector3.new(0,2,0),5,math.atan2(-dir.X,-dir.Z),"ImportedCannon")
     if m then hide(rig:FindFirstChild("Base"));hide(rig:FindFirstChild("Barrel")) end
    end
   end
  elseif key=="Sword" then
   for _,rig in ipairs(pirates.PirateMotion.Swords:GetChildren()) do
    local blade=rig:FindFirstChild("Blade")
    if blade then
     local m=create(key,blade.Size.X)
     if m then
      local _,extent=m:GetBoundingBox()
      local rot=extent.Y>=extent.X and extent.Y>=extent.Z and CFrame.Angles(0,0,math.pi/2) or extent.Z>extent.X and CFrame.Angles(0,math.pi/2,0) or CFrame.identity
      local cf=blade.CFrame
      m:PivotTo(cf*rot)
      -- Normalize sword orientation into a pivot that the round script can move.
      m.WorldPivot=cf;m.Name="ImportedSword";m.Parent=rig;hide(blade)
     end
    end
   end
  end
 end
 for key in pairs(ids) do task.spawn(function() local ok,err=pcall(install,key);if not ok then warn("Asset setup:",key,err) end end) end
end
return M
