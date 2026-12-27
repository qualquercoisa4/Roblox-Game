-- Server-only progress. Client requests may change display preferences, never counters.
local RS=game:GetService("ReplicatedStorage")
local Rules=require(RS:WaitForChild("AchievementRules"))
local event=Instance.new("RemoteEvent"); event.Name="AchievementEvent"; event.Parent=RS
local Account=require(script.Parent:WaitForChild("AccountRewards"))
local nights={}
local A={}
local states,lastRequest={},{}
local function send(p,new)
 local state=states[p]
 if new then Account.award(p,new) end
 if state and p.Parent then event:FireClient(p,{progress=state.progress,earned=state.earned,pinned=state.pinned,auto=state.auto},new or {}) end
end
function A.add(p,saved,inventory,cartography)
 local state=Rules.new(saved)
 states[p]=state
 for _,slot in pairs(inventory and inventory.slots or {}) do
  if slot and slot.id=="fisher_book" then state.progress.angler_fisher_book=1 end
 end
 if not workspace:GetAttribute("WildsFreeWorld") then Rules.restoreExtras(state,inventory,cartography) end
 Account.enter(p,state.earned)
 local done={}
 if not workspace:GetAttribute("WildsFreeWorld") then local _,new=Rules.add(state,"journey",1); done=new end
 send(p,done)
 return state
end
function A.snapshot()
 local out={}; for p,state in pairs(states) do out[tostring(p.UserId)]=state end; return out
end
function A.remove(p) nights[p]=nil; local state=states[p]; states[p]=nil; lastRequest[p]=nil; return state end
function A.hasProgress(p,id) local state=states[p]; return state~=nil and ((state.progress[id] or 0)>0 or state.earned[id]==true) end
function A.record(p,id,amount)
 if workspace:GetAttribute("WildsFreeWorld") then return end
 local state=states[p]; if not state then return end
 local changed,new=Rules.add(state,id,amount or 1)
 if #new>0 then
  for _,key in ipairs({"all_biomes","ancestral_collection"}) do
   local _,extra=Rules.aggregate(state,key)
   for _,earned in ipairs(extra) do table.insert(new,earned) end
  end
 end
 if changed then send(p,new) end
end
function A.claimBook(p)
 local state=states[p]
 if not state or state.progress.angler_fisher_book==1 then return false end
 state.progress.angler_fisher_book=1
 return true
end
function A.journal(p)
 local seen={fisher_book=true}
 local state=states[p]
 if state then
  for key,value in pairs(state.progress) do
   local id=key:match("^angler_(.+)$")
   if id and value>0 then seen[id]=true end
  end
 end
 return seen
end
function A.catch(p,item,zone,tier)
 local ledger=states[p]
 if ledger then ledger.progress["angler_"..(if item=="chest" then zone.."_chest" else item)]=1 end
 local state=states[p]
 if not state or workspace:GetAttribute("WildsFreeWorld") then return end
 if item=="chest" then A.record(p,"fish_chest"); return end
 if not tier then A.record(p,"fish_weapon"); return end
 A.record(p,"first_fish")
 A.record(p,"fish_25")
 if tier==4 then A.record(p,"fish_legend") end
 if zone=="cave" or zone=="grotto" then A.record(p,"fish_cave") end
 local changed,new=Rules.fished(state,zone)
 if changed then send(p,new) end
end
function A.outfit(p,gear)
 if states[p] and not workspace:GetAttribute("WildsFreeWorld") then
  Rules.outfit(states[p],gear,function(id) A.record(p,id) end)
 end
end
function A.explore(p,biome,night)
 local state=states[p]
 if not state or workspace:GetAttribute("WildsFreeWorld") then return end
 if biome=="beach" or biome=="forest" then
  local key="seen_"..biome
  if not state.progress[key] then
   state.progress[key]=1
   local changed,new=Rules.aggregate(state,"all_biomes")
   if changed then send(p,new) end
  end
 end
 if state.earned.first_night then return end
 local char=p.Character
 local hum=char and char:FindFirstChildOfClass("Humanoid")
 if not hum or hum.Health<=0 then nights[p]=nil; return end
 if night then
  if nights[p] and nights[p].hum==hum then nights[p].dusk=true else nights[p]=nil end
 else
  if nights[p] and nights[p].hum==hum and nights[p].dusk then A.record(p,"first_night") end
  if not nights[p] or nights[p].hum~=hum then nights[p]={hum=hum} end
 end
end
function A.visit(p,x,z)
 if workspace:GetAttribute("WildsFreeWorld") then return end
 local state=states[p]; if not state then return end
 local changed,new=Rules.visit(state,x..":"..z)
 if changed then send(p,new) end
end
function A.coop(players)
 local n=0; for p in pairs(players) do if states[p] and p.Parent and p.Character then n+=1 end end
 if n>=2 then for p in pairs(players) do if states[p] and p.Parent and p.Character then A.record(p,"coop") end end end
end
event.OnServerEvent:Connect(function(p,action,value)
 local state=states[p]; if not state then return end
 local now=os.clock(); if now-(lastRequest[p] or -10)<.15 then return end; lastRequest[p]=now
 if action=="sync" then send(p)
 elseif action=="pin" then Rules.pin(state,value); send(p)
 elseif action=="auto" and type(value)=="boolean" then state.auto=value; send(p) end
end)
return A
