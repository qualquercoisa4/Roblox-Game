return function(gui)
    local ids={"95631466031294","116571498518941","139350361484407"}
    local pool,all={},{}
    for i,id in ipairs(ids) do
        pool[i]={}
        for n=1,4 do
            local s=Instance.new("Sound",gui)
            s.SoundId="rbxassetid://"..id s.Volume=.22
            pool[i][n]=s all[#all+1]=s
        end
    end
    local fallback=Instance.new("Sound",gui)
    fallback.SoundId="rbxasset://sounds/electronicpingshort.wav"
    fallback.Volume=.13
    task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync(all) end) end)
    local self={last=0,slot={0,0,0},active={}}
    function self:Stop()
        for s in pairs(self.active) do s:Stop() end
        fallback:Stop()
        self.active={}
    end
    function self:update(dt)
        for s,t in pairs(self.active) do
            t=t+dt
            if t>=.112 then s:Stop() self.active[s]=nil
            else self.active[s]=t s.Volume=.16*math.min(1,(.112-t)/.07) end
        end
    end
    function self:emit(who)
        local i=(self.last+math.random(1,2)-1)%3+1
        self.last=i self.slot[i]=self.slot[i]%4+1
        local s=pool[i][self.slot[i]]
        if not s.IsLoaded then
            fallback.PlaybackSpeed=(who==1 and 1.82 or 1.1)+math.random()*.09
            fallback.TimePosition=0 fallback:Play()
            return
        end
        local shift=who==1 and 0 or (i==2 and -36 or -24)
        s.PlaybackSpeed=2^((shift+(math.random()-.5)*1.35)/12)
        s.Volume=.16 s.TimePosition=who==1 and .045 or .066 s:Play()
        self.active[s]=0
    end
    return self
end
