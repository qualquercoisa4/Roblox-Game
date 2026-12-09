local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local DSS=game:GetService("DataStoreService")
local Http=game:GetService("HttpService")
local Hazards=require(RS:WaitForChild("MovingHazards"))
local state=RS:WaitForChild("RoundState")
local voteEvent=RS:WaitForChild("VoteMap")
local reward=RS:WaitForChild("RewardEffect")
local maps=workspace:WaitForChild("Arenas")
local spawn=workspace:WaitForChild("LobbySpawn")
local names={"Skyline City","Pirate Cove","Volcano Lab"}
local ids={"City","Pirates","Lab"}
local store=DSS:GetDataStore("LavaProgress_v1")
local rankStores={Wins=DSS:GetOrderedDataStore("LavaWins_v1"),Height=DSS:GetOrderedDataStore("LavaHeight_v1"),Time=DSS:GetOrderedDataStore("LavaTime60_v1")}
local ROUND=60
local PREP=10
local REWARD=50
local MIN_SPEED=1.7
local MAX_SPEED=5.4
local phase="Waiting"
local votes,active,voteRate,profiles={},{},{},{}
local function status(p,t,detail)
 phase=p
 state:SetAttribute("Phase",p)
 state:SetAttribute("Seconds",t)
 state:SetAttribute("Detail",detail or "")
end
local function counts()
 local c={0,0,0}
 for player,v in pairs(votes) do if player.Parent==Players then c[v]+=1 end end
 for i=1,3 do state:SetAttribute("Votes"..i,c[i]) end
 return c
end
voteEvent.OnServerEvent:Connect(function(p,i)
 if phase~="Voting" or type(i)~="number" or i%1~=0 or i<1 or i>3 then return end
 if votes[p]==i then return end
 local now=os.clock()
 if now-(voteRate[p] or -100)<.3 then return end
 voteRate[p]=now
 votes[p]=i
 p:SetAttribute("MapVote",i)
 counts()
end)
local function lobbyReturn(p)
 local c=p.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 local h=c and c:FindFirstChildOfClass("Humanoid")
 if root and h and h.Health>0 then
  c:PivotTo(spawn.CFrame+Vector3.new(0,4,0))
  root.AssemblyLinearVelocity=Vector3.zero
  root.AssemblyAngularVelocity=Vector3.zero
 end
end
local function updateStats(p,profile)
 local stats=p:FindFirstChild("leaderstats")
 if not stats then return end
 stats.Coins.Value=profile.coins
 stats.Wins.Value=profile.wins
 p:SetAttribute("BestHeight",profile.height)
 p:SetAttribute("BestSurvival",profile.time)
end
local function number(v) return math.max(0,math.floor(tonumber(v) or 0)) end
local function load(p,profile)
 if profile.loaded or profile.loading then return end
 profile.loading=true
 local ok,data=pcall(function() return store:GetAsync(tostring(p.UserId)) end)
 if ok then
  profile.loaded=true
  if type(data)=="table" then
   profile.coins+=number(data.coins);profile.wins+=number(data.wins)
   profile.height=math.max(profile.height,number(data.height))
   profile.time=math.max(profile.time,number(data.time60))
  end
  profile.indexDirty=true
  if p.Parent==Players then updateStats(p,profile) end
 else warn("Progress load failed; retry scheduled") end
 profile.loading=false
end
local function flush(p,profile)
 if profile.saving or profile.loading then return end
 if not profile.loaded then load(p,profile) end
 if not profile.loaded then return end
 profile.saving=true
 local batch=table.clone(profile.pending)
 local height,time=profile.height,profile.time
 local saved=nil
 if #batch>0 or height>profile.savedHeight or time>profile.savedTime then
  local ok,result=pcall(function()
   return store:UpdateAsync(tostring(p.UserId),function(old)
    old=type(old)=="table" and old or {}
    local coins,wins=number(old.coins),number(old.wins)
    local receipts=type(old.receipts)=="table" and old.receipts or {}
    local seen={}
    for _,id in ipairs(receipts) do seen[id]=true end
    for _,id in ipairs(batch) do
     if not seen[id] then coins+=REWARD;wins+=1;table.insert(receipts,id);seen[id]=true end
    end
    while #receipts>80 do table.remove(receipts,1) end
    return {coins=coins,wins=wins,height=math.max(number(old.height),height),time=number(old.time),time60=math.max(number(old.time60),time),receipts=receipts}
   end)
  end)
  if ok and type(result)=="table" then
   saved=result
   for _=1,#batch do table.remove(profile.pending,1) end
   profile.savedHeight=number(saved.height);profile.savedTime=number(saved.time60)
   profile.height=math.max(profile.height,profile.savedHeight);profile.time=math.max(profile.time,profile.savedTime)
   profile.coins=number(saved.coins)+#profile.pending*REWARD;profile.wins=number(saved.wins)+#profile.pending
   profile.indexDirty=true
   if p.Parent==Players then updateStats(p,profile) end
  else warn("Progress save failed",result);profile.saving=false;return end
 end
 if profile.indexDirty then
  local values={Wins=profile.wins-#profile.pending,Height=profile.savedHeight,Time=profile.savedTime}
  local allOK=true
  for kind,value in pairs(values) do
   if value>0 and value>(profile.indexed[kind] or 0) then
    local ok=pcall(function()
     rankStores[kind]:UpdateAsync(tostring(p.UserId),function(old) return math.max(number(old),value) end)
    end)
    if ok then profile.indexed[kind]=value else allOK=false end
   end
  end
  profile.indexDirty=not allOK
 end
 profile.saving=false
end
local function record(p,entry)
 local profile=profiles[p]
 if not profile or not entry then return end
 profile.height=math.max(profile.height,entry.peak or 0)
 profile.time=math.max(profile.time,entry.seconds or 0)
 updateStats(p,profile)
end
local function removeActive(p)
 local entry=active[p]
 if not entry then return end
 active[p]=nil
 record(p,entry)
 local profile=profiles[p]
 if profile then task.spawn(flush,p,profile) end
end
local function setup(p)
 if profiles[p] then return end
 local profile={coins=0,wins=0,height=0,time=0,loaded=false,loading=false,pending={},saving=false,savedHeight=0,savedTime=0,indexDirty=false,indexed={}}
 profiles[p]=profile
 local stats=Instance.new("Folder")
 stats.Name="leaderstats"
 for _,name in ipairs({"Coins","Wins"}) do
  local value=Instance.new("IntValue");value.Name=name;value.Parent=stats
 end
 stats.Parent=p
 p:SetAttribute("MapVote",0)
 p:SetAttribute("BestHeight",0)
 p:SetAttribute("BestSurvival",0)
 local function onCharacter(c)
  local hum=c:WaitForChild("Humanoid",10)
  if hum then
   hum.Died:Connect(function()
    if active[p] and active[p].character==c then removeActive(p) end
   end)
  end
 end
 p.CharacterAdded:Connect(onCharacter)
 if p.Character then task.spawn(onCharacter,p.Character) end
 task.spawn(function()
  load(p,profile)
  if profile.loaded then flush(p,profile) end
 end)
end
local function award(p,entry)
 local profile=profiles[p]
 if not profile then return end
 record(p,entry)
 profile.coins+=REWARD;profile.wins+=1
 table.insert(profile.pending,Http:GenerateGUID(false))
 updateStats(p,profile)
 lobbyReturn(p)
 reward:FireClient(p,REWARD)
 task.spawn(flush,p,profile)
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(p)
 votes[p]=nil;voteRate[p]=nil
 removeActive(p)
 if phase=="Voting" then counts() end
 local profile=profiles[p]
 if profile then
  task.spawn(function()
   for _=1,5 do
    if profile.saving or profile.loading then task.wait(1) else flush(p,profile) end
    if #profile.pending==0 and profile.height<=profile.savedHeight and profile.time<=profile.savedTime and not profile.indexDirty then break end
    task.wait(.5)
   end
   profiles[p]=nil
  end)
 end
end)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
task.spawn(function()
 while true do
  task.wait(45)
  for p,profile in pairs(profiles) do task.spawn(flush,p,profile) end
 end
end)
game:BindToClose(function()
 for p,profile in pairs(profiles) do task.spawn(flush,p,profile) end
 local stop=os.clock()+20
 repeat
  local busy=false
  for p,profile in pairs(profiles) do
   if profile.saving or profile.loading then busy=true
   elseif #profile.pending>0 or profile.height>profile.savedHeight or profile.time>profile.savedTime or profile.indexDirty then busy=true;task.spawn(flush,p,profile) end
  end
  if not busy then break end
  task.wait(1)
 until os.clock()>=stop
end)
-- Global top ten; keep the last valid page if the datastore is temporarily unavailable.
local boards=workspace:WaitForChild("Lobby"):WaitForChild("Leaderboards")
local nameCache={}
local function username(key)
 local uid=tonumber(key)
 if not uid then return "Unknown" end
 if nameCache[uid] then return nameCache[uid] end
 local ok,n=pcall(function() return Players:GetNameFromUserIdAsync(uid) end)
 if ok then nameCache[uid]=n;return n end
 return "Player "..key
end
local function formatted(kind,value)
 if kind=="Height" then return tostring(value).." studs" end
 if kind=="Time" then return string.format("%d:%02d",math.floor(value/60),value%60) end
 return tostring(value)
end
local function refreshBoard(kind)
 local board=boards:FindFirstChild(kind)
 if not board then return end
 local gui=board:FindFirstChild("RankGui")
 if not gui then return end
 local ok,pages=pcall(function() return rankStores[kind]:GetSortedAsync(false,10,1) end)
 if not ok then gui.Status.Text="Global ranking temporarily unavailable";return end
 local page=pages:GetCurrentPage()
 for i=1,10 do
  local row=gui:FindFirstChild("Row"..i)
  local item=page[i]
  if item then row.Text=string.format("%02d   %s   |   %s",i,username(item.key),formatted(kind,item.value))
  else row.Text=string.format("%02d   —",i) end
 end
 gui.Status.Text="GLOBAL TOP 10  |  Updated every 60s"
end
task.spawn(function()
 while true do
  for _,kind in ipairs({"Wins","Height","Time"}) do
   local ok,err=pcall(refreshBoard,kind)
   if not ok then warn("Rank board",kind,err) end
  end
  task.wait(60)
 end
end)
local function countdown(p,n,detail)
 for t=n,1,-1 do status(p,t,detail);task.wait(1);if #Players:GetPlayers()==0 then return false end end
 return true
end
local function aliveCount()
 local n=0
 for p,entry in pairs(active) do
  local c=entry.character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if p.Parent~=Players or p.Character~=c or not h or h.Health<=0 then removeActive(p) else n+=1 end
 end
 return n
end
local function round(index)
 local arena=maps[ids[index]]
 local lava=arena.Lava
 local initial=lava.Position
 local initialSize=lava.Size
 local bottom=initial.Y-initialSize.Y/2
 local center=arena.Start.Position
 local baseY=arena.Ground.Position.Y+arena.Ground.Size.Y/2
 local maxHeight=arena:FindFirstChild("Finish").Position.Y+10
 local hazardContext=Hazards.new(arena)
 local exits={}
 for _,folder in ipairs(arena:GetChildren()) do
  if string.sub(folder.Name,1,14)=="LadderDismount" then
   local t=folder:FindFirstChild("Trigger");local l=folder:FindFirstChild("Landing")
   if t and l then table.insert(exits,{trigger=t,landing=l}) end
  end
 end
 active={}
 for i,p in ipairs(Players:GetPlayers()) do
  local c=p.Character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  local root=c and c:FindFirstChild("HumanoidRootPart")
  if h and h.Health>0 and root then
   active[p]={character=c,peak=0,seconds=0}
   local angle=i*2.4;local radius=math.min(7,2+math.sqrt(i))
   local pos=center+Vector3.new(math.cos(angle)*radius,4,math.sin(angle)*radius)
   c:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(0,0,-1)));root.AssemblyLinearVelocity=Vector3.zero
  end
 end
 local epoch=workspace:GetServerTimeNow()
 state:SetAttribute("HazardMap",ids[index])
 state:SetAttribute("HazardEpoch",epoch)
 for t=PREP,1,-1 do
  if aliveCount()==0 then break end
  status("Get ready",t,names[index].." | Find high ground!")
  task.wait(1)
 end
 local start=os.clock()
 local last=-1
 local winners=0
 while aliveCount()>0 do
  local elapsed=math.min(ROUND,os.clock()-start)
  local speed=MIN_SPEED+(MAX_SPEED-MIN_SPEED)*elapsed/ROUND
  local lavaTop=initial.Y+initialSize.Y/2+MIN_SPEED*elapsed+(MAX_SPEED-MIN_SPEED)*elapsed*elapsed/(2*ROUND)
  lava.Size=Vector3.new(initialSize.X,lavaTop-bottom,initialSize.Z)
  lava.Position=Vector3.new(initial.X,(lavaTop+bottom)/2,initial.Z)
  local remaining=math.ceil(ROUND-elapsed)
  Hazards.step(hazardContext,workspace:GetServerTimeNow()-epoch,active)
  for p,entry in pairs(active) do
   local c=entry.character
   local root=c:FindFirstChild("HumanoidRootPart")
   local hum=c:FindFirstChildOfClass("Humanoid")
   if root and hum then
    local pos=root.Position
    for _,exit in ipairs(exits) do
     local t,l=exit.trigger,exit.landing
     if math.abs(pos.X-t.Position.X)<=3.8 and math.abs(pos.Z-t.Position.Z)<=3.8 and pos.Y>=t.Position.Y-1.5 and pos.Y<=t.Position.Y+7 and pos.Y-2.5>lavaTop then
      local dest=l.Position+Vector3.new(0,3.6,0)
      c:PivotTo(CFrame.lookAt(dest,dest+Vector3.new(0,0,-1)))
      root.AssemblyLinearVelocity=Vector3.zero;root.AssemblyAngularVelocity=Vector3.zero
      pos=dest;break
     end
    end
    entry.seconds=math.floor(elapsed)
    local outside=math.abs(pos.X-initial.X)>initialSize.X/2+2 or math.abs(pos.Z-initial.Z)>initialSize.Z/2+2
    if not outside and pos.Y<=maxHeight+12 and hum.FloorMaterial~=Enum.Material.Air or (not outside and pos.Y<=maxHeight+12 and hum:GetState()==Enum.HumanoidStateType.Climbing) then
     entry.peak=math.max(entry.peak,math.floor(math.max(0,pos.Y-2.5-baseY)))
    end
    if pos.Y-2.5<=lavaTop or outside or pos.Y>maxHeight+12 then
     removeActive(p);hum.Health=0
    elseif elapsed>=ROUND then
     active[p]=nil;winners+=1;award(p,entry)
    end
   end
  end
  if remaining~=last then
   last=remaining
   status("SURVIVE!",remaining,string.format("%s | %d alive | Lava %.1f/s",names[index],aliveCount(),speed))
  end
  if elapsed>=ROUND then break end
  task.wait(.05)
 end
 for p in pairs(active) do removeActive(p) end
 Hazards.reset(hazardContext)
 state:SetAttribute("HazardMap","")
 lava.Size=initialSize;lava.Position=initial
 for _,p in ipairs(Players:GetPlayers()) do lobbyReturn(p) end
 countdown("Round over",5,winners>0 and (winners.." survived!") or "Nobody survived!")
end
status("Waiting",0,"Waiting for players")
while true do
 if #Players:GetPlayers()==0 then status("Waiting",0,"Waiting for players");task.wait(1)
 else
  votes={}
  for _,p in ipairs(Players:GetPlayers()) do p:SetAttribute("MapVote",0) end
  counts()
  if countdown("Intermission",20,"Next round starts soon") and countdown("Voting",20,"Choose a map!") then
   local c=counts()
   local best=math.max(c[1],c[2],c[3])
   local tied={}
   for i=1,3 do if c[i]==best then table.insert(tied,i) end end
   round(tied[math.random(1,#tied)])
  end
 end
end
