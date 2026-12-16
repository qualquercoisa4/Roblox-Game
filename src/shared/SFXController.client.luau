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
local stepIds={grass="123463499",sand="173656827",snow="8453425942",stone="137307604623976"}
local function materialKey(m)
 if m==Enum.Material.Grass or m==Enum.Material.LeafyGrass or m==Enum.Material.Ground or m==Enum.Material.Mud then return "grass" end
 if m==Enum.Material.Sand or m==Enum.Material.Sandstone then return "sand" end
 if m==Enum.Material.Snow or m==Enum.Material.Ice or m==Enum.Material.Glacier then return "snow" end
 return "stone"
end
local function onCharacter(c)
 local h=c:WaitForChild("Humanoid",10); local root=c:WaitForChild("HumanoidRootPart",10); if not h or not root or player.Character~=c then return end
 local hp=h.Health
 h.HealthChanged:Connect(function(n)
  if n<hp and player.Character==c then SFX.play(if n<=0 then "heavy" else "hit") end
  hp=n
 end)
 -- Material-specific local footstep loops; retain native audio if an asset fails to load.
 local group=SoundService:FindFirstChild("WildsMutedNativeSteps")
 if not group then group=Instance.new("SoundGroup"); group.Name="WildsMutedNativeSteps"; group.Volume=0; group.Parent=SoundService end
 local clips={}
 for k,id in pairs(stepIds) do
  local s=Instance.new("Sound"); s.Name="WildsStep_"..k; s.SoundId="rbxassetid://"..id; s.Volume=.20; s.Looped=true; s.SoundGroup=SoundService:FindFirstChild("WildsSFX"); s.Parent=root; clips[k]=s
 end
 task.spawn(function() local list={}; for _,s in pairs(clips) do table.insert(list,s) end; pcall(function() game:GetService("ContentProvider"):PreloadAsync(list) end) end)
 local active=nil; local native=nil; local nativeGroup=nil
 local function stop()
  if active then active:Stop(); active=nil end
  if native and native.Parent and native.SoundGroup==group then native.SoundGroup=nativeGroup end
  native=nil; nativeGroup=nil
 end
 task.spawn(function()
  while c.Parent and root.Parent and player.Character==c and h.Health>0 do
   local v=root.AssemblyLinearVelocity; local speed=Vector3.new(v.X,0,v.Z).Magnitude
   local m=h.FloorMaterial
   local clip=if m~=Enum.Material.Air and m~=Enum.Material.Water and h.MoveDirection.Magnitude>.05 and speed>1.5 then clips[materialKey(m)] else nil
   if not clip or not clip.IsLoaded then stop()
   else
    if active~=clip then stop(); active=clip; clip:Play() end
    clip.PlaybackSpeed=math.clamp(speed/13,.65,1.55); clip.Volume=if c:GetAttribute("WildsStealth") then .09 else .20
    local running=root:FindFirstChild("Running"); if running and running:IsA("Sound") and running~=native then native=running; nativeGroup=native.SoundGroup; native.SoundGroup=group end
   end
   task.wait(.10)
  end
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
