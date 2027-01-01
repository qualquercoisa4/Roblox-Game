math.clamp=function(x,a,b)return math.max(a,math.min(b,x)) end
local obj={X=1,Y=1,Z=1,Stop=function()end,Play=function()end,Destroy=function()end}
obj.Position=obj obj.Unit=obj
setmetatable(obj,{__mul=function()return obj end,__add=function()return obj end,__sub=function()return obj end})
local function new()return obj end
obj.Lerp=new obj.FindFirstChildOfClass=new
local event={Connect=function(_,fn)return {Disconnect=new} end}
game={GetService=function()return {InputBegan=event} end}
Vector3={new=new} CFrame={new=new,lookAt=new,Angles=new}
Vector2=Vector3 UDim2={new=new,fromScale=new,fromOffset=new} UDim=Vector3 Color3={fromHex=new}
Enum={NormalId={},SurfaceGuiSizingMode={},AutomaticSize={},ScrollingDirection={},Font={},TextXAlignment={},TextYAlignment={}}
task={spawn=new}
local btn,labels={},{}
Instance={new=function(t)
 local b=setmetatable({Activated={Connect=function(self,f)self.f=f end}},{__index=obj})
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
local function frames(n)for i=1,n do update(1/30,camera,i/30,new,false) end end
local function click(i)assert(btn[i].Visible,i) btn[i].Activated.f() frames(2) end
local function byText(t)
 for i,b in ipairs(btn) do if b.Text==t and b.Visible then click(i) return end end
 error("No button "..t)
end
local function visible(text)
 for _,v in ipairs(labels) do if v.Visible and v.Text==text then return true end end
end

frames(1)
byText("Caderno") byText("Câmeras") assert(opened==2)
byText("Caderno") byText("Lia") byText("×")
byText("Ver foto 1 / 4  →") assert(opened==1)
update(1/30,camera,0,new,"next")
byText("Próxima  →") assert(opened=="next")
update(1/30,camera,0,new,"last")
byText("Guardar") assert(opened=="close")
for _,p in ipairs(db.photos) do db:read(p.folder,p.page) end
frames(1)
byText("Caderno") byText("Fechar") byText("Caderno") click(1) frames(185)
local function choose(i)
 click(#btn-10+(i-1)*2+1) frames(14) click(2)
 click(#btn-10+(i-1)*2+1) frames(14) click(3) frames(320)
end
local function ask(txt)
 byText(txt) byText("Mostrar tudo")
end
local function show(txt)
 ask(txt) frames(34) byText("Guardar")
end
choose(2)
ask("Como foi a ronda?")
byText("Contrariar • Porta") byText("Cancelar") assert(db.strain[2]==0)
byText("Contrariar • Porta") ask("08 • 23:19") assert(db.strain[2]==1)
byText("Contrariar • Porta") ask("09 • 23:21")
assert(db.known["door+"] and visible("!"))
show("!  Mostre a fita do leitor.")
camera.ViewportSize={X=844,Y=390}
byText("Caderno") click(2) choose(3)
ask("Onde estava às 23h20?")
show("Mostre a escala de hoje.")
click(2) choose(1)
ask("Quem ficou no balcão?")
byText("Contrariar • Turno") byText("Anotações 1") ask("Caio • Turno")
ask("!  Qual era seu crachá hoje?")
byText("Contrariar • Crachá") byText("Anotações 1") ask("Escala do turno")
ask("!  Por onde saiu?")
byText("Contrariar • Saída") byText("Anotações 1") byText("Fita do leitor")
assert(not db.solved) frames(300) assert(not db.solved and db.known["exit+"])
click(2) choose(2)
show("!  Mostre a página do 302.")
click(2) choose(3)
ask("Por que queria o livro?")
ask("!  Quem recolheu o dinheiro do 302?")
byText("Contrariar • Envelope") byText("Anotações 1") ask("Via carbono")
assert(db.solved)
click(2) click(2) assert(btn[1].Visible)
print("Interview, exhibits, testimony and closing OK")
