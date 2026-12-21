-- Client-only shadow and non-interactive foliage LOD.
local Run=game:GetService("RunService")
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local Stats=game:GetService("Stats")
local player=Players.LocalPlayer

-- Match vegetation already casting shadows, not structures, caves or combat effects.
local names={Trunk=true,Wood=true,Bark=true,Branch=true,Crown=true,Canopy=true,CanopySlope=true,ButtressRoot=true,CactusStem=true}
local tracked={}
local list={}
local cursor=1
local function track(p)
 if not p:IsA("BasePart") or p.Transparency>=1 or tracked[p] then return end
 if (p.Name=="JungleFern" or p.Name=="JungleShrub" or p.Name=="VineLeaf") and not p.CanCollide and not p.CanQuery and p.LocalTransparencyModifier==0 then
  local e={part=p,index=#list+1,disabled=false,foliage=true}
  tracked[p]=e; table.insert(list,e)
  return
 end
 if not p.CastShadow then return end
 local model=p.Parent
 if not model or not model:IsA("Model") then return end
 if not (model.Name:sub(1,5)=="Tree_" or model.Name=="DesertCactus" or model:GetAttribute("BerryBush")) then return end
 if not (names[p.Name] or p.Name:sub(1,6)=="Baked_") then return end
 local e={part=p,index=#list+1,disabled=false}
 tracked[p]=e; table.insert(list,e)
end
local function forget(p)
 local e=tracked[p]; if not e then return end
 if e.disabled then
  if e.foliage then p.LocalTransparencyModifier=0 else p.CastShadow=true end
 end
 local last=list[#list]; list[e.index]=last; last.index=e.index
 list[#list]=nil; tracked[p]=nil
 if cursor>#list then cursor=1 end
end
task.spawn(function()
 local folder=workspace:WaitForChild("GeneratedChunks",90)
 if not folder then return end
 folder.DescendantAdded:Connect(track)
 folder.DescendantRemoving:Connect(forget)
 for _,p in ipairs(folder:GetDescendants()) do track(p) end
end)

local frameCount,total,slow=0,0,0
local samples={}
local shadowRadius=if UIS.TouchEnabled then 192 else 288
local minRadius=if UIS.TouchEnabled then 136 else 200
local maxRadius=if UIS.TouchEnabled then 240 else 352
Run.RenderStepped:Connect(function(dt)
 frameCount+=1; total+=dt
 if dt>=.033333 then slow+=1 end
 if #samples<2400 then table.insert(samples,dt*1000) end
end)
local function stat(name)
 local ok,v=pcall(function() return Stats[name] end)
 if ok and type(v)=="number" then return tostring(math.floor(v+.5)) end
 return "n/a"
end
local lastReport=os.clock()
local radiusCandidate=shadowRadius
local repeatCount=0
while true do
 task.wait(.15)
 local cam=workspace.CurrentCamera
 if cam then
  local at=cam.CFrame.Position
  -- Incremental pass, bounded even as dense jungle chunks stream simultaneously.
  for _=1,math.min(150,#list) do
   local e=list[cursor]; cursor=if cursor>=#list then 1 else cursor+1
   local p=e.part
   if p.Parent then
    local distance=(p.Position-at).Magnitude
    local radius=if e.foliage then shadowRadius+64 elseif p.Size.Magnitude<4 then shadowRadius*.65 else shadowRadius
    local desired=if e.disabled then distance>radius-24 else distance>radius+24
    if desired~=e.disabled then
     e.disabled=desired
     if e.foliage then p.LocalTransparencyModifier=if desired then 1 else 0
     else p.CastShadow=not desired end
    end
   end
  end
 end
 if os.clock()-lastReport>=8 then
  lastReport=os.clock()
  local count=frameCount
  if count>0 and total>0 then
   local fps=count/total
   table.sort(samples)
   local p95=samples[math.max(1,math.ceil(#samples*.95))] or 0
   local nextRadius=shadowRadius
   if fps<39 or p95>34 then nextRadius=math.max(minRadius,shadowRadius-24)
   elseif fps>49 and p95<25 then nextRadius=math.min(maxRadius,shadowRadius+24) end
   -- Require two consecutive samples before changing shadow quality.
   if nextRadius==radiusCandidate then repeatCount+=1 else radiusCandidate=nextRadius; repeatCount=1 end
   if repeatCount>=2 then
    shadowRadius=nextRadius; repeatCount=0
    player:SetAttribute("WildsLowBudget",shadowRadius<=(if UIS.TouchEnabled then 168 else 240))
   end
   -- No HUD or floating text. Dev/Studio console records actual frame timings,
   -- instance/physics counts, and server chunk stage timings for comparisons.
   if game.GameId==10787517308 or Run:IsStudio() then
    print(string.format("[WildsPerf] biome=%s layer=%s touch=%s fps=%.1f p95=%.1fms slow=%.1f%% shadows=%d radius=%d instances=%s primitives=%s chunk=%sms voxels=%sms populate=%sms queue=%s",
     tostring(player:GetAttribute("WildsAudioBiome")),tostring(player:GetAttribute("WildsLayer")),tostring(UIS.TouchEnabled),fps,p95,slow/count*100,#list,shadowRadius,stat("InstanceCount"),stat("PrimitivesCount"),
     tostring(workspace:GetAttribute("PerfSurfaceChunkLastMs")),tostring(workspace:GetAttribute("PerfSurfaceVoxelWriteMs")),tostring(workspace:GetAttribute("PerfSurfacePopulateMs")),tostring(workspace:GetAttribute("PerfChunkQueue"))))
   end
  end
  frameCount=0; total=0; slow=0; table.clear(samples)
 end
end
