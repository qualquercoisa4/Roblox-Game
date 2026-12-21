-- Local architectural finishes. The original modules remain the sole source of
-- collision, snap, door hinges and foundations. This is also the viewport art.
local Art=require(script.Parent:WaitForChild("AtelierArt"))
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles
local M=Enum.Material
local themes={
 {"plank",M.WoodPlanks},{"bamboo",M.Wood},{"oriental",M.WoodPlanks},
 {"mushroom",M.SmoothPlastic},{"forest",M.Wood},{"living",M.Wood},
 {"brick",M.Brick},{"sandstone",M.Sandstone},{"glacier",M.Ice},
 {"bone",M.Slate},{"abyss",M.Slate},{"void",M.Basalt},
 {"marble",M.Marble},{"blackwood",M.WoodPlanks},{"gilded",M.Metal},
 {"ruby",M.Slate},{"ancestral",M.Wood},{"celestial",M.Marble},
}
local A={themes=themes}
local dark=Color3.new()
local white=Color3.new(1,1,1)
function A.decorate(model,item,live)
 if model:GetAttribute("AtelierDetailed")==item.id then return end
 local theme=themes[item.index]; if not theme then return end
 model:SetAttribute("AtelierDetailed",item.id)
 local base,trim,accent=Art.palette(item)
 base,trim,accent=Color3.fromHex(base),Color3.fromHex(trim),Color3.fromHex(accent)
 local kind=model:GetAttribute("AtelierBaseKind") or model.Name
 local suffix=kind:match("^[^_]+_(.+)$")
 local root=model:GetPivot()
 local mat=theme[2]; local style=theme[1]
 local light=if item.index==11 or item.index==12 or item.index==16 or item.index==18 then M.Neon else M.SmoothPlastic
 local parent=model
 local moving=nil
 local function piece(cf,size,col,material,name,class)
  local p=Instance.new(class or "Part"); p.Name=name or "KitDetail"
  p.Size=size; p.CFrame=cf; p.Color=col; p.Material=material or mat
  p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
  p:SetAttribute("Decor",true); p:SetAttribute("AtelierInlay",true); p:SetAttribute("Invisible",true)
  p.Parent=parent
  if live and moving then
   local weld=Instance.new("WeldConstraint"); weld.Part0=moving; weld.Part1=p; weld.Parent=p
   p.Massless=true; p.Anchored=false
  end
  return p
 end
 -- A common panel vocabulary on walls, doors, floors and sloping roofs. Each
 -- ornament is clipped to the individual solid rectangle, never to openings.
 local function panel(cf,w,h,compact,cover)
  if w<.45 or h<.45 then return end
  local function rect(x,y,ww,hh,col,material,angle,depth)
   if ww<=0 or hh<=0 then return end
   local a=angle or 0
   -- fit even diagonal trims inside narrow window jambs and door headers
   local wx=math.abs(math.cos(a))*ww+math.abs(math.sin(a))*hh
   local hy=math.abs(math.sin(a))*ww+math.abs(math.cos(a))*hh
   local fit=math.min(1,(w-2*math.abs(x)-.05)/wx,(h-2*math.abs(y)-.05)/hy)
   if fit<.16 then return end
   piece(cf*F(x,y,(depth or .10)*.5)*R(0,0,a),V(ww*fit,hh*fit,depth or .10),col,material)
  end
  local function diamond(x,y,sz,col,material)
   rect(x,y,sz,sz,col,material,math.pi/4,.16)
  end
  local function bar(x,y,u,v,col,width,material)
   local dx,dy=u-x,v-y
   rect((x+u)/2,(y+v)/2,math.sqrt(dx*dx+dy*dy),width,col,material,math.atan2(dy,dx),.14)
  end
  local b=base:Lerp(dark,.13)
  if cover then piece(cf*F(0,0,.018),V(w-.025,h-.025,.036),b,mat,"KitPanel") end
  local n=if compact then 3 else 5
  if style=="plank" or style=="blackwood" then
   local rows=if style=="blackwood" then n+1 else n
   for j=1,rows do rect(0,-h/2+(j-.5)*h/rows,w*.98,h/rows-.04,base:Lerp(trim,(j%3)*.08),mat,nil,.07) end
   for _,s in ipairs({-1,1}) do
    rect(s*w*.40,0,.14,h*.97,trim,M.Wood)
    if style=="blackwood" then diamond(s*w*.30,0,math.min(w,h)*.12,accent,M.Metal) end
   end
  elseif style=="bamboo" then
   for j=1,n+1 do rect(-w/2+(j-.5)*w/(n+1),0,w/(n+1)*.84,h*.96,base:Lerp(trim,(j%3)*.18),M.Wood,nil,.13) end
   for _,s in ipairs({-1,1}) do rect(0,s*h*.27,w*.99,.18,trim,M.Wood) end
  elseif style=="oriental" then
   rect(0,0,w*.85,h*.84,trim,M.SmoothPlastic,nil,.08)
   for _,s in ipairs({-1,1}) do
    rect(s*w*.36,0,.23,h*.89,base,M.Wood)
    rect(0,s*h*.34,w*.88,.23,base,M.Wood)
    rect(s*w*.19,0,.13,h*.67,base,M.Wood)
   end
   rect(0,0,w*.75,.14,base,M.Wood)
   diamond(0,0,math.min(w,h)*.16,accent,M.Metal)
  elseif style=="mushroom" then
   for _,s in ipairs({-1,1}) do
    rect(s*w*.25,0,w*.46,h*.90,base:Lerp(trim,.22),M.SmoothPlastic,nil,.09)
    diamond(s*w*.25,h*.24,math.min(w,h)*.18,trim,M.SmoothPlastic)
    diamond(s*w*.25,-h*.18,math.min(w,h)*.13,accent,M.SmoothPlastic)
   end
   rect(0,h*.42,w*.98,.22,trim,M.SmoothPlastic)
  elseif style=="forest" or style=="living" or style=="ancestral" then
   for _,s in ipairs({-1,1}) do
    bar(s*w*.4,-h*.43,s*w*.12,h*.42,trim,if style=="living" then .40 else .19,M.Wood)
    for j=1,2 do
     local y=-h*.28+(j-1)*h*.48; local x=s*w*.24
     rect(x,y,w*.20,h*.10,accent,M.LeafyGrass,-s*.6,.18)
     if style=="ancestral" then diamond(s*w*.37,y,math.min(w,h)*.09,trim,M.Metal) end
    end
   end
   if style=="living" then bar(-w*.13,-h*.44,w*.13,h*.43,base:Lerp(trim,.55),.29,M.Wood)
   elseif style=="ancestral" then diamond(0,0,math.min(w,h)*.19,accent,M.SmoothPlastic) end
  elseif style=="brick" or style=="sandstone" then
   local rows=if style=="brick" then n else 3
   local cols=if style=="brick" and not compact then 3 else 2
   for y=1,rows do
    local cw=w/cols; local ch=h/rows
    local shift=if style=="brick" and y%2==0 then cw*.5 else 0
    for x=0,cols do
     local lo=math.max(-w/2,-w/2+(x-1)*cw+shift)
     local hi=math.min(w/2,-w/2+x*cw+shift)
     if hi-lo>.14 then rect((lo+hi)/2,-h/2+(y-.5)*ch,hi-lo-.085,ch-.085,base:Lerp(trim,((x+y)%3)*.13),mat,nil,.10) end
    end
   end
   if style=="sandstone" then
    rect(0,h*.34,w*.90,.17,trim,M.Sandstone)
    diamond(0,0,math.min(w,h)*.17,accent,M.SmoothPlastic)
   end
  elseif style=="bone" then
   for _,s in ipairs({-1,1}) do
    for j=1,3 do
     local y=-h*.30+(j-1)*h*.30
     bar(s*w*.06,y,s*w*.43,y+h*.12,trim,.28,M.SmoothPlastic)
    end
   end
   rect(0,0,.26,h*.88,trim,M.SmoothPlastic)
   diamond(0,h*.36,math.min(w,h)*.13,accent)
  elseif style=="glacier" then
   -- Long ice slabs in alternating frost shades with faceted diagonal seams.
   for j=1,4 do
    local x=-w*.375+(j-1)*w*.25
    rect(x,0,w*.21,h*.91,base:Lerp(trim,(j%3)*.19),M.Ice,nil,.11)
    bar(x-w*.08,-h*.34,x+w*.08,h*.37,trim,.17,M.Ice)
   end
  elseif style=="abyss" then
   -- Saturated midnight-blue stone, cobalt ribs, pink crystal channels.
   for _,s in ipairs({-1,1}) do
    rect(s*w*.25,0,w*.44,h*.86,base:Lerp(trim,.16),M.Slate,nil,.09)
    bar(s*w*.40,-h*.34,s*w*.14,h*.34,trim,.22,M.SmoothPlastic)
    bar(s*w*.36,-h*.30,s*w*.14,h*.26,accent,.075,M.Neon)
   end
   diamond(0,0,math.min(w,h)*.20,trim,M.SmoothPlastic)
   diamond(0,0,math.min(w,h)*.105,accent,M.Neon)
  elseif style=="void" then
   -- Broken obsidian plates separated by purple angular channels.
   for _,s in ipairs({-1,1}) do
    rect(s*w*.24,s*h*.12,w*.42,h*.60,base:Lerp(dark,.18),M.Basalt,s*.18,.12)
    bar(s*w*.39,-h*.32,s*w*.12,h*.07,accent,.09,M.Neon)
    bar(s*w*.12,h*.07,s*w*.30,h*.39,trim,.13,M.SmoothPlastic)
   end
   diamond(0,0,math.min(w,h)*.15,accent,M.Neon)
  elseif style=="ruby" then
   rect(0,0,w*.88,h*.82,base:Lerp(trim,.09),M.Slate,nil,.09)
   for _,s in ipairs({-1,1}) do
    bar(s*w*.43,-h*.37,s*w*.16,h*.33,trim,.21,M.Metal)
    diamond(s*w*.32,-h*.12,math.min(w,h)*.14,base:Lerp(accent,.55),M.SmoothPlastic)
   end
   diamond(0,0,math.min(w,h)*.33,accent,M.SmoothPlastic)
   diamond(0,0,math.min(w,h)*.20,base:Lerp(white,.31),M.SmoothPlastic)
  elseif style=="marble" or style=="gilded" or style=="celestial" then
   rect(0,0,w*.88,h*.86,base:Lerp(white,.10),mat,nil,.08)
   for _,s in ipairs({-1,1}) do
    rect(s*w*.39,0,.23,h*.91,trim,M.Metal)
    rect(0,s*h*.37,w*.79,.19,trim,M.Metal)
    if style=="marble" then rect(s*w*.29,0,.10,h*.72,base:Lerp(dark,.20),M.Marble)
    else
     bar(s*w*.30,-h*.29,s*w*.10,h*.29,trim,.12,M.Metal)
     diamond(s*w*.24,h*.20,math.min(w,h)*.10,accent,light)
    end
   end
   if style~="marble" then diamond(0,0,math.min(w,h)*.23,accent,light) end
  end
 end
 local function vertical(x,y,w,h,z,cf)
  for _,s in ipairs({-1,1}) do panel((cf or root)*F(x,y,z*s)*R(0,if s<0 then math.pi else 0,0),w,h,w<7,true) end
 end
 local function band(p,y)
  local cf=p.CFrame*F(0,y,0); local size=p.Size
  piece(cf,V(size.X*1.12,.18,size.Z*1.12),trim,mat,"KitBand")
  if item.index>=9 or item.index==3 or item.index==6 then piece(cf*F(0,.13,0),V(size.X*1.05,.08,size.Z*1.05),accent,light) end
 end
 if suffix=="wall" then
  vertical(0,5.6,11.92,10.35,.426)
 elseif suffix=="door" or suffix=="doorframe" or suffix=="window" then
  local opening=if suffix=="window" then 6 else 5.92
  local w=(12.8-opening)/2
  for _,s in ipairs({-1,1}) do vertical(s*(opening/2+w/2),5.6,w-.38,10.4,.426) end
  local top=if suffix=="window" then 8.72 else 8.88
  vertical(0,(11.2+top)/2,opening-.06,11.2-top-.37,.426)
  if suffix=="window" then vertical(0,1.84,opening-.06,3.4,.426) end
  local leaf=model:FindFirstChild("DoorLeaf")
  if leaf and leaf.PrimaryPart then
   parent=leaf; moving=leaf.PrimaryPart
   vertical(2.86,4.36,5.60,8.40,.293,leaf:GetPivot())
   parent=model; moving=nil
  end
 elseif suffix=="foundation" or suffix=="roof" then
  local y=if suffix=="foundation" then 2.82 else .83
  if not kind:match("^stone_") and suffix=="roof" then y=.81 end
  panel(root*F(0,y,0)*R(-math.pi/2,0,0),12.6,12.6,false,true)
  for i=0,3 do
   local cf=root*R(0,i*math.pi/2,0)*F(0,y-.25,6.42)
   piece(cf,V(12.72,.16,.12),trim,mat,"KitEdge")
  end
 elseif suffix=="ramp" then
  local p=model:FindFirstChild("RampSurface")
  if p then panel(p.CFrame*F(0,p.Size.Y/2+.18,0)*R(-math.pi/2,0,0),p.Size.X-.10,p.Size.Z-.10,false,true) end
 elseif suffix=="stairs" then
  for _,p in ipairs(model:GetChildren()) do
   if p.Name=="Step" and p:IsA("BasePart") then
    piece(p.CFrame*F(0,p.Size.Y*.5+.04,0),V(p.Size.X-.12,.06,p.Size.Z-.06),base:Lerp(trim,.16),mat,"KitTread")
    piece(p.CFrame*F(0,p.Size.Y*.5-.075,-p.Size.Z*.5-.035),V(p.Size.X-.10,.16,.07),trim,mat,"KitNose")
   end
  end
 elseif suffix=="pillar" or suffix=="fence" or suffix=="gate" then
  local leaf=model:FindFirstChild("DoorLeaf")
  if leaf and leaf.PrimaryPart then
   parent=leaf; moving=leaf.PrimaryPart
   for _,p in ipairs(leaf:GetChildren()) do
    if p:IsA("BasePart") and p.Name=="GateRail" then
     for _,s in ipairs({-1,1}) do
      piece(p.CFrame*F(0,0,s*(p.Size.Z/2+.04)),V(p.Size.X*.92,.12,.075),if item.index==11 or item.index==12 then accent else trim,light,"KitGateTrim")
     end
    end
   end
   parent=model; moving=nil
  end
  for _,p in ipairs(model:GetChildren()) do
   if p:IsA("BasePart") and p.Name=="Post" then
    for _,s in ipairs({-1,1}) do band(p,s*p.Size.Y*.36) end
    for j=0,3 do
     local cf=p.CFrame*R(0,j*math.pi/2,0)*F(0,0,p.Size.Z/2+.035)
     piece(cf,V(p.Size.X*.27,p.Size.Y*.60,.07),if item.index==11 or item.index==12 then accent else trim,light,"KitFlute")
    end
   end
  end
 elseif suffix=="triangle" then
  -- Match the actual wedge silhouette with a thin duplicate; no phantom
  -- rectangular panel over the open upper half of the gable.
  local p=model:FindFirstChild("Triangle")
  if p then
   for _,s in ipairs({-1,1}) do
    piece(p.CFrame*F(s*(p.Size.X/2+.025),0,0),V(.05,p.Size.Y*.98,p.Size.Z*.98),base:Lerp(trim,.18),mat,"KitGable","WedgePart")
   end
  end
 end
end
return A
