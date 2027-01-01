return function(gui)
    local ids={"95631466031294","116571498518941","139350361484407"}
    local banks,templates={},{}
    for i,id in ipairs(ids) do
        local s=Instance.new("Sound",gui)
        s.SoundId="rbxassetid://"..id
        s.Volume=.058
        templates[i]=s banks[i]={}
    end
    task.spawn(function()
        pcall(function() game:GetService("ContentProvider"):PreloadAsync(templates) end)
        for _,s in ipairs(templates) do if not s.IsLoaded then warn("Voice unavailable",s.SoundId) end end
    end)
    local last=0
    local self={}
    function self:emit(who)
        local i=(last+math.random(1,2)-1)%3+1
        last=i
        local bank=banks[i]
        local s=table.remove(bank)
        if not s then
            s=templates[i]:Clone()
            s.Parent=gui
            s.Ended:Connect(function() bank[#bank+1]=s end)
        end
        local shift=who==1 and 0 or (i==2 and -36 or -24)
        s.PlaybackSpeed=2^((shift+(math.random()-.5)*1.35)/12)
        s.TimePosition=0
        s:Play()
    end
    return self
end
