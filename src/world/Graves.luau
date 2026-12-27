-- The owning member's inventory is the only durable ledger. Clients receive
-- positions and timers, never another player's contents or a writable bag.
local RS=game:GetService("ReplicatedStorage")
local Items=require(RS.Items)
local Inv=require(RS.Inventory)
local Rules=require(script.Parent.GraveRules)
local Difficulty=require(RS.DifficultyRules)
local Achievements=require(script.Parent.Achievements)
local Http=game:GetService("HttpService")
local event=Instance.new("RemoteEvent")
event.Name="GraveEvent"
event.Parent=RS
local G={}
local dirty,notify
local function sync(c)
 local view={}
 for id,g in pairs(c.graves) do
  view[id]={at=Vector3.new(table.unpack(g.p)),layer=g.layer,left=math.ceil(g.left)}
 end
 event:FireClient(c.player,"view",view)
end
function G.init(contexts,onDirty,notice)
 dirty=onDirty; notify=notice
 event.OnServerEvent:Connect(function(p)
  local c=contexts[p]
  if c and os.clock()-(c.lastGraveSync or -5)>2 then c.lastGraveSync=os.clock(); sync(c) end
 end)
end
function G.join(c,saved)
 c.graves=saved and saved.graves or {}
 c.graveTick=os.clock()
 sync(c)
end
local function ground(char,at)
 local q=RaycastParams.new()
 q.FilterDescendantsInstances={char}
 q.RespectCanCollide=true
 local ray=workspace:Raycast(at+Vector3.yAxis,-Vector3.yAxis*80,q)
 if ray then return ray.Position end
 return at-Vector3.yAxis*2
end
function G.death(c,char,at,layer)
 if c.deathCharacter==char then return end
 c.deathCharacter=char
 if c.player:GetAttribute("WildsGameMode")=="free" then return end
 local point=ground(char,at)
 local id=Http:GenerateGUID(false)
 local rank=Difficulty.get(workspace:GetAttribute("WildsDifficulty")).rank
 local stack=Rules.death(Items,c.inventory,rank)
 if stack then
  c.graves[id]={p={point.X,point.Y,point.Z},layer=layer,left=Rules.Lifetime,items=stack}
 end
 dirty()
 Achievements.record(c.player,"first_death")
 if stack then sync(c) end
end
local function remove(c,id,g)
 c.graves[id]=nil
 dirty()
 event:FireClient(c.player,"vanish",id)
end
function G.tick(c,active)
 local now=os.clock()
 local elapsed=now-c.graveTick
 c.graveTick=now
 if not active or not next(c.graves) then return end
 for id,g in pairs(c.graves) do
  local action=Rules.advance(g,elapsed)
  if action=="expired" then
   remove(c,id,g)
   notify(c.player,"Uma lápide expirou.")
  elseif action then
   notify(c.player,if action=="ten" then "Uma lápide expira em 10 minutos." else "Uma lápide expira em 1 minuto.")
  end
 end
 if now-(c.graveCheckpoint or 0)>=30 then
  c.graveCheckpoint=now
  dirty(); sync(c)
 end
end
function G.recover(c,id,root)
 if type(id)~="string" or not root then return false end
 G.tick(c,true)
 local g=c.graves[id]
 if not g or c.player:GetAttribute("WildsLayer")~=g.layer then return false end
 local at=Vector3.new(table.unpack(g.p))+Vector3.yAxis*1.5
 if (root.Position-at).Magnitude>13 then return false end
 local q=RaycastParams.new()
 q.RespectCanCollide=true; q.IgnoreWater=true; q.FilterDescendantsInstances={root.Parent}
 if workspace:Raycast(root.Position,at-root.Position,q) then return false end
 if Rules.recover(Items,Inv,c.inventory,g)==0 then notify(c.player,"Inventário cheio."); return false end
 dirty()
 if #g.items==0 then
  remove(c,id,g)
  notify(c.player,"Lápide recuperada.")
 else
  notify(c.player,"Mochila cheia. O restante ficou na lápide.")
 end
 if not g.recovered then
  g.recovered=true
  Achievements.record(c.player,"grave_recovery")
 end
 return true
end
return G
