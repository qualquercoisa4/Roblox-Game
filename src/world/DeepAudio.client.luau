-- Local spatial ambience: one nearest crystal source, no looping server sounds.
local Players=game:GetService("Players")
local Collection=game:GetService("CollectionService")
local Content=game:GetService("ContentProvider")
local player=Players.LocalPlayer
local sources={}
local TAG="WildsDeepCrystal"
for _,p in ipairs(Collection:GetTagged(TAG)) do sources[p]=true end
Collection:GetInstanceAddedSignal(TAG):Connect(function(p) sources[p]=true end)
Collection:GetInstanceRemovedSignal(TAG):Connect(function(p) sources[p]=nil end)
local sound=Instance.new("Sound")
sound.Name="CrystalChime"; sound.SoundId="rbxassetid://158050602"; sound.Volume=.18; sound.RollOffMode=Enum.RollOffMode.InverseTapered; sound.RollOffMinDistance=6; sound.RollOffMaxDistance=55
local available=false
task.spawn(function()
 local ok=pcall(function() Content:PreloadAsync({sound.SoundId},function(_,status) available=status==Enum.AssetFetchStatus.Success end) end)
 if not ok then available=false end
 if not available then warn("Deep crystal chime unavailable; ambience disabled") end
end)
local rng=Random.new()
while true do
 task.wait(rng:NextNumber(4.5,8.5))
 if not available or player:GetAttribute("WildsLayer")~="deep" or player:GetAttribute("WildsTransition") then sound:Stop(); continue end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root then continue end
 local nearest,dist=nil,55
 for p in pairs(sources) do if p:IsA("BasePart") and p:IsDescendantOf(workspace) then local d=(p.Position-root.Position).Magnitude; if d<dist then nearest,dist=p,d end end end
 if nearest then
  -- Each streamed crystal can disappear. Keep the reusable sound outside its hierarchy
  -- by recreating a local attachment proxy and moving it to the selected position.
  local proxy=workspace:FindFirstChild("LocalCrystalSound_"..player.UserId)
  if not proxy then proxy=Instance.new("Part"); proxy.Name="LocalCrystalSound_"..player.UserId; proxy.Size=Vector3.one*.1; proxy.Transparency=1; proxy.Anchored=true; proxy.CanCollide=false; proxy.CanTouch=false; proxy.CanQuery=false; proxy.Parent=workspace end
  proxy.Position=nearest.Position; sound.Parent=proxy; sound.PlaybackSpeed=rng:NextNumber(.78,1.16); sound:Play()
 end
end
