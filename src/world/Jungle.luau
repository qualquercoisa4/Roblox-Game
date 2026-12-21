-- Seeded vegetation independent of original forest IDs and RNG.
local J={}
local Bank=require(game:GetService("ReplicatedStorage"):WaitForChild("MeshBank"))
local Combat=require(game:GetService("ReplicatedStorage"):WaitForChild("CombatRules"))
local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
local greens={Color3.fromRGB(29,90,47),Color3.fromRGB(42,115,52),Color3.fromRGB(65,140,60),Color3.fromRGB(33,104,63)}
local bark=Color3.fromRGB(79,67,43)
local function piece(m,n,size,cf,col,mat,solid,query,shape)
 local p=Instance.new("Part"); p.Name=n; p.Size=size; p.CFrame=cf; p.Color=col; p.Material=mat; p.Shape=shape or Enum.PartType.Block
 p.Anchored=true; p.CanCollide=solid; p.CanQuery=query; p.CanTouch=false; p.CastShadow=solid or n=="Canopy" or n=="Crown" or n=="Branch"; p.Parent=m; return p
end
local function branch(m,a,b,r,solid)
 local d=b-a; local axis=d.Unit; local up=if math.abs(axis.Y)>.95 then Vector3.zAxis else Vector3.yAxis
 return piece(m,"Branch",Vector3.new(d.Magnitude,r*2,r*2),CFrame.fromMatrix((a+b)*.5,axis,(up-axis*up:Dot(axis)).Unit),bark,Enum.Material.Wood,solid,solid,Enum.PartType.Cylinder)
end
local function wedge(m,n,size,cf,col,mat,shadow)
 local w=Instance.new("WedgePart"); w.Name=n; w.Size=size; w.CFrame=cf; w.Color=col; w.Material=mat
 w.Anchored=true; w.CanCollide=false; w.CanTouch=false; w.CanQuery=false; w.CastShadow=shadow==true; w.Parent=m; return w
end
-- Same angular overlapping crown language as ForestV1, but substantially wider.
local function crownParts(m,cf,sx,sy,sz,col)
 piece(m,"Canopy",Vector3.new(sx*.68,sy*.55,sz*.68),cf,col,Enum.Material.LeafyGrass,false,false)
 for j=0,3 do
  local a=j*math.pi/2; local x,z=if j%2==0 then sx else sz,if j%2==0 then sz else sx
  wedge(m,"CanopySlope",Vector3.new(x*.94,sy*.78,z*.50),cf*CFrame.Angles(0,a,0)*CFrame.new(0,sy*.07,-z*.25),col:Lerp(greens[j%4+1],.28),Enum.Material.LeafyGrass,true)
 end
end
-- Bake only three reusable, color-preserving crown shapes. The source
-- wedges are axis-aligned in crown space, so scaling a baked union on
-- each local axis reproduces the original procedural proportions.
-- Do not union the trunk, branches, vines, hive, or any queryable part.
local crownTemplates={}
local function crownTemplate(col)
 local cached=crownTemplates[col]
 if cached~=nil then return cached end
 -- Cache failures too: no repeated CSG work in generated chunks.
 crownTemplates[col]=false
 local source=Instance.new("Model")
 crownParts(source,CFrame.identity,10,10,10,col)
 local pieces=source:GetChildren()
 local main=source:FindFirstChild("Canopy")
 local others={}
 for _,p in ipairs(pieces) do if p~=main then table.insert(others,p) end end
 local result
 local ok,err=pcall(function()
  result=main:UnionAsync(others,Enum.CollisionFidelity.Box,Enum.RenderFidelity.Precise)
  assert(result and result:IsA("UnionOperation"),"No union")
  -- Reject any unexpected orientation: anisotropic scaling assumes
  -- the original crown axes, rather than rotating or shearing the tree.
  assert(result.CFrame.RightVector:Dot(Vector3.xAxis)>.9999 and result.CFrame.UpVector:Dot(Vector3.yAxis)>.9999,"Unexpected crown axes")
  result.Name="Canopy"; result.Material=Enum.Material.LeafyGrass; result.UsePartColor=false
  result.Anchored=true; result.CanCollide=false; result.CanQuery=false; result.CanTouch=false
  result.CastShadow=true; result.Reflectance=0
 end)
 source:Destroy()
 if not ok then
  if result then result:Destroy() end
  warn("Jungle crown union unavailable; preserving source parts:",err)
  return false
 end
 crownTemplates[col]=result
 return result
end
local function crown(m,cf,sx,sy,sz,col)
 for i=1,3 do
  if col==greens[i] then
   local mesh=Bank.cloneStretched("vegetation","jungleCrown"..i,"JungleCrown",cf,m,true,Vector3.new(sx,sy,sz)/10)
   if mesh then mesh.Name="Canopy"; mesh.Material=Enum.Material.LeafyGrass; return end
   break
  end
 end
 local template=crownTemplates[col]
 if template then
  local part
  local ok=pcall(function()
   part=template:Clone()
   local stretch=Vector3.new(sx,sy,sz)/10
   local wanted=template.Size*stretch
   part.Size=wanted
   assert((part.Size-wanted).Magnitude<.01,"Unexpected crown size")
   part.CFrame=cf*CFrame.new(template.Position*stretch)*template.CFrame.Rotation
   part.Parent=m
  end)
  if ok then return end
  if part then part:Destroy() end
  -- If this client/server geometry cannot be resized, stop trying.
  crownTemplates[col]=false; template:Destroy()
 end
 crownParts(m,cf,sx,sy,sz,col)
end
local function fernParts(parent,at,yaw,s)
 for j=0,4 do
  wedge(parent,"JungleFern",Vector3.new(1.65,1.25,4.5)*s,CFrame.new(at)*CFrame.Angles(0,yaw+j*math.pi*2/5,0)*CFrame.new(0,s,-1.7*s)*CFrame.Angles(-.24,0,0),greens[j%4+1],Enum.Material.LeafyGrass,false)
 end
end
local function shrubParts(parent,at,yaw,s)
 local cf=CFrame.new(at+Vector3.new(0,s*.8,0))*CFrame.Angles(0,yaw,0)
 wedge(parent,"JungleShrub",Vector3.new(4,3,4)*s,cf,greens[2],Enum.Material.LeafyGrass,false)
 wedge(parent,"JungleShrub",Vector3.new(4,3,4)*s,cf*CFrame.Angles(0,math.pi,0),greens[1],Enum.Material.LeafyGrass,false)
end
local decorations={}
local function decorationTemplate(name,builder)
 if decorations[name]~=nil then return decorations[name] end
 decorations[name]=false
 local m=Instance.new("Model")
 builder(m,Vector3.zero,0,1)
 local parts=m:GetChildren()
 local first=table.remove(parts,1)
 local result
 local ok,err=pcall(function()
  result=first:UnionAsync(parts,Enum.CollisionFidelity.Box,Enum.RenderFidelity.Precise)
  assert(result and result:IsA("UnionOperation"),"No decoration union")
  result.Name=name; result.Material=Enum.Material.LeafyGrass; result.UsePartColor=false
  result.Anchored=true; result.CanCollide=false; result.CanQuery=false; result.CanTouch=false; result.CastShadow=false
 end)
 m:Destroy()
 if not ok then
  if result then result:Destroy() end
  warn("Jungle decoration union unavailable:",err)
  return false
 end
 decorations[name]=result; return result
end
local function decoration(parent,at,yaw,s,name,builder,keepOriginal)
 if not keepOriginal then
  local variant=if name=="JungleFern" then "jungleFern" else "jungleShrub"
  local mesh=Bank.clone("vegetation",variant,name,CFrame.new(at)*CFrame.Angles(0,yaw,0),parent,false,s)
  if mesh then mesh.Name=name; mesh.Material=Enum.Material.LeafyGrass; return end
  local template=decorations[name]
  if template then
   local part
   local ok=pcall(function()
    part=template:Clone()
    local size=template.Size*s; part.Size=size
    assert((part.Size-size).Magnitude<.01,"Unexpected decoration size")
    part.CFrame=CFrame.new(at)*CFrame.Angles(0,yaw,0)*CFrame.new(template.Position*s)*template.CFrame.Rotation
    part.Parent=parent
   end)
   if ok then return end
   if part then part:Destroy() end
   decorations[name]=false; template:Destroy()
  end
 end
 builder(parent,at,yaw,s)
end
-- Warm the exact existing CSG fallback before any chunks are streamed.
-- Generated chunks only clone templates, or use source parts if baking failed.
function J.init()
 for i=1,3 do crownTemplate(greens[i]); task.wait() end
 decorationTemplate("JungleShrub",shrubParts); task.wait()
 decorationTemplate("JungleFern",fernParts)
end
function J.populate(parent,cx,cz,sx,sz,height,allowed,keepFootprint,keepDecorationParts)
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
  local oldR=r; tall*=2; r*=2.25
  local safe=keepFootprint and keepFootprint(x,z)
  local function at(x,y,z) return base:PointToWorldSpace(Vector3.new(x,y,z)) end
  local trunk=piece(m,"Trunk",Vector3.new(tall*.56,(if safe then oldR else r)*2,(if safe then oldR else r)*2),base*CFrame.new(0,tall*.28,0)*CFrame.Angles(0,0,math.pi/2),bark,Enum.Material.Wood,true,true,Enum.PartType.Cylinder)
  m.PrimaryPart=trunk; trunk.PivotOffset=trunk.CFrame:ToObjectSpace(base)
  if safe then
   trunk.Transparency=1
   piece(m,"Bark",Vector3.new(tall*.56,r*2,r*2),trunk.CFrame,bark,Enum.Material.Wood,false,false,Enum.PartType.Cylinder)
  end
  branch(m,at(0,tall*.53,0),at(1.3,tall*.93,-.8),r*.66,false)
  for j=1,3 do
   local a=j*math.pi*2/3+.25*math.sin(ix+iz+j)
   local dx,dz=math.cos(a),math.sin(a); local spread=12+3*math.sin(j+ix*1.7+iz)
   local tip=at(dx*spread,tall*(.78+.045*j),dz*spread)
   branch(m,at(0,tall*(.43+.05*j),0),tip,r*.42,false)
    if j==2 and tall>=68 and Combat.plantHost(math.floor(sx*100000+sz*10000),cx,cz,ix,iz) then
     m:SetAttribute("CarnivoreAnchor",tip:Lerp(at(0,tall*(.43+.05*j),0),.17))
    end
   crown(m,CFrame.new(tip+Vector3.new(0,3,0))*CFrame.Angles(0,yaw+a,0),(29+2*j)*foliage,10+2*j,27*foliage,greens[j])
   local len=20+4*j+oldR*5; local top=at(dx*(spread+4),tall*(.78+.045*j),dz*(spread+4))
   piece(m,"HangingVine",Vector3.new(.35,len,.35),CFrame.new(top-Vector3.new(0,len*.5,0))*CFrame.Angles(0,a,.025),greens[4],Enum.Material.Grass,false,false)
   piece(m,"VineLeaf",Vector3.new(1.7,.32,.8),CFrame.new(top-Vector3.new(0,len*.68,0))*CFrame.Angles(0,a,.4),greens[2],Enum.Material.LeafyGrass,false,false)
   wedge(m,"ButtressRoot",Vector3.new(r*.85,r*1.65,r*2.7),base*CFrame.Angles(0,-a,0)*CFrame.new(0,r*.75,r*.9)*CFrame.Angles(0,math.pi,0),bark:Lerp(Color3.new(0,0,0),.08),Enum.Material.Wood,true)
  end
  crown(m,base*CFrame.new(1.3,tall-1,-.8)*CFrame.Angles(0,.6,0),32*foliage,14,31*foliage,greens[2])
  m.Parent=parent
  if hasHive then
   local hive=Instance.new("Model"); hive.Name="Hive_"..id; hive:SetAttribute("BeeHive",true); hive:SetAttribute("HiveTree",id); hive:SetAttribute("HitsRemaining",6)
   local hcf=base*CFrame.new(r+5,tall*.53,0)
   branch(hive,at(0,tall*.63,0),at(r+5,tall*.53+2.5,0),.55,false)
   local core=piece(hive,"HiveCore",Vector3.new(2.2,2.65,2.15),hcf,Color3.fromRGB(142,103,49),Enum.Material.Wood,false,true); hive.PrimaryPart=core
   for j=1,4 do local width=2.3-math.abs(j-2.5)*.28; piece(hive,"WaxBand",Vector3.new(.28,width,width),hcf*CFrame.new(0,(j-2.5)*.48,0)*CFrame.Angles(0,0,math.pi/2),Color3.fromRGB(226-j*10,162-j*8,53),Enum.Material.SmoothPlastic,false,true,Enum.PartType.Cylinder) end
   piece(hive,"Entrance",Vector3.new(.54,.50,.12),hcf*CFrame.new(0,-.35,-1.04),Color3.fromRGB(53,35,21),Enum.Material.SmoothPlastic,false,true)
   hive.Parent=parent
  end
 end end
 -- Independent decoration RNG does not influence tree sites or saved hive IDs.
 local under=Random.new(math.floor((cx*73856093+cz*19349663+sx*100000+sz*10000+1458422)%2147483647))
 for i=1,28 do
  local x,z=cx*64+under:NextNumber(2,62),cz*64+under:NextNumber(2,62)
  local yaw,s=under:NextNumber(0,math.pi*2),under:NextNumber(.75,1.65)
  if not allowed(x,z) or (keepFootprint and keepFootprint(x,z)) then continue end
  local hit=workspace:Raycast(Vector3.new(x,115,z),Vector3.new(0,-145,0),ray)
  if hit and hit.Normal.Y>.55 then
   if i%3==0 then
    decoration(parent,hit.Position,yaw,s,"JungleShrub",shrubParts,keepDecorationParts)
   else decoration(parent,hit.Position,yaw,s,"JungleFern",fernParts,keepDecorationParts) end
  end
 end
end
return J

