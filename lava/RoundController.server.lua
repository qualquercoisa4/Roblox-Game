local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local RunService=game:GetService("RunService")
local state=RS:WaitForChild("RoundState")
local voteEvent=RS:WaitForChild("VoteMap")
local lobby=workspace:WaitForChild("Lobby")
local maps=workspace:WaitForChild("Arenas")
local spawn=workspace:WaitForChild("LobbySpawn")
local names={"Skyline City","Pirate Cove","Volcano Lab"}
local ids={"City","Pirates","Lab"}
local phase="Waiting"
local votes={}
local active={}
local voteRate={}
local function status(p,t,detail)
 phase=p
 state:SetAttribute("Phase",p)
 state:SetAttribute("Seconds",t)
 state:SetAttribute("Detail",detail or "")
 lobby.StatusBoard.Sign.Text.Text=p.."  |  "..t.."s\n"..(detail or "")
end
local function counts()
 local c={0,0,0}
 for player,v in pairs(votes) do
  if player.Parent==Players then c[v]+=1 end
 end
 for i=1,3 do
  state:SetAttribute("Votes"..i,c[i])
  lobby.Voting["Vote"..i].Sign.Text.Text=names[i].."\n"..c[i].." VOTES"
 end
 return c
end
local function vote(p,i)
 if phase~="Voting" or type(i)~="number" or i%1~=0 or i<1 or i>3 then return end
 if votes[p]==i then return end
 local now=os.clock()
 if now-(voteRate[p] or -100)<0.35 then return end
 voteRate[p]=now
 votes[p]=i
 counts()
end
voteEvent.OnServerEvent:Connect(vote)
for i=1,3 do
 local index=i
 lobby.Voting["Vote"..i].Touched:Connect(function(hit)
  local character=hit:FindFirstAncestorOfClass("Model")
  local p=character and Players:GetPlayerFromCharacter(character)
  if p then vote(p,index) end
 end)
end
local function lobbyReturn(p)
 local c=p.Character
 if c and c:FindFirstChild("HumanoidRootPart") then
  c:PivotTo(spawn.CFrame+Vector3.new(0,4,0))
 end
end
local function setup(p)
 local stats=Instance.new("Folder")
 stats.Name="leaderstats"
 local wins=Instance.new("IntValue")
 wins.Name="Wins"
 wins.Parent=stats
 stats.Parent=p
 local function onCharacter(c)
  local hum=c:WaitForChild("Humanoid",10)
  if hum then
   hum.Died:Connect(function()
    active[p]=nil
   end)
  end
 end
 p.CharacterAdded:Connect(onCharacter)
 if p.Character then task.spawn(onCharacter,p.Character) end
end
Players.PlayerAdded:Connect(setup)
Players.PlayerRemoving:Connect(function(p)
 votes[p]=nil
 active[p]=nil
 voteRate[p]=nil
 if phase=="Voting" then counts() end
end)
for _,p in ipairs(Players:GetPlayers()) do setup(p) end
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
 for p in pairs(active) do
  local c=p.Character
  local hum=c and c:FindFirstChildOfClass("Humanoid")
  if p.Parent~=Players or not hum or hum.Health<=0 then active[p]=nil else n+=1 end
 end
 return n
end
local function round(index)
 local arena=maps[ids[index]]
 local lava=arena.Lava
 local initial=lava.Position
 local center=arena.Start.Position
 active={}
 local roster=Players:GetPlayers()
 for i,p in ipairs(roster) do
  local c=p.Character
  local h=c and c:FindFirstChildOfClass("Humanoid")
  if h and h.Health>0 and c:FindFirstChild("HumanoidRootPart") then
   active[p]=true
   local angle=i*2.4
   local radius=math.min(6,2+math.sqrt(i))
   local pos=center+Vector3.new(math.cos(angle)*radius,4,math.sin(angle)*radius)
   c:PivotTo(CFrame.lookAt(pos,pos+Vector3.new(0,0,-1)))
  end
 end
 for t=5,1,-1 do
  status("Get ready",t,names[index].." | CLIMB!")
  task.wait(1)
 end
 local duration=60
 local start=os.clock()
 local last=-1
 while aliveCount()>0 do
  local elapsed=os.clock()-start
  if elapsed>=duration then break end
  local remaining=math.ceil(duration-elapsed)
  if remaining~=last then
   last=remaining
   status("SURVIVE!",remaining,names[index].." | "..aliveCount().." alive")
  end
  local rise=elapsed*0.78
  lava.Position=initial+Vector3.new(0,rise,0)
  local top=lava.Position.Y+lava.Size.Y/2
  for p in pairs(active) do
   local c=p.Character
   local root=c and c:FindFirstChild("HumanoidRootPart")
   local hum=c and c:FindFirstChildOfClass("Humanoid")
   if root and hum and (root.Position.Y-2.5<=top or math.abs(root.Position.X-center.X)>65 or math.abs(root.Position.Z-center.Z)>65) then
    active[p]=nil
    hum.Health=0
   end
  end
  task.wait(0.1)
 end
 local winners={}
 for p in pairs(active) do
  local stats=p:FindFirstChild("leaderstats")
  local w=stats and stats:FindFirstChild("Wins")
  if w then w.Value+=1 end
  table.insert(winners,p.DisplayName)
 end
 local message=#winners>0 and (#winners.." survivor(s)!") or "Nobody survived!"
 active={}
 lava.Position=initial
 for _,p in ipairs(Players:GetPlayers()) do lobbyReturn(p) end
 countdown("Round over",5,message)
end
status("Waiting",0,"Waiting for players")
while true do
 if #Players:GetPlayers()==0 then
  status("Waiting",0,"Waiting for players")
  task.wait(1)
 else
  votes={}
  counts()
  if countdown("Intermission",20,"Next round starts soon") then
   if countdown("Voting",20,"Choose a map!") then
    local c=counts()
    local best=math.max(c[1],c[2],c[3])
    local tied={}
    for i=1,3 do if c[i]==best then table.insert(tied,i) end end
    round(tied[math.random(1,#tied)])
   end
  end
 end
end
