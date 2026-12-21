local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Run=game:GetService("RunService")
local Assets=game:GetService("AssetService")
local data=require(RS:WaitForChild("MeshLabData"))
local V=Vector3.new
local CF=CFrame.new
local G={}
local modes={"Auto","idle","walk","charge","dig","sniff","windup","lie","recover"}
local labels={Auto="Automática",idle="Parado",walk="Caminhada",charge="Corrida",dig="Cavar",sniff="Farejar",windup="Preparar ataque",lie="Deitado",recover="Recuperar"}
local cycle={"idle","walk","charge","dig","sniff","windup","recover","lie"}
local viewModes={"Ambos","Original","Malha"}
local function count(m)
 local parts,welds,mesh=0,0,0
 for _,p in ipairs(m:GetDescendants()) do
  if p:IsA("BasePart") then parts+=1; if p:IsA("MeshPart") then mesh+=1 end
  elseif p:IsA("Weld") or p:IsA("WeldConstraint") then welds+=1 end
 end
 return parts,welds,mesh
end
local function makeState(rig,m)
 return {rig=rig,art=m,phase=0,stride=0,seed=.8,recoil=0,death=0,bank=0,near=false}
end
-- Open Cloud import is preferred; optional EditableMesh fallback uses the exact
-- same authored triangles and colors, never a crude substitute. It is client
-- local, built once per visit, and destroyed on leaving the display.
local function editable(name,objects)
 local d=data[name]; local center=V(table.unpack(d.center))
 local em=Assets:CreateEditableMesh(); if not em then error("Limite de memória para malhas") end
 table.insert(objects,em)
 local ids={}; local vertices={}
 for i,p in ipairs(d.verts) do vertices[i]=V(table.unpack(p))-center; ids[i]=em:AddVertex(vertices[i]) end
 local colors={}
 for i,f in ipairs(d.faces) do
  local a,b,c=f[1]+1,f[2]+1,f[3]+1
  local id=em:AddTriangle(ids[a],ids[b],ids[c]); local col=d.colors[i]
  if not d.native then
   local key=table.concat(col,","); local cid=colors[key]
   if not cid then cid=em:AddColor(Color3.fromRGB(table.unpack(col)),1); colors[key]=cid end
   em:SetFaceColors(id,{cid,cid,cid})
  end
  local n=(vertices[b]-vertices[a]):Cross(vertices[c]-vertices[a]).Unit
  local normal=em:AddNormal(n); em:SetFaceNormals(id,{normal,normal,normal})
 end
 local mesh=Assets:CreateMeshPartAsync(Content.fromObject(em),{CollisionFidelity=Enum.CollisionFidelity.Box,RenderFidelity=Enum.RenderFidelity.Precise})
 mesh.Size=V(table.unpack(d.size)); mesh.CFrame=CFrame.identity
 return mesh
end
function G.start(makeBoar,animateBoar)
 local player=Players.LocalPlayer
 local templates=RS:WaitForChild("MeshLabTemplates",30); if not templates then return end
 local obstacles=workspace:WaitForChild("ArenaObstacles",30); if not obstacles then return end
 local room=obstacles:WaitForChild("MeshComparisonGallery",30); if not room then return end
 local originalTree=templates:WaitForChild("OriginalTree",30); if not originalTree then return end
 local marker={}
 for _,name in ipairs({"BoarOld","BoarNew","TreeOld","TreeNew"}) do
  local p=room:WaitForChild(name,30); if not p then return end
  marker[name]=p.Position
 end
 local localFolder=Instance.new("Folder"); localFolder.Name="LocalMeshLab"; localFolder.Parent=workspace
 local gui=Instance.new("ScreenGui"); gui.Name="MeshLabComparison"; gui.ResetOnSpawn=false; gui.DisplayOrder=34; gui.Enabled=false; gui.Parent=player:WaitForChild("PlayerGui")
 local panel=Instance.new("Frame"); panel.AnchorPoint=Vector2.new(.5,0); panel.Position=UDim2.new(.5,0,0,48); panel.Size=UDim2.new(.79,0,0,106)
 panel.BackgroundColor3=Color3.fromRGB(33,42,36); panel.BackgroundTransparency=.10; panel.BorderSizePixel=0; panel.Parent=gui
 local cap=Instance.new("UISizeConstraint"); cap.MaxSize=Vector2.new(475,106); cap.Parent=panel
 local function label(y,h,text,size)
  local l=Instance.new("TextLabel"); l.Position=UDim2.new(0,7,0,y); l.Size=UDim2.new(1,-14,0,h); l.BackgroundTransparency=1; l.Font=Enum.Font.GothamMedium; l.TextColor3=Color3.fromRGB(236,241,225); l.Text=text; l.TextSize=size; l.TextWrapped=true; l.Parent=panel; return l
 end
 local stats=label(3,23,"Preparando comparação…",13)
 local status=label(27,20,"",12)
 local function button(x)
  local b=Instance.new("TextButton"); b.Position=UDim2.new(x,4,0,53); b.Size=UDim2.new(.5,-8,0,43); b.BackgroundColor3=Color3.fromRGB(82,115,79); b.TextColor3=Color3.fromRGB(251,252,238); b.Font=Enum.Font.GothamBold; b.TextSize=14; b.TextWrapped=true; b.BorderSizePixel=0; b.Parent=panel; return b
 end
 local motionButton,viewButton=button(0),button(.5)
 local mode,view=1,1
 local oldBoar,newBoar,oldTree,newTree
 local oldState,newState
 local memory={}
 local generation=0
 local active=false; local creating=false; local source=""; local importAttempted=false
 local oldCount,oldTreeCount,newCount,newTreeCount,newMeshCount=0,0,0,0,0
 local elapsed=0
 local function resetMotion()
  elapsed=0
  if oldState then oldState=makeState(oldState.rig,oldBoar) end
  if newState then newState=makeState(newState.rig,newBoar) end
 end
 local function visibility()
  if oldBoar then oldBoar.Parent=if view==3 then nil else localFolder end
  if oldTree then oldTree.Parent=if view==3 then nil else localFolder end
  if newBoar then newBoar.Parent=if view==2 then nil else localFolder end
  if newTree then newTree.Parent=if view==2 then nil else localFolder end
  viewButton.Text="Exibir: "..viewModes[view]
  motionButton.Text="Animação: "..labels[modes[mode]]
 end
 motionButton.Activated:Connect(function() mode=mode%#modes+1; resetMotion(); visibility() end)
 viewButton.Activated:Connect(function()
  if not newBoar then view=1 else view=view%#viewModes+1 end
  resetMotion(); visibility()
 end)
 local function makeMeshRig(m,rig,parts)
  local groups={BWBody=rig.body,BWHead=rig.head,BWTail=rig.tail}
  for i,g in ipairs(rig.ears) do groups["BWEar"..i]=g end
  for i,g in ipairs(rig.legs) do groups["BWLeg"..i]=g end
  local bindings={}
  for name,g in pairs(groups) do
   local p=assert(parts[name]); p.Name=name
   local localPose=CF(V(table.unpack(data[name].center)))*p.CFrame.Rotation
   p.Material=Enum.Material.SmoothPlastic; p.Anchored=true; p.Massless=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Color=Color3.new(1,1,1)
   p.CFrame=g.root.CFrame*localPose; p.Parent=m
   table.insert(bindings,{part=p,root=g.root,pose=localPose})
  end
  return bindings
 end
 local newBindings={}
 local function syncNew()
  for _,b in ipairs(newBindings) do b.part.CFrame=b.root.CFrame*b.pose end
 end
 local function createNew(epoch,imported)
  local parts,objects={},{}
  local ok,err=pcall(function()
   for name in pairs(data) do
    if imported then parts[name]=assert(imported:FindFirstChild(name)):Clone()
    else parts[name]=editable(name,objects) end
   end
  end)
  if not ok or generation~=epoch or not active then
   for _,p in pairs(parts) do p:Destroy() end
   for _,obj in ipairs(objects) do obj:Destroy() end
   if not ok then warn("Mesh comparison:",err) end
   return false
  end
  local m=Instance.new("Model"); m.Name="BoarMesh"
  local r=makeBoar(m,.4,true,true); local bindings=makeMeshRig(m,r,parts)
  local t=Instance.new("Model"); t.Name="TreeMesh"
  for name,d in pairs(data) do
   if not d.native then continue end
   local p=parts[name]; p.CFrame=CF(marker.TreeNew+V(table.unpack(d.center)))*p.CFrame.Rotation
   p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=true
   p.Color=Color3.fromRGB(table.unpack(d.color)); p.Material=Enum.Material[d.native]; p.Parent=t
  end
  if newBoar then newBoar:Destroy(); newTree:Destroy() end
  for _,obj in ipairs(memory) do obj:Destroy() end; memory=objects
  newBoar,newTree=m,t; newBindings=bindings; newState=makeState(r,m); local n,_,mp=count(m); newCount,newMeshCount=n,mp; newTreeCount=count(t); source=if imported then "GLB calibrado" else "EditableMesh local"
  resetMotion(); animateBoar(newState,newState.rig,CF(marker.BoarNew)*CFrame.Angles(0,math.rad(32),0),"idle",0,0); syncNew(); visibility(); return true
 end
 local function start()
  active=true; generation+=1; local epoch=generation
  oldBoar=Instance.new("Model"); oldBoar.Name="BoarOriginal"; local r=makeBoar(oldBoar,.4,true)
  oldState=makeState(r,oldBoar)
  oldTree=originalTree:Clone(); oldTree:PivotTo(CF(marker.TreeOld))
  oldCount=count(oldBoar); oldTreeCount=count(oldTree)
  view=1; resetMotion(); animateBoar(oldState,oldState.rig,CF(marker.BoarOld)*CFrame.Angles(0,math.rad(32),0),"idle",0,0); visibility()
  gui.Enabled=true; source="Carregando malhas…"; importAttempted=false
  creating=true
  task.spawn(function()
   local imported=templates:FindFirstChild("ImportedMeshes")
   if not imported and templates:GetAttribute("AssetStatus")=="Carregando asset" then imported=templates:WaitForChild("ImportedMeshes",12) end
   if epoch~=generation or not active then return end
   importAttempted=imported~=nil
   if not (imported and createNew(epoch,imported)) then
    if not createNew(epoch,nil) and epoch==generation then source="Malha indisponível: "..tostring(templates:GetAttribute("AssetStatus")) end
   end
   if epoch==generation then creating=false end
  end)
 end
 local function stop()
  active=false; generation+=1; creating=false
  for _,m in pairs({oldBoar,oldTree,newBoar,newTree}) do m:Destroy() end
  for _,obj in ipairs(memory) do obj:Destroy() end; memory={}
  oldBoar,oldTree,newBoar,newTree=nil,nil,nil,nil; oldState,newState=nil,nil; newBindings={}; gui.Enabled=false
 end
 local nearClock,uiClock,acc,frames=0,0,0,0
 Run.RenderStepped:Connect(function(dt)
  nearClock+=dt
  if nearClock>.24 then
   nearClock=0
   local cam=workspace.CurrentCamera
   local close=cam and (cam.CFrame.Position-V(-81,4,28)).Magnitude<78
   if close and not active then start() elseif not close and active then stop() end
   if active and not creating and not importAttempted and source~="GLB calibrado" then
    local imported=templates:FindFirstChild("ImportedMeshes")
    if imported then
     creating=true; importAttempted=true; local epoch=generation
     task.spawn(function() local ok=createNew(epoch,imported); if generation==epoch then if not ok and not newBoar then source="Importação indisponível" end; creating=false end end)
    end
   end
  end
  if not active then return end
  local rawDt=dt
  dt=math.min(dt,.10); elapsed+=dt
  local motion=if mode==1 then cycle[math.floor(elapsed/3.2)%#cycle+1] else modes[mode]
  -- Same animation implementation, same clock, same variant, same ground plane.
  if oldState and oldBoar.Parent then animateBoar(oldState,oldState.rig,CF(marker.BoarOld)*CFrame.Angles(0,math.rad(32),0),motion,dt,elapsed) end
  if newState and newBoar.Parent then animateBoar(newState,newState.rig,CF(marker.BoarNew)*CFrame.Angles(0,math.rad(32),0),motion,dt,elapsed); syncNew() end
  frames+=1; acc+=rawDt; uiClock+=rawDt
  if uiClock>=.5 then
   uiClock=0
   if newBoar then
    stats.Text=string.format("Javali: %d → %d peças (%d malhas)  |  Árvore: %d → %d",oldCount,newCount,newMeshCount,oldTreeCount,newTreeCount)
    status.Text=string.format("%s · %s · %d FPS local",source,labels[motion],math.floor(frames/math.max(acc,.001)+.5))
   else
    stats.Text=string.format("Original: javali %d peças • árvore %d",oldCount,oldTreeCount)
    status.Text=source
   end
   frames,acc=0,0
  end
 end)
end
return G

