local Players=game:GetService("Players")
Players.CharacterAutoLoads=false
local modules=game:GetService("StarterPlayer").StarterPlayerScripts:WaitForChild("Zuspicious")
local career=require(modules.Career)
local investigation=require(modules.Investigation)
local function L(a) return a end
local cases={}
for _,c in ipairs(require(modules.Catalog)(L,require(modules.Case)(L),require(modules.Lines)(L))) do cases[c.id]=c end
local data=game:GetService("DataStoreService")
local store=data:GetDataStore("ZuspiciousCareer_v1")
local legacy=data:GetDataStore("ZuspiciousTraining_v1")
local sessions={}
local remote=Instance.new("RemoteEvent")
remote.Name="ZuspiciousProgress"
remote.Parent=game:GetService("ReplicatedStorage")
local function publish(p,s)
    p:SetAttribute("XP",s.xp)
    p:SetAttribute("Coins",s.coins)
    p:SetAttribute("RankLevel",career.level(s.xp))
    p:SetAttribute("ZuspiciousTutorialDone",s.done)
    for id,rank in pairs(s.best) do p:SetAttribute("Best_"..id,career.grades[rank]) end
end
local function save(p,s)
    if s.saving or not s.dirty then return end
    s.saving=true
    while s.dirty do
        local snapshot={xp=s.xp,coins=s.coins,done=s.done,best=table.clone(s.best)}
        s.dirty=false
        local ok=pcall(function()
            store:UpdateAsync(tostring(p.UserId),function(old)
                if old then
                    snapshot.xp=math.max(snapshot.xp,old.xp)
                    snapshot.coins=math.max(snapshot.coins,old.coins)
                    snapshot.done=snapshot.done or old.done
                    for id,v in pairs(old.best) do snapshot.best[id]=math.max(snapshot.best[id] or 0,v) end
                end
                return snapshot
            end)
        end)
        p:SetAttribute("SavePending",not ok or s.dirty)
        if not ok then s.dirty=true break end
    end
    s.saving=false
end
local function load(p)
    if sessions[p] then return end
    local s={xp=0,coins=0,best={},done=false,queue={}}
    sessions[p]=s
    task.spawn(function()
        local ok,v
        repeat
            ok,v=pcall(function()
                local key=tostring(p.UserId)
                return store:GetAsync(key) or {xp=0,coins=0,best={},done=legacy:GetAsync(key)==true}
            end)
            if not ok then
                p:SetAttribute("SavePending",true)
                task.wait(6)
            end
        until ok or sessions[p]~=s
        if sessions[p]~=s then return end
        s.xp,s.coins,s.best,s.done=v.xp,v.coins,v.best,v.done
        publish(p,s)
        s.ready=true p:SetAttribute("CareerReady",true) p:SetAttribute("SavePending",false)
        for _,event in ipairs(s.queue) do s.apply(p,s,event[1],event[2],event[3],event[4]) end
        s.queue={}
    end)
end
-- Rebuild progress from individual actions. Clients never supply scores, time or currency.
local function apply(p,s,event,a,b,received)
    if event=="start" then
        local c=cases[a]
        if not c or (not c.tutorial and not s.done) or c.level>career.level(s.xp) then return end
        local rows={}
        for _,r in ipairs(c.rows) do rows[r.id]=r end
        s.run={db=investigation(L,c.rows,c.docs,c),rows=rows,c=c,time=received or os.clock(),miss=0,wrong=0}
        return
    end
    local run=s.run
    if not run then return end
    local db,c=run.db,run.c
    if event=="read" then
        if (a==1 or a==2) and (b==1 or b==2) then db:read(a,b) end
    elseif event=="notes" then db.consulted=true
    elseif event=="visit" and (a==1 or a==2 or a==3) and not db:nextPhoto() then
        run.who=a db.blocked[a]=nil db.strain[a]=0
    elseif event=="answer" and type(a)=="string" then
        local r=run.rows[a]
        if not r or run.who~=r.who or not db:ready(r) or db.blocked[r.who] then return end
        if b==nil then db:answer(r,false)
        elseif type(b)=="string" and r.proof and db.known[a] and not db.known[a.."+"] then
            if db:challenge(r,b) then db:answer(r,true,b) else run.miss=run.miss+1 end
        end
    elseif event=="close" and db:readyReport() then
        if not c.tutorial and a~=c.culprit then run.wrong=run.wrong+1 return end
        local elapsed=math.floor((received or os.clock())-run.time)
        if elapsed<20 or not db:closeCase(a) then return end
        s.run=nil
        local replay=s.best[c.id]~=nil
        local rank,xp,coins=career.score(c,elapsed,run.miss,run.wrong,replay)
        if c.tutorial then s.done=true xp=0 coins=0 end
        s.best[c.id]=math.max(s.best[c.id] or 0,rank)
        s.xp=s.xp+xp s.coins=s.coins+coins
        publish(p,s)
        remote:FireClient(p,c.id,career.grades[rank],xp,coins,elapsed,run.miss,run.wrong,replay)
        s.dirty=true task.spawn(save,p,s)
    end
end
remote.OnServerEvent:Connect(function(p,event,a,b)
    local s=sessions[p]
    if not s or type(event)~="string" then return end
    if s.ready then apply(p,s,event,a,b)
    elseif #s.queue<100 then s.apply=apply table.insert(s.queue,{event,a,b,os.clock()}) end
end)
Players.PlayerAdded:Connect(load)
for _,p in ipairs(Players:GetPlayers()) do load(p) end
local function flush(p)
    local s=sessions[p]
    if not s then return end
    for _=1,3 do
        while s.saving do task.wait(.1) end
        if not s.dirty then break end
        save(p,s)
    end
    sessions[p]=nil
end
Players.PlayerRemoving:Connect(flush)
game:BindToClose(function()
    for p in pairs(sessions) do task.spawn(flush,p) end
    while next(sessions) do task.wait(.1) end
end)
task.spawn(function() while task.wait(20) do for p,s in pairs(sessions) do if s.dirty then task.spawn(save,p,s) end end end end)
