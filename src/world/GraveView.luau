-- Only the owner receives these coordinates. The server verifies each recovery.
local RS=game:GetService("ReplicatedStorage")
local event=RS:WaitForChild("GraveEvent")
local action=RS:WaitForChild("SurvivalEvent")
local lang=require(RS.Language)
local Geo=require(RS:WaitForChild("FacetedGeometry"))
local player=game.Players.LocalPlayer
local Tween=game:GetService("TweenService")
local V,F=Vector3.new,CFrame.new
local view={entries={}}
local models={}
local function make(id,g)
 local m=Instance.new("Model")
 m.Name="Memorial"
 local function piece(x,y,z,w,h,d,hex,angle,material)
  local v=Instance.new("Part")
  v.Anchored=true; v.CanTouch=false; v.CanQuery=false; v.CanCollide=false; v.CastShadow=false
  v.Material=material or Enum.Material.Slate; v.Color=Color3.fromHex(hex)
  v.Size=V(w,h,d); v.CFrame=F(g.at)*F(x,y,z)*CFrame.Angles(0,0,angle or 0)
  v.Parent=m
  return v
 end
 -- Stable per grave across stream-ins and sessions.
 local style=(tonumber(id:sub(1,4),16) or 0)%3
 local gem=({"92FBE6","FFBD89","CAB4FF"})[style+1]
 local stone=({"526778","886561","5D5880"})[style+1]
 local trim=({"94ACBB","D6AB84","AAA3CC"})[style+1]
 local function facet(a,b,c,hex)
  Geo.triangle(m,g.at+a,g.at+b,g.at+c,Color3.fromHex(hex))
 end
 piece(0,.15,0,2.75,.32,1.64,"35434B")
 piece(0,.37,0,2.48,.19,1.42,trim)
 piece(0,.55,0,2.24,.22,1.18,stone)
 local slab=piece(0,1.44,0,1.72,1.68,.68,stone)
 if style==0 then
  -- Chamfered crest
  piece(0,2.43,0,1.14,.46,.68,trim)
  for _,s in ipairs({-1,1}) do piece(.57*s,2.28,0,.54,.54,.67,trim,math.pi/4) end
 elseif style==1 then
  -- Tiny gabled shrine
  piece(0,2.34,0,1.98,.18,.88,trim)
  piece(0,2.46,0,.78,.78,.65,stone,math.pi/4)
  for _,s in ipairs({-1,1}) do piece(.48*s,2.72,0,1.27,.17,.92,trim,-s*.58) end
 else
  -- Crescent horns
  for _,s in ipairs({-1,1}) do
   piece(.71*s,2.37,0,.34,.68,.7,trim,-s*.36)
   piece(.89*s,2.69,0,.21,.35,.43,trim,-s*.41)
  end
  piece(0,2.58,0,.38,.38,.38,gem,math.pi/4,Enum.Material.Neon)
 end
 for _,s in ipairs({-1,1}) do
  piece(.79*s,1.43,0,.14,1.61,.76,trim)
  piece(0,1.73,s*.35,.74,.74,.07,"273040",math.pi/4)
  piece(0,1.73,s*.40,.54,.54,.07,"DCAF63",math.pi/4)
  piece(0,1.73,s*.45,.37,.37,.11,gem,math.pi/4,Enum.Material.Neon)
  for i=0,1 do piece(0,1.10-i*.16,s*.35,.82-i*.34,.055,.05,trim) end
  -- Moss, pointed leaves and four-petal wildflowers at opposite corners.
  local base=V(.83*s,.71,.46*s)
  piece(base.X,.67,base.Z,.74,.18,.52,"607943",s*.12,Enum.Material.Grass)
  for _,d in ipairs({-1,1}) do
   local tip=base+V(.48*d,.37,.12*s)
   local ridge=base+V(.18*d,.25,.21*s)
   facet(base,tip,ridge,"96B957")
   facet(base,ridge,base+V(.07*d,.41,.12*s),"679653")
   for _,t in ipairs({-1,1}) do
    piece(base.X+d*.09,.94+t*.09,.71*s,.16,.16,.09,if s==1 then gem else "FFF1D5",math.pi/4)
   end
  end
  piece(base.X,.94,.77*s,.13,.13,.11,"F5B84F",math.pi/4)
 end
 local q=Instance.new("ProximityPrompt")
 q.ActionText=lang.text("Recuperar itens"); q.KeyboardKeyCode=Enum.KeyCode.F
 q.HoldDuration=.25; q.RequiresLineOfSight=false; q.MaxActivationDistance=11
 q.Parent=slab
 q.Triggered:Connect(function() action:FireServer("reclaim",id) end)
 m.PrimaryPart=slab; m.Parent=workspace
 models[id]={m=m,q=q}
end
local function clear(id,fade)
 local entry=models[id]
 if not entry then return end
 models[id]=nil
 local m=entry.m
 if not fade then m:Destroy(); return end
 entry.q.Enabled=false
 local dust=Instance.new("ParticleEmitter")
 dust.Color=ColorSequence.new(Color3.fromHex("9FFFF0"),Color3.fromHex("FFDA86"))
 dust.Rate=0; dust.LightEmission=1; dust.Speed=NumberRange.new(2,6)
 dust.Lifetime=NumberRange.new(.5,1.25); dust.SpreadAngle=Vector2.new(65,65)
 dust.Size=NumberSequence.new(.42,0); dust.Parent=m.PrimaryPart; dust:Emit(34)
 for _,v in ipairs(m:GetChildren()) do
  Tween:Create(v,TweenInfo.new(.75),{Transparency=1,Position=v.Position+V(0,1.5,0),Size=v.Size*.2}):Play()
 end
 game:GetService("Debris"):AddItem(m,1.6)
end
local synced=false
event.OnClientEvent:Connect(function(kind,data)
 if kind=="vanish" then
  view.entries[data]=nil; clear(data,true)
 elseif kind=="view" then
  synced=true
  view.entries=data
  for id in pairs(models) do if not data[id] then clear(id,true) end end
 end
end)
task.spawn(function()
 local request=-10
 while true do
  if not synced and os.clock()-request>3 then event:FireServer(); request=os.clock() end
  local hr=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
  local active=hr and player:GetAttribute("WildsSpawnReady") and not player:GetAttribute("WildsTransition")
  local dt=task.wait(.35)
  for id,g in pairs(view.entries) do
   if active then g.left=math.max(0,g.left-dt) end
   if hr and hr.Parent and player:GetAttribute("WildsLayer")==g.layer and (hr.Position-g.at).Magnitude<140 then
    if not models[id] then make(id,g) end
    local t=math.ceil(g.left)
    models[id].q.ObjectText=string.format("%s · %d:%02d",lang.text("Lápide"),math.floor(t/60),t%60)
   else clear(id,false) end
  end
 end
end)
return view
