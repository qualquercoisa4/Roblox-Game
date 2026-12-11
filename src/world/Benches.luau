local RS=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local Models=require(RS:WaitForChild("ItemModels"))
local Placement=require(RS:WaitForChild("Placement"))
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local Caves=require(script.Parent:WaitForChild("Caves"))
local B={}
local records,folder
local live={}
function B.init(record)
 records=record.benches or {}; record.benches=records
 folder=Instance.new("Folder"); folder.Name="PlacedBenches"; folder.Parent=workspace
end
local function cf(e) return CFrame.new(e.p[1],e.p[2],e.p[3])*CFrame.Angles(0,e.angle,0) end
local function spawn(id,e)
 local m=Models.make("bench"); m.Name="Bench_"..id; m:PivotTo(cf(e))
 for _,p in ipairs(m:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide=true; p.CanQuery=true; p.CastShadow=true end end
 m.Parent=folder; live[id]=m
end
function B.near(pos)
 for _,e in pairs(records) do if (cf(e).Position-pos).Magnitude<=15 then return true end end
 return false
end
function B.tick(player,root)
 local pos=root.Position
 for id,e in pairs(records) do
  local distance=(cf(e).Position-pos).Magnitude
  if distance<=190 then if not live[id] then spawn(id,e) end
  elseif live[id] then live[id]:Destroy(); live[id]=nil end
 end
 local near=B.near(pos)
 if player:GetAttribute("NearWorkbench")~=near then player:SetAttribute("NearWorkbench",near) end
end
function B.place(player,point,turn)
 local at=Placement.candidate(player.Character,point,turn)
 if not at then return false,"Local inadequado para a bancada." end
 local pos=at.Position
 local cx,cz=math.floor(pos.X/64),math.floor(pos.Z/64)
 if player:GetAttribute("WildsLayer")=="cave" then
  if not Caves.has(cx,cz) then return false,"Chunk não carregado." end
  local f,h=Caves.height(pos.X,pos.Z)
  if h<14 or math.abs(pos.Y-f)>4 then return false,"Sem espaço na caverna." end
 else
  if not Chunk.land(cx,cz) or not Chunk.has(cx,cz) then return false,"Escolha terra firme." end
 end
 for _,e in pairs(records) do if (cf(e).Position-pos).Magnitude<5.5 then return false,"Há outra bancada neste local." end end
 local _,angle,_=at:ToOrientation()
 local id=Http:GenerateGUID(false)
 records[id]={p={pos.X,pos.Y,pos.Z},angle=angle}
 spawn(id,records[id])
 return true,"Bancada posicionada."
end
return B
