local Forest={}
local palettes={
	{bark=Color3.fromRGB(100,71,44),leaf=Color3.fromRGB(74,145,43),light=Color3.fromRGB(108,176,56)},
	{bark=Color3.fromRGB(124,94,62),leaf=Color3.fromRGB(91,157,54),light=Color3.fromRGB(139,185,62)},
	{bark=Color3.fromRGB(77,57,42),leaf=Color3.fromRGB(40,105,46),light=Color3.fromRGB(67,137,54)},
}
local function piece(parent,name,size,cf,color,shape,solid)
	local p=Instance.new("Part")
	p.Name=name; p.Size=size; p.CFrame=cf; p.Color=color
	p.Shape=shape or Enum.PartType.Block
	p.Material=Enum.Material.SmoothPlastic
	p.Anchored=true; p.CanCollide=solid; p.CanTouch=false; p.CanQuery=solid
	p.CastShadow=solid or name=="Crown"
	p.TopSurface=Enum.SurfaceType.Smooth; p.BottomSurface=Enum.SurfaceType.Smooth
	p.Parent=parent
	return p
end
local function limb(parent,a,b,r,color,solid)
	local d=b-a
	return piece(parent,"Wood",Vector3.new(d.Magnitude,r*2,r*2),CFrame.lookAt((a+b)*.5,b)*CFrame.Angles(0,math.pi/2,0),color,Enum.PartType.Cylinder,solid)
end
local function treeTemplate(variant)
	local m=Instance.new("Model")
	m.Name="Tree"
	local p=palettes[variant]
	local base=Vector3.zero
	local trunk=limb(m,base-Vector3.new(0,1,0),Vector3.new(0,22,0),1.5,p.bark,true)
	trunk.Name="Trunk"
	m.PrimaryPart=trunk
	-- Branches and asymmetric overlapping crowns create one continuous silhouette.
	limb(m,Vector3.new(0,11,0),Vector3.new(-5,21,1),.75,p.bark,false)
	limb(m,Vector3.new(0,13,0),Vector3.new(5,23,-1),.65,p.bark,false)
	local canopy=if variant==3 then 1.08 elseif variant==2 then .86 else 1
	piece(m,"Crown",Vector3.new(19,15,17)*canopy,CFrame.new(-4,24,1)*CFrame.Angles(.12,.4,-.15),p.leaf,Enum.PartType.Ball,false)
	piece(m,"CrownSide",Vector3.new(17,13,16)*canopy,CFrame.new(5,25,-2)*CFrame.Angles(-.16,-.4,.18),p.leaf:Lerp(p.light,.32),Enum.PartType.Ball,false)
	piece(m,"CrownTop",Vector3.new(16,15,15)*canopy,CFrame.new(0,31,1)*CFrame.Angles(.08,.7,.13),p.light,Enum.PartType.Ball,false)
	-- Define a stable root pivot, independent of the bounding box.
	trunk.PivotOffset=trunk.CFrame:ToObjectSpace(CFrame.new())
	return m
end
local templates={}
function Forest.init()
	for i=1,#palettes do templates[i]=treeTemplate(i) end
end
function Forest.populate(parent,cx,cz,seedX,seedZ,height)
	local x0,z0=cx*128,cz*128
	local hash=math.floor((cx*73856093+cz*19349663+seedX*100000+seedZ*10000)%2147483647)
	local rng=Random.new(hash)
	-- Six by six stratified sites: avoid random barren patches or tree stacks.
	local spacing=128/6
	local rayParams=RaycastParams.new()
	rayParams.FilterType=Enum.RaycastFilterType.Include
	rayParams.FilterDescendantsInstances={workspace.Terrain}
	for ix=0,5 do for iz=0,5 do
		local x=x0+(ix+.5)*spacing+rng:NextNumber(-4,4)
		local z=z0+(iz+.5)*spacing+rng:NextNumber(-4,4)
		local density=math.noise(x/150+seedX,z/150+seedZ,19)
		local chance=math.clamp(.84+density*.38,.62,.98)
		if x*x+z*z>25*25 and rng:NextNumber()<chance then
			local hit=workspace:Raycast(Vector3.new(x,115,z),Vector3.new(0,-145,0),rayParams)
			local h=if hit then hit.Position.Y else height(x,z)
			local variant=rng:NextInteger(1,#templates)
			local m=templates[variant]:Clone()
			m.Name=string.format("Tree_%d_%d_%d_%d",cx,cz,ix,iz)
			m:ScaleTo(rng:NextNumber(.78,1.12))
			m:PivotTo(CFrame.new(x,h-.6,z)*CFrame.Angles(0,rng:NextNumber(0,math.pi*2),0))
			m.Parent=parent
		end
	end end
	-- A sparse understory provides depth at ground level without dense collision.
	for i=1,8 do
		local x,z=x0+rng:NextNumber(4,124),z0+rng:NextNumber(4,124)
		if x*x+z*z>22*22 then
			local hit=workspace:Raycast(Vector3.new(x,115,z),Vector3.new(0,-145,0),rayParams)
			local h=if hit then hit.Position.Y else height(x,z)
			local s=rng:NextNumber(2.8,5.2)
			if i<=6 then
				piece(parent,"Shrub",Vector3.new(s*1.5,s*.72,s),CFrame.new(x,h+s*.23,z)*CFrame.Angles(0,rng:NextNumber(0,6.28),0),Color3.fromRGB(72,133+rng:NextInteger(0,25),48),Enum.PartType.Ball,false)
			else
				piece(parent,"Rock",Vector3.new(s,s*.62,s*.84),CFrame.new(x,h+s*.15,z)*CFrame.Angles(.13,rng:NextNumber(0,6.28),.23),Color3.fromRGB(123,128,115),Enum.PartType.Ball,false)
			end
		end
	end
end
return Forest
