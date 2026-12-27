local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local player=Players.LocalPlayer
local SFX=require(RS:WaitForChild("WildsSFX"))
local gui=player:WaitForChild("PlayerGui")
local wired=setmetatable({}, {__mode="k"})
local function bind(o)
 if not o:IsA("GuiButton") or wired[o] then return end
 wired[o]=true
 o.Activated:Connect(function()
  if o.Active and not o:GetAttribute("WildsSpecialSFX") then SFX.play("click") end
 end)
end
gui.DescendantAdded:Connect(bind)
for _,o in ipairs(gui:GetDescendants()) do bind(o) end
if not RS:FindFirstChild("Items") then return end -- lobby only needs menu clicks
local remote=RS:WaitForChild("SurvivalEvent")
remote.OnClientEvent:Connect(function(kind,key,at) if kind=="sfx" and type(key)=="string" then SFX.play(key,at) end end)
local SoundService=game:GetService("SoundService")
-- Short grass recording and distinct ice loop; the older grass ID was unreliable.
local stepIds={grass="133687456650659",grassFallback="9120063187",ice="4981969796",iceFallback="7047108275",sand="173656827",snow="8453425942",stone="137307604623976"}
local stepVolumes={grass=.24,grassFallback=.22,ice=.24,iceFallback=.24,sand=.20,snow=.20,stone=.20}
local oneShot={grass=true,grassFallback=true}
local function materialKey(m)
 if m==Enum.Material.Grass or m==Enum.Material.LeafyGrass or m==Enum.Material.Ground or m==Enum.Material.Mud then return "grass" end
 if m==Enum.Material.Sand or m==Enum.Material.Sandstone then return "sand" end
 if m==Enum.Material.Ice or m==Enum.Material.Glacier then return "ice" end
 if m==Enum.Material.Snow then return "snow" end
 return "stone"
end
local function onCharacter(c)
 local h=c:WaitForChild("Humanoid",10); local root=c:WaitForChild("HumanoidRootPart",10); if not h or not root or player.Character~=c then return end
 -- Custom water uses Physics, so Roblox never plays its Swimming entry cue.
 -- Keep one quiet native splash per avatar, with a cooldown at the shoreline.
 local splash=Instance.new("Sound")
 splash.Name="WildsSplash"
 splash.SoundId="rbxasset://sounds/impact_water.mp3"
 splash.SoundGroup=SoundService:FindFirstChild("WildsSFX")
 splash.RollOffMinDistance=6
 splash.RollOffMaxDistance=48
 splash.Parent=root
 local lastSplash=-math.huge
 root.ChildAdded:Connect(function(child)
  if child.Name~="WildsSwimVelocity" or not child:IsA("LinearVelocity") then return end
  if player.Character~=c or h.Health<=0 or os.clock()-lastSplash<.86 then return end
  lastSplash=os.clock()
  local strength=math.clamp(-root.AssemblyLinearVelocity.Y/52,0,1)
  splash.Volume=.11+.16*strength
  splash.PlaybackSpeed=1.08-.16*strength
  splash.TimePosition=0
  splash:Play()
 end)
 local hp=h.Health
 h.HealthChanged:Connect(function(n)
  if n<hp and player.Character==c then
   SFX.play(if n<=0 then "heavy" else "hit")
   local old=c:FindFirstChild("WildsDamageFlash"); if old then old:Destroy() end
   local flash=Instance.new("Highlight"); flash.Name="WildsDamageFlash"; flash.Adornee=c; flash.DepthMode=Enum.HighlightDepthMode.Occluded; flash.FillColor=Color3.fromRGB(255,69,63); flash.FillTransparency=if game:GetService("GuiService").ReducedMotionEnabled then .86 else .62; flash.OutlineColor=Color3.fromRGB(255,176,108); flash.OutlineTransparency=.46; flash.Parent=c
   game:GetService("TweenService"):Create(flash,TweenInfo.new(.22),{FillTransparency=1,OutlineTransparency=1}):Play(); task.delay(.25,function() flash:Destroy() end)
  end
  hp=n
 end)
 -- Material-specific local footstep loops; retain native audio if an asset fails to load.
 local group=SoundService:FindFirstChild("WildsMutedNativeSteps")
 if not group then group=Instance.new("SoundGroup"); group.Name="WildsMutedNativeSteps"; group.Volume=0; group.Parent=SoundService end
 local clips={}
 local groundRay=RaycastParams.new()
 groundRay.FilterType=Enum.RaycastFilterType.Exclude
 groundRay.FilterDescendantsInstances={c}
 groundRay.RespectCanCollide=true
 groundRay.IgnoreWater=true
 for k,id in pairs(stepIds) do
  local s=Instance.new("Sound"); s.Name="WildsStep_"..k; s.SoundId="rbxassetid://"..id; s.Volume=stepVolumes[k]; s.Looped=not oneShot[k]; s.SoundGroup=SoundService:FindFirstChild("WildsSFX"); s.Parent=root; clips[k]=s
 end
 task.spawn(function() local list={}; for _,s in pairs(clips) do table.insert(list,s) end; pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end) end)
 local active=nil; local native=nil; local nativeGroup=nil
 local nextFoot=0
 local lastBoost=c:GetAttribute("WildsBootBoost")==true
 local lastStealth=c:GetAttribute("WildsStealth")==true
 local lantern=Instance.new("Sound")
 lantern.Name="WildsLanternAmbience"; lantern.SoundId="rbxassetid://9120750810"
 lantern.Looped=true; lantern.Volume=0; lantern.PlaybackSpeed=.86
 lantern.SoundGroup=SoundService:FindFirstChild("WildsSFX")
 lantern.RollOffMinDistance=4; lantern.RollOffMaxDistance=22
 lantern.Parent=root
 task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({lantern}) end) end)
 local eq=Instance.new("EqualizerSoundEffect"); eq.HighGain=-7; eq.MidGain=-2; eq.LowGain=0; eq.Parent=lantern
 local lanternWanted=false
 local lanternTween=nil
 local function setLantern(wanted)
  if wanted==lanternWanted then return end
  lanternWanted=wanted
  if lanternTween then lanternTween:Cancel() end
  if wanted and not lantern.IsPlaying then lantern:Play() end
  lanternTween=game:GetService("TweenService"):Create(lantern,TweenInfo.new(.55),{Volume=if wanted then .075 else 0})
  lanternTween:Play()
  if not wanted then task.delay(.6,function() if lantern.Parent and not lanternWanted then lantern:Stop() end end) end
 end
 local function stop()
  if active then active:Stop(); active=nil end
  if native and native.Parent and native.SoundGroup==group then native.SoundGroup=nativeGroup end
  native=nil; nativeGroup=nil
 end
 task.spawn(function()
  while c.Parent and root.Parent and player.Character==c and h.Health>0 do
   local v=root.AssemblyLinearVelocity; local speed=Vector3.new(v.X,0,v.Z).Magnitude
   local m=h.FloorMaterial
   local walking=m~=Enum.Material.Air and m~=Enum.Material.Water and h.MoveDirection.Magnitude>.05 and speed>1.5 and not root:FindFirstChild("WildsSwimVelocity") and not player:GetAttribute("WildsFlying") and not player:GetAttribute("WildsTransition")
   local key=materialKey(m)
   if walking then
    -- FrozenRiver is SmoothPlastic for visual reasons: check the real collider.
    local floor=workspace:Raycast(root.Position,Vector3.new(0,-(h.HipHeight+root.Size.Y*.5+2),0),groundRay)
    if floor and floor.Instance:GetAttribute("WildsIce")==true then key="ice" end
   end
   local clip=if walking then clips[key] else nil
   if clip and not clip.IsLoaded and clips[key.."Fallback"] then key=key.."Fallback"; clip=clips[key] end
   if not clip or not clip.IsLoaded then stop()
   else
    if active~=clip then stop(); active=clip; nextFoot=0; if not oneShot[key] then clip:Play() end end
    local volume=stepVolumes[key] or .20
    clip.Volume=if c:GetAttribute("WildsStealth") then volume*.45 else volume
    if oneShot[key] then
     if os.clock()>=nextFoot then
      nextFoot=os.clock()+math.clamp(5.8/speed,.22,.65)
      clip.PlaybackSpeed=.95+math.random()*.13
      clip.TimePosition=0; clip:Play()
     end
    else clip.PlaybackSpeed=math.clamp(speed/13,.65,1.55) end
    local running=root:FindFirstChild("Running"); if running and running:IsA("Sound") and running~=native then native=running; nativeGroup=native.SoundGroup; native.SoundGroup=group end
   end
   local boost=c:GetAttribute("WildsBootBoost")==true
   local stealth=c:GetAttribute("WildsStealth")==true
   if boost and not lastBoost then SFX.play("bootBoost") end
   if stealth and not lastStealth then SFX.play("cloakReady") end
   lastBoost=boost; lastStealth=stealth
   local held=c:FindFirstChild("WildsHeld")
   local hasLantern=c:FindFirstChild("WildsLantern")~=nil or (held and (held:GetAttribute("Kind")=="abissalite_lantern" or held:GetAttribute("Kind")=="old_lantern"))
   setLantern(hasLantern==true and lantern.IsLoaded and not player:GetAttribute("WildsTransition"))
   task.wait(.08)
  end
  if lanternTween then lanternTween:Cancel() end
  lantern:Destroy()
  stop(); for _,s in pairs(clips) do s:Destroy() end
 end)
end
player.CharacterAdded:Connect(onCharacter)
if player.Character then task.spawn(onCharacter,player.Character) end

-- Nearby creature locomotion, cosmetic and client-local; no per-mob server traffic.
local lastMotion=setmetatable({}, {__mode="k"})
local nextStep=setmetatable({}, {__mode="k"})
task.spawn(function()
 local folder=workspace:WaitForChild("WildsCreatures")
 while folder.Parent do
  local camera=workspace.CurrentCamera
  if camera then
   local now=os.clock(); local at=camera.CFrame.Position
   for _,m in ipairs(folder:GetChildren()) do
    if not m:IsA("Model") then continue end
    local r=m.PrimaryPart; if not r then continue end
    local kind=m:GetAttribute("CreatureKind"); local motion=m:GetAttribute("Motion")
    local near=(at-r.Position).Magnitude<65
    if near and (m:GetAttribute("Health") or 0)>0 then
     if kind=="slime" or kind=="cave_slime" or kind=="abyss_slime" then
      local old=lastMotion[m]
      if (old=="jump" or old=="heavy_jump") and motion~="jump" and motion~="heavy_jump" and motion~="hurt" then SFX.play(if kind=="abyss_slime" then "abyssMove" else "slimeMove",r.Position) end
     elseif kind=="skeleton" or kind=="frozen_skeleton" then
      if motion=="walk" and now>=(nextStep[m] or 0) then nextStep[m]=now+.55; SFX.play("skeletonMove",r.Position) end
      if motion=="swing" and lastMotion[m]~="swing" then SFX.play("mobSwing",r.Position) end
     end
    end
    lastMotion[m]=motion
   end
  end
  task.wait(.12)
 end
end)

local Lighting=game:GetService("Lighting")
local ambience={forestDay={"9116970949",.095},forestNight={"9112764573",.075},jungleDay={"9112805227",.10},jungleNight={"9112826124",.08},wind={"9116258071",.055},beach={"9114586981",.075},cave={"9120505060",.055}}
local ambientGroup=Instance.new("SoundGroup"); ambientGroup.Name="WildsAmbience"; ambientGroup.Volume=1; ambientGroup.Parent=SoundService
local tracks={}
local Content=game:GetService("ContentProvider")
local function getTrack(key)
 if tracks[key] then return tracks[key] end
 local def=ambience[key]
 local sound=Instance.new("Sound"); sound.Name="WildsAmbience_"..key; sound.SoundId="rbxassetid://"..def[1]; sound.Volume=0; sound.Looped=true; sound.SoundGroup=ambientGroup; sound.Parent=SoundService
 local e={sound=sound,gain=0,peak=def[2],fadeIn=if key=="beach" then 5 else 3.2}
 tracks[key]=e
 task.spawn(function() pcall(function() Content:PreloadAsync({sound}) end) end)
 return e
end
local function smooth(x) return x*x*(3-2*x) end
local gull=Instance.new("Sound"); gull.Name="WildsCoastalBirds"; gull.SoundId="rbxassetid://9118858002"; gull.Volume=0; gull.SoundGroup=ambientGroup; gull.Parent=SoundService
task.spawn(function() pcall(function() Content:PreloadAsync({gull}) end) end)
local nextGull=0
task.spawn(function()
 local lastLayer,lastBiome=nil,nil
 local desired,candidate=nil,nil
 local candidateSince=os.clock()
 local lastTick=os.clock()
 while player.Parent do
  local now=os.clock(); local dt=math.clamp(now-lastTick,0,.25); lastTick=now
  local layer=player:GetAttribute("WildsLayer"); local biome=player:GetAttribute("WildsAudioBiome"); local night=Lighting.ClockTime>=18 or Lighting.ClockTime<6
  local ready=workspace:GetAttribute("WorldReady") and player:GetAttribute("WildsSpawnReady") and not player:GetAttribute("WildsTransition")
  local key=nil
  if ready then
   key=if layer=="cave" or layer=="deep" then "cave" elseif biome=="jungle" then (if night then "jungleNight" else "jungleDay") elseif biome=="beach" or biome=="ocean" then "beach" elseif biome=="snow" or biome=="desert" then "wind" else (if night then "forestNight" else "forestDay")
  end
  if key~=candidate then candidate=key; candidateSince=now end
  if not ready or not desired or now-candidateSince>=.85 then desired=candidate end
  local target=if desired then getTrack(desired) else nil
  local targetReady=target and target.sound.IsLoaded
  for name,e in pairs(tracks) do
   local wanted=name==desired and targetReady
   local keepOld=desired~=nil and not targetReady and e.gain>0 and now-candidateSince<8
   if wanted and not e.sound.IsPlaying then
    e.gain=0; e.sound.Volume=0; e.sound.TimePosition=0; e.sound:Play()
   elseif e.sound.IsPlaying then
    if wanted then e.gain=math.min(1,e.gain+dt/e.fadeIn)
    elseif not keepOld then e.gain=math.max(0,e.gain-dt/3.2) end
    e.sound.Volume=e.peak*smooth(e.gain)
    if e.gain<=0 and not wanted then e.sound:Stop() end
   end
  end
  local coastal=ready and desired=="beach" and biome=="beach" and not night and targetReady and target.gain>.65
  if coastal then
   if nextGull==0 then nextGull=now+math.random(4,9) end
   if now>=nextGull and gull.IsLoaded and not gull.IsPlaying then gull.Volume=0; gull.TimePosition=0; gull:Play(); nextGull=now+math.random(14,27) end
  else nextGull=0 end
  if gull.IsPlaying then
   local remain=math.max(0,gull.TimeLength-gull.TimePosition)
   local goal=if coastal then .10*math.min(1,gull.TimePosition/.7,remain/.7) else 0
   gull.Volume=if goal>gull.Volume then math.min(goal,gull.Volume+dt*.14) else math.max(goal,gull.Volume-dt*.14)
   if not coastal and gull.Volume<=0 then gull:Stop() end
  end
  if ready then
   if lastLayer and layer~=lastLayer then SFX.play("portal") end
   if lastBiome and biome and biome~=lastBiome and layer==lastLayer then SFX.play("discover") end
   lastLayer=layer; lastBiome=biome
  end
  task.wait(.10)
 end
end)
