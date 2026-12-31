local Players=game:GetService("Players")
local Rep=game:GetService("ReplicatedStorage")
local Http=game:GetService("HttpService")
local E=require(Rep:WaitForChild("Economy"))
local db=game:GetService("DataStoreService"):GetDataStore("ZavolutionIncrementalV1")
Players.CharacterAutoLoads=false
local remote=Instance.new("RemoteEvent")
remote.Name="EvolutionAction"
local active={}
local function send(p,a,n)
    remote:FireClient(p,a.state,a.warning,n or 0,a.offline,a.pearl or 0)
    a.offline=0
end
local function save(a,release)
    if not a.ready or a.guest or a.closed then return end
    if release then a.leaving=true end
    while a.busy do task.wait(.1) end
    if a.closed or (a.leaving and not release) then return end
    a.busy=true
    local snapshot=table.clone(a.state)
    for attempt=1,3 do
        local ok,data=pcall(function()
            return db:UpdateAsync(a.key,function(old)
                if not old or old.owner~=a.token then return nil end
                return {owner=release and "" or a.token,stamp=os.time(),state=snapshot}
            end)
        end)
        if ok and data then a.warning=false break end
        a.warning=true
        if attempt<3 then task.wait(attempt) end
    end
    if release then a.closed=true end
    a.busy=false
end
local function join(p)
    if active[p] then return end
    local a={token=Http:GenerateGUID(false),key="u"..p.UserId,state=E.new(),last=-1,request=-1,offline=0}
    active[p]=a
    for attempt=1,4 do
        local ok,record=pcall(function()
            return db:UpdateAsync(a.key,function(old)
                local now=os.time()
                if old and old.owner~="" and old.owner~=a.token and now-old.stamp<100 then return nil end
                local data=old and old.state or E.new()
                local gain=old and E.offline(data,now-old.stamp) or 0
                return {owner=a.token,state=data,stamp=now,bonus=gain}
            end)
        end)
        if ok and record then
            a.state=record.state
            a.offline=record.bonus
            a.ready=true
            break
        end
        if attempt<4 then task.wait(1.5*attempt) end
    end
    if not a.ready then a.ready=true a.guest=true a.warning=true end
    if a.leaving or not p.Parent then save(a,true) active[p]=nil return end
    local tickCount=0
    local nextPearl=12
    while p.Parent and not a.leaving do
        task.wait(1)
        if a.leaving then break end
        tickCount=tickCount+1
        if a.started then
            nextPearl=nextPearl-1
            if nextPearl<=0 then
                a.pearl=7
                nextPearl=math.random(18,29)
            elseif a.pearl then
                a.pearl=math.max(0,a.pearl-1)
            end
            E.credit(a.state,E.rate(a.state))
            send(p,a)
        end
        if tickCount%40==0 and not a.busy then task.spawn(save,a,false) end
    end
end
remote.OnServerEvent:Connect(function(p,action,index,bulk)
    local a=active[p]
    if not a or not a.ready or a.leaving then return end
    local now=os.clock()
    if action=="tap" then
        if not a.started or now-a.last<.135 then return end
        a.last=now
        send(p,a,E.tap(a.state))
        return
    end
    if now-a.request<.07 then return end
    a.request=now
    if action=="sync" then a.started=true
    elseif not a.started then return
    elseif action=="pearl" and a.pearl and a.pearl>0 then
        a.pearl=0
        local n=E.power(a.state)*20+E.rate(a.state)*5
        E.credit(a.state,n)
        send(p,a,n)
        return
    elseif action=="buy" and (index==1 or index==2 or index==3) then
        E.buy(a.state,index,bulk==true)
    elseif action=="rebirth" then
        if E.rebirth(a.state) then a.pearl=0 task.spawn(save,a,false) end
    else return end
    send(p,a)
end)
remote.Parent=Rep
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(join,p) end
local function leave(p)
    local a=active[p]
    if not a then return end
    a.leaving=true
    if not a.ready then return end
    save(a,true)
    active[p]=nil
end
Players.PlayerRemoving:Connect(leave)
game:BindToClose(function()
    for p in pairs(active) do task.spawn(leave,p) end
    local endAt=os.clock()+25
    while next(active) and os.clock()<endAt do task.wait(.1) end
end)
