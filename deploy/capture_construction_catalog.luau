-- Offline geometry inventory. Evaluate the real procedural art constructors,
-- not approximations from screenshots. The mock records only data, never
-- starts gameplay or grants access to network/datastores. Run with Lune.
local fs=require("@lune/fs")
local luau=require("@lune/luau")
local roblox=require("@lune/roblox")
local serde=require("@lune/serde")
local V,CF,C,Enum=roblox.Vector3,roblox.CFrame,roblox.Color3,roblox.Enum
local function vector(v) return {v.X,v.Y,v.Z} end
local function color(c) return {math.round(c.R*255),math.round(c.G*255),math.round(c.B*255)} end
local function matrix(cf) return {cf:GetComponents()} end
local function enum(e) return tostring(e):match("([^%.]+)$") end
local methods={}
local meta={}
local base={Part=true,WedgePart=true,CornerWedgePart=true,MeshPart=true,UnionOperation=true,TrussPart=true,Seat=true}
function meta.__index(o,k)
 if k=="Position" and base[o._class] then return o._props.CFrame.Position end
 if k=="ClassName" then return o._class end
 local m=methods[k]; if m then return m end
 if o._props[k]~=nil then return o._props[k] end
 for _,child in ipairs(o._children) do if child.Name==k then return child end end
 return nil
end
function meta.__newindex(o,k,v)
 if k=="Parent" then
  local old=o._props.Parent
  if old then local i=table.find(old._children,o); if i then table.remove(old._children,i) end end
  if v then table.insert(v._children,o) end
 elseif k=="Position" and base[o._class] then o._props.CFrame=CF.new(v)*o._props.CFrame.Rotation; return end
 o._props[k]=v
end
local function inst(class,parent)
 local o=setmetatable({_class=class,_props={Name=class,Size=V.new(4,1,2),CFrame=CF.identity,WorldPivot=CF.identity,PivotOffset=CF.identity,Transparency=0,Color=C.new(.64,.64,.64),Material=Enum.Material.Plastic,Shape=Enum.PartType.Block,CastShadow=true,CanCollide=true,CanQuery=true,CanTouch=true,Anchored=false,Reflectance=0},_children={},_attrs={},_scale=1},meta)
 if parent then o.Parent=parent end
 return o
end
function methods:IsA(class) return class==self._class or (class=="BasePart" and base[self._class]) or class=="Instance" end
function methods:GetChildren() return table.clone(self._children) end
function methods:GetDescendants()
 local result={}
 local function walk(n) for _,c in ipairs(n._children) do table.insert(result,c); walk(c) end end
 walk(self); return result
end
function methods:FindFirstChild(n,recursive)
 for _,c in ipairs(self._children) do if c.Name==n then return c end end
 if recursive then for _,c in ipairs(self:GetDescendants()) do if c.Name==n then return c end end end
 return nil
end
function methods:FindFirstChildWhichIsA(n,recursive)
 local list=if recursive then self:GetDescendants() else self._children
 for _,c in ipairs(list) do if c:IsA(n) then return c end end
 return nil
end
methods.FindFirstChildOfClass=methods.FindFirstChildWhichIsA
function methods:WaitForChild(n) return self:FindFirstChild(n) or inst("ModuleScript",self):_rename(n) end
function methods:_rename(n) self.Name=n; return self end
function methods:GetAttribute(k) return self._attrs[k] end
function methods:SetAttribute(k,v) self._attrs[k]=v end
function methods:AddTag(_) end
function methods:RemoveTag(_) end
function methods:GetAttributes() return table.clone(self._attrs) end
function methods:IsDescendantOf(o) local p=self.Parent; while p do if p==o then return true end; p=p.Parent end; return false end
function methods:FindFirstAncestorOfClass(n) local p=self.Parent; while p do if p:IsA(n) then return p end; p=p.Parent end; return nil end
function methods:Destroy() for _,c in ipairs(self:GetChildren()) do c:Destroy() end; self.Parent=nil end
function methods:Clone()
 local map={}
 local function clone(o)
  local n=inst(o.ClassName); map[o]=n
  n._attrs=table.clone(o._attrs); n._scale=o._scale
  for k,v in pairs(o._props) do if k~="Parent" then n._props[k]=v end end
  for _,c in ipairs(o._children) do clone(c).Parent=n end
  return n
 end
 local r=clone(self)
 for _,o in pairs(map) do
  for _,key in ipairs({"PrimaryPart","Part0","Part1","Attachment0","Attachment1"}) do if map[o._props[key]] then o._props[key]=map[o._props[key]] end end
 end
 return r
end
function methods:GetPivot()
 if self:IsA("BasePart") then return self.CFrame*self.PivotOffset end
 return if self.PrimaryPart then self.PrimaryPart:GetPivot() else self.WorldPivot
end
function methods:PivotTo(target)
 local delta=target*self:GetPivot():Inverse()
 if self:IsA("BasePart") then self.CFrame=delta*self.CFrame; return end
 for _,c in ipairs(self:GetDescendants()) do
  if c:IsA("BasePart") then c.CFrame=delta*c.CFrame elseif c:IsA("Model") then c.WorldPivot=delta*c.WorldPivot end
 end
 self.WorldPivot=target
end
function methods:GetScale() return self._scale end
function methods:ScaleTo(scale)
 local factor=scale/self._scale; local pivot=self:GetPivot()
 for _,c in ipairs(self:GetDescendants()) do if c:IsA("BasePart") then
  local localCF=pivot:ToObjectSpace(c.CFrame); c.CFrame=pivot*CF.new(localCF.Position*factor)*localCF.Rotation
  c.Size*=factor
 end end
 self._scale=scale
end
function methods:UnionAsync() error("CSG deliberately not simulated; source primitives retained") end
function methods:IsServer() return false end
function methods:IsClient() return false end
function methods:GetService(n) return self:WaitForChild(n) end
local game=inst("DataModel"); local rs=inst("ReplicatedStorage",game); rs.Name="ReplicatedStorage"
local work=inst("Workspace",game); work.Name="Workspace"; work.Terrain=inst("Terrain",work)
local fakeRandom={new=function(seed)
 local state=math.abs(seed or 1)%2147483647
 local r={}
 function r:NextNumber(a,b) state=(state*48271+1)%2147483647; return (a or 0)+((b or 1)-(a or 0))*state/2147483647 end
 function r:NextInteger(a,b) return math.min(b,math.floor(self:NextNumber(a,b+1))) end
 return r
end}
local cache={}
local facets={}
local function captureTriangle(t)
 if t then
  local rec={a=t[1],b=t[2],c=t[3],part=t[4],other=t[5]}; t[4]._props.CaptureFacet=rec; t[5]._props.CaptureFacet=rec
 end
 return t
end
local function module(n)
 n=if type(n)=="string" then n:match("([^/]+)$") else n.Name
 if n=="MeshBank" then return {available=function() return false end,parts=function() return nil end,tree=function() return false end,clone=function() return nil end,cloneStretched=function() return nil end} end
 if cache[n] then return cache[n] end
 local path
 for _,dir in ipairs({"src/shared/","src/world/","src/lobby/"}) do if fs.isFile(dir..n..".luau") then path=dir..n..".luau"; break end end
 assert(path,"Missing module "..n)
 local data=fs.readFile(path)
 if n=="ForestV1" then data=data:gsub("return Forest%s*$","Forest.captureTree=treeTemplate\nreturn Forest") end
 if n=="Minerals" then data=data:gsub("return Minerals%s*$","Minerals.captureRock=rock\nreturn Minerals") end
 if n=="Camps" then data=data:gsub("return M%s*$","M.captureArt=art\nreturn M") end
 local env={game=game,workspace=work,script=rs:WaitForChild(n),require=module,Instance={new=inst},Vector3=V,CFrame=CF,Color3=C,Enum=Enum,Random=fakeRandom,task={defer=function() end,spawn=function() end,delay=function() end,wait=function() end}}
 for _,k in ipairs({"Vector2","UDim","UDim2","NumberRange","NumberSequence","NumberSequenceKeypoint","ColorSequence","ColorSequenceKeypoint","BrickColor","Rect","RaycastParams"}) do env[k]=roblox[k] or {new=function(...) return {...} end} end
 local result=luau.load(data,{environment=env,debugName=path})()
 cache[n]=result
 if n=="FacetedGeometry" then
  local original=result.triangle
  result.triangle=function(...) return captureTriangle(original(...)) end
 end
 return result
end
local catalog,failures={},{}
local function capture(name,fn)
 local ok,result=pcall(fn)
 if not ok or not result then failures[name]=tostring(result); print("SKIP",name,tostring(result)); return end
 local nodes,parts,triangles,seen={}, {}, {}, {}
 local function visit(o,path)
  local parent=o.Parent; local pth=path
  if o:IsA("BasePart") then
   -- Ignore the two physical wedges of each original mathematical triangle.
   local f=o.CaptureFacet
   if f then
    if not seen[f] then seen[f]=true; table.insert(triangles,{group=path,vertices={vector(f.a),vector(f.b),vector(f.c)},color=color(o.Color),material=enum(o.Material),transparency=o.Transparency,shadow=o.CastShadow}) end
   else
    local desc={name=o.Name,group=path,class=o.ClassName,shape=enum(o.Shape),size=vector(o.Size),cf=matrix(o.CFrame),color=color(o.Color),material=enum(o.Material),transparency=o.Transparency,shadow=o.CastShadow,collide=o.CanCollide,query=o.CanQuery,touch=o.CanTouch,children=#o:GetChildren(),inlay=o:GetAttribute("AtelierInlay")==true,decor=o:GetAttribute("Decor")==true,invisible=o:GetAttribute("Invisible")==true,pivot=parent and parent.PrimaryPart==o or false}
    table.insert(parts,desc)
   end
  elseif o:IsA("Model") then
   pth=path.."/"..o.Name
   table.insert(nodes,{name=o.Name,path=pth,pivot=matrix(o:GetPivot())})
  end
  for _,child in ipairs(o:GetChildren()) do
   -- For creatures, invisible BasePart pivots are the rigid joint identity.
   visit(child,if o:IsA("BasePart") then pth.."/"..o.Name else pth)
  end
 end
 visit(result,"")
 local count=#parts+#triangles*2
 catalog[name]={parts=parts,triangles=triangles,nodes=nodes,sourceParts=count}
 print("MODEL",name,count,#triangles)
 result:Destroy()
end
local function guard(name,fn) local ok,err=pcall(fn); if not ok then failures[name]=tostring(err); print("FAMILY SKIP",name,tostring(err)) end end

local art=module("BuildModels")
if require("@lune/process").args[1]=="--test-colliders" then
 local compact=module("ConstructionColliders")
 local bank=serde.decode("json",fs.readFile("assets/mesh-bank/construction/construction01/manifest.json"))
 local before,after,visuals=0,0,0
 for key,groups in pairs(bank.variants) do
  local model=art.make(key:sub(7),false)
  local original=model:Clone()
  compact(model)
  local volume=0
  for _,p in ipairs(original:GetDescendants()) do
   if not p:IsA("BasePart") then continue end
   before+=1
   volume+=p.Size.X*p.Size.Y*p.Size.Z
   local parent=if p.Parent==original then model else model:FindFirstChild(p.Parent.Name)
   local covered=false
   for _,q in ipairs(parent:GetChildren()) do
    if p.Name~=q.Name or not q:IsA("BasePart") then continue end
    local rel=q.CFrame:ToObjectSpace(p.CFrame)
    if rel.UpVector.Y<.99999 or rel.RightVector.X<.99999 then continue end
    local d=rel.Position
    if math.abs(d.X)*2+p.Size.X<=q.Size.X+.0001 and math.abs(d.Y)*2+p.Size.Y<=q.Size.Y+.0001 and math.abs(d.Z)*2+p.Size.Z<=q.Size.Z+.0001 then
     covered=true; break
    end
   end
   assert(covered,key.." "..p.Name)
  end
  for _,q in ipairs(model:GetDescendants()) do
   if q:IsA("BasePart") then
    volume-=q.Size.X*q.Size.Y*q.Size.Z
    after+=1
   end
  end
  assert(math.abs(volume)<.001,key)
  for group in pairs(groups) do
   visuals+=1
   local name=group:match("^(.-)_%d+$")
   local a=if name=="Root" then model else model:FindFirstChild(name)
   local b=if name=="Root" then original else original:FindFirstChild(name)
   assert(a.PrimaryPart.Parent==a and (a:GetPivot().Position-b:GetPivot().Position).Magnitude<.0001,key)
  end
 end
 print("Collider coverage, volume and pivots passed",before,after,visuals)
 return
end
local atelier=module("Atelier")
local detail=module("ConstructionArt")
local kit=module("ConstructionCatalog")
local names={}
for id in pairs(art.sizes) do table.insert(names,id) end
table.sort(names)
for _,id in ipairs(names) do
 capture("build_"..id,function()
  if id=="bench" or id=="furnace" or id=="anvil" then return module("ItemModels").make(id,false) end
  return art.make(id,false)
 end)
 if kit.items[id] then
  capture("detail_"..id,function()
   local m=art.make(id,false)
   detail.decorate(m,atelier.items[kit.items[id].skin],false)
   return m
  end)
 end
end
-- Preserve exact live Forest King palette and geometry before changing rendering.
for id,item in pairs(atelier.items) do
 if item.category==4 and not item.legacy and item.base=="king" then
  capture("skin_"..id,function()
   local m=module("ForestKingArt").forestKing(CF.identity)
   local cosmetics=module("CreatureCosmetics"); cosmetics.paint(m,item); cosmetics.decorate(m,item)
   return m
  end)
 end
end
fs.writeDir("mesh-capture")
fs.writeFile("mesh-capture/construction.json",serde.encode("json",{models=catalog,failures=failures}))
print("CAPTURE_DONE",#names)
