-- Reverse recipe lookup: read-only, no station or possession requirement.
local G={}
function G.materials(slots,items)
 local totals={}
 for _,slot in ipairs(slots or {}) do
  if slot and items.Definitions[slot.id] then totals[slot.id]=(totals[slot.id] or 0)+slot.n end
 end
 return totals
end
function G.forMaterial(recipes,items,id)
 local out={}
 if not items.Definitions[id] then return out end
 for _,recipe in ipairs(recipes) do
  if recipe.cost[id] or ((id=="coal" or id=="charcoal") and (recipe.cost.coal or recipe.cost.charcoal)) then out[#out+1]=recipe end
 end
 local processed=({iron_ore="iron_bar",wood="charcoal",abissalite="glass"})[id]
 if processed then out[#out+1]={id="smelt:"..id,output=processed,station="furnace",cost={[id]=1},fuel=true} end
 local cooked=items.Definitions[id].cooksTo
 if cooked and items.Definitions[cooked] then out[#out+1]={id="cook:"..id,output=cooked,station="campfire",cost={[id]=1}} end
 return out
end
return G
