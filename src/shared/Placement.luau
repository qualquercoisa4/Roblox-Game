local RS=game:GetService("ReplicatedStorage")
local Water=require(RS:WaitForChild("WaterSurface"))
local P={}
function P.candidate(character,point,turn)
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if not root or typeof(point)~="Vector3" or point.X~=point.X or point.Y~=point.Y or point.Z~=point.Z or (root.Position-point).Magnitude>19 then return nil end
 if type(turn)~="number" or turn%1~=0 or turn<0 or turn>3 then return nil end
 local ray=RaycastParams.new(); ray.FilterType=Enum.RaycastFilterType.Include; ray.FilterDescendantsInstances={workspace.Terrain}; ray.IgnoreWater=true
 local hit=workspace:Raycast(point+Vector3.new(0,3,0),Vector3.new(0,-6,0),ray)
 if not hit or hit.Normal.Y<.85 then return nil end
 local pos=hit.Position
 local direction=root.Position-pos
 local facing=math.floor(math.atan2(direction.X,direction.Z)/(math.pi*.5)+.5)
 local rotation=CFrame.Angles(0,(facing+turn)%4*math.pi*.5,0)
 local lo,hi=pos.Y,pos.Y
 for _,x in ipairs({-2.35,2.35}) do for _,z in ipairs({-1.35,1.35}) do
  local q=pos+rotation:VectorToWorldSpace(Vector3.new(x,0,z))
  local ground=workspace:Raycast(q+Vector3.new(0,3,0),Vector3.new(0,-6,0),ray)
  if not ground or ground.Normal.Y<.78 then return nil end
  lo=math.min(lo,ground.Position.Y); hi=math.max(hi,ground.Position.Y)
  local sea=Water.surfaceAt(q)
  if sea and sea>ground.Position.Y then return nil end
 end end
 if hi-lo>1.5 then return nil end
 local cf=CFrame.new(pos.X,hi+.12,pos.Z)*rotation
 local overlap=OverlapParams.new(); overlap.FilterType=Enum.RaycastFilterType.Exclude
 overlap.FilterDescendantsInstances={workspace.Terrain}; overlap.MaxParts=50
 for _,part in ipairs(workspace:GetPartBoundsInBox(cf*CFrame.new(0,1.95,0),Vector3.new(4.85,3.7,2.85),overlap)) do
  if part.CanCollide or part:IsDescendantOf(character) then return nil end
 end
 local sight=RaycastParams.new(); sight.FilterType=Enum.RaycastFilterType.Exclude; sight.FilterDescendantsInstances={character}; sight.IgnoreWater=true
 local obstruction=workspace:Raycast(root.Position,cf.Position+Vector3.new(0,1.6,0)-root.Position,sight)
 if obstruction and (obstruction.Position-cf.Position).Magnitude>2.6 then return nil end
 return cf
end
return P
