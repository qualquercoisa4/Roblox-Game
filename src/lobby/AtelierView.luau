local RS=game:GetService("ReplicatedStorage")
local Geo=require(RS:WaitForChild("FacetedGeometry"))
local Art=require(RS:WaitForChild("AtelierArt"))
local Bases=require(RS:WaitForChild("AtelierBases"))
local View={}
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local function poly(parent,cf,w,h,d,color,n,lo,hi)
 local function ring(y,r)
  local pts={}
  for i=1,n do
   local u=2*pi*i/n
   pts[i]=cf*V(math.sin(u)*w*.5*r,y,math.cos(u)*d*.5*r)
  end
  return pts
 end
 local bottom,mid,top=ring(-h*.5,lo),ring(0,1),ring(h*.5,hi)
 for j=1,n do
  local k=j%n+1
  local light=color:Lerp(Color3.new(1,1,1),.026*(j%3))
  local shade=color:Lerp(Color3.new(),.13)
  Geo.triangle(parent,mid[j],mid[k],top[j],light)
  Geo.triangle(parent,mid[j],mid[k],bottom[j],shade)
  if hi>0 then
   Geo.triangle(parent,mid[k],top[k],top[j],light)
   Geo.triangle(parent,top[k],top[j],cf*V(0,h*.5,0),light)
  end
  if lo>0 then
   Geo.triangle(parent,mid[k],bottom[k],bottom[j],shade)
   Geo.triangle(parent,bottom[k],bottom[j],cf*V(0,-h*.5,0),shade)
  end
 end
end
function View.new(parent,spec)
 local frame=Instance.new("ViewportFrame")
 frame.Size=UDim2.fromScale(1,1); frame.BackgroundTransparency=1; frame.Parent=parent
 frame.LightDirection=V(.55,-.86,-.75)
 frame.LightColor=Color3.fromRGB(244,248,255); frame.Ambient=Color3.fromRGB(177,185,198)
 local model=Instance.new(if spec.rank and spec.category==5 then "WorldModel" else "Model"); model.Parent=frame
 local lid=Instance.new("Model"); lid.Parent=model
 local animate
 if spec.rank then animate=Bases.mount(model,spec) else
 Art.draw(spec,function(group,x,y,z,w,h,d,hex,a,n,lo,hi)
  local container=if group==1 then lid else model
  local cf=F(x,y,z)*R(0,0,a)
  local color=Color3.fromHex(hex)
  if n==0 then
   local p=Instance.new("Part")
   p.Size=V(w,h,d); p.Color=color; p.Anchored=true; p.CastShadow=false
   p.CanTouch=false; p.CanQuery=false; p.CanCollide=false
   p.Material=Enum.Material.SmoothPlastic; p.CFrame=cf; p.Parent=container
  else poly(container,cf,w,h,d,color,n,lo,hi) end
 end)
 end
 local camera=Instance.new("Camera"); camera.FieldOfView=27; camera.Parent=frame; frame.CurrentCamera=camera
 if animate then animate() end
 local center,size=model:GetBoundingBox()
 local focus=center.Position
 local radius=math.max(size.Y*1.1,size.X,size.Z)
 -- Conservative perspective fit over a full orbit. Reserve headroom for
 -- the maximum reveal zoom and vertical hover without shrinking flat items.
 local pitch=if spec.piece then .38 elseif spec.rank then .18 else .29
 local unit=math.sqrt(1+pitch*pitch)
 local sn,cs=pitch/unit,1/unit
 local cot=1/math.tan(math.rad(camera.FieldOfView/2))
 local orbit=radius*2.85
 if spec.rank then
  for _,part in ipairs(model:GetDescendants()) do
   if part:IsA("BasePart") then
    local half=part.Size*.5
    local cf=part.CFrame
    for sx=-1,1,2 do for sy=-1,1,2 do for sz=-1,1,2 do
     local v=cf*V(sx*half.X,sy*half.Y,sz*half.Z)-focus
     local radial=math.sqrt(v.X*v.X+v.Z*v.Z)
     local vertical=radial*cs+v.Y*sn+(math.abs(v.Y)*cs+radial*sn)*cot
     local horizontal=v.Y*sn+radial*math.sqrt(cs*cs+cot*cot)
     orbit=math.max(orbit,math.max(vertical,horizontal)*1.18/unit)
    end end end
   end
  end
 end
 if animate then focus=V(0,-.25,0); orbit=math.max(22,orbit) end
 local base=lid:GetPivot()
 local hinge=F(0,.32,-1.26)
 local initial=if spec.category==3 and spec.rank then .22 else .44
 local function pose(yaw,zoom,open)
  if animate then animate() end
  if open then lid:PivotTo(hinge*R(-open*1.88,0,0)*hinge:Inverse()*base) end
  local angle=initial+(yaw or 0)
  local look=focus+V(0,(open or 0)*.58,0)
  local distance=orbit/(zoom or 1)
  camera.CFrame=CFrame.lookAt(look+V(math.sin(angle),pitch,math.cos(angle))*distance,look)
 end
 pose()
 return frame,pose
end
return View
