-- Server-controlled flight; physics collisions remain enabled, no arbitrary CFrame movement.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Rules=require(RS:WaitForChild("CommandRules"))
local Items=require(RS:WaitForChild("Items"))
local event=Instance.new("RemoteEvent"); event.Name="FreeModeEvent"; event.Parent=RS
local M={}
local ctx,flights,rate=nil,{},{}
local function free() return Rules.canModify(workspace:GetAttribute("WildsFreeWorld"),workspace:GetAttribute("WildsGameMode")) end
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
 if flights[p] then stop(p); return "Voo desligado." end
 if not free() then return "Voo disponível somente no Modo Livre." end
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
 return "Voo ligado: Espaço sobe, Ctrl desce, Shift acelera."
end
local help="/ajuda · /pos · /seed · /itens [nome/ID] · /limpar\n/reveal · /localizar casa|ruina|templo|selva|templo_selva|brilhante\n/tp X Y Z [superficie|caverna] · /tp ~10 ~ ~ · /spawn\n/modo livre|sobrevivencia · /voar · /dar ID [1–999]\n/hora dia|noite|0..23.99 · /curar · /inverter\n/peca mover|girar · /agua +x|-x|+z|-z METROS\nComandos de alteração: mundos Livre; horário e modo: proprietário."
local function execute(p,raw)
 local cmd,args=Rules.parse(raw); if not cmd or cmd=="" then return "" end
 if cmd=="ajuda" then return help end
 if cmd=="limpar" then return "",true end
 local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
 if not root then return "Personagem indisponível." end
 local at=root.Position; local layer=p:GetAttribute("WildsLayer") or "surface"
 if cmd=="pos" then return string.format("X %.2f · Y %.2f · Z %.2f · %s",at.X,at.Y,at.Z,layer) end
 if cmd=="seed" then return string.format("Seed: %s · %s studs · %s",tostring(workspace:GetAttribute("WorldSeed")),tostring(workspace:GetAttribute("WorldWidthStuds")),tostring(workspace:GetAttribute("WildsGameMode"))) end
 if cmd=="itens" then
  local q=Rules.plain(table.concat(args," ")); local rows={}
  for id,d in pairs(Items.Definitions) do
   local legacy=""; for n,k in pairs(Rules.Legacy) do if k==id then legacy=tostring(n).." · "; break end end
   if q=="" or Rules.plain(d.name):find(q,1,true) or id:find(q,1,true) or Rules.Legacy[tonumber(q) or -1]==id then table.insert(rows,legacy..id.." — "..d.name) end
  end
  table.sort(rows); return if #rows>0 then table.concat(rows,"\n") else "Nenhum item encontrado."
 end
 if cmd=="modo" then
  if not workspace:GetAttribute("WildsFreeWorld") or not ctx.owner(p) then return "A troca de modo exige um mundo criado como Livre e seu proprietário." end
  local m=Rules.plain(args[1]); if m~="livre" and m~="criativo" and m~="sobrevivencia" then return "Uso: /modo livre|sobrevivencia" end
  local value=if m=="sobrevivencia" then "survival" else "free"
  for _,who in ipairs(Players:GetPlayers()) do
   stop(who)
   local c=who.Character; local h=c and c:FindFirstChildOfClass("Humanoid")
   if c then
    local shield=c:FindFirstChild("FreeProtection"); if shield then shield:Destroy() end
    if value=="free" then local ff=Instance.new("ForceField"); ff.Name="FreeProtection"; ff.Visible=false; ff.Parent=c; if h then h.Health=h.MaxHealth end end
   end
  end
  workspace:SetAttribute("WildsGameMode",value); ctx.dirty()
  return "Modo alterado. Conquistas continuam desativadas neste mundo."
 end
 if cmd=="localizar" then return "Estrutura ou bioma ainda não implementado no Blank Wilds: "..tostring(args[1] or "") end
 if cmd=="peca" or cmd=="agua" then return "Comando exclusivo do Mundo de Construção, ainda não disponível no Blank Wilds." end
 if not free() then return "Comando de alteração disponível somente no Modo Livre." end
 if cmd=="voar" then return toggle(p) end
 if cmd=="curar" then local h=p.Character:FindFirstChildOfClass("Humanoid"); if h then h.Health=h.MaxHealth; return "Vida recuperada." end end
 if cmd=="reveal" then return if ctx.reveal(p) then "Revelando as duas camadas em lotes." else "Revelação já em andamento." end
 if cmd=="inverter" then event:FireClient(p,"invert"); return "Prévia triangular invertida." end
 if cmd=="dar" then
  local id=Rules.item(args[1],Items.Definitions); local n=if args[2] then Rules.number(args[2]) else 1
  if not id or not n or n%1~=0 or n<1 or n>999 then return "Uso: /dar ID [1–999]. Consulte /itens." end
  local added=ctx.give(p,id,n); return string.format("%s: %d de %d adicionados.",Items.Definitions[id].name,added,n)
 end
 if cmd=="hora" then
  if not ctx.owner(p) then return "Somente o proprietário pode mudar o horário." end
  local a=Rules.plain(args[1]); local hour=if a=="dia" or a=="day" then 8 elseif a=="noite" or a=="night" then 20 else Rules.number(a)
  if not hour or hour<0 or hour>=24 then return "Uso: /hora dia|noite|0..23.99" end
  local elapsed=workspace:GetAttribute("WildsElapsed") or 0
  workspace:SetAttribute("WildsElapsed",math.floor(elapsed/600)*600+((hour-6)%24)/24*600); ctx.dirty()
  return string.format("Horário: %.2f",hour)
 end
 if cmd=="tp" or cmd=="spawn" then
  local x,y,z,which
  if cmd=="spawn" then x,y,z,which=0,0,0,"surface"
  elseif #args==1 then return "Destino ainda não implementado: "..args[1]
  else
   if #args~=3 and #args~=4 then return "Uso: /tp X Y Z [superficie|caverna]" end
   x,y,z=Rules.coord(args[1],at.X),Rules.coord(args[2],at.Y),Rules.coord(args[3],at.Z)
   local requested=Rules.plain(args[4] or layer)
   which=if requested=="superficie" or requested=="surface" then "surface" elseif requested=="caverna" or requested=="cave" then "cave" else nil
   if not x or not y or not z or not which then return "Coordenadas ou camada inválidas." end
  end
  stop(p)
  return ctx.teleport(p,x,y,z,which,cmd=="spawn")
 end
 return "Comando desconhecido. Use /ajuda."
end
function M.init(options) ctx=options end
function M.restore(p,saved) if saved and free() then toggle(p) end end
function M.stop(p) stop(p) end
event.OnServerEvent:Connect(function(p,action,a,b)
 if not ctx or not ctx.ready(p) then return end
 local now=os.clock(); local f=flights[p]
 if action=="flightInput" then
  if not f or not free() or typeof(a)~="Vector3" or a.X~=a.X or a.Y~=a.Y or a.Z~=a.Z or a.Magnitude>1.1 then return end
  f.dir=a; f.fast=b==true; f.last=now; return
 end
 if now-(rate[p] or -10)<.25 then return end; rate[p]=now
 if action=="flight" then event:FireClient(p,"result",toggle(p))
 elseif action=="command" then
  local ok,result,clear=pcall(execute,p,a); event:FireClient(p,"result",if ok then result else "Não foi possível executar o comando.",clear==true)
 end
end)
Run.Heartbeat:Connect(function()
 for p,f in pairs(flights) do
  if not free() or not p.Parent or p.Character~=f.root.Parent or not f.root.Parent or f.hum.Health<=0 then stop(p)
  else
   local dir=if os.clock()-f.last>.4 or p:GetAttribute("WildsTransition") then Vector3.zero else f.dir
   local speed=if f.fast then 44 else 24
   local nextPos=f.root.Position+dir*speed*.45
   if not ctx.loaded(p,nextPos) then dir=Vector3.zero end
   local y=f.root.Position.Y
   local cave=p:GetAttribute("WildsLayer")=="cave"
   local top,bottom=if cave then -190 else 172,if cave then -305 else -16
   if (y>=top and dir.Y>0) or (y<=bottom and dir.Y<0) then dir=Vector3.new(dir.X,0,dir.Z) end
   local horizontal=Vector3.new(dir.X,0,dir.Z)
   if horizontal.Magnitude>.1 then f.orientation.CFrame=CFrame.lookAt(Vector3.zero,horizontal.Unit) end
   f.velocity.VectorVelocity=dir*speed
  end
 end
end)
function M.remove(p) stop(p); rate[p]=nil end
return M
