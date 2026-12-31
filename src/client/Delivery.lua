-- The same clock drives glyphs, jaw movement, beeps and the breath cue.
local D={}
D.moods={
    calm={speed=31,lean=.01,gaze=.02,brow=.18,tension=.06,gesture=.18},
    cautious={speed=27,lean=-.05,gaze=.17,brow=.56,tension=.22,gesture=.1},
    anxious={speed=35,lean=-.115,gaze=-.24,brow=.94,tension=.52,gesture=.33},
    firm={speed=33,lean=-.16,gaze=0,brow=.05,tension=.86,gesture=.66},
    weary={speed=24,lean=-.09,gaze=.13,brow=.46,tension=.05,gesture=.04},
    startled={speed=36,lean=.14,gaze=-.08,brow=.95,tension=.15,gesture=.75}
}
local pauses={["."]=.40,[","]=.20,["?"]=.42,["!"]=.36,[":"]=.23,[";"]=.30,["…"]=.78,["—"]=.26}
function D.start(text,style)
    style=style or {}
    local mood=style.emotion or "calm"
    local interval=1/(style.speed or D.moods[mood].speed)
    local chars={}
    if utf8.graphemes then
        for a,b in utf8.graphemes(text) do chars[#chars+1]=text:sub(a,b) end
    else
        for _,cp in utf8.codes(text) do chars[#chars+1]=utf8.char(cp) end
    end
    local clock=style.sigh and .91 or 0
    local line={times={},count=#chars,voiced={},shown=0,time=0,sigh=style.sigh,mood=mood,style=style}
    local run=0
    for i,ch in ipairs(chars) do
        local prev,nxt=chars[i-1] or "",chars[i+1] or ""
        local wait=pauses[ch]
        if (ch==":" or ch=="." or ch==",") and prev:match("%d") and nxt:match("%d") then wait=nil end
        if ch=="." then
            run=run+1
            if nxt=="." then wait=.105 elseif run>1 then wait=.62 end
        else run=0 end
        line.times[i]=clock
        line.voiced[i]=not wait and not ch:match("[%s%p]") and ch~="“" and ch~="”"
        clock=clock+(wait or interval)
    end
    line.duration=clock
    return line
end
function D.advance(line,dt,skip)
    local last=line.time
    line.time=skip and line.duration or line.time+dt
    local beep=false
    while line.shown<line.count and line.times[line.shown+1]<=line.time do
        line.shown=line.shown+1
        if line.voiced[line.shown] then
            line.lastWord=line.times[line.shown]
            if not line.beat or line.lastWord-line.beat>=.084 then
                line.beat=line.lastWord beep=true
            end
        else line.lastWord=nil end
    end
    local done=line.time>=line.duration
    local voiced=not done and line.lastWord and line.time-line.lastWord<.085
    local breath=0
    if line.sigh and line.time<.91 then
        breath=math.sin(math.pi*(line.time/.91)^.78)^2
    end
    local mood=line.mood
    if line.style.turn and line.shown>=line.count*(line.style.at or .55) then mood=line.style.turn end
    return {done=done,beep=beep and voiced or false,mouth=voiced and 1 or 0,
        emotion=mood,breath=breath,exhale=line.sigh and not skip and last<.29 and line.time>=.29}
end
return D
