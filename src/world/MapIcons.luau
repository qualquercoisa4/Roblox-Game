-- Original 9x9 glyphs. Merge horizontal runs and recycle a bounded number of badges.
local Language=require(game.ReplicatedStorage.Language)
local M={}
local groups={"Estruturas","Baús","Passagens","Recursos","Estações","Lápides","Jogadores"}
local defs={
 watchtower={1,"...aaa... ..aaaaa.. .aaaaaaa. ..a...a.. ..aaaaa.. ..a.b.a.. ..ab..a.. ..a.b.a.. .aa..baa."},
 fishing_hut={1,"..a...... .aaa..... aaaaa..b. .a.a...b. .aaaabbb. ....b.b.. bbb...bbb ...bbb... ........."},
 shelter={1,"......aa. ...b..a.. ..bbbba.. .bbbbbb.. bbbbbbbb. .aa..aa.. .aa..aa.. .aa..aa.. bbbbbbbb."},
 camp={1,"...a.a... ....a.... ...aaa... ...aba... ..abbba.. ..ab.ba.. .ab...ba. aab...baa ........."},
 miners={1,".bbbb.... ...abbb.. ..a..bb.. .a.a..b.. ..aaa.... .aabaa... aab.baa.. ab...ba.. ........."},
 ruin={1,".aaaaaa.. .a.a..a.. .a....a.. .a...aa.. ......... ..bbb.... .bb.bb... .bb.bbb.. bbbbbbbbb"},
 snow={1,".bb...bb. .bb.b.bb. .bbbbbbb. ..aaaaa.. ..abbba.. ..ab.ba.. ..ab.ba.. .aaa.aaa. bbbbbbbbb"},
 mine={1,".aaaaaaa. aaaaaaaaa .a.bbb.a. .a..b.ba. .a.b..ba. .ab...ba. .a.....a. aabbbbbaa ........."},
 crypt={1,"..aaaaa.. .aabbbaa. .ab...ba. .ab.b.ba. .ab...ba. .aabbbaa. .aaaaaaa. bbbbbbbbb aaaaaaaaa"},
 spawn={1,"..b...... ..baaa... ..baaaaa. ..baaa... ..b...... ..b...... ..b...... .bbb..... bbbbb...."},
 chest={2,"......... .aaaaaaa. aa.....aa aaaaaaaaa ...bbb... aa.b.b.aa aa.bbb.aa aaaaaaaaa ........."},
 rooted={2,"..b...b.. .aabaaab. a.b...b.a aabaaaaba .b..a..b. ab.aaa.ba a.b.a.b.a aabaaaaba .b.....b."},
 frozen={2,".b..b..b. ..bbbbb.. .bbbbbbb. baabaabab ..bbbbb.. baabaabab a.b.b.b.a abaaabaab ....b...."},
 petrified={2,"..bbb.... .baaabbb. bb.aa..ab aabbbbaaa ..b..bb.. abb.a.bba ab.aaba.a baabaaaab ........."},
 cache={2,"....b.... ...bbb... .aaabaa.. .aaaaaa.. .a..b.a.. .a.baba.. .a..b.a.. aaaaaaaa. bbbbbbbbb"},
 gate={3,"...aaa... ..aaaaa.. .aabbbaa. .abb.bba. aab...baa ab.....ba ab.....ba ab.....ba aa.....aa"},
 deep={3,"..b...b.. ..bb.bb.. .aaaaaaa. .a..b..a. .a..b..a. .a.bbb.a. .a..b..a. .a.....a. .aaaaaaa."},
 exit={3,"....b.... ...bbb... ..bbbbb.. .bb.b.bb. ....b.... ..aaaaa.. ..a...a.. ..aaaaa.. ..a...a.."},
 fruit={4,"....b.... .bb.b.bb. ..bbbbb.. .aaa.aaa. aabaabaaa aaaaaaaa. .aaaaaa.. ..aaaa... ...aa...."},
 ancestral={4,"...bbb... ..bbbbb.. bbbbbbbbb bbabbabbb .bbaabb.. ...aa.... ...aa.... ..aaaa... .aa..aa.."},
 sacred={4,"....b.... .b.bbb.b. ..bbbbb.. bbaabaabb .bbaabb.. ...aa.... ...aa.... ..aaaa... .a.aa.a.."},
 bed={5,"......... ......... a........ a.bb..... abbbbbbaa aaaaaaaaa aaaaaaaaa a.......a ........."},
 bench={5,".....bb.. ....bb... ...bb.... aaaaaaaaa aaaaaaaaa .a.....a. .a..b..a. aa..b..aa ........."},
 furnace={5,"..aaaaa.. .aaaaaaa. .aa...aa. .a..b..a. .a.bb..a. .abbbbaa. .aaaaaaa. aaaaaaaaa ........."},
 anvil={5,"......... ...aaaaaa aaaaaaaaa .aaaaaaa. ..aaaaa.. ...bbb... ..aaaaa.. .aaaaaaa. ........."},
 loom={5,".a.....a. .aaaaaaa. .ab.b.ba. .abbbaba. .abababa. .abababa. .aaaaaaa. .a.....a. ........."},
 fire={5,"....a.... ...aa.... ...a.a... ..aaba... .aabbbaa. ..abbba.. ...aaa... bb.....bb ..bbbbb.."},
 merchant={5,"...aaa... ..aaaaa.. .bbbbbbb. ...aa.... ..aaaaa.. ..abbba.. .aaabaa.. .aaaaaa.. ........."},
 grave={6,"...aaa... ..aaaaa.. .aaaaaaa. .aaabaaa. .aabbbaa. .aaabaaa. .aaaaaaa. aaaaaaaaa bbbbbbbbb"},
}
local tint={watchtower="EBB977",fishing_hut="E4B371",shelter="D58A57",ruin="FFCD77",snow="86CFFF",mine="DA9056",crypt="D7A469",fruit="FF586C",frozen="78CAFF",rooted="CB925D",petrified="E8B66D",cache="FFC46D",grave="BEC9DB",fire="FF7A3A",ancestral="D99B57",sacred="FFB65B"}
local accent={rooted="8FE866",ancestral="8CCA62",sacred="FF8799",fruit="BDF871",fishing_hut="58DBFF",grave="60EEDB",gate="7FCEE8",crypt="FFF1C5",furnace="FF833B"}
local function draw(o,kind)
 local spec=defs[kind]
 local ink={a=Color3.fromHex(tint[kind] or (if spec[1]==3 then "94DAED" else "F8CD79")),b=Color3.fromHex(accent[kind] or "FFF2CB")}
 local y=0
 for row in spec[2]:gmatch("%S+") do
  local i=1
  while i<=#row do
   local ch=row:sub(i,i)
   local j=i+1
   while j<=#row and row:sub(j,j)==ch do j+=1 end
   if ink[ch] then
    local r=Instance.new("Frame")
    r.BorderSizePixel=0; r.BackgroundColor3=ink[ch]; r.ZIndex=o.ZIndex+1
    r.Position=UDim2.fromScale(i/11,(y+1)/11); r.Size=UDim2.fromScale((j-i)/11,1/11)
    r.Parent=o
   end
   i=j
  end
  y+=1
 end
end
-- Priority, then world coordinates, keep the same representative while
-- panning. A cluster never changes its representative's true position.
local priorities={grave=1,exit=3,gate=4,deep=4,spawn=5,crypt=6,bed=7,sacred=8,ancestral=9,mine=25}
function M.layout(pins,w,h,full,span)
 local size=if full then math.clamp(math.floor(13+18*w/span+.5),14,22) else 16
 local gap=size+(if full then 5 else 2)
 local visible={}
 local limit=if full then 80 else 16
 table.sort(pins,function(a,b)
  if a.priority~=b.priority then return a.priority<b.priority end
  if a.u~=b.u then return a.u<b.u end
  if a.v~=b.v then return a.v<b.v end
  return a.kind<b.kind
 end)
 for _,pin in ipairs(pins) do
  local clash=false
  for _,other in ipairs(visible) do
   if math.abs(other.u-pin.u)*w<gap and math.abs(other.v-pin.v)*h<gap then
    other.cluster=true; clash=true; break
   end
  end
  if not clash and #visible<limit then
   pin.cluster=false; table.insert(visible,pin)
  end
 end
 return visible,size
end
function M.new(shade,layer,button,frame)
 local enabled=table.create(#groups,true)
 local toggle=button(shade,"Filtros",UDim2.fromOffset(85,28),UDim2.new(0,9,1,-32),25)
 local menu=frame(shade,UDim2.fromOffset(166,224),UDim2.new(0,9,1,-261),Color3.fromHex("262F2D"),25)
 menu.Visible=false
 toggle.Activated:Connect(function() menu.Visible=not menu.Visible end)
 shade:GetPropertyChangedSignal("Visible"):Connect(function() menu.Visible=false end)
 for i,name in ipairs(groups) do
  local b=button(menu,name,UDim2.new(1,-8,0,28),UDim2.fromOffset(4,3+(i-1)*31),26)
  b.TextSize=12
  local function paint()
   b.BackgroundColor3=Color3.fromHex(if enabled[i] then "426953" else "313B39")
   b.TextColor3=Color3.fromHex(if enabled[i] then "FFF3D4" else "A3A8A4")
   b.Text=(if enabled[i] then "✓  " else "–  ")..Language.text(name)
  end
  b.Activated:Connect(function() enabled[i]=not enabled[i]; paint() end)
  paint()
 end
 local pool,pins={},{}
 local api={enabled=enabled}
 function api.begin() table.clear(pins) end
 function api.pin(kind,u,v,priority)
  local spec=defs[kind]
  if not spec or not enabled[spec[1]] or u<0 or v<0 or u>1 or v>1 then return end
  table.insert(pins,{kind=kind,u=u,v=v,priority=priority or priorities[kind] or 10+spec[1]})
 end
 function api.finish(full,span)
  local visible,size=M.layout(pins,layer.AbsoluteSize.X,layer.AbsoluteSize.Y,full,span)
  for n,pin in ipairs(visible) do
   local o=pool[n]
   if not o then
    o=frame(layer,UDim2.fromOffset(size,size),UDim2.new(),Color3.fromHex("192324"),15)
    o.AnchorPoint=Vector2.new(.5,.5); pool[n]=o
   end
   if o.Name~=pin.kind then
    o:ClearAllChildren(); o.Name=pin.kind
    Instance.new("UICorner",o).CornerRadius=UDim.new(.29,0)
    draw(o,pin.kind)
    local badge=Instance.new("TextLabel")
    badge.Name="More"; badge.Size=UDim2.fromOffset(10,10); badge.Position=UDim2.new(1,-6,0,-4)
    badge.Text="+"; badge.Font=Enum.Font.GothamBold; badge.TextSize=12; badge.ZIndex=17
    badge.TextColor3=Color3.fromHex("192324"); badge.BackgroundColor3=Color3.fromHex("FFE3A0")
    Instance.new("UICorner",badge).CornerRadius=UDim.new(1,0); badge.Parent=o
   end
   o.More.Visible=full and pin.cluster
   o.Size=UDim2.fromOffset(size,size); o.Position=UDim2.fromScale(pin.u,pin.v); o.Visible=true
  end
  for i=#visible+1,#pool do pool[i].Visible=false end
 end
 return api
end
return M
