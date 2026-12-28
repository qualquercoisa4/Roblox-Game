-- Articulated linen figure. Only the hitbox and action times replicate.
local G=require(game.ReplicatedStorage:WaitForChild("FacetedGeometry"))
local folder=workspace:WaitForChild("WildsCreatures")
local V,F,A,C=Vector3.new,CFrame.new,CFrame.Angles,Color3.fromRGB
local linen,aged,black,gold,jade=C(227,205,160),C(168,136,95),C(43,34,32),C(233,169,52),C(23,101,108)
local rigs={}
local function build(m,root)
 local rig=Instance.new("Model");rig.Name="Guardião das Dunas";rig.Parent=workspace
 local function joint(name)
  local g=Instance.new("Model");g.Name=name;g.Parent=rig;g.WorldPivot=F();return g
 end
 local function shape(g,cf,sz,col)
  G.ellipsoid(g,cf,sz,col,7,4)
 end
 local function strip(g,cf,sz,col)
  local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.CastShadow=false
  p.Size=sz;p.CFrame=cf;p.Material=Enum.Material.SmoothPlastic;p.Color=col;p.Parent=g;return p
 end
 local torso=joint("Linho");local head=joint("Máscara")
 shape(torso,F(0,.6,0),V(3.45,3.8,1.94),aged)
 for i=0,6 do
  local w=2.3+.16*i
  strip(torso,F(0,-.8+i*.4,0)*A(0,0,(-1)^i*.07),V(w,.48,1.65),if i%2==0 then linen else aged)
 end
 strip(torso,F(0,1.75,0),V(3.6,.46,1.95),jade)
 strip(torso,F(0,1.53,0),V(3.45,.14,1.99),gold)
 strip(torso,F(0,1.19,-1)*A(0,0,.785),V(.75,.75,.2),gold)
 strip(torso,F(0,-.77,0),V(2.55,.45,1.85),gold)
 strip(torso,F(0,-1.4,-.95),V(.94,1.52,.13),jade)
 shape(head,F(),V(2.25,2.48,2.13),linen)
 strip(head,F(0,.04,-.88),V(1.94,.6,.42),black)
 for _,s in ipairs({-1,1}) do
  strip(head,F(s*.45,.06,-1.105)*A(0,0,s*.15),V(.55,.15,.1),gold).Material=Enum.Material.Neon
  strip(head,F(s*1.09,-.12,.2)*A(0,0,s*.13),V(.42,2.6,1.48),jade)
  for k=-1,1 do strip(head,F(s*(1.09-k*.07),k*.55,-.57),V(.5,.17,.12),gold) end
 end
 for i=1,3 do strip(head,F(0,-.24-i*.19,-.82)*A(0,0,.09*(-1)^i),V(1.92-i*.16,.26,.43),if i==2 then aged else linen) end
 strip(head,F(0,.62,0),V(2.4,.36,2.08),gold)
 strip(head,F(0,.7,-1.1)*A(0,0,.785),V(.48,.48,.19),jade)
 local legs,arms={},{}
 for _,s in ipairs({-1,1}) do
  for _,arm in ipairs({true,false}) do
   local g=joint(if arm then "Braço" else "Perna")
   if arm then arms[s]=g else legs[s]=g end
   local w=if arm then .89 else 1.08
   shape(g,F(0,-1.32,0),V(w,3.36,w),aged)
   for j=0,4 do strip(g,F(0,-.28-j*.55,0)*A(0,0,.13*(-1)^j),V(w,.48,w*.94),if j==3 then gold else linen) end
   strip(g,F(0,-2.91,-.18),V(w,.62,w+.36),aged)
   if arm then for k=-1,1 do strip(g,F(k*.28,-3.3,-.25),V(.2,.5,.33),linen) end end
  end
 end
 local cloth={}
 local showing=false
 local function bandage(hand,tip,age)
  if not tip or age<0 or age>1.27 then
   if showing then
    showing=false
    for _,piece in ipairs(cloth) do piece.Transparency=1 end
   end
   return
  end
  showing=true
  local release=math.clamp((age-.58)/.32,0,1)
  local pull=math.clamp((age-.93)/.34,0,1)
  local amount=(.09+.91*release)*(1-pull)
  local previous=hand
  for i=1,10 do
   local piece=cloth[i]
   if not piece then
    piece=strip(rig,F(hand),V(.5,.08,.1),if i==10 or i==3 then gold elseif i%2==1 then linen else aged)
    cloth[i]=piece
   end
   local f=i/10
   local offset=math.sin(f*math.pi)*(1-release+pull)
   local point=hand:Lerp(tip,f*amount)+V(0,offset*(.34*math.sin(age*17+f*5)-.75),0)
   local length=(point-previous).Magnitude
   piece.Transparency=if length>.01 then 0 else 1
   if length>.01 then
    piece.Size=V(.52,.09,length+.04)
    piece.CFrame=CFrame.lookAt((point+previous)*.5,point)*A(0,0,.38*math.sin(f*5+age*12))
   end
   previous=point
  end
 end
 local gui=Instance.new("BillboardGui");gui.Adornee=root;gui.Size=UDim2.fromOffset(150,26);gui.StudsOffset=V(0,5.7,0);gui.MaxDistance=105;gui.Parent=rig
 local label=Instance.new("TextLabel");label.BackgroundColor3=black;label.BackgroundTransparency=.2;label.Size=UDim2.fromScale(1,1);label.Font=Enum.Font.GothamBold;label.TextColor3=gold;label.TextSize=14;label.Parent=gui
 return {rig=rig,draw=function()
  local t=workspace:GetServerTimeNow()
  local roar=math.sin(math.pi*math.clamp((t-(m:GetAttribute("Roar") or 0))/1.35,0,1))
  local cast=math.sin(math.pi*math.clamp((t-(m:GetAttribute("Summon") or 0))/1.45,0,1))
  local age=t-(m:GetAttribute("LinenAt") or 0)
  local reach=math.clamp(age/.38,0,1)*(1-math.clamp((age-.93)/.34,0,1))
  local upright=math.clamp(root.CFrame.UpVector.Y,0,1)
  gui.Enabled=upright>.98 and not m:GetAttribute("Returning")
  local lift=math.sin(math.pi*math.clamp((t-(m:GetAttribute("Stomp") or 0))/.8,0,1))
  local stride=if m:GetAttribute("Motion")=="walk" then math.sin(t*7) else 0
  local strike=math.sin(math.pi*math.clamp((t-(m:GetAttribute("Strike") or 0))/.96,0,1))
  local cf=root.CFrame*F(0,.12*math.abs(stride),0)
  torso:PivotTo(cf*A(-strike*.25+roar*.22-lift*.16,stride*.12,0));head:PivotTo(cf*F(0,3+.04*math.sin(t*3),0)*A(.55*roar-.22*cast,0,0))
  for _,s in ipairs({-1,1}) do
   legs[s]:PivotTo(cf*F(s*.68,-.85+math.max(s,0)*lift,0)*A(s*stride*.55+math.max(s,0)*lift,0,0))
   local liftArm=.85*upright-s*stride*.32+strike*1.16+cast*1.55+roar*.85
   if s==1 then liftArm+=(math.pi*.5-liftArm)*reach else liftArm-=.68*reach end
   local arm=cf*F(s*1.94,1.69,0)*A(liftArm,-s*strike*.4,s*(.09*(1-reach)+roar*1.14+cast*.44))
   arms[s]:PivotTo(arm)
   if s==1 then bandage((arm*F(0,-3.3,0)).Position,m:GetAttribute("LinenTip"),age) end
  end
  label.Text="Múmia  •  "..tostring(math.ceil(m:GetAttribute("Health") or 0)).." / "..m:GetAttribute("MaxHealth")
 end}
end
local function register(m)
 if m:GetAttribute("CreatureKind")=="mummy" then rigs[m]={} end
end
folder.ChildAdded:Connect(register)
for _,m in ipairs(folder:GetChildren()) do register(m) end
game:GetService("RunService").RenderStepped:Connect(function()
 for m,v in pairs(rigs) do
  local root=m.PrimaryPart;local cam=workspace.CurrentCamera
  if not m.Parent or not root or not cam or (cam.CFrame.Position-root.Position).Magnitude>160 then
   if v.rig then v.rig:Destroy();rigs[m]={} end
   if not m.Parent then rigs[m]=nil end
  else
   if not v.rig then v=build(m,root);rigs[m]=v end
   v.draw()
  end
 end
end)

