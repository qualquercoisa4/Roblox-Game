local A={
 categories={"Construções","Armaduras","Armas","Criaturas","Efeitos"},
 tiers={"Madeira","Ferro","Ouro"},
 ranks={"Comum","Incomum","Raro","Épico","Lendário","Mítico"},
 prices={50,100,200},
 weights={{500,270,140,65,23,2},{310,290,220,120,50,10},{150,220,280,210,110,30}},
 items={},boxes={}
}
local names={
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
for i,line in ipairs(names) do
 local c=math.ceil(i/3)
 local t=(i-1)%3+1
 local box={category=c,tier=t,cost=A.prices[t],drops={}}
 A.boxes[i]=box
 for r,name in ipairs(string.split(line,"|")) do
  local id="atelier1_"..i.."_"..r
  local item={id=id,name=name,category=c,tier=t,rank=r,weight=A.weights[t][r]}
  A.items[id]=item
  table.insert(box.drops,item)
 end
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
