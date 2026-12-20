-- Original achievement emblems, drawn with native GUI primitives.
-- One semantic design per stable achievement ID; same renderer for tree,
-- account collection, notification and above-player profile. No textures required.
local A={}
local C=Color3.fromRGB
local ink=C(30,34,40)
local white=C(237,240,243)
local gray=C(150,163,176)
local brown=C(142,97,71)
local green=C(80,167,89)
local blue=C(74,163,222)
local teal=C(55,207,190)
local red=C(218,76,65)
local gold=C(244,190,53)
local violet=C(159,111,218)
local ice=C(182,227,247)
local sand=C(215,173,113)
local dark=C(77,83,96)
local palette={wood=brown,stone=gray,iron=ice,crystal=teal,ruby=red,forest=green,ice=ice,sand=sand,coal=dark,blue=blue,gold=gold,violet=violet,white=white}
local spec={}
local function register(subject,material,action,ids)
 for id in ids:gmatch("%S+") do assert(not spec[id],id); spec[id]={subject,material,action} end
end
register("compass","blue",nil,"journey")
register("tree","forest","cut","tree")
register("logs","wood",nil,"wood")
register("bench","wood","craft","bench_craft")
register("bench","wood","place","bench")
register("cave","stone",nil,"cave")
register("rock","stone",nil,"rock")
register("pick","stone","craft","stone")
register("rock","coal","spark","coal")
register("rock","iron","spark","iron")
register("furnace","stone","craft","furnace_craft")
register("furnace","stone","place","furnace")
register("bars","iron",nil,"bars")
register("logs","coal","fire","charcoal")
register("torch","gold","craft","torch_craft")
register("torch","gold","place","torch")
register("axe","stone","craft","axe_craft")
register("sword","stone","craft","sword_craft")
register("hammer","wood",nil,"hammer")
register("floor","wood","craft","foundation_craft")
register("floor","wood","place","foundation")
register("floor","wood","stack","pieces")
register("house","wood",nil,"home")
register("house","wood","stack","architect")
register("chest","wood","craft","chest_craft")
register("chest","wood","place","chest")
register("slime","forest",nil,"slime")
register("hare","stone",nil,"hare")
register("fire","gold","craft","fire_craft")
register("fire","gold","place","fire_place")
register("food","wood","fire","cook")
register("food","wood","heart","eat")
register("mountain","forest",nil,"chunks")
register("waves","blue",nil,"ocean")
register("people","blue",nil,"coop")
register("sword","iron","duel","pvp")
register("anvil","iron","craft","anvil_craft")
register("anvil","iron","place","anvil_place")
register("pick","iron","craft","iron_pick")
register("sword","iron","craft","iron_blade")
register("axe","iron","craft","iron_wood")
register("armor","iron","craft","iron_armor")
register("helmet","iron","shield","armor_wear")
register("berries","ruby",nil,"berry_collect")
register("berries","ruby","heart","berry_eat")
register("food","wood","plus","hunger_meal")
register("mountain","sand","sun","desert_visit")
register("waves","blue","arrow","river_swim")
register("tree","ice","snow","snow_visit")
register("floor","ice","snow","ice_walk")
register("rock","stone","cut","deep_break")
register("cave","crystal","arrow","deep_enter")
register("crystal","crystal","spark","deep_crystal")
register("crystal","crystal","cut","abissalite_mine")
register("lantern","crystal",nil,"abissalite_lantern")
register("window","blue","craft","glass_make")
register("window","blue","place","glass_window")
register("torch","violet","spark","color_torch")
register("skull","white",nil,"skeleton")
register("skull","ice","snow","frozen_skeleton")
register("ruin","ice",nil,"snow_ruin")
register("chest","ice","snow","ruin_chest")
register("cloak","ice","spark","ruin_accessory")
register("boot","wood","spark","accessory_wear")
register("boot","wood","arrow","boots_run")
register("fist","wood","cut","gloves_use")
register("cloak","forest","moon","cloak_hide")
register("floor","stone","craft","stone_build")
register("ruin","stone","shield","stone_place")
register("fence","wood",nil,"fence_place")
register("loom","wood","craft","loom_craft")
register("loom","wood","place","loom_place")
register("painting","forest","craft","painting")
register("painting","gold","place","painting_place")
register("sprout","forest",nil,"plant_tree")
register("boar","wood",nil,"boar")
register("slime","violet","stack","cave_slime")
register("slime","crystal","shield","abyss_slime")
register("crystal","violet","heart","pressure_core")
register("bow","wood","craft","bow_craft")
register("arrow","stone","craft","arrow_craft")
register("bow","wood","arrow","bow_shot")
register("target","ruby",nil,"bow_hit")
register("arrow","iron","craft","iron_arrows")
register("tusk","white",nil,"tusk_collect")
register("arrow","white","craft","tusk_arrows")
register("arrow","crystal","craft","abissalite_arrows")
register("target","crystal","spark","abissalite_arrow_hit")
register("hammer","crystal","craft","maul_craft")
register("hammer","crystal","wave","maul_wave")
register("crystal","ruby","cut","ruby_mine")
register("sword","crystal","craft","abissalite_blade")
register("daggers","iron",nil,"daggers_craft")
register("staff","ruby","craft","ruby_staff_craft")
register("orb","ruby",nil,"magic_hit")
register("orb","ruby","stack","magic_pierce")
register("crossbow","wood","craft","crossbow_craft")
register("crossbow","wood","arrow","crossbow_shot")
register("tree","forest","stack","jungle_visit")
register("axe","iron","leaf","jungle_tree")
register("hive","gold","cut","hive_break")
register("tusk","gold","spark","stinger_collect")
register("scroll","gold","craft","bee_scroll_craft")
register("target","gold","leaf","bee_mark")
register("bee","gold",nil,"bee_hit")
register("tree","wood","cut","ancestral_fell")
register("crystal","forest","heart","forest_core")
register("king","wood","craft","miniature_craft")
register("king","forest","spark","king_summon")
register("king","forest","duel","forest_king")
register("fruit","gold",nil,"sacred_fruit_collect")
register("fruit","gold","plus","sacred_fruit_eat")
register("tree","gold","cut","sacred_fell")
register("heart","forest","spark","forest_heart")
register("sword","forest",nil,"ancestral_sword")
register("fist","forest",nil,"ancestral_fists")
register("crossbow","forest",nil,"tree_launcher")
register("daggers","wood",nil,"wooden_stakes")
register("staff","forest",nil,"rooter")
register("sprout","forest","spark","autoseeder")
register("sword","forest","arrow","ancestral_sword_hit")
register("fist","forest","wave","ancestral_fists_hit")
register("crossbow","forest","arrow","tree_launcher_hit")
register("daggers","wood","arrow","wooden_stakes_hit")
register("staff","forest","leaf","rooter_hit")
register("sprout","forest","shield","autoseeder_hit")
register("sprout","forest","stack","autoseeder_three")
register("tent","blue",nil,"camp_visit")
register("chest","wood","spark","camp_chest")
register("map","white",nil,"map_used")
register("map","white","spark","marked_treasure")
register("book","blue",nil,"read_book")
register("bag","crystal","plus","bag_upgrade")
register("armor","iron","shield","full_iron")
register("boot","wood","stack","three_accessories")
register("sword","forest","stack","ancestral_collection")
register("mountain","violet","moon","first_night")
register("compass","forest","spark","all_biomes")
register("tree","forest","leaf","plant_ten")

-- Coordinates in a 64-unit square. A dark keyline makes small emblems readable.
local function draw(parent,z)
 local function shape(x,y,w,h,col,angle,r,edge)
  local f=Instance.new("Frame"); f.BackgroundColor3=col; f.BorderSizePixel=0; f.Position=UDim2.fromScale(x/64,y/64); f.Size=UDim2.fromScale(w/64,h/64); f.Rotation=angle or 0; f.ZIndex=z; f.Parent=parent
  if r then local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(r,0); c.Parent=f end
  if edge then local s=Instance.new("UIStroke"); s.Color=ink; s.Thickness=1.5; s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; s.Parent=f end
  return f
 end
 local function rect(x,y,w,h,col,angle,r) return shape(x,y,w,h,col,angle,r,true) end
 local function dot(x,y,d,col) return rect(x,y,d,d,col,0,.5) end
 local function line(x1,y1,x2,y2,w,col,edge)
  local dx,dy=x2-x1,y2-y1; local d=math.sqrt(dx*dx+dy*dy)
  return shape((x1+x2-d)/2,(y1+y2-w)/2,d,w,col,math.deg(math.atan2(dy,dx)),.15,edge)
 end
 return rect,dot,line,shape
end
local function motif(root,kind,col,z)
 local r,d,l,s=draw(root,z)
 local function sword(x,y,a) r(x,y,10,35,col,a,.12); r(x-6,y+23,22,7,gray,a,.12); r(x+1,y+31,8,14,brown,a,.15) end
 if kind=="sword" or kind=="daggers" then sword(26,7,35); if kind=="daggers" then sword(10,8,-30) end
 elseif kind=="axe" or kind=="pick" or kind=="hammer" then
  r(27,15,9,43,brown,32,.12)
  if kind=="pick" then r(12,13,39,9,col,-18,.28); r(42,9,8,19,col,-25,.15)
  elseif kind=="axe" then r(16,9,30,21,col,-15,.18); r(12,8,10,25,col,-15,.2)
  else r(13,8,40,22,col,-10,.12) end
 elseif kind=="tree" then r(27,30,11,26,brown); r(11,26,42,23,col,0,.45); r(16,13,32,25,col,0,.45); r(23,5,18,25,col,0,.45)
 elseif kind=="sprout" then l(32,53,32,20,7,brown,true); r(9,15,25,18,col,36,.5); r(32,8,25,18,col,-38,.5); r(15,49,35,9,brown,0,.2)
 elseif kind=="logs" then for i=0,2 do r(10+i*11,18+i*7,30,15,col,-23,.2); d(9+i*11,21+i*7,14,col:Lerp(white,.32)) end
 elseif kind=="cave" or kind=="mountain" or kind=="tent" then
  r(9,19,37,37,col,45,.12); r(29,25,25,25,col:Lerp(ink,.15),45,.12)
  if kind=="cave" then r(23,29,24,27,ink,0,.35)
  elseif kind=="tent" then l(10,52,32,10,5,white,true); l(32,10,54,52,5,white,true); r(25,33,17,22,ink,0,.2)
  else r(17,12,17,17,col==sand and sand or white,45,.12) end
 elseif kind=="rock" then r(10,22,36,30,col,16,.18); r(31,13,23,27,col:Lerp(white,.2),-16,.15); l(21,36,40,30,4,col:Lerp(ink,.4),false)
 elseif kind=="crystal" then r(25,8,22,43,col,30,.08); r(8,28,16,26,col:Lerp(white,.25),-25,.08); l(29,15,38,33,4,white,false)
 elseif kind=="bars" then for i=0,2 do r(10+i*6,15+i*13,40,12,col,-8,.12) end
 elseif kind=="bench" or kind=="loom" then
  r(12,19,40,12,col,0,.12); r(15,31,8,24,col); r(41,31,8,24,col)
  if kind=="loom" then r(17,5,30,28,col,0,.05); for i=1,4 do l(17+i*6,8,17+i*6,29,3,white,false) end else r(29,11,16,8,gray) end
 elseif kind=="furnace" then r(9,13,46,42,col,0,.2); r(20,27,24,27,ink,0,.35); r(27,34,13,16,red,0,.45); r(30,38,8,11,gold,0,.45)
 elseif kind=="torch" then r(27,26,10,33,brown,12); r(17,10,25,26,col,20,.45); r(27,14,10,18,white,20,.45)
 elseif kind=="fire" then r(8,47,47,9,brown,15,.15); r(8,47,47,9,brown,-15,.15); r(15,15,34,33,red,25,.45); r(24,22,18,25,gold,-18,.45)
 elseif kind=="lantern" then r(16,17,32,36,gray,0,.12); r(21,23,22,24,col,0,.1); r(24,7,16,10,gray,0,.35)
 elseif kind=="floor" or kind=="fence" then
  if kind=="floor" then r(8,22,48,30,col,-12,.08); for i=1,3 do l(13+i*10,23,17+i*10,46,2,ink,false) end
  else for i=1,4 do r(7+i*9,12,7,42,col,0,.1) end; r(9,30,46,7,col) end
 elseif kind=="house" or kind=="ruin" then
  r(12,25,40,31,col,0,.1); r(16,10,32,32,col:Lerp(ink,.1),45,.08); r(25,35,15,21,ink,0,.12)
  if kind=="ruin" then for i=0,2 do r(11+i*16,12,10,11,col,0,0) end end
 elseif kind=="chest" then r(9,27,46,27,col,0,.12); r(9,12,46,22,col,0,.26); for _,x in ipairs({17,42}) do r(x,13,6,40,gray) end; r(27,28,12,13,gold,0,.15)
 elseif kind=="slime" then r(8,18,48,36,col,0,.38); d(20,31,7,ink); d(37,31,7,ink); r(28,43,10,3,ink)
 elseif kind=="hare" or kind=="boar" then
  r(12,24,41,28,col,0,.38); r(16,10,11,24,col,-13,.3); r(39,10,11,24,col,13,.3); d(20,33,6,ink); d(38,33,6,ink)
  if kind=="boar" then r(22,41,20,13,brown,0,.3); r(16,43,8,13,white,-22,.2); r(40,43,8,13,white,22,.2) end
 elseif kind=="food" then r(14,12,35,30,col,-30,.45); r(31,33,13,22,white,-30,.3); d(38,45,12,white)
 elseif kind=="berries" or kind=="fruit" then
  r(24,9,25,10,green,-25,.45)
  if kind=="berries" then d(10,23,25,col); d(32,21,24,col); d(22,37,26,col)
  else d(9,16,46,col); r(17,24,8,15,white,28,.5) end
 elseif kind=="waves" then
  for i=0,2 do r(6,15+i*14,36,9,col,0,.45); r(27,10+i*14,31,9,col,0,.45); l(12,15+i*14,35,15+i*14,2,white,false) end
 elseif kind=="people" then for _,x in ipairs({10,34}) do d(x,12,20,col); r(x-3,35,26,20,col,0,.2) end
 elseif kind=="anvil" then r(6,15,52,13,col,0,.12); r(22,26,21,15,col); r(13,41,39,12,col,0,.1)
 elseif kind=="armor" then r(17,11,30,45,col,0,.12); r(5,12,16,21,col,18,.15); r(43,12,16,21,col,-18,.15); r(24,13,16,9,ink,0,.2)
 elseif kind=="helmet" then r(10,12,44,39,col,0,.38); r(15,33,34,13,ink,0,.12)
 elseif kind=="window" or kind=="painting" then
  r(9,9,46,46,brown,0,.1); r(15,15,34,34,col,0,.04)
  if kind=="window" then l(32,15,32,49,4,white,true); l(15,32,49,32,4,white,true) else r(21,28,20,20,green,45,.1); d(34,17,10,gold) end
 elseif kind=="skull" then r(10,8,44,39,col,0,.36); r(20,36,24,19,col,0,.15); d(17,25,12,ink); d(35,25,12,ink); r(29,36,7,7,ink,0,.4); l(24,50,40,50,3,ink,false)
 elseif kind=="cloak" then r(15,13,34,43,col,0,.15); r(20,5,24,19,col,0,.45); r(26,13,12,9,ink,0,.3); l(24,25,19,51,3,ink,false)
 elseif kind=="boot" then r(26,9,23,35,col,-9,.12); r(10,35,43,17,col,0,.25); r(10,50,43,7,gray,0,.1); for i=0,2 do l(26,17+i*7,39,17+i*7,3,white,false) end
 elseif kind=="fist" then r(14,22,40,31,col,0,.19); for i=0,3 do r(11+i*10,12,11,22,col,0,.15) end; r(8,29,17,13,col,-25,.2)
 elseif kind=="bow" or kind=="crossbow" then
  l(16,9,45,32,7,col,true); l(45,32,16,55,7,col,true); l(16,9,16,55,2,white,false); l(9,32,51,32,4,gray,true)
  if kind=="crossbow" then r(27,27,12,30,col,0,.15) end
 elseif kind=="arrow" then l(12,50,47,15,6,brown,true); r(40,8,15,15,col,45,.1); r(9,41,13,16,col,45,.1)
 elseif kind=="target" then d(6,6,52,col); d(15,15,34,white); d(24,24,16,col); l(34,30,55,9,4,ink,false)
 elseif kind=="tusk" then r(18,15,20,38,col,-28,.4); r(29,8,13,25,col,30,.4)
 elseif kind=="staff" then r(28,15,9,43,brown,20,.1); d(19,7,28,col); d(25,13,9,white)
 elseif kind=="orb" then d(10,10,44,col); d(18,16,15,white); l(7,43,18,52,4,col,false)
 elseif kind=="hive" or kind=="bee" then
  r(10,18,44,34,col,0,.45); for i=0,2 do r(17+i*12,21,7,27,ink,0,.22) end
  if kind=="bee" then r(9,7,24,18,ice,-30,.5); r(31,7,24,18,ice,30,.5); d(41,29,5,white) end
 elseif kind=="scroll" or kind=="book" or kind=="map" then
  r(11,8,42,48,col,0,.12); r(16,12,32,40,white,0,.06)
  if kind=="map" then r(20,20,13,13,green,20,.4); l(24,43,42,24,2,ink,false); l(36,28,46,38,4,red,false); l(46,28,36,38,4,red,false)
  else for i=0,3 do l(21,21+i*7,43,21+i*7,3,col,false) end end
 elseif kind=="king" then r(11,26,42,27,col,0,.2); r(10,12,12,20,col,-12,.08); r(26,7,12,25,gold,0,.08); r(42,12,12,20,col,12,.08); d(20,33,6,ink); d(38,33,6,ink)
 elseif kind=="heart" then d(10,12,25,col); d(29,12,25,col); r(17,24,30,30,col,45,.08)
 elseif kind=="bag" then r(10,18,44,38,col,0,.2); r(20,7,24,13,gray,0,.35); r(10,19,44,17,col:Lerp(white,.18),0,.2); for _,x in ipairs({20,38}) do r(x,32,7,19,gray,0,.1) end
 else -- compass/default: neutral, readable, not a letter or random symbol
  d(5,5,54,gray); d(10,10,44,ink); r(27,12,10,40,white,35,.1); r(27,12,10,20,col,35,.1); d(29,29,6,white)
 end
end
local function action(root,kind,z)
 local r,d,l=draw(root,z)
 d(3,3,58,ink)
 if kind=="craft" or kind=="plus" then l(32,15,32,48,9,green,false); l(15,32,48,32,9,green,false)
 elseif kind=="place" or kind=="arrow" then l(32,12,32,44,8,white,false); l(15,30,32,47,7,white,false); l(49,30,32,47,7,white,false); if kind=="place" then l(12,53,52,53,5,green,false) end
 elseif kind=="cut" or kind=="duel" then l(15,48,48,13,8,white,false); l(16,14,49,48,8,kind=="duel" and red or gray,false)
 elseif kind=="spark" or kind=="sun" then for i=0,3 do local a=i*math.pi/4; l(32+math.cos(a)*18,32+math.sin(a)*18,32-math.cos(a)*18,32-math.sin(a)*18,5,gold,false) end
 elseif kind=="snow" then for i=0,2 do local a=i*math.pi/3; l(32+math.cos(a)*19,32+math.sin(a)*19,32-math.cos(a)*19,32-math.sin(a)*19,5,ice,false) end
 elseif kind=="stack" then for i=0,2 do r(14+i*3,13+i*13,35,10,white,0,.1) end
 elseif kind=="fire" then r(19,12,27,40,red,25,.45); r(28,29,14,23,gold,0,.45)
 elseif kind=="heart" then d(13,15,22,red); d(29,15,22,red); r(20,25,25,25,red,45,.12)
 elseif kind=="shield" then r(16,10,32,37,blue,0,.18); l(24,27,30,35,5,white,false); l(30,35,42,22,5,white,false)
 elseif kind=="moon" then d(12,11,40,ice); d(22,6,34,ink)
 elseif kind=="leaf" then r(15,13,34,34,green,-25,.4); l(19,45,43,20,4,white,false)
 elseif kind=="wave" then for i=0,2 do l(12,17+i*13,52,17+i*13,5,teal,false) end
 else d(19,19,26,white) end
end
function A.mount(parent,node,z)
 local cfg=spec[node.id] or {"compass","white","spark"}
 local root=Instance.new("Frame"); root.Name="AchievementIcon"; root.BackgroundTransparency=1; root.Size=UDim2.fromScale(1,1); root.AnchorPoint=Vector2.new(.5,.5); root.Position=UDim2.fromScale(.5,.5); root.ZIndex=z or parent.ZIndex+1; root.Parent=parent
 local ar=Instance.new("UIAspectRatioConstraint"); ar.AspectRatio=1; ar.Parent=root
 motif(root,cfg[1],palette[cfg[2]] or white,root.ZIndex)
 if cfg[3] then
  local corner=Instance.new("Frame"); corner.BackgroundTransparency=1; corner.Size=UDim2.fromScale(.43,.43); corner.Position=UDim2.fromScale(.57,.57); corner.ZIndex=root.ZIndex+1; corner.Parent=root
  action(corner,cfg[3],corner.ZIndex)
 end
 return root
end
function A.signature(id) local s=spec[id]; return s and table.concat({s[1],s[2],s[3] or ""},":") end
return A
