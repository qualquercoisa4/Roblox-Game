-- Ordered, stable IDs. Progress is cumulative and independent per player/world.
local A={}
A.nodes={
 {id="journey",name="Uma nova jornada",description="Toda aventura começa com um primeiro passo.",goal="Entre em um mundo",target=1,icon="starter_sword",parents={},x=0,y=3},
 {id="wood",name="Todo começo é pequeno",description="A floresta oferece os primeiros recursos para sua jornada.",goal="Colete madeira",target=10,icon="wood",parents={"journey"},x=1,y=3},
 {id="bench",name="Mãos à obra",description="Uma bancada abre novas possibilidades de fabricação.",goal="Posicione uma bancada",target=1,icon="bench",parents={"wood"},x=2,y=3},
 {id="stone",name="A idade da pedra",description="Ferramentas melhores permitem minerar novos recursos.",goal="Fabrique uma picareta de pedra",target=1,icon="stone_pickaxe",parents={"bench"},x=3,y=3},
 {id="home",name="Lar, doce lar",description="Erga seu próprio refúgio nas terras selvagens.",goal="Posicione peças de construção",target=10,icon="wood_foundation",parents={"bench"},x=3,y=1},
 {id="architect",name="Arquiteto",description="Transforme um pequeno refúgio em algo maior.",goal="Posicione peças de construção",target=50,icon="wood_roof",parents={"home"},x=4,y=1},
 {id="chest",name="Lugar para tudo",description="Organize os materiais que encontrou pelo caminho.",goal="Posicione um baú",target=1,icon="chest",parents={"bench"},x=3,y=2},
 {id="cave",name="Nas profundezas",description="Existe um mundo inteiro abaixo dos seus pés.",goal="Entre em uma caverna",target=1,icon="stone_pickaxe",parents={"stone"},x=4,y=3},
 {id="torch",name="Luz na escuridão",description="Ilumine o caminho para suas próximas descobertas.",goal="Posicione tochas",target=5,icon="torch",parents={"cave"},x=5,y=2},
 {id="furnace",name="Fogo e metal",description="O calor transforma pedra em novas possibilidades.",goal="Posicione uma fornalha",target=1,icon="furnace",parents={"cave"},x=5,y=3},
 {id="iron",name="Um brilho diferente",description="Encontre um metal que mudará sua jornada.",goal="Minere depósitos de ferro",target=5,icon="iron_ore",parents={"cave"},x=5,y=4},
 {id="bars",name="A era do ferro",description="Retire o metal fundido e prepare-se para o futuro.",goal="Retire barras de ferro da fornalha",target=5,icon="iron_bar",parents={"furnace","iron"},x=6,y=3},
 {id="chunks",name="Terras distantes",description="Vá além das regiões que você já conhece.",goal="Explore chunks diferentes na superfície",target=50,icon="starter_axe",parents={"journey"},x=1,y=5},
 {id="ocean",name="Além do horizonte",description="Descubra as águas que cercam as terras selvagens.",goal="Entre no oceano",target=1,icon="coal",parents={"journey"},x=2,y=5},
 {id="coop",name="Melhor acompanhado",description="Compartilhe uma aventura com outro explorador.",goal="Jogue com outra pessoa",target=1,icon="wood_table",parents={"journey"},x=1,y=0},
 {id="pvp",name="Que vença o melhor",description="Prove sua habilidade em um mundo PvP.",goal="Derrote outro jogador no PvP",target=1,icon="stone_sword",parents={"coop"},x=2,y=0},
}
A.byId={}
for _,n in ipairs(A.nodes) do A.byId[n.id]=n end
-- Nodes are topologically sorted; completion never depends on the pinned objective.
function A.completed(state)
 local done={}
 for _,n in ipairs(A.nodes) do
  local unlocked=true
  for _,id in ipairs(n.parents) do if not done[id] then unlocked=false; break end end
  if unlocked and (state.progress[n.id] or 0)>=n.target then done[n.id]=true end
 end
 return done
end
function A.unlocked(n,done)
 for _,id in ipairs(n.parents) do if not done[id] then return false end end
 return true
end
function A.next(state,previous)
 local done=A.completed(state)
 if previous then
  for _,n in ipairs(A.nodes) do if table.find(n.parents,previous) and not done[n.id] and A.unlocked(n,done) then return n.id end end
 end
 for _,n in ipairs(A.nodes) do if not done[n.id] and A.unlocked(n,done) then return n.id end end
 return false
end
function A.new(saved)
 saved=type(saved)=="table" and saved or {}
 local state={progress={},visited={},pinned=false,auto=saved.auto~=false}
 local source=type(saved.progress)=="table" and saved.progress or {}
 for _,n in ipairs(A.nodes) do
  local v=source[n.id]
  state.progress[n.id]=if type(v)=="number" and v==v then math.clamp(math.floor(v),0,n.target) else 0
 end
 -- Cap distinct chunk records at the goal, never retain an unbounded travel history.
 if type(saved.visited)=="table" then
  for _,k in ipairs(saved.visited) do
   if type(k)=="string" and #k<=24 and k:match("^%-?%d+:%-?%d+$") and not table.find(state.visited,k) and #state.visited<50 then table.insert(state.visited,k) end
  end
 end
 state.progress.chunks=math.max(state.progress.chunks,#state.visited)
 local done=A.completed(state)
 if saved.pinned==nil then state.pinned=A.next(state)
 elseif A.byId[saved.pinned] and not done[saved.pinned] and A.unlocked(A.byId[saved.pinned],done) then state.pinned=saved.pinned
 elseif A.byId[saved.pinned] and done[saved.pinned] and state.auto then state.pinned=A.next(state,saved.pinned) end
 return state
end
function A.add(state,id,amount)
 local n=A.byId[id]
 if not n or type(amount)~="number" or amount~=amount or amount<=0 then return false,{} end
 local old=state.progress[id] or 0
 local value=math.min(n.target,old+math.floor(amount))
 if value==old then return false,{} end
 local before=A.completed(state)
 state.progress[id]=value
 local done=A.completed(state); local completed={}
 for _,node in ipairs(A.nodes) do if done[node.id] and not before[node.id] then table.insert(completed,node.id) end end
 if state.pinned and done[state.pinned] then state.pinned=if state.auto then A.next(state,state.pinned) else false end
 return true,completed
end
function A.visit(state,key)
 if state.progress.chunks>=50 or type(key)~="string" or #key>24 or not key:match("^%-?%d+:%-?%d+$") or table.find(state.visited,key) then return false,{} end
 table.insert(state.visited,key)
 return A.add(state,"chunks",1)
end
function A.pin(state,id)
 if id==false then state.pinned=false; return true end
 if type(id)~="string" then return false end
 local n=A.byId[id]; local done=A.completed(state)
 if not n or done[id] or not A.unlocked(n,done) then return false end
 state.pinned=id; return true
end
return A
