-- The server owns hit detection; only visual transforms are simulated here.
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local player=Players.LocalPlayer
local state=RS:WaitForChild("RoundState")
local Hazards=require(RS:WaitForChild("MovingHazards"))
local maps=workspace:WaitForChild("Arenas")
local current=nil
local context=nil
local accum=0
local function refresh()
 local id=state:GetAttribute("HazardMap")
 if current==id then return end
 if context then Hazards.reset(context) end
 current=id
 context=nil
 if type(id)=="string" and id~="" then
  local arena=maps:FindFirstChild(id)
  if arena then context=Hazards.new(arena) end
 end
end
state:GetAttributeChangedSignal("HazardMap"):Connect(refresh)
refresh()
RunService.RenderStepped:Connect(function(dt)
 accum+=dt
 if accum<1/30 then return end
 accum=0
 if not context then return end
 local epoch=state:GetAttribute("HazardEpoch")
 if type(epoch)~="number" then return end
 local c=player.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 local arena=maps:FindFirstChild(current)
 if not root or not arena or (root.Position-arena.Ground.Position).Magnitude>400 then return end
 Hazards.render(context,math.max(0,workspace:GetServerTimeNow()-epoch))
end)
