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
-- Use the pre-baked crown bank; unavailable assets fall back to the exact
-- source parts. Never run CSG at startup or while generating a chunk.
local function crown(m,cf,sx,sy,sz,col)
 for i=1,3 do
  if col==greens[i] then
   local mesh=Bank.cloneStretched("vegetation","jungleCrown"..i,"JungleCrown",cf,m,true,Vector3.new(sx,sy,sz)/10)
   if mesh then mesh.Name="Canopy"; mesh.Material=Enum.Material.LeafyGrass; return end
   break
  end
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
local function decoration(parent,at,yaw,s,name,builder,keepOriginal)
 if not keepOriginal then
  local variant=if name=="JungleFern" then "jungleFern" else "jungleShrub"
  local mesh=Bank.clone("vegetation",variant,name,CFrame.new(at)*CFrame.Angles(0,yaw,0),parent,false,s)
  if mesh then mesh.Name=name; mesh.Material=Enum.Material.LeafyGrass; return end
 end
 builder(parent,at,yaw,s)
end
function J.init() end -- No runtime CSG or asynchronous geometry allocation.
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
  -- Keep the original visible cylinder and harvesting pivot. Physics uses a
  -- single invisible box with the same dimensions (including protected worlds).
  trunk.Transparency=1; trunk.CastShadow=false
  if not safe then trunk.Shape=Enum.PartType.Block end -- retain historical protected footprint
  local visible=piece(m,"Bark",Vector3.new(tall*.56,r*2,r*2),trunk.CFrame,bark,Enum.Material.Wood,false,false,Enum.PartType.Cylinder)
  visible.CastShadow=true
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
-- Fixed sites 100..163 share the cave depletion mask, beyond ore and fossil IDs.
function J.grove(parent,cx,cz,seed,height,hub,depleted)
 local rng=Random.new(bit32.bxor(seed,cx*8719,cz*32771,347))
 local V=Vector3.new
 local trees,lights,curtains=0,0,0
 local sites,coverage={},{}
 local decor=Instance.new("Folder"); decor.Name="Rainforest"; decor.Parent=parent
 for i=0,63 do
  local x=cx*64+4+i%8*8+rng:NextNumber(-2,2)
  local z=cz*64+4+math.floor(i/8)*8+rng:NextNumber(-2,2)
  local yaw=rng:NextNumber(0,6.28)
  local y,h,_,wet,_,_,lush=height(x,z)
  if not lush or h<12 or (x-hub.x*4)^2+(z-hub.z*4)^2<12^2 then continue end
  local origin=V(x,y+h*.45,z)
  if i%3==0 and curtains<6 and h>20 then
   local roof=workspace:Raycast(origin,V(0,h*.55+5,0),ray)
   if roof and roof.Normal.Y<-.4 then
    curtains+=1
    local cf=CFrame.new(roof.Position)*CFrame.Angles(0,yaw,0)
    for j=-1,1 do
     local len=math.min(h-10,8+(i*7+j*5)%19)
     local stem=cf*CFrame.new(j*.85,1,0)*CFrame.Angles(.07*j,0,.08*j)
     piece(decor,"HangingVine",V(.24,len,.25),stem*CFrame.new(0,-len/2,0),greens[1],Enum.Material.Grass,false,false)
     wedge(decor,"VineLeaf",V(1,3,.7),stem*CFrame.new(.25,-len+.7,0)*CFrame.Angles(.2,0,.34),greens[2+j],Enum.Material.LeafyGrass,false)
    end
   end
  end
  if wet then continue end
  local hit=workspace:Raycast(origin,V(0,-h*.45-5,0),ray)
  if not hit or hit.Normal.Y<.62 then continue end
  local at=hit.Position
  table.insert(coverage,at)
  local size=.65+.68*(yaw/6.29)
  local shrub=i%4==0
  decoration(decor,at,yaw,size,if shrub then "JungleShrub" else "JungleFern",if shrub then shrubParts else fernParts,false)
  if h>=30 and trees<3 and i%2==0 and hit.Normal.Y>.85 and x%64>7 and x%64<57 and z%64>7 and z%64<57 then
   local clear=true
   for _,p in ipairs(sites) do if (at-p).Magnitude<18 then clear=false end end
   for _,ore in ipairs(parent:GetChildren()) do
    if ore:IsA("Model") and ore:GetAttribute("OreKind") and (ore:GetPivot().Position-at).Magnitude<6 then clear=false end
   end
   if clear then
    trees+=1; table.insert(sites,at)
    if not depleted(cx,cz,100+i) then
     local m=Instance.new("Model"); m.Name="Tree_Grove_"..cx.."_"..cz.."_"..i
     local base=CFrame.new(at)*CFrame.Angles(0,yaw,0)
     local tall=math.min(h-7,16+2*yaw)
     local trunk=branch(m,at-V(0,1,0),at+V(0,tall*.75,0),1.15,true)
     trunk.Name="Trunk"; m.PrimaryPart=trunk; trunk.PivotOffset=trunk.CFrame:ToObjectSpace(base)
     for j=1,3 do
      local axis=base*CFrame.Angles(0,j*2.094,0)
      local tip=axis*CFrame.new(4,tall*(.68+j*.09),0)
      branch(m,at+V(0,tall*.47,0),tip.Position,.55,false)
      crown(m,tip,12,5,10,greens[j])
      branch(m,at+V(0,3,0),(axis*CFrame.new(4,-1,0)).Position,.65,false)
     end
     m:SetAttribute("GroveTree",true); m:SetAttribute("TreeHealth",10)
     m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m:SetAttribute("Site",100+i); m:SetAttribute("Layer","cave")
     m.Parent=parent
    end
   end
  elseif lights<2 and i%5==1 then
   lights+=1
   local color=if lights==1 then Color3.fromRGB(255,210,92) else Color3.fromRGB(103,235,172)
   for j=1,3 do
    local pos=at+V(math.sin(j*2),1.2+j*.35,math.cos(j*2))
    local bulb=piece(decor,"GlowBloom",V(.62,1,.62),CFrame.new(pos),color,Enum.Material.Neon,false,false,Enum.PartType.Ball)
    piece(decor,"Stem",V(.15,pos.Y-at.Y,.15),CFrame.new(pos-V(0,(pos.Y-at.Y)/2,0)),greens[2],Enum.Material.Grass,false,false)
    if j==2 then
     local light=Instance.new("PointLight"); light.Range=19; light.Brightness=1.35; light.Color=color; light.Shadows=false; light.Parent=bulb
    end
   end
  end
 end

 -- The first scatter retains its seeded collectible tree IDs. Fill holes using
 -- a separate deterministic grid, so low ceilings, hills and seams still have foliage.
 local fill=Random.new(bit32.bxor(seed,cx*12979,cz*7919,836))
 for iz=0,3 do for ix=0,3 do
  local cellX,cellZ=cx*64+ix*16,cz*64+iz*16
  local count,cellTree=0,false
  for _,p in ipairs(coverage) do
   if p.X>=cellX and p.X<cellX+16 and p.Z>=cellZ and p.Z<cellZ+16 then count+=1 end
  end
  for attempt=1,12 do
   if count>=3 then break end
   local x,z=cellX+fill:NextNumber(1,15),cellZ+fill:NextNumber(1,15)
   local yaw=fill:NextNumber(0,math.pi*2)
   local size=fill:NextNumber(.68,1.16)
   local y,h,_,wet,_,_,lush=height(x,z)
   local distance=(x-hub.x*4)^2+(z-hub.z*4)^2
   if not lush or wet or h<5.5 or distance<7^2 then continue end
   local hit=workspace:Raycast(V(x,y+math.min(h*.5,7),z),V(0,-17,0),ray)
   if not hit or hit.Normal.Y<.36 then continue end
   local at=hit.Position
   local clear=true
   for _,p in ipairs(coverage) do
    if (at-p).Magnitude<3.5 then clear=false; break end
   end
   if not clear then continue end
   for _,p in ipairs(sites) do if (at-p).Magnitude<3 then clear=false; break end end
   if not clear then continue end
   local shrub=attempt%3==0 and h>=8
   decoration(decor,at,yaw,math.min(size,h/7),if shrub then "JungleShrub" else "JungleFern",if shrub then shrubParts else fernParts,false)
   table.insert(coverage,at); count+=1
   -- Smaller trees in chambers where the original 30-stud clearance rule
   -- rejected the tall canopy. Dedicated IDs keep harvested trees depleted.
   if not cellTree and trees<3 and h>=19 and distance>15^2 and x%64>7 and x%64<57 and z%64>7 and z%64<57 and hit.Normal.Y>.58 then
    local space=true
    for _,p in ipairs(sites) do if (p-at).Magnitude<18 then space=false; break end end
    for _,ore in ipairs(parent:GetChildren()) do
     if ore:IsA("Model") and ore:GetAttribute("OreKind") and (ore:GetPivot().Position-at).Magnitude<6 then space=false; break end
    end
    if space then
     local site=164+iz*4+ix
     cellTree=true; trees+=1; table.insert(sites,at)
     if not depleted(cx,cz,site) then
      local m=Instance.new("Model"); m.Name="Tree_Grove_"..cx.."_"..cz.."_fill_"..site
      local base=CFrame.new(at)*CFrame.Angles(0,yaw,0)
      local tall=math.min(h-6,14+size*4)
      local trunk=branch(m,at-V(0,1,0),at+V(0,tall*.78,0),.8,true)
      trunk.Name="Trunk"; m.PrimaryPart=trunk; trunk.PivotOffset=trunk.CFrame:ToObjectSpace(base)
      for k=1,3 do
       local axis=base*CFrame.Angles(0,k*2.094,0)
       local tip=axis*CFrame.new(2.8,tall*(.68+k*.09),0)
       branch(m,at+V(0,tall*.47,0),tip.Position,.42,false)
       crown(m,tip,8.4,3.3,7,greens[k])
      end
      m:SetAttribute("GroveTree",true); m:SetAttribute("TreeHealth",10)
      m:SetAttribute("CX",cx); m:SetAttribute("CZ",cz); m:SetAttribute("Site",site); m:SetAttribute("Layer","cave")
      m.Parent=parent
     end
    end
   end
  end
 end end
end
return J



