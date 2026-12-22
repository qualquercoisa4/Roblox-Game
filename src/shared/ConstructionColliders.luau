-- Run in model coordinates before placement. Merge only flush boxes with
-- identical cross sections and physics, never across a hinge or opening.
local axes={"X","Y","Z"}
local mergeable={Board=true,DoorBoard=true,RoofStone=true,FoundationStone=true}
local function join(a,b)
 if a.Name~=b.Name or a.Material~=b.Material or a:GetAttribute("Decor")~=b:GetAttribute("Decor") then return false end
 local delta=a.CFrame:ToObjectSpace(b.CFrame)
 if delta.RightVector:Dot(Vector3.xAxis)<.999999 or delta.UpVector:Dot(Vector3.yAxis)<.999999 then return false end
 local d=delta.Position
 for i,k in ipairs(axes) do
  local u,v=axes[i%3+1],axes[(i+1)%3+1]
  if math.abs(d[u])+math.abs(d[v])<.00001 and a.Size[u]==b.Size[u] and a.Size[v]==b.Size[v]
   and math.abs(math.abs(d[k])-(a.Size[k]+b.Size[k])/2)<.00001 then
   local pivot=a:GetPivot()
   local direction=d.Unit
   a.CFrame*=CFrame.new(direction*b.Size[k]/2)
   a.Size+=Vector3.new(math.abs(direction.X),math.abs(direction.Y),math.abs(direction.Z))*b.Size[k]
   a.PivotOffset=a.CFrame:ToObjectSpace(pivot)
   b:Destroy()
   return true
  end
 end
 return false
end
local function compact(model)
 local boxes={}
 for _,p in ipairs(model:GetChildren()) do
  if p:IsA("Model") then compact(p)
  elseif p:IsA("Part") and p.Name~="Canvas" then
   p.Transparency=1
   p:SetAttribute("Invisible",true)
   if mergeable[p.Name] then table.insert(boxes,p) end
  end
 end
 for i,a in ipairs(boxes) do
  if not a.Parent then continue end
  local changed=true
  while changed do
   changed=false
   for j=i+1,#boxes do
    local b=boxes[j]
    if b.Parent and b~=model.PrimaryPart and join(a,b) then changed=true end
   end
  end
 end
end
return compact
