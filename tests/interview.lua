math.clamp=function(x,a,b)return math.max(a,math.min(b,x)) end
local obj={X=1,Y=1,Z=1,Stop=function()end,Play=function()end,Destroy=function()end}
obj.Position=obj obj.Unit=obj
setmetatable(obj,{__mul=function()return obj end,__add=function()return obj end,__sub=function()return obj end})
local function new()return obj end
obj.Clone=new
obj.Lerp=new obj.FindFirstChildOfClass=new
local event={Connect=function(_,fn)return {Disconnect=new} end}
obj.Ended=event
game={GetService=function()return {InputBegan=event} end}
Vector3={new=new} CFrame={new=new,lookAt=new,Angles=new}
Vector2=Vector3 UDim2={new=new,fromScale=new,fromOffset=new} UDim=Vector3 Color3={fromHex=new}
Enum={NormalId={},SurfaceGuiSizingMode={},AutomaticSize={},ScrollingDirection={},Font={},TextXAlignment={},TextYAlignment={}}
task={spawn=new}
local btn,labels={},{}
Instance={new=function(t)
 local b=setmetatable({Activated={Connect=function(self,f)self.f=f end}},{__index=obj,__newindex=function(o,k,v)
  assert(not (t=="TextLabel" and k=="AutoButtonColor"),k.." is not a TextLabel property")
  rawset(o,k,v)
 end})
 if t=="TextButton" then table.insert(btn,b) elseif t=="TextLabel" then table.insert(labels,b) end
 return b
end}
script={Parent=setmetatable({},{__index=function(_,k)return k end})}
require=function(k)
 if k=="Set" then return {part=new} elseif k=="Wing" then return function()return new end
 elseif k=="Print" then return new end
 return dofile("src/client/"..k..".lua")
end
local a={pose=new,model={RightHand={Position=obj},Head={Position=obj}}}
local function L(x,y) return x end
local db=require("Investigation")(L,require("Lines")(L),require("Case")(L))
local opened
local update=require("Interview")({Destroying=event}, {}, {a,a,a},L,db,function(i) opened=i end)
local camera={ViewportSize={X=390,Y=844},WorldToViewportPoint=new}
local busy=false
local function frames(n)for i=1,n do update(1/30,camera,i/30,new,busy) end end
local function click(i)assert(btn[i].Visible,i) btn[i].Activated.f() frames(2) end
local function byText(t)
 for i,b in ipairs(btn) do if b.Text==t and b.Visible then click(i) return end end
 error("No button "..t)
end
local function visible(text)
 for _,v in ipairs(labels) do if v.Visible and v.Text==text then return true end end
end

local function step(txt)
 frames(10)
 local target
 for i,b in ipairs(btn) do
    if b.Visible and b.ZIndex==71 then
        assert(not target,"multiple actions") target=i
    end
 end
 assert(target,"No action: "..txt)
 assert(btn[target].Text==txt,txt.." vs "..btn[target].Text)
 click(target)
end
frames(1) step("Examinar foto") assert(opened==1)
for i,p in ipairs(db.photos) do
 db:read(p.folder,p.page)
 busy=i==4 and "last" or "next"
 frames(2) step(({"Ver depois","Ver câmera","Ver 23h21","Guardar foto"})[i])
end
busy=false frames(2)
step("Abrir caderno") step("Fechar caderno") step("Ver suspeitos") frames(185)
local function choose(name)
 step("Ficha de "..name) frames(14) step("Interrogar "..name:match("^%S+")) frames(400)
end
local function ask(t) step(t) frames(250) end
choose("Nilo Cruz")
ask("A porta ficou fechada?")
step("Contrariar • Porta") ask("09 • 23:21")
ask("!  Mostre o registro.") step("Guardar registro")
step("Voltar à sala") choose("Bia Reis")
ask("O que viu da coxia?") ask("Como foi o ensaio?")
step("Voltar à sala") choose("Davi Melo")
ask("Pegou alguma chave?")
step("Contrariar • Chave") step("Ver anotações") ask("Registro de chaves")
ask("!  Por que mais uma noite?")
step("Voltar à sala") assert(not db.solved)
step("Concluir simulação") assert(db.solved)
print("Guided interview OK")
