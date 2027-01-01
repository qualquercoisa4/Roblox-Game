game={GetService=function() return {} end}
local active={}
local who,pitchOverride
Instance={new=function()return {IsLoaded=true,Clone=function(template)
 local o={SoundId=template.SoundId,Ended={}}
 function o.Ended:Connect(fn) o.recycle=fn end
 function o:Play()
  assert(not active[self] and self.TimePosition==0)
  if pitchOverride then
    if pitchOverride>=-12 then assert(self.PlaybackSpeed>=.5 and self.PlaybackSpeed<=.68)
    else assert(math.abs(self.PlaybackSpeed/2^(pitchOverride/12)-1)<.05) end
  else
  local pitch=who==1 and 1 or self.SoundId:find("116571498518941") and .125 or .25
  assert(math.abs(self.PlaybackSpeed/pitch-1)<.05) end
  active[self]=true
 end
 return o
end}end}
task={spawn=function()end}
local v=dofile("src/client/Voice.lua")({Parent=true,Destroying={Connect=function()end}})
for i=1,3 do
 who=i
 for j=1,200 do v:emit(i) end
 local count=0
 for o in pairs(active) do count=count+1 o.recycle() end
 assert(count==200) active={}
end
print("600 complete starts, no active sample reused")

pitchOverride=-12
for i=1,250 do v:emit(3,pitchOverride) end
print("Young male pitch limit verified in 250 starts")

local function drain()
    local n=0
    for o in pairs(active) do n=n+1 o.recycle() end
    active={}
    return n
end
assert(drain()==250)
pitchOverride=-24
v:beginLine()
for i=1,100 do v:emit(2,pitchOverride,2) end
assert(drain()==50)
v:beginLine()
v:emit(2,pitchOverride,2)
v:emit(2,pitchOverride,2)
v:emit(2,pitchOverride,2)
assert(drain()==2)
v:beginLine()
v:emit(2,pitchOverride,2)
assert(drain()==1)
print("Deep voice emits every second voiced grapheme, and resets per line")
