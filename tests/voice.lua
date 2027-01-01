game={GetService=function() return {} end}
local active={}
local who
Instance={new=function()return {IsLoaded=true,Clone=function(template)
 local o={SoundId=template.SoundId,Ended={}}
 function o.Ended:Connect(fn) o.recycle=fn end
 function o:Play()
  assert(not active[self] and self.TimePosition==0)
  local pitch=who==1 and 1 or self.SoundId:find("116571498518941") and .125 or .25
  assert(math.abs(self.PlaybackSpeed/pitch-1)<.05)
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
