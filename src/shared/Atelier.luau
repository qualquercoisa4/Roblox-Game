local A={
 categories={"Construções","Armaduras","Armas","Criaturas","Efeitos"},
 tiers={"Madeira","Ferro","Ouro"},
 rankHex={"C6D4DC","6FFF98","60BAFF","CD8BFF","FFCB43","FF5178"},
 ranks={"Comum","Incomum","Raro","Épico","Lendário","Mítico"},
 prices={50,100,200},
 scale=10000, weights={{6000,2500,1000,400,99,1},{3500,3500,2000,800,195,5},{1500,2500,3500,2000,490,10}},
 items={},boxes={}
}
local legacy={
 "Guirlanda iluminada|Cabana de pinho|Baú de ferro|Casa de gengibre|Vila de Natal|Palácio de gelo",
 "Tijolo vermelho|Oficina de cobre|Conjunto de ferro|Fortaleza de arenito|Castelo de ossos|Cidadela solar",
 "Baú de pedra|Bambu imperial|Baú ancestral|Torre de rubi|Conjunto de abissalita|Santuário astral",
 "Couro tingido|Túnica de musgo|Guarda do pinhal|Batedor polar|Sentinela de âmbar|Cavaleiro das raízes",
 "Malha de cobre|Patrulha de bronze|Guerreiro de aço|Gladiador de jade|Guardião de rubi|Titã da forja",
 "Manto de areia|Traje marinho|Vestes de quartzo|Paladino abissal|Armadura auroral|Regalia do eclipse",
 "Espada de faia|Arco de cipó|Machado de âmbar|Adagas de mel|Cajado de geada|Espada silvestre",
 "Lâmina de cobre|Machado naval|Arco de aço|Marreta vulcânica|Adagas de safira|Espada prismática",
 "Espada de coral|Arco lunar|Marreta de jade|Cajado celeste|Espada abissal|Lâmina da aurora",
 "Slime de menta|Lebre malhada|Abelha de mel|Javali de outono|Esqueleto florido|Forest King espectral",
 "Slime cinza|Lebre de cobre|Abelha mecânica|Esqueleto de ferro|Javali de diamante|Slime Abissal de rubi",
 "Lebre de areia|Slime dourado|Abelha de jade|Javali de cristal|Esqueleto solar|Forest King celestial",
 "Serragem|Folhas ao vento|Pólen|Vagalumes|Pétalas de cerejeira|Floresta encantada",
 "Cinzas|Faíscas|Limalha azul|Brasas|Rastro de lava|Tempestade elétrica",
 "Pó dourado|Bolhas|Flocos de neve|Estrelas cadentes|Chuva de cristais|Aurora boreal"
}
-- Keep previous private-test rewards readable without reassigning their IDs.
for i,line in ipairs(legacy) do
 for r,name in ipairs(string.split(line,"|")) do
  local id="atelier1_"..i.."_"..r
  A.items[id]={id=id,name=name,category=math.ceil(i/3),tier=(i-1)%3+1,rank=r,legacy=true,target="Coleção original"}
 end
end
local names={
 "Rústico|Bambu|Oriental|Cogumelos|Floresta encantada|Árvore viva",
 "Tijolos|Arenito|Glacial|Ossos|Abissalita|Fortaleza do vazio",
 "Mármore|Madeira negra|Dourado|Rubi|Ancestral|Palácio celestial",
 "Ferro oxidado|Traje do viajante|Caçador do deserto|Mago glacial|Necromante|Ceifador de almas",
 "Ferro escurecido|Cavaleiro de bronze|Assassino das sombras|Armadura vulcânica|Guardião ancestral|Devorador de mundos",
 "Caçador ártico|Ferro ornamentado|Mago escarlate|Caçador espectral|Cavaleiro de rubi|Arquimago celestial",
 "Espada enferrujada|Arco de bambu|Adagas congeladas|Cajado de ametista|Lâmina de jade|Lâmina devoradora",
 "Espada de bronze|Besta industrial|Adagas escarlates|Marreta vulcânica|Espada de pressão|Punhos do cataclismo",
 "Arco dourado|Espada de cerejeira|Lançador de espinhos|Punhos glaciais|Cajado celestial|Lâmina do eclipse",
 "Lebre marrom|Slime de mel|Esqueleto musgoso|Abelha mecânica|Javali de diamante|Forest King de cerejeira",
 "Lebre malhada|Slime de carvão|Esqueleto vulcânico|Carnívora bioluminescente|Slime abissal de rubi|Slime do vazio",
 "Javali albino|Abelha esmeralda|Esqueleto cristalino|Companheiro espectral|Forest King espectral|Forest King celestial",
 "Passos de poeira|Passos de folhas|Passos glaciais|Rastro de borboletas|Morte em flores|Renascimento da natureza",
 "Faíscas metálicas|Passos de brasas|Impacto elétrico|Impacto vulcânico|Morte em cristais|Singularidade",
 "Brilho dourado|Pétalas|Impacto de estrelas|Rastro de aurora|Ascensão celestial|Morte cósmica",
}
local targets={
 [4]="Ferro|Gambiarra|Caçador|Mago|Ossos|Ossos",
 [5]="Ferro|Ferro|Gambiarra|Ferro pesada|Ferro pesada|Ferro pesada",
 [6]="Caçador|Ferro|Mago|Caçador|Ferro|Mago",
 [7]="Espada de ferro|Arco de madeira|Adagas de ferro|Cajado de rubi|Espada de abissalita|Espada de abissalita",
 [8]="Espada de ferro|Besta de madeira|Adagas de ferro|Marreta de abissalita|Espada de abissalita|Punhos ancestrais",
 [9]="Arco de madeira|Espada de madeira ancestral|Lança Árvores|Punhos ancestrais|Cajado de rubi|Espada de madeira ancestral",
 [10]="Lebre|Slime|Esqueleto|Abelha invocada|Javali|Forest King",
 [11]="Lebre|Slime de caverna|Esqueleto|Planta carnívora|Slime abissal|Slime abissal",
 [12]="Javali|Abelha|Esqueleto congelado|Guerreiro árvore invocado|Forest King|Forest King",
 [13]="Passos|Passos|Passos|Corrida|Morte|Renascimento",
 [14]="Impacto|Passos|Impacto|Impacto|Morte|Morte",
 [15]="Corrida|Corrida|Impacto|Corrida|Renascimento|Morte"
}
-- Stable source IDs independent of translated labels.
local bases={
 "wood wood wood wood wood wood stone stone stone stone stone stone stone wood stone stone wood stone",
 "iron rogue hunter mage necro necro iron iron rogue heavy heavy heavy hunter iron mage hunter iron mage",
 "iron_sword wood_bow iron_daggers ruby_staff abissalite_sword abissalite_sword iron_sword wood_crossbow iron_daggers abissalite_maul abissalite_sword ancestral_fists wood_bow ancestral_sword tree_launcher ancestral_fists ruby_staff ancestral_sword",
 "hare slime skeleton bee_summon boar king hare cave_slime skeleton carnivore abyss_slime abyss_slime boar bee frozen_skeleton warrior king king",
 "step step step run death spawn hit step hit hit death death run run hit run spawn death",
}
for i,line in ipairs(names) do
 local c=math.ceil(i/3)
 local t=(i-1)%3+1
 local box={category=c,tier=t,cost=A.prices[t],drops={}}
 A.boxes[i]=box
 for r,name in ipairs(string.split(line,"|")) do
  local id="atelier2_"..i.."_"..r
  local target=if targets[i] then string.split(targets[i],"|")[r] else "Projeto de construção"
  if c==2 then target="Armadura • "..target end
  local item={id=id,target=target,index=(t-1)*6+r,name=name,category=c,tier=t,rank=r,weight=A.weights[t][r]}
  item.base=string.split(bases[c]," ")[item.index]
  item.remodel=c==1 or r>=({4,3,1})[t]
  A.items[id]=item
  table.insert(box.drops,item)
 end
end
-- Construction kits are one active finish across both building materials.
-- Other cosmetic slots are independent by their actual target.
function A.slot(item)
 if not item or item.legacy then return nil end
 return if item.category==1 then nil else tostring(item.category)..":"..item.base
end
function A.supported(item)
 return item and not item.legacy and (item.category==2 or item.category==3 or item.category==4 or item.category==5)
end
function A.normalize(data)
 local equipped={}
 if type(data.equipped)=="table" then
  for slot,id in pairs(data.equipped) do
   local item=A.items[id]
   if A.supported(item) and A.slot(item)==slot and (data.cosmetics[id] or 0)>0 then equipped[slot]=id end
  end
 end
 data.equipped=equipped
 return equipped
end
function A.equip(data,id,enabled)
 local item=A.items[id]
 if not A.supported(item) or (data.cosmetics[id] or 0)<=0 or type(enabled)~="boolean" then return false end
 local slot=A.slot(item)
 local current=A.normalize(data)
 if enabled then current[slot]=id
 elseif current[slot]==id then current[slot]=nil end
 return true
end
function A.selected(data,category,base)
 if category==1 or type(base)~="string" or base=="" or not data or type(data.equipped)~="table" then return nil end
 local slot=tostring(category)..":"..base
 local id=data.equipped[slot]
 local item=A.items[id]
 if A.supported(item) and A.slot(item)==slot and (data.cosmetics[id] or 0)>0 then return item end
end
-- Replicate only server-verified equipped IDs, never client-proposed cosmetics.
function A.visualToken(data)
 local ids={}
 for _,id in pairs(A.normalize(data)) do
  local item=A.items[id]
  if item.category==4 or item.category==5 then table.insert(ids,id) end
 end
 table.sort(ids)
 return table.concat(ids,"|")
end
function A.visualSlots(token)
 local slots={}
 if type(token)~="string" then return slots end
 for id in token:gmatch("[^|]+") do
  local item=A.items[id]
  if A.supported(item) and (item.category==4 or item.category==5) then slots[A.slot(item)]=item end
 end
 return slots
end
function A.roll(box,n)
 for _,item in ipairs(box.drops) do
  n-=item.weight
  if n<=0 then return item.id end
 end
 error("Invalid draw")
end
function A.purchase(data,order)
 if data.lastBox and data.lastBox.token==order.token then return data.lastBox end
 local box=A.boxes[order.index]
 if data.gems<box.cost then return {error=true} end
 data.gems-=box.cost
 local id=order.id
 data.cosmetics[id]=(data.cosmetics[id] or 0)+1
 data.lastBox={token=order.token,id=id}
 return data.lastBox
end
return A

