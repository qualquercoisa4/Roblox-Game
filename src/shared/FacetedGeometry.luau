-- Flat-shaded geometry from the Godot NatureArt ellipsoid algorithm.
-- No downloadable assets, image/mesh API permissions or runtime CSG are required.
local G={}
local function wedge(parent,color)
 local p=Instance.new("WedgePart"); p.Name="Facet"; p.Anchored=true; p.CanCollide=false; p.CanQuery=false; p.CanTouch=false
 p.CastShadow=false; p.Material=Enum.Material.SmoothPlastic; p.Color=color; p.Reflectance=0; p.Parent=parent; return p
end
-- Each triangle is split at the altitude of its longest edge into two right triangles.
-- Wedge faces are actual planar geometry, not the smooth spheres used before.
function G.placeTriangle(a,b,c,p1,p2)
 local ab,ac,bc=b-a,c-a,c-b
 if ab:Dot(ab)>ac:Dot(ac) and ab:Dot(ab)>bc:Dot(bc) then a,c=c,a
 elseif ac:Dot(ac)>bc:Dot(bc) and ac:Dot(ac)>ab:Dot(ab) then a,b=b,a end
 ab,ac,bc=b-a,c-a,c-b
 local normal=ac:Cross(ab)
 if normal.Magnitude<.00001 or bc.Magnitude<.00001 then return end
 local right=normal.Unit; local back=bc.Unit; local up=back:Cross(right).Unit
 local height=math.abs(ab:Dot(up))
 p1.Size=Vector3.new(.012,math.max(.001,height),math.max(.001,math.abs(ab:Dot(back))))
 p1.CFrame=CFrame.fromMatrix((a+b)*.5,right,up,back)
 p2.Size=Vector3.new(.012,math.max(.001,height),math.max(.001,math.abs(ac:Dot(back))))
 p2.CFrame=CFrame.fromMatrix((a+c)*.5,-right,up,-back)
end
function G.triangle(parent,a,b,c,color)
 if (b-a):Cross(c-a).Magnitude<.00001 then return nil end
 local p,q=wedge(parent,color),wedge(parent,color)
 G.placeTriangle(a,b,c,p,q)
 return {a,b,c,p,q}
end
function G.ellipsoid(parent,cf,size,color,sides,rings,shade)
 local list={}
 local function vertex(j,i)
  local lat=-math.pi/2+math.pi*j/rings; local angle=2*math.pi*i/sides
  return cf:PointToWorldSpace(Vector3.new(math.cos(lat)*math.cos(angle),math.sin(lat),math.cos(lat)*math.sin(angle))*size*.5)
 end
 local function add(a,b,c,col)
  local t=G.triangle(parent,a,b,c,col); if t then table.insert(list,t) end
 end
 for j=0,rings-1 do
  for i=0,sides-1 do
   local a,b,c,d=vertex(j,i),vertex(j,i+1),vertex(j+1,i),vertex(j+1,i+1)
   local col=color:Lerp(Color3.new(1,1,1),(shade or .035)*((i+j)%3))
   if j>0 then add(a,b,c,col) end
   if j<rings-1 then add(b,d,c,col:Lerp(Color3.new(0,0,0),.025)) end
  end
 end
 return list
end
return G
