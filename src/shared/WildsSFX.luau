local SoundService=game:GetService("SoundService")
local Tween=game:GetService("TweenService")
local Content=game:GetService("ContentProvider")
local S={}
-- {Creator Store asset ID, volume, playback speed, pitch variation, audible radius}
local bank={
 gem1={"9125644410",.17,1,0,0},
 gem2={"9125644410",.16,1.125,0,0},
 gem3={"9125644410",.16,1.25,0,0},
 gem4={"9125644410",.16,1.5,0,0},
 gem5={"9125644410",.20,2,0,0},
 click={"139719503904449",.24,1,0,0},
 bagOpen={"3834500350",.36,1,0,0},
 bagClose={"79760769367225",.15,1,0,0}, -- separate zipper clip; reverse playback unsupported
 select={"117008203765162",.32,1,0,0},
 invalid={"139719503904449",.26,.65,0,0}, -- provisional distinct pitch, same recorded asset
 craft={"117008203765162",.38,.85,0,0}, -- provisional confirmation
 anvil={"866697902",.46,1,0,0},
 woodHit={"9120888980",.48,1,.08,60},
 woodBreak={"9120259711",.22,1,.04,55},
 treeFall={"1911995155",.25,1,0,75},
 stoneHit={"9125869504",.46,1,.08,55},
 stoneBreak={"7158347304",.22,1,.04,50},
 oreHit={"9113132124",.39,1,.08,55},
 oreBreak={"7158347304",.20,.86,.04,50},
 crystalHit={"9114588782",.28,1.15,.06,55}, -- Glass Boom 2: short brittle impact
 crystalBreak={"9114890176",.38,1.12,.05,65}, -- Juice Glass Smashes 2: separate fracture and debris
 pickup={"76905474546464",.36,1,.06,0},
 drop={"140562468516526",.40,1,.05,0},
 bow={"9113166206",.27,1,.06,65}, -- Arrow Out Whooshing Pass By 1
 hookLaunch={"9113166206",.42,1.25,.03,90},
 hookLatch={"866697902",.39,1.40,.03,80},
 hookRelease={"9120804993",.27,1.45,.04,65},
 hookPull={"9113166206",.18,.75,.02,70},
 magic={"905731845",.42,1,.06,70},
 summon={"9125644410",.25,.95,.04,65},
 hit={"139520673393967",.40,1,.08,60},
 heavy={"9119641536",.67,.85,.04,150},
 kingEmerge={"9114224675",.78,1,0,200},
 kingRoar={"7127123554",.76,1,0,200},
 kingDeath={"84103328033337",.78,1,0,200},
 build={"9120888980",.38,1.16,.06,45},
 demolish={"9120804993",.44,.94,.06,55},
 eat={"9113723284",.28,1,.09,0}, -- licensed recorded bite/chew, not a game sample
 treeLaunch={"9120711836",.44,.92,.08,75},
 treeSplinter={"9120259711",.32,1.18,.10,65},
 rootCast={"9125644410",.29,.80,.04,65},
 rootBurst={"9120888980",.43,.72,.09,75},
 ancestralChip={"9126283595",.30,.95,.08,65},
 stakeBurst={"9126283592",.27,1.12,.08,55},
 sporeShot={"9120711836",.20,1.32,.08,50},
 bootBoost={"9125644410",.28,1.24,.03,0},
 cloakReady={"9126284289",.19,.78,.04,0},
 seagull={"9118858002",.12,1,.04,0},
 slimeMove={"9119990452",.13,1.13,.13,27},
 slimeDeath={"9119990100",.35,.78,.06,45},
 abyssMove={"9119990452",.23,.73,.08,55},
 abyssDeath={"9119990100",.55,.55,.05,75},
 skeletonMove={"9125869504",.11,1.42,.10,25}, -- provisional dry click
 skeletonDeath={"9120804993",.30,1.25,.06,45}, -- provisional crack
 mobSwing={"7118966167",.25,1,.08,45},
 crystalShot={"9114588782",.22,1.38,.05,80},
 crystalSlash={"7118966167",.24,1.35,.08,55},
 beeSting={"139520673393967",.18,1.32,.04,30},
 chestOpen={"9120880880",.27,1,.04,0},
 chestClose={"9120881682",.22,1.12,.04,0},
 door={"9120838740",.18,1.35,.06,38},
 gate={"9114145200",.16,1.35,.06,42},
 equip={"3834500350",.13,1.18,.04,0},
 move={"117008203765162",.13,1.13,.04,0},
 portal={"9125644410",.22,.80,.02,0},
 discover={"9125644410",.17,1.10,.02,0},
 craftReady={"9125644410",.15,1.2,0,0},
}
local group=SoundService:FindFirstChild("WildsSFX")
if not group then group=Instance.new("SoundGroup"); group.Name="WildsSFX"; group.Volume=1; group.Parent=SoundService end
local count=0
local last={}
function S.play(key,at)
 local d=bank[key]; if not d then return end
 local spatial=typeof(at)=="Vector3" and d[5]>0
 if spatial then
  local camera=workspace.CurrentCamera
  if not camera or (camera.CFrame.Position-at).Magnitude>d[5] then return end
 end
 local now=os.clock(); local gap=if key=="pickup" then .15 elseif key=="invalid" then .2 elseif key=="click" then .06 else .035
 if now-(last[key] or -100)<gap or count>=24 then return end
 last[key]=now
 local parent=SoundService
 if spatial then
  local node=Instance.new("Part"); node.Name="LocalSFX"; node.Size=Vector3.one*.1; node.Position=at; node.Anchored=true; node.Transparency=1; node.CanCollide=false; node.CanTouch=false; node.CanQuery=false; node.CastShadow=false; node.Parent=workspace; parent=node
 end
 local sound=Instance.new("Sound"); sound.Name="Wilds_"..key; sound.SoundId="rbxassetid://"..d[1]; sound.Volume=d[2]; sound.PlaybackSpeed=d[3]+(math.random()-.5)*2*d[4]; sound.SoundGroup=group
 if spatial then sound.RollOffMode=Enum.RollOffMode.InverseTapered; sound.RollOffMinDistance=if d[5]>=150 then 18 else 5; sound.RollOffMaxDistance=d[5] end
 sound.Parent=parent; count+=1
 local finished=false
 local function cleanup()
  if finished then return end; finished=true; count=math.max(0,count-1)
  if spatial then parent:Destroy() else sound:Destroy() end
 end
 sound.Ended:Once(cleanup); task.delay(20,cleanup); sound:Play()
 local duration=if key=="hookLaunch" or key=="hookLatch" or key=="hookRelease" then .40 elseif key=="hookPull" then .65 elseif key=="treeFall" then 4.15 elseif key=="woodBreak" then .85 elseif key=="door" or key=="gate" then 1.05 elseif key=="eat" then 1.1 elseif key=="treeSplinter" then .95 elseif key=="crystalHit" then .55 elseif key=="crystalBreak" then 1.25 elseif key=="crystalShot" then .42 else nil
 if duration then
  local fade=if key=="treeFall" then 1.3 elseif key=="crystalHit" or key=="crystalShot" then .16 elseif key=="crystalBreak" then .30 else .35
  task.delay(duration-fade,function()
   if not finished and sound.Parent then Tween:Create(sound,TweenInfo.new(fade,Enum.EasingStyle.Linear),{Volume=0}):Play() end
  end)
  task.delay(duration,cleanup)
 end
end
task.spawn(function()
 local ids={}
 for _,key in ipairs({"click","bagOpen","bagClose","select","pickup","woodHit","stoneHit","crystalHit","crystalBreak","crystalShot","hit","eat","treeLaunch","treeSplinter","rootCast","rootBurst","bootBoost","seagull","hookLaunch","hookLatch","hookRelease","hookPull"}) do table.insert(ids,"rbxassetid://"..bank[key][1]) end
 pcall(function() Content:PreloadAsync(ids,function(id,status) if status~=Enum.AssetFetchStatus.Success then warn("Wilds SFX unavailable:",id,status) end end) end)
end)
return S

