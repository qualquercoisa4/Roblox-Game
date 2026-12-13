-- Seeded vegetation independent of original forest IDs and RNG.
local J={}
local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
local greens={Color3.fromRGB(29,90,47),Color3.fromRGB(42,115,52),Color3.fromRGB(65,140,60),Color3.fromRGB(33,104,63)}
local bark=Color3.fromRGB(79,67,43)
local function piece(m,n,size,cf,col,mat,solid,query,shape)
 local p=Instance.new("Part"); p.Name=n; p.Size=size; p.CFrame=cf; p.Color=col; p.Material=mat; p.Shape=shape or Enum.PartType.Block
 p.Anchored=true; p.CanCollide=solid; p.CanQuery=query; p.CanTouch=false; p.CastShadow=solid; p.Parent=m; return p
end
local function branch(m,a,b,r,solid)
 local d=b-a; local axis=d.Unit; local up=if math.abs(axis.Y)>.95 then Vector3.zAxis else Vector3.yAxis
 return piece(m,"Branch",Vector3.new(d.Magnitude,r*2,r*2),CFrame.fromMatrix((a+b)*.5,axis,(up-axis*up:Dot(axis)).Unit),bark,Enum.Material.Wood,solid,solid,Enum.PartType.Cylinder)
end
function J.populate(parent,cx,cz,sx,sz,height,allowed)
 local rng=Random.new(math.floor((cx*73856093+cz*19349663+sx*100000+sz*10000+531891)%2147483647))
 for ix=0,3 do for iz=0,3 do
  local x,z=cx*64+ix*16+8+rng:NextNumber(-3,3),cz*64+iz*16+8+rng:NextNumber(-3,3)
  local tall=rng:NextNumber(30,48); local r=rng:NextNumber(1.15,1.85); local yaw=rng:NextNumber(0,math.pi*2)
  local hasHive=rng:NextNumber()<.12; local foliage=rng:NextNumber(.85,1.2); local skip=rng:NextNumber()<.16
  if not allowed(x,z) or skip then continue end
  local hit=workspace:Raycast(Vector3.new(x,115,z),Vector3.new(0,-145,0),ray)
  if not hit or hit.Normal.Y<.72 then continue end
  local base=CFrame.new(x,hit.Position.Y-.2,z)*CFrame.Angles(0,yaw,0)
  local id=string.format("Tree_J_%d_%d_%d_%d",cx,cz,ix,iz)
  local m=Instance.new("Model"); m.Name=id; m:SetAttribute("JungleTree",true); m:SetAttribute("TreeHealth",42)
  local trunk=piece(m,"Trunk",Vector3.new(tall,r*2,r*2),base*CFrame.new(0,tall*.5,0)*CFrame.Angles(0,0,math.pi/2),bark,Enum.Material.Wood,true,true,Enum.PartType.Cylinder)
  m.PrimaryPart=trunk; trunk.PivotOffset=trunk.CFrame:ToObjectSpace(base)
  for j=1,3 do
   local a=j*math.pi*2/3; local dir=Vector3.new(math.cos(a),0,math.sin(a)); local start=base:PointToWorldSpace(Vector3.new(0,tall*.67,0)); local tip=base:PointToWorldSpace(dir*5.7+Vector3.new(0,tall*.86,0))
   branch(m,start,tip,r*.38,true)
   piece(m,"Canopy",Vector3.new(12*foliage,6.8,11*foliage),CFrame.new(tip+Vector3.new(0,2.6,0))*CFrame.Angles(0,a,0),greens[j],Enum.Material.LeafyGrass,false,false,Enum.PartType.Ball)
  end
  piece(m,"Crown",Vector3.new(15*foliage,8,14*foliage),base*CFrame.new(0,tall-1,0),greens[4],Enum.Material.LeafyGrass,false,false,Enum.PartType.Ball)
  for j=1,3 do
   local a=j*math.pi*2/3; local d=Vector3.new(math.cos(a),0,math.sin(a))
   branch(m,base:PointToWorldSpace(Vector3.new(0,3,0)),base:PointToWorldSpace(d*3+Vector3.new(0,.3,0)),r*.34,true)
   local len=8+j*2
   piece(m,"HangingVine",Vector3.new(.28,len,.28),base*CFrame.new(d.X*5.3,tall*.86-len*.5,d.Z*5.3)*CFrame.Angles(0,a,.04),greens[j],Enum.Material.Grass,false,false)
  end
  m.Parent=parent
  if hasHive then
   local hive=Instance.new("Model"); hive.Name="Hive_"..id; hive:SetAttribute("BeeHive",true); hive:SetAttribute("HiveTree",id); hive:SetAttribute("HitsRemaining",6)
   local hcf=base*CFrame.new(r+1.3,4.4,0)
   branch(hive,base:PointToWorldSpace(Vector3.new(0,6,0)),base:PointToWorldSpace(Vector3.new(r+1.5,5.9,0)),.38,true)
   local core=piece(hive,"HiveCore",Vector3.new(2.2,2.65,2.15),hcf,Color3.fromRGB(185,121,35),Enum.Material.Wood,false,true,Enum.PartType.Ball); hive.PrimaryPart=core
   for j=1,4 do local width=2.3-math.abs(j-2.5)*.28; piece(hive,"WaxBand",Vector3.new(.28,width,width),hcf*CFrame.new(0,(j-2.5)*.48,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(226-j*10,162-j*8,53),Enum.Material.SmoothPlastic,false,true,Enum.PartType.Cylinder) end
   piece(hive,"Entrance",Vector3.new(.54,.50,.12),hcf*CFrame.new(0,-.35,-1.04),Color3.fromRGB(53,35,21),Enum.Material.SmoothPlastic,false,true,Enum.PartType.Ball)
   hive.Parent=parent
  end
  local gx,gz=x+5,z+5
  if allowed(gx,gz) then
   local gy=height(gx,gz)
   for j=1,3 do local a=yaw+j*2.1; piece(parent,"JungleFern",Vector3.new(1.1,.24,4.4),CFrame.new(gx+math.sin(a)*1.1,gy+1.1,gz+math.cos(a)*1.1)*CFrame.Angles(.45,a,.18),greens[j],Enum.Material.LeafyGrass,false,false,Enum.PartType.Ball) end
  end
 end end
end
return J
