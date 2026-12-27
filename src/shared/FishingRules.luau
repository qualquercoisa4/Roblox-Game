local F={escapeSeconds=6}
F.rods={wood_rod=5,iron_rod=2.5,abissalite_rod=1}
F.baits={"bait_common","bait_good","bait_great"}
F.order={"forest","beach","desert","snow","jungle","cave","grotto"}
-- Name, body, fins, silhouette. Keep the dish order stable across client and server.
F.waters={
 forest={weapon="angler_spear",loot={"wood","red_berry","fur","arrow_stone"},
  {"Lambari","989BAB","ED5734"},{"Carpa","B99755","806525"},{"Dourado","FFB52E","ED7614"},{"Peixe Ancestral","398E76","FFDC69","crest"}},
 beach={weapon="tide_trident",loot={"glass","thread","iron_hook","arrow_iron"},
  {"Sardinha","B1C3DB","697A9C"},{"Atum","325BA2","162F68"},{"Peixe-Espada","4757A4","222D6C","sword"},{"Peixe Real","993FEB","FFAD28","crest"}},
 desert={weapon="fossil_maul",loot={"bone","fossil","iron_ore","coal"},
  {"Peixe de Oásis","C69C70","90633D"},{"Bagre do Deserto","966451","CA9775","cat"},{"Peixe Dourado","FFB113","EB7611"},{"Peixe Solar","FF6711","FFDC28","crest"}},
 snow={weapon="glacial_bow",loot={"snowball","manekita","fur","arrow_tusk"},
  {"Truta","A16F83","664B61"},{"Salmão","DB4E58","792E46"},{"Peixe Cristalino","3975D9","A0EFFF","crest"},{"Peixe Glacial","63B7F3","CCFFFF","crest"}},
 jungle={weapon="piranha_daggers",loot={"vine","honey","bee_stinger","leather"},
  {"Piranha","574A51","ED4531","tooth"},{"Tucunaré","BAA320","534D14","bars"},{"Enguia Elétrica","7148BD","BF87FF","eel"},{"Peixe Primordial","148D74","5FFFAF","crest"}},
 cave={weapon="glow_staff",loot={"coal","iron_ore","iron_chain","slime_gel"},
  {"Peixe Cego","ECAAC6","D97897","blind"},{"Bagre Pálido","B4A6BC","E3D6E0","cat"},{"Peixe Luminoso","0189DA","30EFFF","glow"},{"Peixe Fantasma","5895CA","A8E7FF","glow"}},
 grotto={weapon="vine_trident",loot={"vine","slime_gel","honey","iron_bar"},
  {"Tetra de Musgo","548E79","D0EE77"},{"Bagre de Jade","178D6F","70DCD0","cat"},{"Enguia de Néon","157B93","40FFD0","eel"},{"Guardião da Gruta","37678C","DEFF76","crest"}},
}
F.weapons={
 angler_spear={description="Estocada longa e estreita para a frente.",name="Lança de Pescador",damage=15,impact=.21,reach=16,vertical=5.5,interval=.68},
 tide_trident={description="Perfura e dispara dois peixes contra inimigos à frente.",name="Tridente",damage=14,impact=.25,reach=15,vertical=5.5,interval=.78},
 fossil_maul={description="Ergue uma fileira de rochas a partir do impacto.",name="Marreta Fóssil",damage=24,slam=true},
 glacial_bow={description="Gasta uma flecha e divide o dano entre três. Cada acerto desacelera por 0,5 s.",name="Arco Glacial",damage=8,ranged=true},
 piranha_daggers={description="Cada golpe chama piranhas para morder o alvo.",name="Adagas de Piranha",damage=7,interval=.28,impact=.06,reach=7.4,vertical=5.5,dual=true},
 glow_staff={description="Três orbes caem sobre a mira e dividem 150% do dano.",name="Cajado Luminescente",damage=15,magic=true},
 vine_trident={description="Marca um alvo e invoca um leviatã que arremessa inimigos uns contra os outros.",name="Leviathan's Scroll",damage=17,summon=true},
}
function F.id(zone,tier) return "fish_"..zone.."_"..tier end
F.plaques={}
for _,zone in ipairs(F.order) do
 for tier=1,4 do
  local fish=F.id(zone,tier)
  table.insert(F.plaques,{id="trophy_"..fish,fish=fish,tier=tier})
 end
end
F.mealByTier={[2]="berry_soup",[3]="meat_skewer",[4]="meat_feast"}
function F.define(defs)
 for _,v in ipairs(F.plaques) do
  defs[v.id]={kind="placeable",model=v.id,max=16,mountedFish=v.fish,description="Pendure o peixe em uma parede de madeira ou pedra."}
 end
 for i,id in ipairs({"wood_rod","iron_rod","abissalite_rod"}) do
  defs[id]={name="Vara de pesca de "..({"madeira","ferro","abissalita"})[i],kind="tool",max=1,model=id,rod=F.rods[id],
   description="Sorteio a cada "..F.rods[id].." s. Usa primeiro a melhor isca disponível. Solte ao ver a linha vermelha."..(if i==1 then " Não pesca armas." else "")}
  local bait=F.baits[i]
  defs[bait]={name="Isca "..({"comum","boa","ótima"})[i],kind="material",max=99,model=bait,bait=i,
   description=({"Consumida ao fisgar.","25% de chance de melhorar a captura.","50% de chance de melhorar a captura."})[i]}
 end
 for id,data in pairs(F.weapons) do
  local d=table.clone(data)
  d.kind="weapon"; d.model=id; d.max=1; d.description=data.description or "Arma exclusiva da pesca."
  defs[id]=d
 end
 for zone,pool in pairs(F.waters) do
  for i,species in ipairs(pool) do
   local id=F.id(zone,i)
   defs[id]={name=species[1],kind="food",max=99,model=id,cooksTo=id.."_cooked",fish=species,tierFish=i}
   defs["trophy_"..id].name="Troféu • "..species[1]
   local meal=defs[F.mealByTier[i]]
   defs[id.."_cooked"]={description=meal and meal.description,name=species[1].." • assado",kind="food",max=99,model=id.."_cooked",hunger=3+i*2,fish=species,tierFish=i}
  end
 end
end
-- Keep 49 bites per 100 rolls. Better rods unlock more weapon slots.
local weaponSlots={wood_rod=0,iron_rod=2,abissalite_rod=3}
function F.roll(n,quality,bonus,rod)
 if n<=25 or n>=75 then return nil end
 local slots=weaponSlots[rod] or 0
 local tier=if n<=40 then 1 elseif n<=52 then 2 elseif n<=62 then 3 elseif n<=70-slots then 4 elseif n<=74-slots then 5 else 6
 if bonus<=25*(quality-1) then return math.min(if slots==0 then 5 else 6,tier+1) end
 return tier
end
function F.loot(zone,rng)
 local slots=table.create(27,false)
 slots[1]={id="gold_coin",n=rng:NextInteger(8,30)}
 local choices=table.clone(F.waters[zone].loot)
 for i=2,4 do slots[i]={id=table.remove(choices,rng:NextInteger(1,#choices)),n=rng:NextInteger(1,3)} end
 return slots
end
return F
