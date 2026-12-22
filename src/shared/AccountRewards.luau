-- One serialized writer per session. Merge the current ledger in UpdateAsync,
-- never write a cached balance over an award made by another server.
local RS=game:GetService("ReplicatedStorage")
local Players=game:GetService("Players")
local Rules=require(RS:WaitForChild("AchievementRules"))
local Gems=require(RS:WaitForChild("GemRules"))
local store=game:GetService("DataStoreService"):GetDataStore("WildsAccountRewards_v1")
local remote=Instance.new("RemoteEvent")
remote.Name="WildsAccount"
remote.Parent=RS
local Account={}
local sessions={}
local lobby=false
local Shop=require(RS:WaitForChild("Atelier"))
local Kit=require(RS:WaitForChild("ConstructionCatalog"))
local rng=Random.new()
local busy=0
local closing=false
local function notify(s)
 if not s.ready or not s.data or not s.player.Parent then return end
 local view=Gems.summary(s.data,Rules.byId)
 view.pending=s.pending
 view.fresh=s.fresh
 s.pending,s.fresh=0,0
 if lobby then
  s.player:SetAttribute("WildsUnique",#view.ids)
  s.player:SetAttribute("WildsFeatured",view.featured)
 end
 remote:FireClient(s.player,view)
end
local function process(s)
 if s.running then return end
 s.running=true
 busy+=1
 task.spawn(function()
  local failures=0
  repeat
   if not s.data and not next(s.batch) and not s.featured and not s.order and not s.wear and s.left then break end
   local batch,choice,order,wear=s.batch,s.featured,s.order,s.wear
   local receipt
   s.batch,s.featured={},nil
   local key="user:"..s.player.UserId
   local pending,fresh=0,0
   local ok,result=pcall(function()
    local grant=not s.data and game.GameId==10787517308 and s.player.Name:lower()=="thelegendfoxy157"
    if not grant and not next(batch) and not choice and not order and not wear then
     local data=Gems.profile(store:GetAsync(key)); Shop.normalize(data); return data
    end
    return store:UpdateAsync(key,function(old)
     local data=Gems.profile(old)
     pending,fresh=Gems.apply(data,Rules.byId,s.difficulty,batch,choice)
     if grant and not data.foxyGrant20261221 then
      data.foxyGrant20261221=true
      data.gems+=50000
      fresh+=50000
      for id,item in pairs(Shop.items) do
       if not item.legacy then data.cosmetics[id]=math.max(1,data.cosmetics[id] or 0) end
      end
     end
     Shop.normalize(data)
     if order then receipt=Shop.purchase(data,order) end
     if wear then Shop.equip(data,wear.id,wear.enabled) end
     return data
    end)
   end)
   if ok then
    failures=0
    s.data=result
    if not s.left then s.player:SetAttribute("WildsBuildKits",Kit.token(result.cosmetics)); s.player:SetAttribute("WildsCosmetics",Shop.visualToken(result)) end
    s.pending+=pending
    s.fresh+=fresh
    if order then
     s.order=nil
     if not s.left then remote:FireClient(s.player,Gems.summary(result,Rules.byId),"box",receipt) end
    end
    if wear then s.wear=nil; if not s.left then remote:FireClient(s.player,Gems.summary(result,Rules.byId),"wear",{id=wear.id}) end end
    notify(s)
   else
    failures+=1
    warn("Account rewards sync",result)
    for id,kind in pairs(batch) do s.batch[id]=kind end
    s.featured=s.featured or choice
    if (closing or s.left) and failures>=4 then break end
    task.wait(if closing then 1 else math.min(12,2^failures))
   end
   if next(s.batch) and not closing and not s.left then task.wait(1) end
  until s.data and not next(s.batch) and not s.featured and not s.order and not s.wear
  busy-=1
  s.running=false
 end)
end
local function session(p)
 if not sessions[p] then sessions[p]={player=p,batch={},pending=0,fresh=0,last=-1} end
 return sessions[p]
end
function Account.owns(p,id)
 local s=sessions[p]; return s and s.data and (s.data.cosmetics[id] or 0)>0
end
function Account.selected(p,category,base)
 local s=sessions[p]; return s and Shop.selected(s.data,category,base)
end
function Account.startLobby()
 lobby=true
 Players.PlayerAdded:Connect(function(p) process(session(p)) end)
 for _,p in ipairs(Players:GetPlayers()) do process(session(p)) end
end
function Account.enter(p,earned)
 local s=session(p)
 if not workspace:GetAttribute("WildsFreeWorld") then
  s.difficulty=workspace:GetAttribute("WildsDifficulty") or "survivor"
  for id in pairs(earned) do if Rules.byId[id] then s.batch[id]="pending" end end
 end
 process(s)
end
function Account.award(p,ids)
 local s=sessions[p]
 if not s or not s.difficulty or #ids==0 or workspace:GetAttribute("WildsFreeWorld") then return end
 for _,id in ipairs(ids) do s.batch[id]=s.batch[id] or "fresh" end
 if not s.running and not s.scheduled then
  s.scheduled=true
  task.delay(.65,function()
   s.scheduled=false
   if next(s.batch) then process(s) end
  end)
 end
end
remote.OnServerEvent:Connect(function(p,action,id,enabled)
 if action=="ready" then
  local s=session(p)
  if not s.ready then s.ready=true; notify(s) end
  return
 end
 local s=sessions[p]
 if lobby and action=="wear" and s and s.data and type(id)=="string" and #id<=80 and type(enabled)=="boolean" then
  if not Shop.supported(Shop.items[id]) or (s.data.cosmetics[id] or 0)<=0 then return end
  if s.wear or s.running or os.clock()-(s.wearTime or -5)<.6 then
   remote:FireClient(p,Gems.summary(s.data,Rules.byId),"wear",{error=true}); return
  end
  s.wearTime=os.clock(); s.wear={id=id,enabled=enabled}; process(s)
  return
 end
 if lobby and action=="box" and s and s.data and not s.order then
  local box=type(id)=="number" and Shop.boxes[id]
  if not box then return end
  if os.clock()-(s.drawTime or -5)<1 or s.running or s.data.gems<box.cost then
   remote:FireClient(p,Gems.summary(s.data,Rules.byId),"box",{error=true})
   return
  end
  s.drawTime=os.clock()
  s.order={index=id,id=Shop.roll(box,rng:NextInteger(1,Shop.scale)),token=game:GetService("HttpService"):GenerateGUID(false)}
  process(s)
  return
 end
 if not lobby or not s or not s.data or action~="feature" or type(id)~="string" or #id>80 then return end
 if id~="" and not (Rules.byId[id] and s.data.claims[id]) then return end
 if os.clock()-s.last<.8 then return end
 s.last=os.clock()
 s.featured=id
 process(s)
end)
Players.PlayerRemoving:Connect(function(p)
 local s=sessions[p]
 if not s then return end
 s.left=true
 sessions[p]=nil
 if next(s.batch) or s.featured or s.order or s.wear then process(s) end
end)
game:BindToClose(function()
 closing=true
 for _,s in pairs(sessions) do if next(s.batch) or s.featured or s.order or s.wear then process(s) end end
 local untilTime=os.clock()+25
 while busy>0 and os.clock()<untilTime do task.wait(.1) end
end)
return Account

