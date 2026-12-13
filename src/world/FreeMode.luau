-- Server-controlled flight; physics collisions remain enabled, no arbitrary CFrame movement.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Rules=require(RS:WaitForChild("CommandRules"))
local Items=require(RS:WaitForChild("Items"))
local RuinRules=require(RS:WaitForChild("RuinRules"))
local Ruins=require(script.Parent:WaitForChild("SnowRuins"))
local event=Instance.new("RemoteEvent"); event.Name="FreeModeEvent"; event.Parent=RS
local M={}
local ctx,flights,rate=nil,{},{}
local running=false
local function free(p) return Rules.canModify(workspace:GetAttribute("WildsFreeWorld"),p:GetAttribute("WildsGameMode")) end
local function stop(p)
 local f=flights[p]; flights[p]=nil; p:SetAttribute("WildsFlying",false)
 if not f then return end
 f.velocity:Destroy(); f.orientation:Destroy(); f.attach:Destroy()
 if f.root.Parent then
  f.root.AssemblyLinearVelocity=Vector3.zero
  pcall(function() f.root:SetNetworkOwnershipAuto() end)
 end
 if f.hum.Parent then f.hum.PlatformStand=false; f.hum:ChangeState(Enum.HumanoidStateType.Freefall) end
end
local function toggle(p)
 if flights[p] then stop(p); return "Flight disabled." end
 if not free(p) then return "Flight requires Free mode." end
 local c=p.Character; local root=c and c:FindFirstChild("HumanoidRootPart"); local h=c and c:FindFirstChildOfClass("Humanoid")
 if not root or not h or h.Health<=0 or root.Anchored then return "Personagem indisponível." end
 local a=Instance.new("Attachment"); a.Parent=root
 local v=Instance.new("LinearVelocity"); v.Attachment0=a; v.RelativeTo=Enum.ActuatorRelativeTo.World; v.MaxForce=math.max(1,root.AssemblyMass)*workspace.Gravity*7; v.VectorVelocity=Vector3.zero; v.Parent=root
 pcall(function() root:SetNetworkOwner(nil) end)
 local orientation=Instance.new("AlignOrientation"); orientation.Attachment0=a; orientation.Mode=Enum.OrientationAlignmentMode.OneAttachment; orientation.Responsiveness=12; orientation.MaxTorque=math.max(1,root.AssemblyMass)*5000
 local look=root.CFrame.LookVector; local horizontal=Vector3.new(look.X,0,look.Z)
 orientation.CFrame=CFrame.lookAt(Vector3.zero,if horizontal.Magnitude>.01 then horizontal.Unit else Vector3.new(0,0,-1)); orientation.Parent=root
 h.PlatformStand=true; flights[p]={root=root,hum=h,attach=a,velocity=v,orientation=orientation,dir=Vector3.zero,last=os.clock(),fast=false}
 p:SetAttribute("WildsFlying",true)
 return "Flight enabled: Space up, Ctrl down, Shift faster."
end
local help="/help · /pos · /seed · /players · /items [name/ID] · /clear\n/mode <me|@username|all> <free|f|0|creative|c|survival|s|1>\n/give [me|@username|all] ITEM [amount]\n/tp <me|@username|all> <me|@username>\n/tp [me|@username|all] X Y Z [surface|cave|deep]\n/spawn [me|@username|all] · /fly · /heal [me|@username|all]\n/reveal [me|@username|all] · /time day|night|0..23.99\n/locate ruins · /tp [me|@username|all] ruins\n/invert · /piece · /water\nOwner: administrative commands in Free worlds. Guests: personal commands only while in Free mode. Use exact Roblox usernames with @."
local function active()
 local result={}
 for _,who in ipairs(Players:GetPlayers()) do if ctx.ready(who) then table.insert(result,who) end end
 return result
end
local function targets(p,token) return Rules.targets(token or "me",p,active()) end
local function permitted(p,list)
 return #list>0 and Rules.canTarget(workspace:GetAttribute("WildsFreeWorld"),ctx.owner(p),p:GetAttribute("WildsGameMode"),#list==1 and list[1]==p)
end
local function applyMode(who,value)
 stop(who); who:SetAttribute("WildsGameMode",value)
 local char=who.Character; local h=char and char:FindFirstChildOfClass("Humanoid")
 if char then
  local shield=char:FindFirstChild("FreeProtection"); if shield then shield:Destroy() end
  if value=="free" then local ff=Instance.new("ForceField"); ff.Name="FreeProtection"; ff.Visible=false; ff.Parent=char; if h then h.Health=h.MaxHealth end end
 end
 ctx.setMode(who,value); ctx.dirty()
end
local function execute(p,raw)
 local cmd,args=Rules.parse(raw); if not cmd or cmd=="" then return "" end
 if cmd=="help" then return help end
 if cmd=="clear" then return "",true end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not root then return "Character unavailable." end
 local at=root.Position; local layer=p:GetAttribute("WildsLayer") or "surface"
 if cmd=="pos" then return string.format("X %.2f · Y %.2f · Z %.2f · %s",at.X,at.Y,at.Z,layer) end
 if cmd=="seed" then return string.format("Seed: %s · %s studs · %s",tostring(workspace:GetAttribute("WorldSeed")),tostring(workspace:GetAttribute("WorldWidthStuds")),tostring(p:GetAttribute("WildsGameMode"))) end
 if cmd=="players" then
  local list={}; for _,who in ipairs(active()) do table.insert(list,"@"..who.Name.." · "..tostring(who:GetAttribute("WildsGameMode"))) end
  table.sort(list); return table.concat(list,"\n")
 end
 if cmd=="items" then
  local q=Rules.plain(table.concat(args," ")); local rows={}
  for id,d in pairs(Items.Definitions) do
   local legacy=""; for n,k in pairs(Rules.Legacy) do if k==id then legacy=tostring(n).." · "; break end end
   if q=="" or Rules.plain(d.name):find(q,1,true) or id:find(q,1,true) or Rules.Legacy[tonumber(q) or -1]==id then table.insert(rows,legacy..id.." — "..d.name) end
  end
  table.sort(rows); return if #rows>0 then table.concat(rows,"\n") else "No matching items."
 end
 if cmd=="mode" then
  if not workspace:GetAttribute("WildsFreeWorld") or not ctx.owner(p) then return "Only the owner of a Free world can change player modes." end
  local selector,value=if #args==1 then "me" else args[1],Rules.mode(args[#args])
  if not value or #args>2 then return "Usage: /mode <me|@username|all> <free|f|0|survival|s|1>" end
  local list=targets(p,selector); if #list==0 then return "Player not found." end
  for _,who in ipairs(list) do
   applyMode(who,value)
   if who~=p then event:FireClient(who,"result","Your mode: "..value) end
  end
  return string.format("Mode set to %s for %d player(s). Achievements remain disabled.",value,#list)
 end
 if cmd=="locate" then
  if #args~=1 or not RuinRules.isTarget(Rules.plain(args[1])) then return "Usage: /locate ruins" end
  local site,distance=Ruins.nearest(at.X,at.Z)
  if not site then return "Nenhuma Ruína Nevada foi gerada neste mundo. Não há local registrado." end
  return string.format("Ruínas Nevadas (%d no mundo) · X %.1f · Y %.1f · Z %.1f · superfície · distância horizontal %.0f m",#Ruins.sites(),site.x,site.y,site.z,distance/4)
 end
 if cmd=="piece" or cmd=="water" then return "Construction World command: not implemented yet." end
 if cmd=="time" then
  if not workspace:GetAttribute("WildsFreeWorld") or not ctx.owner(p) then return "Only the Free world owner can change time." end
  local a=Rules.plain(args[1]); local hour=if a=="dia" or a=="day" then 8 elseif a=="noite" or a=="night" then 20 else Rules.number(a)
  if not hour or hour<0 or hour>=24 then return "Usage: /time day|night|0..23.99" end
  local elapsed=workspace:GetAttribute("WildsElapsed") or 0
  workspace:SetAttribute("WildsElapsed",math.floor(elapsed/600)*600+((hour-6)%24)/24*600); ctx.dirty()
  return string.format("Time: %.2f",hour)
 end
 if cmd=="fly" or cmd=="invert" then
  if not free(p) then return "Personal command requires Free mode." end
  if cmd=="fly" then return toggle(p) end
  event:FireClient(p,"invert"); return "Triangle preview inverted."
 end
 if cmd=="give" or cmd=="heal" or cmd=="reveal" or cmd=="spawn" or cmd=="tp" then
  local selector="me"
  if Rules.isSelector(args[1]) then selector=table.remove(args,1) end
  local list=targets(p,selector)
  if not permitted(p,list) then return "Player not found or permission denied." end
  local admin=ctx.owner(p)==true
  if cmd=="give" then
   local id=Rules.item(args[1],Items.Definitions); local n=if args[2] then Rules.number(args[2]) else 1
   if not id or not n or n%1~=0 or n<1 or n>999 or #args>2 then return "Usage: /give [me|@username|all] ITEM [1–999]. Use /items." end
   local rows={}
   for _,who in ipairs(list) do
    local added=ctx.give(who,id,n,admin)
    table.insert(rows,string.format("@%s: %s %d/%d",who.Name,id,added,n))
   end
   return table.concat(rows,"\n")
  end
  if cmd=="heal" or cmd=="reveal" then
   if #args~=0 then return "Usage: /"..cmd.." [me|@username|all]" end
   local count=0
   for _,who in ipairs(list) do
    if cmd=="heal" then local h=who.Character and who.Character:FindFirstChildOfClass("Humanoid"); if h and h.Health>0 then h.Health=h.MaxHealth; count+=1 end
    elseif ctx.reveal(who,admin) then count+=1 end
   end
   return string.format("%s: %d/%d player(s).",cmd,count,#list)
  end
  local destination,coordinates,ruinTarget
  if cmd=="spawn" then
   if #args~=0 then return "Usage: /spawn [me|@username|all]" end
  elseif #args==1 and RuinRules.isTarget(Rules.plain(args[1])) then
   ruinTarget=true
   if #Ruins.sites()==0 then return "Nenhuma Ruína Nevada foi gerada neste mundo. Não há destino registrado." end
  elseif #args==1 and Rules.isSelector(args[1]) then
   local dest=targets(p,args[1])
   if #dest~=1 then return "Select exactly one destination player." end
   destination=dest[1]
   local dr=destination.Character and destination.Character:FindFirstChild("HumanoidRootPart")
   if not dr then return "Destination unavailable." end
   coordinates={dr.Position.X,dr.Position.Y,dr.Position.Z,destination:GetAttribute("WildsLayer") or "surface"}
  elseif #args==3 or #args==4 then
   -- Relative coordinates are relative to each teleported player.
  else return "Usage: /tp [me|@username|all] <@username|me> or X Y Z [surface|cave|deep] or ruins" end
  local rows={}; local moved=0
  for _,who in ipairs(list) do
   if who==destination then continue end
   local wr=who.Character and who.Character:FindFirstChild("HumanoidRootPart")
   if not wr or not ctx.ready(who) then table.insert(rows,"@"..who.Name..": unavailable"); continue end
   local x,y,z,which
   if cmd=="spawn" then x,y,z,which=0,0,0,"surface"
   elseif ruinTarget then
    local site=Ruins.nearest(wr.Position.X,wr.Position.Z)
    x,y,z=RuinRules.arrival(site); which="surface"
   elseif coordinates then
    x,y,z,which=table.unpack(coordinates)
    -- Separate arrivals around the destination to avoid collision.
    local angle=moved*math.pi/2; x+=math.cos(angle)*6; z+=math.sin(angle)*6; moved+=1
   else
    x,y,z=Rules.coord(args[1],wr.Position.X),Rules.coord(args[2],wr.Position.Y),Rules.coord(args[3],wr.Position.Z)
    local requested=Rules.plain(args[4] or who:GetAttribute("WildsLayer") or "surface")
    which=if requested=="surface" or requested=="superficie" then "surface" elseif requested=="cave" or requested=="caverna" then "cave" elseif requested=="deep" or requested=="profundas" then "deep" else nil
   end
   if not x or not y or not z or not which then return "Invalid coordinates or layer." end
   stop(who)
   table.insert(rows,"@"..who.Name..": "..ctx.teleport(who,x,y,z,which,cmd=="spawn"))
  end
  return if #rows>0 then table.concat(rows,"\n") else "Already at destination."
 end
 return "Unknown command. Use /help."
end
function M.init(options) ctx=options end
function M.restore(p,saved) if saved and free(p) then toggle(p) end end
function M.stop(p) stop(p) end
event.OnServerEvent:Connect(function(p,action,a,b)
 if not ctx or not ctx.ready(p) then return end
 local now=os.clock(); local f=flights[p]
 if action=="flightInput" then
  if not f or not free(p) or typeof(a)~="Vector3" or a.X~=a.X or a.Y~=a.Y or a.Z~=a.Z or a.Magnitude>1.1 then return end
  f.dir=a; f.fast=b==true; f.last=now; return
 end
 if now-(rate[p] or -10)<.25 then return end; rate[p]=now
 if action=="restoreFree" then
  if not running and Rules.canRestoreFree(workspace:GetAttribute("WildsFreeWorld"),ctx.owner(p),p:GetAttribute("WildsGameMode")) then applyMode(p,"free") end
  return
 end
 if not free(p) then return end
 if action=="flight" then event:FireClient(p,"result",toggle(p))
 elseif action=="command" then
  if running then event:FireClient(p,"result","Another command is running."); return end
  running=true; local ok,result,clear=pcall(execute,p,a); running=false
  if p.Parent then event:FireClient(p,"result",if ok then result else "Command failed.",clear==true) end
 end
end)
Run.Heartbeat:Connect(function()
 for p,f in pairs(flights) do
  if not free(p) or not p.Parent or p.Character~=f.root.Parent or not f.root.Parent or f.hum.Health<=0 then stop(p)
  else
   local dir=if os.clock()-f.last>.4 or p:GetAttribute("WildsTransition") then Vector3.zero else f.dir
   local speed=if f.fast then 44 else 24
   local nextPos=f.root.Position+dir*speed*.45
   if not ctx.loaded(p,nextPos) then dir=Vector3.zero end
   local y=f.root.Position.Y
   local which=p:GetAttribute("WildsLayer")
   local top,bottom=if which=="deep" then -440 elseif which=="cave" then -190 else 172,if which=="deep" then -632 elseif which=="cave" then -305 else -16
   if (y>=top and dir.Y>0) or (y<=bottom and dir.Y<0) then dir=Vector3.new(dir.X,0,dir.Z) end
   local horizontal=Vector3.new(dir.X,0,dir.Z)
   if horizontal.Magnitude>.1 then f.orientation.CFrame=CFrame.lookAt(Vector3.zero,horizontal.Unit) end
   f.velocity.VectorVelocity=dir*speed
  end
 end
end)
function M.remove(p) stop(p); rate[p]=nil end
return M
