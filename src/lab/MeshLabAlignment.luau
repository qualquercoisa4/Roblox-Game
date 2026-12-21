-- Recover the transform actually applied by Roblox's importer instead of
-- assuming it preserves the GLB's local +X/+Y/+Z directions and stud scale.
local A={}
function A.solve(parts,data,V,CF)
 local body,head,ear1,ear2=parts.BWBody,parts.BWHead,parts.BWEar1,parts.BWEar2
 if not (body and head and ear1 and ear2) then return nil,"calibration markers missing" end
 local origin=body.Position
 local x,y,z=head.Position-origin,ear1.Position-origin,ear2.Position-origin
 local scale=(x.Magnitude+y.Magnitude+z.Magnitude)/210
 if scale<.0001 then return nil,"degenerate calibration" end
 for _,axis in ipairs({x,y,z}) do
  if math.abs(axis.Magnitude/70/scale-1)>.025 then return nil,"nonuniform importer scale" end
 end
 x,y,z=x.Unit,y.Unit,z.Unit
 if math.abs(x:Dot(y))>.015 or math.abs(x:Dot(z))>.015 or math.abs(y:Dot(z))>.015 or x:Cross(y):Dot(z)<.99 then
  return nil,"reflected or skewed import"
 end
 local basis=CF.fromMatrix(origin,x,y,z)
 local result={}
 local function abs(v) return V.new(math.abs(v.X),math.abs(v.Y),math.abs(v.Z)) end
 for name,d in pairs(data) do
  local p=parts[name]; if not p then return nil,"missing "..name end
  local center=basis:PointToObjectSpace(p.Position)/scale
  if (center-V.new(table.unpack(d.upload))).Magnitude>.25 then return nil,"unexpected imported position "..name end
  local rotation=basis.Rotation:ToObjectSpace(p.CFrame.Rotation)
  local size=p.Size/scale
  local bounds=abs(rotation.RightVector*size.X)+abs(rotation.UpVector*size.Y)+abs(rotation.LookVector*size.Z)
  local expected=V.new(table.unpack(d.size))
  if (bounds-expected).Magnitude>math.max(.09,expected.Magnitude*.035) then
   return nil,"distorted imported bounds "..name
  end
  result[name]={rotation=rotation,size=size}
 end
 return result
end
return A
