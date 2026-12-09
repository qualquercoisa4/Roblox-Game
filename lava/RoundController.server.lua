local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local DSS=game:GetService("DataStoreService")
local Http=game:GetService("HttpService")
local state=RS:WaitForChild("RoundState")
local voteEvent=RS:WaitForChild("VoteMap")
local reward=RS:WaitForChild("RewardEffect")
local maps=workspace:WaitForChild("Arenas")
local spawn=workspace:WaitForChild("LobbySpawn")
local names={"Skyline City","Pirate Cove","Volcano Lab"}
local ids={"City","Pirates","Lab"}
local store=DSS:GetDataStore("LavaProgress_v1")
local phase="Waiting"
local votes,active,voteRate,profiles={},{},{},{}
local REWARD=50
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
 if c and c:FindFirstChild("HumanoidRootPart") then
  c:PivotTo(spawn.CFrame+Vector3.new(0,4,0))
  c.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
  c.HumanoidRootPart.AssemblyAngularVelocity=Vector3.zero
 end
end
local function updateStats(p,profile)
 local stats=p:FindFirstChild("leaderstats")
 if not stats then return end
 stats.Coins.Value=profile.coins
 stats.Wins.Value=profile.wins
end
local function setup(p)
 if profiles[p] then return end
 local profile={coins=0,wins=0,loaded=false,ready=false,pending={},saving=false}
 profiles[p]=profile
 local stats=Instance.new("Folder")
 stats.Name="leaderstats"
 for _,name in ipairs({"Coins","Wins"}) do
  local value=Instance.new("IntValue")
  value.Name=name
  value.Parent=stats
 end
 stats.Parent=p
 p:SetAttribute("MapVote",0)
 local function onCharacter(c)
  local hum=c:WaitForChild("Humanoid",10)
  if hum then
   hum.Died:Connect(function() if active[p]==c then active[p]=nil end end)
  end
 end
 p.CharacterAdded:Connect(onCharacter)
 if p.Character then task.spawn(onCharacter,p.Character) end
 task.spawn(function()
  local ok,data=pcall(function() return store:GetAsync(tostring(p.UserId)) end)
  if ok then
   profile.loaded=true
   if type(data)=="table" then profile.coins+=tonumber(data.coins) or 0;profile.wins+=tonumber(data.wins) or 0 end
  else warn("Progress load failed; using session balance") end
  profile.ready=true
  if p.Parent==Players then updateStats(p,profile) end
 end)
end
local function flush(p,profile)
 if profile.saving or not profile.loaded or #profile.pending==0 then return end
 profile.saving=true
 local batch=table.clone(profile.pending)
 local ok,err=pcall(function()
  store:UpdateAsync(tostring(p.UserId),function(old)
   old=type(old)=="table" and old or {}
   local coins=tonumber(old.coins) or 0
   local wins=tonumber(old.wins) or 0
   local receipts=type(old.receipts)=="table" and old.receipts or {}
   local seen={}
   for _,id in ipairs(receipts) do seen[id]=true end
   for _,id in ipairs(batch) do
    if not seen[id] then
     coins+=REWARD;wins+=1;table.insert(receipts,id);seen[id]=true
    end
   end
   while #receipts>80 do table.remove(receipts,1) end
   return {coins=coins,wins=wins,receipts=receipts}
  end)
 end)
 if ok then for _=1,#batch do table.remove(profile.pending,1) end else warn("Progress save failed",err) end
 profile.saving=false
end
local function award(p)
 local profile=profiles[p]
 if not profile then return end
 profile.coins+=REWARD
 profile.wins+=1
 table.insert(profile.pending,Http:GenerateGUID(false))
 updateStats(p,profile)
 lobbyReturn(p)
 reward:FireClient(p,REWARD)
 task.spawn(flush,p,profile)
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(p)
 votes[p]=nil;active[p]=nil;voteRate[p]=nil
 if phase=="Voting" then counts() end
 local profile=profiles[p]
 if profile then
  task.spawn(function()
   for _=1,3 do
    if profile.saving then task.wait(1) else flush(p,profile) end
    if #profile.pending==0 then break end
   end
   profiles[p]=nil
  end)
 end
end)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
task.spawn(function()
 while true do
  task.wait(30)
  for p,profile in pairs(profiles) do task.spawn(flush,p,profile) end
 end
end)
game:BindToClose(function()
 for p,profile in pairs(profiles) do task.spawn(flush,p,profile) end
 local stop=os.clock()+8
 while os.clock()<stop do
  local pending=false
  for _,profile in pairs(profiles) do if profile.saving then pending=true end end
  if not pending then break end
  task.wait(.2)
 end
end)
local function countdown(p,n,detail)
 for t=n,1,-1 do
  status(p,t,detail)
  task.wait(1)
  if #Players:GetPlayers()==0 then return false end
 end
 return true
end
local function aliveCount()
 local n=0
 for p,c in pairs(active) do
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if p.Parent~=Players or p.Character~=c or not h or h.Health<=0 then active[p]=nil else n+=1 end
 end
 return n
end
local function round(index)
 local arena=maps[ids[index]]
 local lava=arena.Lava
 local finish=arena.Finish
 local dismount=arena:FindFirstChild("LadderDismount")
 local initial=lava.Position
 local initialSize=lava.Size
 local lavaBottom=initial.Y-initialSize.Y/2
 local center=arena.Start.Position
 local topFinish=finish.Position.Y+finish.Size.Y/2
 local winners=0
 active={}
 local roster=Players:GetPlayers()
 for i,p in ipairs(roster) do
  local c=p.Character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if h and h.Health>0 and c:FindFirstChild("HumanoidRootPart") then
   active[p]=c
   local angle=i*2.4
   local radius=math.min(6,2+math.sqrt(i))
   local pos=center+Vector3.new(math.cos(angle)*radius,4,math.sin(angle)*radius)
   c:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(0,0,-1)))
   c.HumanoidRootPart.AssemblyLinearVelocity=Vector3.zero
  end
 end
 for t=10,1,-1 do status("Get ready",t,names[index].." | Lava rises in "..t.."s");task.wait(1) end
 local duration=math.ceil((topFinish+1.5-(initial.Y+initialSize.Y/2))/0.95)
 local start=os.clock()
 local last=-1
 while aliveCount()>0 do
  local elapsed=math.min(duration,os.clock()-start)
  local fraction=elapsed/duration
  local lavaTop=initial.Y+initialSize.Y/2+(topFinish+1.5-initial.Y-initialSize.Y/2)*fraction
  lava.Size=Vector3.new(initialSize.X,lavaTop-lavaBottom,initialSize.Z)
  lava.Position=Vector3.new(initial.X,(lavaTop+lavaBottom)/2,initial.Z)
  local remaining=math.ceil(duration-elapsed)
  for p,c in pairs(active) do
   local root=c:FindFirstChild("HumanoidRootPart")
   local hum=c:FindFirstChildOfClass("Humanoid")
   if root and hum then
    local pos=root.Position
    if dismount then
     local trigger=dismount:FindFirstChild("Trigger")
     local landing=dismount:FindFirstChild("Landing")
     if trigger and landing and math.abs(pos.X-trigger.Position.X)<=3.8 and math.abs(pos.Z-trigger.Position.Z)<=3.8 and pos.Y>=trigger.Position.Y-1.5 and pos.Y<=trigger.Position.Y+7 and pos.Y-2.5>lavaTop then
      local destination=landing.Position+Vector3.new(0,3.6,0)
      c:PivotTo(CFrame.lookAt(destination,destination+Vector3.new(0,0,-1)))
      root.AssemblyLinearVelocity=Vector3.zero
      root.AssemblyAngularVelocity=Vector3.zero
      pos=destination
     end
    end
    local d=pos-finish.Position
    if math.abs(d.X)<=finish.Size.X/2+0.5 and math.abs(d.Z)<=finish.Size.Z/2+0.5 and pos.Y>=topFinish+1 and pos.Y<=topFinish+9 and pos.Y-2.5>lavaTop then
     active[p]=nil;winners+=1;award(p)
    elseif pos.Y-2.5<=lavaTop or math.abs(pos.X-initial.X)>lava.Size.X/2+2 or math.abs(pos.Z-initial.Z)>lava.Size.Z/2+2 or remaining<=0 then
     active[p]=nil;hum.Health=0
    end
   end
  end
  if remaining~=last then last=remaining;status("ESCAPE!",remaining,names[index].." | "..aliveCount().." climbing | "..winners.." escaped") end
  if remaining<=0 then break end
  task.wait(.1)
 end
 active={}
 lava.Size=initialSize
 lava.Position=initial
 for _,p in ipairs(Players:GetPlayers()) do lobbyReturn(p) end
 countdown("Round over",5,winners>0 and (winners.." escaped!") or "Nobody escaped!")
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
