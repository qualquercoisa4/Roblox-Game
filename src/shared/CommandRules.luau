local R={}
R.Legacy={[0]="starter_sword",[1]="starter_axe",[2]="starter_pickaxe",[11]="stone_sword",[12]="stone_axe",[15]="stone_pickaxe",[25]="iron_sword",[26]="iron_axe",[27]="iron_pickaxe",[110]="wood_hammer",[111]="stone_hammer",[112]="iron_hammer",[3]="wood",[4]="tree_seed",[5]="stone",[6]="coal",[7]="iron_ore",[13]="iron_bar",[16]="slime_gel",[21]="leather",[35]="fur",[8]="bench",[9]="furnace",[104]="wood_foundation",[105]="wood_roof",[106]="wood_door",[107]="wood_window",[108]="wood_ramp",[109]="wood_triangle",[116]="wood_stairs",[10]="wood_wall",[14]="torch",[28]="anvil",[113]="iron_helmet",[114]="iron_chestplate",[115]="iron_leggings",[120]="wood_table",[121]="wood_chair",[32]="chest",[103]="campfire",[122]="hare_raw",[123]="hare_cooked",[124]="charcoal",[199]="wood_pillar"}
function R.plain(s)
 s=string.lower(s or "")
 for a,b in pairs({["á"]="a",["à"]="a",["ã"]="a",["â"]="a",["é"]="e",["ê"]="e",["í"]="i",["ó"]="o",["ô"]="o",["õ"]="o",["ú"]="u",["ç"]="c"}) do s=s:gsub(a,b) end
 return s
end
function R.parse(raw)
 if type(raw)~="string" or #raw>180 then return nil,{} end
 local args={}; for word in raw:gmatch("%S+") do table.insert(args,word) end
 local cmd=R.plain(table.remove(args,1) or ""):gsub("^/","")
 local aliases={ajuda="help",limpar="clear",teleport="tp",gamemode="mode",modo="mode",voar="fly",itens="items",dar="give",hora="time",curar="heal",localizar="locate",inverter="invert",peca="piece",agua="water",position="pos",revelar="reveal"}
 return aliases[cmd] or cmd,args
end
function R.number(s)
 if type(s)~="string" then return nil end
 local n=tonumber((s:gsub(",",".")))
 return if n and n==n and math.abs(n)<1000000 then n else nil
end
function R.coord(token,current)
 if type(token)~="string" then return nil end
 if token=="~" then return current end
 if token:sub(1,1)=="~" then local n=R.number(token:sub(2)); return if n then current+n else nil end
 return R.number(token)
end
function R.item(token,defs)
 local id=R.Legacy[tonumber(token) or -1] or token
 return if defs[id] then id else nil
end
function R.mode(token)
 local s=R.plain(token)
 if s=="survival" or s=="s" or s=="1" or s=="sobrevivencia" then return "survival" end
 if s=="free" or s=="f" or s=="creative" or s=="c" or s=="0" or s=="livre" or s=="criativo" then return "free" end
end
function R.isSelector(token)
 return type(token)=="string" and (token:sub(1,1)=="@" or token:lower()=="me" or token:lower()=="all")
end
-- Exact Roblox usernames only; never guess by display name or prefix.
function R.targets(token,issuer,players)
 if type(token)~="string" then return {} end
 local s=token:lower()
 if s=="me" or s=="@me" then return {issuer} end
 if s=="all" or s=="@all" then return table.clone(players) end
 if s:sub(1,1)~="@" then return {} end
 for _,p in ipairs(players) do if p.Name:lower()==s:sub(2) then return {p} end end
 return {}
end
function R.memberMode(freeWorld,saved,default)
 if not freeWorld then return "survival" end
 if saved=="free" or saved=="survival" then return saved end
 return if default=="survival" then "survival" else "free"
end
function R.canTarget(freeWorld,owner,mode,selfOnly)
 return R.canModify(freeWorld,mode) and (owner==true or selfOnly==true)
end
function R.canModify(freeWorld,mode) return freeWorld==true and mode=="free" end
function R.canRestoreFree(freeWorld,owner,mode) return freeWorld==true and owner==true and mode=="survival" end
return R
