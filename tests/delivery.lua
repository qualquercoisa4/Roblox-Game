local D=dofile("src/client/Delivery.lua")
local function check(t,expected)
    local l=D.start(t)
    assert(math.abs(l.times[l.count]-l.times[l.count-1]-expected)<.0001,t)
end
check("a,b",.2) check("a.b",.4) check("a…b",.78) check("a......b",.62)
check("3:1",1/31)
local l=D.start("Ontem eu...... fiz algo.",{sigh=true,emotion="cautious",turn="anxious"})
local breaths=0
for i=1,500 do
    local a=D.advance(l,.01)
    if a.exhale then breaths=breaths+1 end
    if i<90 or (l.shown>=10 and l.shown<=15) then assert(not a.beep and a.mouth==0) end
    if a.done then assert(a.emotion=="anxious") break end
end
assert(breaths==1 and l.shown==l.count)
local n=0
for _,pt in ipairs({true,false}) do
    local rows=dofile("src/client/Lines.lua")(function(a,b) if pt then return a else return b end end)
    for _,r in ipairs(rows) do
        for _,k in ipairs({"answer","press"}) do
            local text=k=="answer" and r.a or r.p
            if text then
                local cue=r.acting[k]
                assert(cue and D.moods[cue.emotion] and (not cue.turn or D.moods[cue.turn]))
                for _,dt in ipairs({1/24,1/60,1/120}) do
                    local line=D.start(text,cue)
                    local elapsed=0
                    repeat
                        local state=D.advance(line,dt)
                        elapsed=elapsed+dt
                        assert(elapsed<15)
                    until state.done
                    assert(line.shown==utf8.len(text))
                end
                n=n+1
            end
        end
    end
end
print(n,"localized deliveries passed at 24, 60, 120 fps")
-- Both posture and face should ease smoothly after a punctuation break.
script={Parent={Delivery="Delivery"}}
require=function()return D end
math.clamp=function(x,a,b)return math.min(b,math.max(a,x))end
local express=dofile("src/client/Expression.lua")
for id=1,3 do
    local face={}
    local frame=express({Head={FindFirstChildWhichIsA=function()return face end}},id)
    local cue={emotion="firm",mouth=1,breath=0}
    local v=frame(0,0,cue,.016)
    assert(v.emphasis>0 and v.emphasis<v.mouth and face.JawDrop>0)
    for i=1,90 do frame(i/60,0,cue,1/60) end
    local before=v.tension
    local rest={emotion="weary",mouth=0,breath=1}
    v=frame(1.52,0,rest,.02)
    assert(v.tension<before and v.tension>before-.1 and v.emphasis>.7)
    for i=1,75 do frame(1.52+i/60,0,rest,1/60) end
    assert(face.LeftEyeClosed>.75 and v.emphasis<.01 and v.tension<.06)
end
print("Facial and gesture transitions OK")
local eyes={}
for id=1,3 do
    local face={}
    local pose=express({Head={FindFirstChildWhichIsA=function()return face end}},id)
    pose(0,0,nil,1)
    eyes[id]=face
end
assert(eyes[1].LeftInnerBrowRaiser>eyes[2].LeftInnerBrowRaiser+.5)
assert(eyes[2].RightBrowLowerer>eyes[2].LeftBrowLowerer+.6)
assert(eyes[3].RightEyeUpperLidRaiser>eyes[1].RightEyeUpperLidRaiser+.3)
print("Three different resting brow and eyelid poses OK")
for _,fps in ipairs({15,30,60,120}) do
 local line=D.start("É… um teste! 302.")
 local count=0
 repeat
    local a=D.advance(line,1/fps)
    count=count+a.voices
 until a.done
 assert(count==11,count)
 assert(D.advance(D.start("Ignorar"),1,true).voices==0)
end
print("Letter counts OK")
