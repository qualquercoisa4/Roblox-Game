-- Frozen vegetation algorithm v1. Do not change RNG sequence or tree IDs.
-- Shared low-poly forest prototypes. No uploaded assets or per-tree scripts.
local Forest={}
local SIZE=64
local palettes={
	{bark=Color3.fromRGB(91,68,45),leaf=Color3.fromRGB(67,103,44),light=Color3.fromRGB(91,130,54),dark=Color3.fromRGB(49,82,39)},
	{bark=Color3.fromRGB(132,114,83),leaf=Color3.fromRGB(104,133,53),light=Color3.fromRGB(134,151,65),dark=Color3.fromRGB(76,108,44)},
	{bark=Color3.fromRGB(75,59,45),leaf=Color3.fromRGB(48,88,49),light=Color3.fromRGB(72,111,54),dark=Color3.fromRGB(39,72,43)},
	{bark=Color3.fromRGB(101,75,49),leaf=Color3.fromRGB(54,94,49),light=Color3.fromRGB(76,119,62),dark=Color3.fromRGB(39,72,42)},
}
local function piece(parent,name,size,cf,color,mat,shape,solid,shadow)
	local p=Instance.new("Part")
	p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color
	p.Shape=shape or Enum.PartType.Block; p.Material=mat; p.Reflectance=0
	p.Anchored=true; p.CanCollide=solid==true; p.CanTouch=false; p.CanQuery=solid==true
	p.CastShadow=shadow==true
	p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end
local function limb(parent,a,b,r,color,solid)
	local d=b-a
	return piece(parent,"Wood",Vector3.new(d.Magnitude,r*2,r*2),CFrame.lookAt((a+b)*.5,b)*CFrame.Angles(0,math.pi/2,0),color,Enum.Material.Wood,Enum.PartType.Cylinder,solid,true)
end
-- Faceted foliage: overlapping sloped volumes, not exposed spherical primitives.
-- Each wedge has a high edge toward the middle and a low edge toward the exterior.
local function foliage(parent,center,sx,sy,sz,yaw,p,shade)
	local cf=CFrame.new(center)*CFrame.Angles(0,yaw,0)
	local core=piece(parent,"Crown",Vector3.new(sx*.67,sy*.53,sz*.67),cf,p.leaf:Lerp(p.dark,shade),Enum.Material.LeafyGrass,Enum.PartType.Block,false,true)
	local function wedge(size,offset,angle,col)
		local w=Instance.new("WedgePart")
		w.Name="CanopySlope"; w.Size=size
		w.CFrame=cf*CFrame.new(offset)*CFrame.Angles(0,angle,0)
		w.Color=col; w.Material=Enum.Material.LeafyGrass; w.Reflectance=0
		w.Anchored=true; w.CanCollide=false; w.CanTouch=false; w.CanQuery=false; w.CastShadow=true
		w.Parent=parent
	end
	-- Wedge slopes rise toward local +Z. Orient each toward crown center.
	local h=sy*.78
	wedge(Vector3.new(sx*.94,h,sz*.50),Vector3.new(0,sy*.07,-sz*.25),0,p.leaf)
	wedge(Vector3.new(sx*.94,h,sz*.50),Vector3.new(0,sy*.07,sz*.25),math.pi,p.light)
	wedge(Vector3.new(sz*.94,h,sx*.50),Vector3.new(-sx*.25,sy*.07,0),math.pi/2,p.leaf:Lerp(p.dark,.17))
	wedge(Vector3.new(sz*.94,h,sx*.50),Vector3.new(sx*.25,sy*.07,0),-math.pi/2,p.leaf:Lerp(p.light,.30))
	return core
end
local function treeTemplate(variant)
	local m=Instance.new("Model"); m.Name="Tree"
	local p=palettes[variant]
	local pine=variant==4
	local top=if pine then 29 elseif variant==2 then 24 else 22
	local lean=if variant==2 then Vector3.new(2.3,top,-1.4) else Vector3.new(-1.2,top,1.1)
	local trunk=limb(m,Vector3.new(0,-1.2,0),Vector3.new(0,12,0),if pine then 1.25 else 1.7,p.bark,true)
	trunk.Name="Trunk"; m.PrimaryPart=trunk
	limb(m,Vector3.new(0,10,0),lean,if pine then .85 else 1.12,p.bark,true)
	-- Root flare is one low profile piece, anchored into the terrain.
	limb(m,Vector3.new(0,-1.3,0),Vector3.new(0,2.1,0),if pine then 1.65 else 2.2,p.bark,false)
	if pine then
		foliage(m,Vector3.new(0,16,0),20,13,19,.22,p,.18)
		foliage(m,Vector3.new(-.4,23,0),15,12,14,.62,p,.05)
		foliage(m,Vector3.new(-1,30,1),9,12,9,.1,p,0)
	else
		local broad=if variant==3 then 1.18 elseif variant==2 then .86 else 1
		local a=Vector3.new(-5,21,2)
		local b=Vector3.new(6,23,-2)
		limb(m,Vector3.new(0,10,0),a,.77,p.bark,false)
		limb(m,Vector3.new(0,14,0),b,.66,p.bark,false)
		foliage(m,a+Vector3.new(-2,3,0),19*broad,13,17*broad,.34,p,.16)
		foliage(m,b+Vector3.new(1,3,0),18*broad,12,16*broad,-.44,p,0)
		foliage(m,lean+Vector3.new(0,8,0),17*broad,14,18*broad,.92,p,0)
	end
	trunk.PivotOffset=trunk.CFrame:ToObjectSpace(CFrame.new())
	return m
end
local templates={}
function Forest.init()
	for i=1,#palettes do
		local model=treeTemplate(i)
		-- Fuse each reusable canopy once; do not run CSG per tree/chunk.
		local leaves={}
		for _,part in ipairs(model:GetChildren()) do
			if part.Name=="Crown" or part.Name=="CanopySlope" then table.insert(leaves,part) end
		end
		local main=table.remove(leaves,1)
		if main and #leaves>0 then
			local ok,result=pcall(function()
				return main:UnionAsync(leaves,Enum.CollisionFidelity.Box,Enum.RenderFidelity.Automatic)
			end)
			if ok and result then
				result.Name="Canopy"; result.Material=Enum.Material.LeafyGrass; result.UsePartColor=false
				result.Anchored=true; result.CanCollide=false; result.CanTouch=false; result.CanQuery=false
				result.CastShadow=true; result.Reflectance=0; result.Parent=model
				main:Destroy()
				for _,part in ipairs(leaves) do part:Destroy() end
			else
				-- Keep the original geometry if CSG is unavailable on this server.
				warn("Forest canopy union unavailable; using primitive fallback",i)
			end
		end
		templates[i]=model
	end
end
function Forest.planted(id,position,variant,yaw,stage)
 local template=templates[variant] or templates[1]
 if not template then return nil end
 local m=template:Clone(); m.Name=id
 m:ScaleTo(.06+.94*(stage/20)^1.25)
 m:PivotTo(CFrame.new(position)*CFrame.Angles(0,yaw,0))
 m:SetAttribute("PlantedStage",stage)
 return m
end
local function slopeAt(x,z,height)
	return math.max(math.abs(height(x+4,z)-height(x-4,z)),math.abs(height(x,z+4)-height(x,z-4)))/8
end
local function tuft(parent,x,y,z,rng)
	local s=rng:NextNumber(.75,1.45)
	local palette={Color3.fromRGB(77,113,44),Color3.fromRGB(97,132,53),Color3.fromRGB(121,142,60)}
	local yaw=rng:NextNumber(0,math.pi*2)
	for j=1,3 do
		local a=yaw+j*math.pi*2/3
		local dir=Vector3.new(math.cos(a),0,math.sin(a))
		local len=s*rng:NextNumber(1.2,2)
		local blade=Instance.new("WedgePart")
		blade.Name="GrassBlade"; blade.Size=Vector3.new(.22*s,len,.56*s)
		blade.CFrame=CFrame.new(Vector3.new(x,y+len*.43,z)+dir*.25)*CFrame.Angles(0,-a,0)*CFrame.Angles(.32,0,0)
		blade.Color=palette[j]; blade.Material=Enum.Material.Grass; blade.Anchored=true
		blade.CanCollide=false; blade.CanTouch=false; blade.CanQuery=false; blade.CastShadow=false
		blade.Parent=parent
	end
end
function Forest.populate(parent,cx,cz,seedX,seedZ,height,allowTree)
	local x0,z0=cx*SIZE,cz*SIZE
	local hash=math.floor((cx*73856093+cz*19349663+seedX*100000+seedZ*10000)%2147483647)
	local rng=Random.new(hash)
	local rayParams=RaycastParams.new()
	rayParams.FilterType=Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances={workspace.Terrain}
	local function ground(x,z)
		local hit=workspace:Raycast(Vector3.new(x,115,z),Vector3.new(0,-145,0),rayParams)
		return if hit then hit.Position.Y else height(x,z)
	end
	-- Continuous noise across chunk edges: woodland belts and grassy clearings.
	local sites=math.floor(SIZE/(128/6)+.5)
	local spacing=SIZE/sites
	for ix=0,sites-1 do for iz=0,sites-1 do
		local x=x0+(ix+.5)*spacing+rng:NextNumber(-6,6)
		local z=z0+(iz+.5)*spacing+rng:NextNumber(-6,6)
		local density=math.noise(x/158+seedX,z/158+seedZ,19)*.7+math.noise(x/67+seedX,z/67+seedZ,7)*.3
		local chance=math.clamp(.76+density*1.6,.18,.98)
		-- Reserve an approachable initial clearing and avoid steep cliffs.
		if x*x+z*z>28*28 and rng:NextNumber()<chance and slopeAt(x,z,height)<.78 then
			local variant=rng:NextInteger(1,#templates)
			if density<-.10 and variant==4 then variant=2 end
			-- Consume identical random draws even when the climate rejects this tree.
			local scale=rng:NextNumber(.73,1.12); local yaw=rng:NextNumber(0,math.pi*2)
			if not allowTree or allowTree(x,z) then
				local m=templates[variant]:Clone()
				m.Name=string.format("Tree_%d_%d_%d_%d",cx,cz,ix,iz)
				m:ScaleTo(scale)
				m:PivotTo(CFrame.new(x,ground(x,z)-.65,z)*CFrame.Angles(0,yaw,0))
				m.Parent=parent
			end
		end
	end end
	-- Small clusters instead of isolated green spheres.
	for i=1,4 do
		local x,z=x0+rng:NextNumber(5,SIZE-5),z0+rng:NextNumber(5,SIZE-5)
		if x*x+z*z>15*15 and slopeAt(x,z,height)<.8 then
			tuft(parent,x,ground(x,z)-.1,z,rng)
			if i%3==0 then
				local nx,nz=x+rng:NextNumber(-2,2),z+rng:NextNumber(-2,2)
				tuft(parent,nx,ground(nx,nz)-.1,nz,rng)
			end
		end
	end
	for i=1,2 do
		local x,z=x0+rng:NextNumber(5,SIZE-5),z0+rng:NextNumber(5,SIZE-5)
		if x*x+z*z>23*23 then
			local y=ground(x,z)
			local s=rng:NextNumber(1.4,3.9)
			-- Low faceted stones, grey/brown, not smooth green balls.
			piece(parent,"Stone",Vector3.new(s,s*.60,s*.81),CFrame.new(x,y-.06,z)*CFrame.Angles(.08,rng:NextNumber(0,6.28),.18),Color3.fromRGB(108,111,98),Enum.Material.Rock,Enum.PartType.CornerWedge,false,false):SetAttribute("StoneSite",i-1)
		end
	end
 -- Independent RNG preserves original tree and stone placements.
 local bushRng=Random.new((hash+19374411)%2147483647)
 for i=1,2 do
  local x,z=x0+bushRng:NextNumber(7,57),z0+bushRng:NextNumber(7,57)
  if x*x+z*z>30*30 and bushRng:NextNumber()<.57 and slopeAt(x,z,height)<.55 and (not allowTree or allowTree(x,z)) then
   local y=ground(x,z); local scale=bushRng:NextNumber(.7,1.12)
   local m=Instance.new("Model"); m.Name="BerryBush"
   local col={Color3.fromRGB(62,112,52),Color3.fromRGB(82,132,57),Color3.fromRGB(49,91,43)}
   for n=1,4 do
    local angle=n*math.pi*.5+bushRng:NextNumber(-.4,.4); local at=Vector3.new(x+math.cos(angle)*.65*scale,y+.68*scale,z+math.sin(angle)*.65*scale)
    piece(m,"BerryLeaves",Vector3.new(1.85,1.5,1.7)*scale,CFrame.new(at)*CFrame.Angles(0,angle,0),col[n%3+1],Enum.Material.LeafyGrass,Enum.PartType.Ball,false,false)
   end
   for n=1,6 do
    local angle=n*math.pi/3+bushRng:NextNumber(-.25,.25); local at=Vector3.new(x+math.cos(angle)*1.32*scale,y+bushRng:NextNumber(.85,1.38)*scale,z+math.sin(angle)*1.32*scale)
    piece(m,"RedBerry",Vector3.new(.26,.29,.26)*scale,CFrame.new(at),Color3.fromRGB(187+n*5,34,39),Enum.Material.SmoothPlastic,Enum.PartType.Ball,false,false)
   end
   m.Parent=parent
  end
 end
end
return Forest
