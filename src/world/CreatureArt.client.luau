-- Client-side original-style creature art. No replicated decorative parts or physics joints on server.
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local G=require(RS:WaitForChild("FacetedGeometry"))
local folder=workspace:WaitForChild("WildsCreatures")
local localFolder=Instance.new("Folder"); localFolder.Name="LocalCreatureArt"; localFolder.Parent=workspace
local states={}
local function part(parent,name)
 local p=Instance.new("Part"); p.Name=name; p.Size=Vector3.new(.05,.05,.05); p.Transparency=1
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=parent; return p
end
local function v(x,y,z) return Vector3.new(x,y,z)*4 end
local function cf(x,y,z,rx,ry,rz) return CFrame.new(v(x,y,z))*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0)) end
local function group(model,name,offset)
 local p=part(model,name); p.CFrame=CFrame.identity
 return {root=p,offset=offset or CFrame.identity}
end
local function attach(group,at,size,col,detail,rx,ry,rz)
 local pose=CFrame.new(at)*CFrame.Angles(math.rad(rx or 0),math.rad(ry or 0),math.rad(rz or 0))
 local triangles=G.ellipsoid(group.root,pose,size,col,detail[1],detail[2])
 for _,t in ipairs(triangles) do
  for i=4,5 do
   local p=t[i]; local w=Instance.new("Weld"); w.Part0=group.root; w.Part1=p; w.C0=p.CFrame; w.Parent=p
   p.Massless=true; p.Anchored=false
  end
 end
end
local function makeHare(model,variant,high)
 local fur=if variant<.65 then Color3.fromHex("#95704d") else Color3.fromHex("#786657")
 local pale=Color3.fromHex("#dfc9a6"); local dark=fur:Lerp(Color3.new(0,0,0),.22)
 local detail=if high then {8,4} else {6,3}
 local small=if high then {6,3} else {4,2}
 local body=group(model,"Body",CFrame.identity)
 attach(body,v(0,.32,.08),v(.40,.50,.68),fur,detail,-12)
 attach(body,v(0,.25,-.12),v(.30,.37,.42),pale,detail)
 attach(body,v(0,.37,.40),v(.20,.21,.22),pale,small)
 local head=group(model,"Head",cf(0,.47,-.22))
 attach(head,v(0,.035,-.065),v(.34,.32,.35),fur,detail,-10)
 attach(head,v(0,-.035,-.22),v(.24,.17,.25),pale,small)
 attach(head,v(0,.003,-.337),v(.085,.066,.058),Color3.fromHex("#423031"),small)
 local ears,legs={},{}
 for _,side in ipairs({-1,1}) do
  attach(head,v(side*.145,.07,-.15),v(.072,.086,.078),Color3.fromHex("#231e1c"),small)
  if high then attach(head,v(side*.176,.095,-.17),v(.024,.026,.026),Color3.fromHex("#fff4da"),{4,2}) end
  local ear=group(model,"Ear",cf(side*.103,.27,.025,-13,0,side*-13))
  attach(ear,Vector3.zero,v(.115,.46,.14),fur,small)
  attach(ear,v(0,.01,-.053),v(.066,.34,.045),Color3.fromHex("#c79a92"),small)
  if high then attach(ear,v(0,.18,.005),v(.097,.09,.12),dark,small) end
  table.insert(ears,ear)
  local rear=group(model,"RearLeg",cf(side*.15,.27,.22))
  attach(rear,v(0,-.015,0),v(.21,.31,.33),fur,detail,-22)
  attach(rear,v(0,-.19,-.035),v(.13,.12,.28),dark,small)
  table.insert(legs,rear)
  local front=group(model,"FrontLeg",cf(side*.10,.24,-.22))
  attach(front,v(0,-.09,0),v(.10,.21,.11),fur,small)
  attach(front,v(0,-.19,-.048),v(.11,.10,.19),pale,small)
  table.insert(legs,front)
 end
 return {body=body,head=head,ears=ears,legs=legs}
end
local function makeSlime(model,variant,high)
 local color=Color3.fromHex("#75a84b"):Lerp(Color3.fromHex("#98bc5d"),variant*.65)
 -- One opaque low-poly body, no face, no sphere hidden inside.
 local triangles=G.ellipsoid(model,cf(0,.39,0),v(.94,.80,.94),color,if high then 10 else 6,if high then 5 else 3,0)
 return {triangles=triangles,squash=1,cf=nil}
end
local function destroy(state)
 if state.art then state.art:Destroy(); state.art=nil end
 if state.bar then state.bar:Destroy(); state.bar=nil end
end
local function build(state,high)
 destroy(state)
 local m=Instance.new("Model"); m.Name=state.kind.."Art"
 state.art=m
 state.detail=high
 state.rig=if state.kind=="slime" then makeSlime(m,state.variant,high) else makeHare(m,state.variant,high)
 local flash=Instance.new("Highlight"); flash.Name="HitFlash"; flash.Adornee=m; flash.DepthMode=Enum.HighlightDepthMode.Occluded; flash.FillColor=Color3.fromHex("#ffba93"); flash.FillTransparency=.27; flash.OutlineTransparency=1; flash.Enabled=false; flash.Parent=m; state.flash=flash
 m.Parent=localFolder
 local bar=Instance.new("BillboardGui"); bar.Name="CreatureHealth"; bar.Adornee=state.root; bar.Size=UDim2.fromOffset(68,15); bar.StudsOffsetWorldSpace=Vector3.new(0,if state.kind=="hare" then 3.1 else 2.2,0); bar.MaxDistance=55; bar.AlwaysOnTop=false; bar.Enabled=false; bar.Parent=m
 local bg=Instance.new("Frame"); bg.Size=UDim2.fromScale(1,.42); bg.BackgroundColor3=Color3.fromRGB(39,29,25); bg.BorderSizePixel=0; bg.Parent=bar
 local fill=Instance.new("Frame"); fill.BackgroundColor3=Color3.fromRGB(184,70,55); fill.BorderSizePixel=0; fill.Size=UDim2.fromScale(1,1); fill.Parent=bg
 local label=Instance.new("TextLabel"); label.Size=UDim2.fromScale(1,.58); label.Position=UDim2.fromScale(0,.42); label.BackgroundTransparency=1; label.TextColor3=Color3.fromRGB(250,240,220); label.TextStrokeTransparency=.3; label.Font=Enum.Font.GothamBold; label.TextSize=10; label.Parent=bar
 state.bar=bar; state.fill=fill; state.label=label
end
local function add(m)
 if not m:IsA("Model") or states[m] then return end
 local root=m:FindFirstChild("CreatureRoot")
 local kind=m:GetAttribute("CreatureKind")
 if root and (kind=="slime" or kind=="hare") then states[m]={model=m,root=root,kind=kind,variant=m:GetAttribute("FurVariant") or .4,pose=root.CFrame,phase=0,hop=0,pitch=0} end
end
for _,m in ipairs(folder:GetChildren()) do add(m) end
folder.ChildAdded:Connect(function(m) task.defer(add,m) end)
folder.DescendantAdded:Connect(function(p) if p.Name=="CreatureRoot" and p.Parent then add(p.Parent) end end)
folder.ChildRemoved:Connect(function(m) local e=states[m]; if e then destroy(e); states[m]=nil end end)
local lastLOD=0
local lastScan=0
Run.RenderStepped:Connect(function(dt)
 local camera=workspace.CurrentCamera; if not camera then return end
 local now=workspace:GetServerTimeNow()
 -- Only nearest visible creatures get full original tessellation. Remote creatures keep simplified facets.
 if os.clock()-lastLOD>.3 then
  lastLOD=os.clock()
  if lastLOD-lastScan>1 then lastScan=lastLOD; for _,m in ipairs(folder:GetChildren()) do add(m) end end
  local ranked={}
  for _,e in pairs(states) do if e.root.Parent then table.insert(ranked,{e=e,d=(e.root.Position-camera.CFrame.Position).Magnitude}) end end
  table.sort(ranked,function(a,b) return a.d<b.d end)
  local made=0
  for i,r in ipairs(ranked) do
   local high=i<=4 and r.d<55
   if r.d>145 then if r.e.art then destroy(r.e) end
   elseif made<2 and (not r.e.art or (r.e.detail~=high and (r.d<45 or r.d>65 or i>6))) then build(r.e,high); made+=1 end
  end
 end
 for m,e in pairs(states) do
  if not e.art or not e.root.Parent then continue end
  local target=e.root.CFrame
  local far=(target.Position-camera.CFrame.Position).Magnitude>70
  e.step=(e.step or 0)+dt
  if far and e.step<.065 then continue end
  local dt=e.step; e.step=0
  if (target.Position-e.pose.Position).Magnitude>20 then e.pose=target else e.pose=e.pose:Lerp(target,1-math.exp(-dt*18)) end
  local base=e.pose*CFrame.new(0,-e.root.Size.Y*.5,0)
  local motion=m:GetAttribute("Motion") or "idle"
  local hit=m:GetAttribute("HitAt"); local age=if type(hit)=="number" then now-hit else 100
  e.flash.Enabled=age>=0 and age<.19
  local hp,max=m:GetAttribute("Health"),m:GetAttribute("MaxHealth")
  e.bar.Enabled=type(hp)=="number" and type(max)=="number" and hp<max and hp>0 and age<6
  if e.bar.Enabled then e.fill.Size=UDim2.fromScale(math.clamp(hp/max,0,1),1); e.label.Text=string.format("%g / %g",math.floor(hp*10+.5)/10,max) end
  local rig=e.rig
  if e.kind=="slime" then
   local wanted=if age>=0 and age<.16 then .72 elseif motion=="crouch" then .76 elseif motion=="jump" then 1.13 elseif motion=="hurt" then .90 else 1
   rig.squash+=(wanted-rig.squash)*math.min(1,dt*12)
   local scale=Vector3.new(1/math.sqrt(rig.squash),rig.squash,1/math.sqrt(rig.squash))
   -- Each original triangle is transformed relative to the ground, never the hitbox.
   -- Recompute wedge geometry only when the shape actually changes. Rigid transforms use BulkMoveTo.
   local changed=not rig.cachedScale or math.abs(rig.cachedScale-rig.squash)>.018
   if changed then
    rig.parts=rig.parts or {}; rig.poses=rig.poses or {}; rig.frames=rig.frames or {}; table.clear(rig.parts); table.clear(rig.poses)
    for _,t in ipairs(rig.triangles) do
     G.placeTriangle(t[1]*scale,t[2]*scale,t[3]*scale,t[4],t[5])
     for i=4,5 do table.insert(rig.parts,t[i]); table.insert(rig.poses,t[i].CFrame) end
    end
    rig.cachedScale=rig.squash
   end
   if changed or not rig.lastBase or (base.Position-rig.lastBase.Position).Magnitude>.01 or base.LookVector:Dot(rig.lastBase.LookVector)<.9998 then
    for i,pose in ipairs(rig.poses) do rig.frames[i]=base*pose end
    workspace:BulkMoveTo(rig.parts,rig.frames,Enum.BulkMoveMode.FireCFrameChanged); rig.lastBase=base
   end
  else
   local moving=motion=="walk" or motion=="flee"
   if moving then e.phase+=dt*(if motion=="flee" then 12.5 else 8) end
   local hop=if moving then math.max(0,math.sin(e.phase))*(if motion=="flee" then .22 else .12)*4 else 0
   e.hop+=(hop-e.hop)*math.min(1,dt*14)
   local pitch=if moving then math.sin(e.phase)*.12 else 0
   e.pitch+=(pitch-e.pitch)*math.min(1,dt*12)
   local rigCF=base*CFrame.new(0,e.hop,0)*CFrame.Angles(e.pitch,0,0)
   rig.body.root.CFrame=rigCF
   local headCF=rigCF*rig.head.offset*CFrame.Angles(if moving then math.sin(e.phase)*.10 else 0,0,0)
   rig.head.root.CFrame=headCF
   for i,ear in ipairs(rig.ears) do
    local angle=if moving then -.32+math.sin(e.phase+i)*.16 else -.13+math.sin(now*3+i)*.065
    ear.root.CFrame=headCF*ear.offset*CFrame.Angles(angle,0,0)
   end
   for i,leg in ipairs(rig.legs) do leg.root.CFrame=rigCF*leg.offset*CFrame.Angles(if moving then math.sin(e.phase+(if i%2==0 then math.pi else 0))*.62 else 0,0,0) end
  end
 end
end)
