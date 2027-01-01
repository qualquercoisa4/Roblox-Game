-- All hit targets share the same viewport coordinate system as the scene.
return function(w,h)
    local wide=w/h>=1.45 and h<570
    local pad=math.max(6,math.min(18,w*.025,h*.023))
    local gap=math.max(4,math.min(10,h*.012))
    local controls=math.min(48,math.max(32,h*.061))
    local toast=math.min(29,math.max(19,h*.035))
    local bottom=h-toast-gap-4
    local bar=bottom-controls
    local area=math.min(w-2*pad,920)
    local left=(w-area)/2
    local out={wide=wide}
    local function row(name,x,y,width,height)
        out[name]={x,y,width,height}
    end
    local function pair(name1,name2,x,y,width,height)
        local k=(width-gap)/2
        row(name1,x,y,k,height) row(name2,x+k+gap,y,k,height)
    end
    pair("go","deskNotes",left,bar,area,controls)
    pair("back","confirm",left,bar,area,controls)
    row("toast",left,bottom+gap,area,toast)
    local nameWidth=(area-gap*2)/3
    for i,k in ipairs({"waitBack","waitNotes","waitConfirm"}) do
        row(k,left+(i-1)*(nameWidth+gap),bar,nameWidth,controls)
    end
    for i=1,3 do row("tag"..i,left+(i-1)*(nameWidth+gap),bar-gap-controls,nameWidth,controls) end
    local x=wide and w*.443 or left
    local width=wide and w-pad-x or area
    local col=(width-gap*2)/3
    for n,k in ipairs({"returnBtn","page","notes"}) do row(k,x+(n-1)*(col+gap),bar,col,controls) end
    local start=wide and math.max(44,h*.116) or math.max(h*.511,bar-270)
    local available=bar-start-3*gap
    local q=math.min(68,available*.288)
    local answer=available-2*q
    row("speech",x,start,width,answer)
    pair("q1","q2",x,bar-2*gap-2*q,width,q)
    pair("q3","q4",x,bar-gap-q,width,q)
    row("empty",x,bar-2*gap-2*q,width,q*2+gap)
    local top=56
    local bw=wide and x-2*pad or math.min(w-2*pad,590)
    -- On tablets and desktop, leave the centre of the shot free even when reading.
    local sideRoom=.5*w-math.max(110,h*.17)-2*pad
    local side=not wide and sideRoom>=265
    if side then bw=math.min(bw,sideRoom) end
    local bh=math.min(605,start-top-gap)
    if wide then bh=bottom-top end
    row("book",(wide or side) and pad or (w-bw)/2,top,bw,bh)
    local tall=math.min(565,bar-controls-2*gap-top)
    local paperWidth=math.min(w-2*pad,590)
    row("read",w-pad-paperWidth,top,paperWidth,tall)
    return out
end
