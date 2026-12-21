-- LAB only. The comparison objects themselves are local to each viewer, never
-- part of AI, loot, collisions or saved procedural generation.
local RS=game:GetService("ReplicatedStorage")
local Insert=game:GetService("InsertService")
local data=require(RS:WaitForChild("MeshLabData"))
local assetId=require(RS:WaitForChild("MeshLabAsset"))
local V=Vector3.new
local M={}
local function block(parent,name,size,pos,color,material)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos; p.Color=color; p.Material=material
 p.Anchored=true; p.CanTouch=false; p.CanCollide=true; p.CanQuery=true; p.Parent=parent; return p
end
local function sign(parent,at,title,sub)
 local p=block(parent,"Sign",V(14,3,.65),at,Color3.fromRGB(62,49,36),Enum.Material.WoodPlanks)
 p.CanCollide=false; p.CanQuery=false
 for _,face in ipairs({Enum.NormalId.Front,Enum.NormalId.Back}) do
  local surface=Instance.new("SurfaceGui"); surface.Face=face; surface.CanvasSize=Vector2.new(840,180); surface.LightInfluence=.1; surface.Parent=p
  local function label(y,h,text,size,color)
   local l=Instance.new("TextLabel"); l.Size=UDim2.new(1,-20,0,h); l.Position=UDim2.fromOffset(10,y); l.BackgroundTransparency=1
   l.Font=Enum.Font.GothamBold; l.TextSize=size; l.TextColor3=color; l.Text=text; l.Parent=surface
  end
  label(7,100,title,66,Color3.fromRGB(246,239,215))
  label(109,58,sub,34,Color3.fromRGB(175,208,168))
 end
end
function M.build(parent,Forest,groundAt)
 local gallery=Instance.new("Folder"); gallery.Name="MeshComparisonGallery"; gallery.Parent=parent
 local templates=Instance.new("Folder"); templates.Name="MeshLabTemplates"; templates.Parent=RS
 local tree=Forest.decorative(1,Vector3.zero,1,0,false); tree.Name="OriginalTree"
 for _,p in ipairs(tree:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=false; p.CanTouch=false; p.CanQuery=false end end
 tree.Parent=templates
 block(gallery,"ExhibitWalkway",V(8,.2,66),V(-92,groundAt(-92,23)+.1,23),Color3.fromRGB(91,94,96),Enum.Material.Cobblestone)
 for i,x in ipairs({-108,-76}) do
  local isNew=i==2
  for _,z in ipairs({12,44}) do
   local ground=groundAt(x,z); local size=if z==12 then V(20,.6,15) else V(26,.6,25)
   block(gallery,"StoneExhibit",size,V(x,ground+.30,z),Color3.fromRGB(119,126,124),Enum.Material.Slate)
   local trim=if isNew then Color3.fromRGB(86,128,110) else Color3.fromRGB(112,97,82)
   block(gallery,"ExhibitTrim",V(size.X,.18,.34),V(x,ground+.65,z-size.Z/2+.15),trim,Enum.Material.WoodPlanks)
   sign(gallery,V(x,ground+2.15,z+size.Z/2+.7),if isNew then "MALHA" else "ORIGINAL",if z==12 then "JAVALI" else "ÁRVORE")
   local marker=block(gallery,if z==12 then (if isNew then "BoarNew" else "BoarOld") else (if isNew then "TreeNew" else "TreeOld"),V(.1,.1,.1),V(x,ground+.60,z),Color3.new(),Enum.Material.SmoothPlastic)
   marker.Transparency=1; marker.CanCollide=false; marker.CanQuery=false
  end
 end
 sign(gallery,V(-92,groundAt(-92,-6)+7.8,-5),"LAB DE MALHAS","Compare o original e a versão otimizada")
 templates:SetAttribute("AssetStatus",if assetId>0 then "Carregando asset" else "Sem asset publicado")
 if assetId<=0 then return end
 task.spawn(function()
  for attempt=1,3 do
   local ok,asset=pcall(function() return Insert:LoadAsset(assetId) end)
   if ok and asset then
    local found={}
    for _,p in ipairs(asset:GetDescendants()) do
     if not p:IsA("MeshPart") then continue end
     local name=p.Name:match("^(BW%a+%d*)")
     if not data[name] then continue end
     if found[name]~=nil then if found[name] then found[name]:Destroy() end; found[name]=false; continue end
     local expected=V(table.unpack(data[name].size))
     -- Refuse incomplete / distorted import rather than silently mislabel a fake comparison.
     if (p.Size.Unit-expected.Unit).Magnitude>.16 then continue end
     if p.TextureID=="" and not p:FindFirstChildWhichIsA("SurfaceAppearance") then continue end
     local clone=p:Clone(); clone.Name=name
     for _,child in ipairs(clone:GetChildren()) do if not child:IsA("SurfaceAppearance") then child:Destroy() end end
     clone.Size=expected; clone.CFrame=CFrame.identity; clone.Color=Color3.new(1,1,1); clone.Anchored=true; clone.CanCollide=false; clone.CanTouch=false; clone.CanQuery=false; clone.CastShadow=false
     found[name]=clone
    end
    asset:Destroy()
    local total=0; for name in pairs(data) do if found[name] then total+=1 end end
    if total==11 then
     local folder=Instance.new("Folder"); folder.Name="ImportedMeshes"
     for name,p in pairs(found) do if p then p.Parent=folder end end
     folder.Parent=templates; templates:SetAttribute("AssetStatus","GLB importado"); return
    end
    for _,p in pairs(found) do if p then p:Destroy() end end
    templates:SetAttribute("AssetStatus","Importação incompleta ("..total.."/11)")
   else templates:SetAttribute("AssetStatus","Asset indisponível / moderação") end
   task.wait(6*attempt)
  end
 end)
end
return M
