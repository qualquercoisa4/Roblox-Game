-- Called only by server AI. No delayed damage tasks, no client hit reports.
local RS=game:GetService("ReplicatedStorage")
local Combat=require(RS:WaitForChild("CombatRules"))
local Difficulty=require(RS:WaitForChild("DifficultyRules"))
local Patterns=require(script.Parent.EnemyPatterns)
local event=Instance.new("RemoteEvent")
event.Name="WildsEnemyCast"; event.Parent=RS
local Skills={}
local serial=0
local pressure=setmetatable({},{__mode="k"})
local function valid(v,layer)
 if not v or v.ally or not v.root.Parent then return false end
 local p=v.p
 return p.Parent and p.Character==(v.char or v.c) and (v.hum or v.h).Health>0
  and p:GetAttribute("WildsSpawnReady") and not p:GetAttribute("WildsTransition")
  and (p:GetAttribute("WildsLayer") or "surface")==layer
end
local function clear(e,v)
 local from=e.root.Position
 local delta=v.root.Position-from
 if delta.Magnitude<.01 then return true end
 local q=RaycastParams.new()
 q.FilterDescendantsInstances={e.root.Parent,v.char or v.c,e.host}
 q.IgnoreWater=true; q.RespectCanCollide=true
 return not workspace:Raycast(from,delta,q)
end
local function finish(e,action)
 local cast=e.cast
 if not cast then return end
 e.cast=nil
 for p in pairs(cast.warned) do
  if p.Parent then event:FireClient(p,action,cast.id) end
 end
end
function Skills.cancel(e)
 if e then finish(e,"cancel") end
end
local function strike(e,players,now,eligible)
 local cast=e.cast
 for _,v in ipairs(players) do
  local p=v.p
  if cast.warned[p]~=(v.char or v.c) or not valid(v,e.layer) or p:GetAttribute("WildsGameMode")=="free"
   or now<(p:GetAttribute("WildsMobHitUntil") or 0) or (eligible and not eligible(v)) then continue end
  for _,zone in ipairs(cast.zones) do
   if Patterns.contains(zone,v.root.Position) and clear(e,v) then
    p:SetAttribute("WildsMobHitUntil",now+.8)
    local dealt=Combat.profileImpact(v.hum or v.h,cast.damage,e.root.Position,cast.profile,nil,e)
    if dealt>0 and e.kind=="frozen_skeleton" then
     v.char:SetAttribute("WildsFrostUntil",math.max(v.char:GetAttribute("WildsFrostUntil") or 0,workspace:GetServerTimeNow()+.65))
    end
    break
   end
  end
 end
 finish(e,"impact")
 e.restUntil=now+.38
end
function Skills.step(e,target,players,rank,canStart,eligible)
 if rank<=1 then return false end
 local kit=Patterns.kits[e.kind]
 if not kit then return false end
 local now=os.clock()
 if e.cast then
  if e.hp<=0 or not e.root.Parent or e.invulnerable or (e.rootedUntil or 0)>now then
   Skills.cancel(e); return false
  end
  if now>=e.cast.due then strike(e,players,now,eligible) end
  return true
 end
 if now<(e.restUntil or 0) then return true end
 if not canStart or now<(e.skillAt or 0) or (e.rootedUntil or 0)>now or not valid(target,e.layer) then return false end
 local p=target.p
 if now<(pressure[p] or 0) then return false end
 local pos=target.root.Position
 local char=target.char or target.c
 local detect=if e.kind=="forest_king" or e.kind=="mummy" or e.kind=="bee" then 1
  else (if char:GetAttribute("WildsStealth") then .35 else 1)*(char:GetAttribute("WildsDetectionFactor") or 1)
 if (pos-e.root.Position).Magnitude>kit.range*detect or not clear(e,target) then return false end
 local move,tier=Patterns.next(e.kind,rank,e.skillTier)
 local boss=e.kind=="forest_king" or e.kind=="mummy"
 local scale=if e.kind=="forest_king" then 1.65 elseif e.kind=="mummy" or e.kind=="abyss_slime" then 1.3 else 1
 local ray=RaycastParams.new()
 local ignored={e.root.Parent}
 for _,v in ipairs(players) do
  local model=v.char or v.c
  if model then table.insert(ignored,model) end
 end
 ray.FilterDescendantsInstances=ignored
 ray.RespectCanCollide=true; ray.IgnoreWater=true
 local zones={}
 for _,z in ipairs(Patterns.zones(move,e.root.Position,pos,scale)) do
  local floor=workspace:Raycast(z.at+Vector3.yAxis*1.5,-Vector3.yAxis*10,ray)
  if floor and floor.Normal.Y>.45 then
   z.at=floor.Position+Vector3.yAxis*.13
   table.insert(zones,z)
  end
 end
 if #zones==0 then e.skillAt=now+.5; return false end
 serial+=1
 local cfg=Difficulty.get(Difficulty.Order[rank])
 local damage=kit.base*(if boss then cfg.bossDamage else cfg.damage)
 local cast={id=serial,due=now+kit.windup,zones=zones,warned={},damage=damage,
  profile=if e.kind=="forest_king" then "rockfall" elseif e.kind=="soliscorpius" then "poison" else e.kind}
 e.cast=cast; e.skillTier=tier
 e.skillAt=now+kit.cooldown
 pressure[p]=cast.due+.65
 local deadline=workspace:GetServerTimeNow()+kit.windup
 for _,v in ipairs(players) do
  if valid(v,e.layer) and (v.root.Position-pos).Magnitude<145 then
   cast.warned[v.p]=v.char or v.c
   event:FireClient(v.p,"warn",serial,kit.style,zones,deadline,kit.windup,e.root.Position,tier,e.layer)
  end
 end
 return true
end
return Skills
