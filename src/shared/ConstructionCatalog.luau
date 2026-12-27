-- Stable independently stackable cosmetic pieces. A kit is a recipe unlock,
-- never a global selected building skin. Base piece geometry and costs remain.
local A=if script then require(script.Parent:WaitForChild("Atelier")) else require("./Atelier")
local C={items={},ordered={}}
local names={foundation="Fundação",wall="Parede",window="Janela",door="Porta",roof="Piso / teto",ramp="Rampa",stairs="Escada",triangle="Parede triangular",pillar="Pilar",doorframe="Batente",fence="Cerca",gate="Portão"}
function C.pieces(item)
 local out={}
 for _,k in ipairs({"foundation","wall","window","door","roof","ramp","stairs","triangle","pillar"}) do table.insert(out,item.base.."_"..k) end
 if item.base=="stone" then table.insert(out,"stone_doorframe") end
 table.insert(out,"wood_fence"); table.insert(out,"wood_gate")
 return out
end
function C.id(skin,base)
 local item=A.items[skin]
 if not item or item.legacy or item.category~=1 then return nil end
 local id="kit_"..item.index.."_"..base
 return C.items[id] and id or nil
end
for box=1,3 do
 for _,item in ipairs(A.boxes[box].drops) do
  for _,base in ipairs(C.pieces(item)) do
   local id="kit_"..item.index.."_"..base
   local name=names[base:match("^[^_]+_(.+)$")].." • "..item.name
   local v={id=id,base=base,skin=item.id,name=name}
   C.items[id]=v; table.insert(C.ordered,v)
  end
 end
end
function C.ownsToken(token,skin)
 return type(token)=="string" and string.find(token,"|"..skin.."|",1,true)~=nil
end
function C.token(owned)
 local ids={}
 for _,item in ipairs(C.ordered) do
  if (owned[item.skin] or 0)>0 and ids[#ids]~=item.skin then table.insert(ids,item.skin) end
 end
 return "|"..table.concat(ids,"|").."|"
end
function C.addDefinitions(definitions)
 for _,v in ipairs(C.ordered) do
  local base=definitions[v.base]; assert(base and base.kind=="placeable")
  local d=table.clone(base); d.name=v.name; d.model=v.id; d.buildBase=v.base; d.buildSkin=v.skin; d.rarity=A.items[v.skin].rank
  d.description="Peça independente do conjunto "..A.items[v.skin].name..". Mesmos encaixes e resistência da peça original."
  definitions[v.id]=d
 end
end
function C.addRecipes(recipes)
 local base={}
 for _,r in ipairs(recipes) do if r.id==r.output then base[r.output]=r end end
 for _,v in ipairs(C.ordered) do
  local r=assert(base[v.base]); local copy=table.clone(r)
  copy.id=v.id; copy.output=v.id; copy.cost=table.clone(r.cost); copy.unlock=v.skin
  table.insert(recipes,copy)
 end
 return recipes
end
return C
