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
sound.Name="CrystalChime"; sound.SoundId="rbxassetid://158050602"; sound.Volume=0; sound.RollOffMode=Enum.RollOffMode.InverseTapered; sound.RollOffMinDistance=6; sound.RollOffMaxDistance=55
local available=false
task.spawn(function()
 local ok=pcall(function() Content:PreloadAsync({sound.SoundId},function(_,status) available=status==Enum.AssetFetchStatus.Success end) end)
 if not ok then available=false end
 if not available then warn("Deep crystal chime unavailable; ambience disabled") end
end)
local rng=Random.new()
local Tween=game:GetService("TweenService")
local fade
local generation=0
local function active()
 return player:GetAttribute("WildsLayer")=="deep" and not player:GetAttribute("WildsTransition")
end
local function fadeOut()
 generation+=1
 local serial=generation
 if fade then fade:Cancel() end
 if not sound.IsPlaying then sound.Volume=0; return end
 fade=Tween:Create(sound,TweenInfo.new(.9,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{Volume=0}); fade:Play()
 task.delay(.95,function() if generation==serial then sound:Stop() end end)
end
local function changed() if not active() then fadeOut() end end
player:GetAttributeChangedSignal("WildsLayer"):Connect(changed)
player:GetAttributeChangedSignal("WildsTransition"):Connect(changed)
while true do
 task.wait(rng:NextNumber(4.5,8.5))
 if not available or not active() or sound.IsPlaying then continue end
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not root then continue end
 local nearest,dist=nil,55
 for p in pairs(sources) do if p:IsA("BasePart") and p:IsDescendantOf(workspace) then local d=(p.Position-root.Position).Magnitude; if d<dist then nearest,dist=p,d end end end
 if nearest then
  -- Each streamed crystal can disappear. Keep the reusable sound outside its hierarchy
  -- by recreating a local attachment proxy and moving it to the selected position.
  local proxy=workspace:FindFirstChild("LocalCrystalSound_"..player.UserId)
  if not proxy then proxy=Instance.new("Part"); proxy.Name="LocalCrystalSound_"..player.UserId; proxy.Size=Vector3.one*.1; proxy.Transparency=1; proxy.Anchored=true; proxy.CanCollide=false; proxy.CanTouch=false; proxy.CanQuery=false; proxy.Parent=workspace end
  proxy.Position=nearest.Position; sound.Parent=proxy; sound.PlaybackSpeed=rng:NextNumber(.78,1.16)
  if not sound.IsLoaded then continue end
  generation+=1; if fade then fade:Cancel() end
  sound.Volume=0; sound.TimePosition=0; sound:Play()
  fade=Tween:Create(sound,TweenInfo.new(.55,Enum.EasingStyle.Sine,Enum.EasingDirection.Out),{Volume=.18}); fade:Play()
 end
end
