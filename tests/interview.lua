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
Vector2=Vector3 UDim2={new=new,fromScale=new,fromOffset=function(x,y)return {px=x,py=y} end} UDim=Vector3 Color3={fromHex=new}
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
local function click(i)
 local target=btn[i]
 assert(target.Visible,i)
 -- Simulate the real pointer: two visible sibling controls must never
 -- occupy the same click area, even when one is disabled by training.
 local p,z=target.Position,target.Size
 if p and z and p.px and z.px and target.ZIndex<=6 then
    for _,other in ipairs(btn) do
       local q,v=other.Position,other.Size
       if other~=target and other.Parent==target.Parent and other.Visible and q and v and q.px and v.px then
          assert(math.abs(p.px-q.px)>=(z.px+v.px)/2-.01 or math.abs(p.py-q.py)>=(z.py+v.py)/2-.01,
            "Overlapping active controls: "..target.Text.." / "..other.Text)
       end
    end
 end
 target.Activated.f() frames(2)
end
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
    if b.Visible and b.AutoButtonColor==true and b.ZIndex<=6 then
        assert(not target,"multiple actions") target=i
    end
 end
 assert(target,"No action: "..txt)
 assert(btn[target].Text==txt,txt.." vs "..btn[target].Text)
 click(target)
end
frames(1) step("Ver foto 1 / 4  →") assert(opened==1)
for i,p in ipairs(db.photos) do
 db:read(p.folder,p.page)
 busy=i==4 and "last" or "next"
 frames(2) step((i==4 and "Guardar" or "Próxima  →"))
end
busy=false frames(2)
step("Caderno") step("Fechar") step("Ver suspeitos  →") frames(185)
local function choose(name)
 step(name:match("^%S+")) frames(14) step("Interrogar  →") frames(400)
end
local function ask(t) step(t) frames(250) end
choose("Nilo Cruz")
ask("A porta ficou fechada?")
step("Contrariar • Porta") ask("09 • 23:21")
ask("!  Mostre o registro.") step("Guardar")
step("Encerrar") frames(430) choose("Bia Reis")
ask("O que viu da coxia?") ask("Como foi o ensaio?")
step("Encerrar") frames(430) choose("Davi Melo")
ask("Pegou alguma chave?")
step("Contrariar • Chave") step("Anotações 1") ask("Registro de chaves")
ask("!  Por que mais uma noite?")
step("Encerrar") frames(430) assert(not db.solved)
-- Regression: the old Caderno occupied exactly the conclusion hitbox.
frames(2)
for _,b in ipairs(btn) do if b.Name=="Notebook" then assert(not b.Visible) end end
step("Concluir simulação") assert(db.solved)
print("Guided interview OK")
local cases=require("Catalog")(L,require("Case")(L),require("Lines")(L))
for _,config in ipairs({table.unpack(cases,2)}) do
    btn,labels={},{}
    db=require("Investigation")(L,config.rows,config.docs,config)
    local completed=false
    update=require("Interview")({Destroying=event}, {}, {a,a,a},L,db,function(i) opened=i end,function() completed=true end)
    busy=false
    frames(2) byText("Ver registro 1 / 4  →")
    for i,p in ipairs(db.photos) do
        db:read(p.folder,p.page)
        busy=i==4 and "last" or "next"
        frames(3) byText(i==4 and "Guardar" or "Próxima  →")
    end
    busy=false frames(2) byText("Ver suspeitos  →") frames(185)
    local visits=0
    while not db:readyReport() do
        visits=visits+1 assert(visits<8,config.id.." too many visits")
        for i,person in ipairs(config.people) do
            local opts=db:options(i)
            if #opts>0 then
                local name=person.name:match("^%S+")
                local selected
                for j,b in ipairs(btn) do if b.Visible and b.ZIndex==6 and (b.Text==name or b.Text==name.."  !") then selected=j break end end
                assert(selected,config.id.." missing suspect "..name)
                click(selected) frames(18) byText("Interrogar  →") frames(420)
                local function four()
                    local count=0
                    for _,b in ipairs(btn) do if b.Visible and b.Text and b.Text:find("?",1,true) or b.Visible and b.Text:find("Contrariar",1,true) then count=count+1 end end
                    assert(count==4,config.id.." missing questions "..count)
                end
                four()
                local loop=0
                while #db:options(i)>0 do
                    loop=loop+1 assert(loop<9,"questions loop")
                    local opt=db:options(i)[1]
                    local r=opt.row
                    local txt=opt.press and "Contrariar • "..r.topic or (#r.needs>0 and "!  " or "")..r.q
                    byText(txt)
                    if opt.press then
                        local found=false
                        for _,p in ipairs(db.photos) do if p.id==r.proof then byText(p.title) found=true break end end
                        if not found then
                            for j,p in ipairs(db:sources(r)) do
                                if (j-1)%4==0 then byText("Anotações "..math.ceil(j/4)) end
                                if p.id==r.proof then byText(p.title) found=true break end
                            end
                        end
                        assert(found,r.id)
                    end
                    frames(300)
                    if r.exhibit then byText("Guardar") end
                end
                four()
                local before=db.version
                byText("Qual é sua função?") frames(300)
                assert(db.version==before)
                four()
                byText("Encerrar") frames(450)
            end
        end
    end
    -- The free case keeps all three controls, with independent slots.
    local book,accuse
    for _,b in ipairs(btn) do
        if b.Visible and b.Name=="Notebook" then book=b end
        if b.Visible and b.Text=="Acusar" then accuse=b end
    end
    assert(book and accuse and math.abs(book.Position.px-accuse.Position.px)>=(book.Size.px+accuse.Size.px)/2-.01)
    byText("Acusar")
    frames(3) byText(config.people[config.culprit].name)
    frames(2) byText("Seleção de casos  →")
    assert(completed and db.solved)
end
print("All five selectable investigations playable through the actual controls")
