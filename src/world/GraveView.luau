-- Only the owner receives these coordinates. The server verifies each recovery.
local RS=game:GetService("ReplicatedStorage")
local event=RS:WaitForChild("GraveEvent")
local action=RS:WaitForChild("SurvivalEvent")
local lang=require(RS.Language)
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
 piece(0,.16,0,2.7,.35,1.55,"394449")
 piece(0,.44,0,2.3,.28,1.26,"718183")
 local slab=piece(0,1.49,0,1.94,1.95,.7,"536470")
 piece(0,2.53,0,1.49,.45,.7,"819299")
 for _,s in ipairs({-1,1}) do
  piece(s*.80,2.45,0,.43,.44,.69,"819299",math.pi*.25)
  piece(0,1.65,s*.36,.69,.69,.08,"253242",math.pi*.25)
  piece(0,1.65,s*.42,.36,.36,.08,"A3FAEB",math.pi*.25,Enum.Material.Neon)
  piece(s*.79,.67,.28,.64,.19,.7,"668452",s*.24,Enum.Material.Grass)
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
