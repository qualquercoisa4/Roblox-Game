local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Selection=require(RS:WaitForChild("CosmeticSelection"))
local Effects=require(RS:WaitForChild("CosmeticEffects"))
local states={}
local function attach(p,c)
 local h=c:WaitForChild("Humanoid",10)
 local hr=c:WaitForChild("HumanoidRootPart",10)
 if not h or not hr or p.Character~=c then return end
 local old=states[p]; if old then for _,conn in ipairs(old.connections) do conn:Disconnect() end end
 local r={char=c,connections={},spawned=false}; states[p]=r
 local function sameLayer()
  local mine=Players.LocalPlayer:GetAttribute("WildsLayer")
  return not mine or mine==p:GetAttribute("WildsLayer")
 end
 local survival=RS:FindFirstChild("SurvivalEvent")~=nil
 local playerGui=if survival and p==Players.LocalPlayer then p:FindFirstChildOfClass("PlayerGui") else nil
 local cover
 local function spawn()
  if r.spawned or p.Character~=c or not c.Parent or h.Health<=0 then return end
  if survival and (not p:GetAttribute("WildsSpawnReady") or not workspace:GetAttribute("WorldReady")) then return end
  if cover and cover.Enabled then return end
  -- Wait for the authoritative account profile, even on the first teleport.
  if p:GetAttribute("WildsCosmetics")==nil then return end
  r.spawned=true
  local item=Selection.selected(p,5,"spawn")
  if not item or not sameLayer() then return end
  local leg=if h.RigType==Enum.HumanoidRigType.R6 then c:FindFirstChild("Left Leg") else nil
  local height=hr.Size.Y*.5+(if leg then leg.Size.Y else h.HipHeight)
  Effects.emit(item,hr.Position-Vector3.yAxis*height)
 end
 table.insert(r.connections,p:GetAttributeChangedSignal("WildsSpawnReady"):Connect(spawn))
 table.insert(r.connections,p:GetAttributeChangedSignal("WildsCosmetics"):Connect(spawn))
 table.insert(r.connections,h.Died:Connect(function()
  if sameLayer() then Effects.emit(Selection.selected(p,5,"death"),hr.Position) end
 end))
 if survival then table.insert(r.connections,workspace:GetAttributeChangedSignal("WorldReady"):Connect(spawn)) end
 if playerGui then
  local function watchCover(gui)
   if gui and gui.Name=="WorldLoadingCover" and gui:IsA("ScreenGui") then
    cover=gui
    table.insert(r.connections,gui:GetPropertyChangedSignal("Enabled"):Connect(spawn))
   end
  end
  table.insert(r.connections,playerGui.ChildAdded:Connect(watchCover))
  watchCover(playerGui:FindFirstChild("WorldLoadingCover"))
 end
 task.delay(.45,spawn)
end
local function add(p)
 p.CharacterAdded:Connect(function(c) task.spawn(attach,p,c) end)
 if p.Character then task.spawn(attach,p,p.Character) end
end
Players.PlayerAdded:Connect(add)
for _,p in ipairs(Players:GetPlayers()) do add(p) end
Players.PlayerRemoving:Connect(function(p)
 local r=states[p]; if r then for _,c in ipairs(r.connections) do c:Disconnect() end end; states[p]=nil
end)
-- Only the survival server emits combatHits. No local guessed attack effects.
task.spawn(function()
 local remote=RS:WaitForChild("SurvivalEvent",30)
 if not remote then return end
 local last={}
 remote.OnClientEvent:Connect(function(action,hits,userId)
  if action~="combatHits" or type(hits)~="table" or type(userId)~="number" then return end
  local p=Players:GetPlayerByUserId(userId)
  if not p or p:GetAttribute("WildsLayer")~=Players.LocalPlayer:GetAttribute("WildsLayer") then return end
  local item=Selection.selected(p,5,"hit")
  if not item then return end
  local now=os.clock()
  if now-(last[userId] or 0)<.10 then return end; last[userId]=now
  for i,hit in ipairs(hits) do
   if i>3 then break end
   if type(hit)=="table" and type(hit.amount)=="number" and hit.amount>0 then Effects.emit(item,hit.at) end
  end
 end)
end)
