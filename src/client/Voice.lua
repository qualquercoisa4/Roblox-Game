return function(gui)
    local audio=game:GetService("SoundService")
    local ids={"95631466031294","116571498518941","139350361484407"}
    local banks,templates,active={},{},{}
    for i,id in ipairs(ids) do
        local s=Instance.new("Sound",audio)
        s.SoundId="rbxassetid://"..id
        s.Volume=.18
        templates[i]=s banks[i]={}
    end
    task.spawn(function()
        pcall(function() game:GetService("ContentProvider"):PreloadAsync(templates) end)
        for _,s in ipairs(templates) do if not s.IsLoaded then warn("Voice unavailable",s.SoundId) end end
    end)
    local last,letter=0,0
    local self={}
    function self:beginLine() letter=0 end
    function self:emit(who,pitch,every)
        letter=letter+1
        if (letter-1)%(every or 1)~=0 then return end
        local i=(last+math.random(1,2)-1)%3+1
        for _=1,3 do
            if templates[i].IsLoaded then break end
            i=i%3+1
        end
        if not templates[i].IsLoaded then return end
        last=i
        local bank=banks[i]
        local s=table.remove(bank)
        if not s then
            s=templates[i]:Clone()
            s.Parent=audio
            s.Ended:Connect(function() active[s]=nil if gui.Parent then bank[#bank+1]=s else s:Destroy() end end)
        end
        local shift=pitch~=nil and pitch or (who==1 and 0 or (i==2 and -36 or -24))
        local varied=shift+(math.random()-.5)*1.35
        -- Young male voices never go below -12 semitones, including random variation.
        if pitch and pitch<0 and pitch>=-12 then varied=math.max(-12,varied) end
        s.PlaybackSpeed=2^(varied/12)
        s.TimePosition=0
        active[s]=true
        s:Play()
    end
    gui.Destroying:Connect(function()
        for s in pairs(active) do s:Destroy() end
        for _,t in ipairs(templates) do t:Destroy() end
        for _,bank in ipairs(banks) do
            for _,s in ipairs(bank) do s:Destroy() end
        end
    end)
    return self
end
