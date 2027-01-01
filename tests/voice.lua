local played=0
local who
Instance={new=function()return {IsLoaded=true,Stop=function()end,Play=function(o)
 local pitch=who==1 and 1 or o.SoundId:find("116571498518941") and .125 or .25
 assert(math.abs(o.PlaybackSpeed/pitch-1)<.05)
 assert(o.TimePosition>=.045)
 played=played+1
end}end}
task={spawn=function()end}
local v=dofile("src/client/Voice.lua")({})
for i=1,3 do
 who=i
 for j=1,200 do v:emit(i) v:update(.03) end
 v:Stop()
end
assert(played==600)
print("600 sampled playback rates OK")
