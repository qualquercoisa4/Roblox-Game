-- Run the actual client visibility handlers against simulated attribute changes.
local source=require("@lune/fs").readFile("src/world/Survival.client.luau")
local ready=source:match("(local function ready%(%) .-\nend)\nlocal function toggle")
local handlers=source:match('(player:GetAttributeChangedSignal%("WildsTransition"%).-\nsyncReady%(%))')
local signals={}
local player={WildsSpawnReady=true}
function player:GetAttribute(k) return self[k] end
function player:GetAttributeChangedSignal(k)
 return {Connect=function(_,f) signals[k]=f end}
end
local function change(k,v)
 player[k]=v
 signals[k]()
end
local gui={}
local function noop() end
require("@lune/luau").load(ready.."\n"..handlers,{environment={
 player=player,workspace={GetAttribute=function() return true end},gui=gui,revision=1,
 remote={FireServer=noop},dismissDemolition=noop,setOpen=noop,ghost={},refresh=noop,
}})()
assert(gui.Enabled)
change("WildsTerminalOpen",true)
change("WildsTransition",true)
change("WildsTerminalOpen",false)
assert(not gui.Enabled)
change("WildsTransition",false)
assert(gui.Enabled,"HUD stayed hidden after free teleport")
for _,key in ipairs({"WildsMapOpen","WildsMenuOpen","WildsRecipeGuideOpen","WildsAchievementsOpen","WildsTerminalOpen"}) do
 change("WildsTransition",true)
 assert(not gui.Enabled)
 change(key,true)
 change("WildsTransition",false)
 assert(not gui.Enabled)
 change(key,false)
 assert(gui.Enabled)
end
change("WildsTransition",true)
change("WildsSpawnReady",false)
change("WildsTransition",false)
assert(not gui.Enabled)
change("WildsSpawnReady",true)
assert(gui.Enabled)
print("Teleport HUD restoration and menu guards passed")
return true
