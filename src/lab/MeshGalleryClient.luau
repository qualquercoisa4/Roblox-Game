-- The same imported models as the private game. Only one pair exists locally.
-- No ScreenGui, no overlay in the viewing area, no collision with specimens.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Bank=require(RS:WaitForChild("MeshBank"))
local Models=require(RS:WaitForChild("CreatureModels"))
local Baked=require(RS:WaitForChild("BakedCreatureRig"))
local Manifest=require(RS:WaitForChild("MeshBankManifest"))
local Motion=require(RS:WaitForChild("GalleryCreatureMotion"))
local KingMotion=require(RS:WaitForChild("GalleryKingMotion"))
local KingClips=require(RS:WaitForChild("ForestKingMotion"))
local OldArt=require(RS:WaitForChild("GalleryOriginalKingArt"))
local NewArt=require(RS:WaitForChild("GalleryOptimizedKingArt"))
local CF=CFrame.new
local G={}
local families={}
local function add(title,kind,bank,variants,clips,scale)
 table.insert(families,{title=title,kind=kind,bank=bank,variants=variants,clips=clips,scale=scale or 1})
end
local function creatures(kind,colors)
 local v={}
 for i,n in ipairs(colors) do for _,high in ipairs({true,false}) do
  table.insert(v,{key=kind..i..(if high then "H" else "L"),seed=n,high=high,label="Cor "..i.." / "..(if high then "perto" else "longe")})
 end end
 return v
end
add("Javali","boar","boar",creatures("boar",{.1,.4,.8}),{"idle","walk","charge","dig","sniff","windup","lie","recover"})
add("Lebre","hare","hare",creatures("hare",{.4,.8}),{"idle","walk","flee"})
add("Pinguim","penguin","penguin",creatures("penguin",{.4,.8}),{"idle","walk","slide","flee"})
local trees={}
for i=1,5 do table.insert(trees,{key="tree"..i,label=if i==5 then "Pinheiro nevado" else "Variação "..i,index=i}) end
add("Árvores","tree","tree",trees,nil,.78)
add("Slime","slime","minor",{{key="Slime_high",high=true,label="Perto"},{key="Slime_low",high=false,label="Longe"}},{"idle","crouch","jump","heavy_crouch","heavy_jump","slam"})
add("Planta carnívora","carnivore","minor",{{key="Carnivore_high",high=true,label="Perto"},{key="Carnivore_low",high=false,label="Longe"}},{"idle","windup","lunge","bite","retract"})
add("Abelha invocada","bee","minor",{{key="bee",label="Original"}},{"idle"})
local king={}
for _,clip in ipairs(KingClips.Clips) do table.insert(king,clip.id) end
add("Forest King","king","boss",{{key="forestKing",label="Escala de exposição"}},king,.86)
add("Árvore ancestral","ancestralTree","boss",{{key="ancestralTree",label="Escala de exposição"}},nil,.55)
add("Árvore sagrada","sacredTree","boss",{{key="sacredTree",label="Escala de exposição"}},nil,.8)
local function textOn(part,face)
 local gui=Instance.new("SurfaceGui"); gui.Face=face; gui.CanvasSize=Vector2.new(1050,150); gui.LightInfluence=.2; gui.Parent=part
 local t=Instance.new("TextLabel"); t.Size=UDim2.fromScale(1,1); t.BackgroundTransparency=1; t.TextColor3=Color3.fromRGB(238,241,231); t.Font=Enum.Font.GothamMedium; t.TextSize=37; t.TextWrapped=true; t.Parent=gui; return t
end
local function count(m)
 local n=0; for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then n+=1 end end; return n
end
local function sanitize(m)
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") then p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
  elseif p:IsA("ParticleEmitter") or p:IsA("PointLight") then p.Enabled=false end
 end
end
local function triangleCount(f,v)
 local spec=Manifest[f.bank]; local total=0
 for _,name in pairs(spec.variants[v.key]) do total+=spec.meshes[name].triangles or 0 end
 return total
end
local function make(f,v,new,base,templates,parent)
 local kind=f.kind
 local m,step
 if kind=="tree" then
  if new then
   m=Instance.new("Model")
   for group in pairs(assert(Bank.parts("tree",v.key))) do
    assert(Bank.clone("tree",v.key,group,base,m,true,f.scale))
   end
  else
   m=templates:WaitForChild("Tree"..v.index):Clone(); m:ScaleTo(f.scale); m:PivotTo(base)
  end
 elseif kind=="king" then
  m=if new then assert(NewArt.bakedKing(CFrame.identity)) else OldArt.forestKing(CFrame.identity)
  local pose=KingMotion.make(m,base,f.scale)
  step=function(clip,dt,now,age) pose(clip,if clip=="idle" then now else age) end
 elseif kind=="ancestralTree" or kind=="sacredTree" then
  local art=if new then NewArt else OldArt
  m=art[kind](CFrame.identity); m:ScaleTo(f.scale); m:PivotTo(base)
 elseif kind=="bee" then
  local wings
  if new then m,wings=Models.bee(function(parentModel) return Bank.clone("minor","bee","Root",CFrame.identity,parentModel,false) end)
  else m,wings=Models.bee() end
  assert(not new or m:GetAttribute("BakedBee"))
  step=function(_,dt,now)
   local hover=math.sin(now*6+.8); local cf=base*CF.new(0,3+hover*.1,0)*CFrame.Angles(.065*hover,0,0)
   m:PivotTo(cf)
   local wave=.22+.77*math.sin(now*46); local sweep=.23*math.cos(now*46)
   for _,side in ipairs({-1,1}) do wings[side]:PivotTo(cf*CF.new(side*.48,.57,-.46)*CFrame.Angles(0,-side*sweep,side*wave)) end
  end
 else
  m=Instance.new("Model")
  local rig
  if kind=="carnivore" then
   rig=Models.makeCarnivore(m,v.high,if new then function(name,p) return Bank.clone("minor",v.key,name,CFrame.identity,p,false) end else nil)
   assert(not new or rig.baked)
  elseif kind=="slime" then
   if new then
    local p,offset=Bank.clone("minor",v.key,"Root",CFrame.identity,m,false); assert(p)
    p.Color=Color3.fromHex("#75a84b"):Lerp(Color3.fromHex("#98bc5d"),.4*.65)
    rig={baked=true,gel=p,restSize=p.Size,offset=offset}
   else rig=Models.makeSlime(m,.4,v.high) end
  elseif new then rig=assert(Baked.make(m,kind,v.seed,v.high,Models.part))
  else
   local fn=({boar=Models.makeBoar,hare=Models.makeHare,penguin=Models.makePenguin})[kind]
   rig=fn(m,v.seed,v.high)
  end
  local e=Motion.state(rig,m,base)
  step=function(clip,dt,now,age)
   local p=base
   if kind=="slime" and (clip=="jump" or clip=="heavy_jump") then
    local q=math.clamp(age/1.1,0,1); p=base*CF.new(0,4*q*(1-q)*(if clip=="heavy_jump" then 2.5 else 1.25),0)
   end
   Motion.pose(kind,e,p,clip,dt,now,age)
  end
 end
 m.Name=if new then "OptimizedSpecimen" else "OriginalSpecimen"
 sanitize(m); m.Parent=parent
 if step then step("idle",0,0,0) end
 return m,step
end
function G.start()
 local templates=RS:WaitForChild("MeshLabTemplates",45); if not templates then return end
 local obstacles=workspace:WaitForChild("ArenaObstacles",45); if not obstacles then return end
 local room=obstacles:WaitForChild("MeshComparisonGallery",45); if not room then return end
 local oldBase=CF(room:WaitForChild("OldPose").Position)
 local newBase=CF(room:WaitForChild("NewPose").Position)
 local board=room:WaitForChild("SelectorBoard")
 local labels={textOn(board,Enum.NormalId.Front),textOn(board,Enum.NormalId.Back)}
 local localFolder=Instance.new("Folder"); localFolder.Name="LocalMeshLab"; localFolder.Parent=workspace
 local family,variant=1,3
 local auto=true; local active=false; local old,new,oldStep,newStep; local time=0; local nearTick=0; local retry=0; local attempted=false
 local function selected() local f=families[family]; return f,f.variants[variant] end
 local function refresh()
  local f,v=selected()
  local detail=if new then ("%d → %d peças • %d triângulos nas malhas"):format(count(old),count(new),triangleCount(f,v)) else "Aguardando malha publicada"
  for _,l in ipairs(labels) do l.Text=f.title.."  |  "..v.label.."\n"..detail end
 end
 local function clear()
  localFolder:ClearAllChildren(); old,new,oldStep,newStep=nil,nil,nil,nil; time=0; attempted=false; retry=0
 end
 local function optimized()
  local f,v=selected()
  if new or attempted or not Bank.available(f.bank,v.key) then return end
  attempted=true
  local holder=Instance.new("Folder"); holder.Name="New"; holder.Parent=localFolder
  local ok,m,step=pcall(make,f,v,true,newBase,templates,holder)
  if ok then new,newStep=m,step; time=0 else holder:Destroy(); warn("Mesh gallery:",m) end
  refresh()
 end
 local function rebuild()
  clear()
  if not active then return end
  local f,v=selected()
  local holder=Instance.new("Folder"); holder.Name="Old"; holder.Parent=localFolder
  local ok,m,step=pcall(make,f,v,false,oldBase,templates,holder)
  if not ok then holder:Destroy(); warn("Original gallery:",m); return end
  old,oldStep=m,step
  optimized(); refresh()
 end
 local function prompt(name,action,key,callback)
  local p=Instance.new("ProximityPrompt"); p.ActionText=action; p.ObjectText=""; p.KeyboardKeyCode=key; p.MaxActivationDistance=8
  p.RequiresLineOfSight=false; p.HoldDuration=0; p.Exclusivity=Enum.ProximityPromptExclusivity.AlwaysShow
  p.Parent=room:WaitForChild(name); p.Triggered:Connect(callback)
  return p
 end
 prompt("Previous","Anterior",Enum.KeyCode.Q,function() family=(family-2)%#families+1; variant=1; rebuild() end)
 prompt("Next","Próximo",Enum.KeyCode.E,function() family=family%#families+1; variant=1; rebuild() end)
 prompt("Variant","Variação",Enum.KeyCode.R,function() variant=variant%#families[family].variants+1; rebuild() end)
 local motionPrompt
 motionPrompt=prompt("Motion","Só repouso",Enum.KeyCode.F,function()
  auto=not auto; time=0; motionPrompt.ActionText=if auto then "Só repouso" else "Animar"
 end)
 local function stage(f,t)
  if not auto or not f.clips then return "idle",t end
  if f.kind=="king" then
   local sum=0; for _,clip in ipairs(f.clips) do sum+=math.max(2.8,KingClips.ById[clip].duration+.35) end
   local q=t%sum
   for _,clip in ipairs(f.clips) do local duration=math.max(2.8,KingClips.ById[clip].duration+.35); if q<duration then return clip,q end; q-=duration end
  end
  local interval=if f.kind=="carnivore" then 1.1 else 3.2
  return f.clips[math.floor(t/interval)%#f.clips+1],t%interval
 end
 refresh()
 Run.Heartbeat:Connect(function(dt)
  nearTick+=dt
  if nearTick>=.3 then
   nearTick=0; local cam=workspace.CurrentCamera
   local close=cam and (cam.CFrame.Position-Vector3.new(-81,4,30)).Magnitude<82
   if close and not active then active=true; rebuild()
   elseif not close and active then active=false; clear() end
   if active and old and not new then optimized() end
  end
  if not active or not old or not new then return end
  local f=selected()
  dt=math.min(dt,.1); time+=dt
  local clip,age=stage(f,time)
  if oldStep then oldStep(clip,dt,time,age) end
  if newStep then newStep(clip,dt,time,age) end
 end)
end
return G
