-- Accessory shapes are shared by inventory models and fitted avatar equipment.
local A={}
local Items=require(script.Parent:WaitForChild("Items"))
local navy=Color3.fromRGB(30,58,104)
local blue=Color3.fromRGB(55,111,183)
local pale=Color3.fromRGB(173,208,231)
local fur=Color3.fromRGB(224,232,231)
local rubber=Color3.fromRGB(35,47,65)
local leather=Color3.fromRGB(89,116,135)
local metal=Color3.fromRGB(162,192,204)
local function component(model,limb,name,size,cf,col,material,shape)
 local p=Instance.new("Part"); p.Name=name; p.Size=Vector3.new(math.max(.035,size.X),math.max(.035,size.Y),math.max(.035,size.Z)); p.Color=col; p.Material=material or Enum.Material.Fabric
 p.Shape=shape or Enum.PartType.Block
 p.CFrame=if limb then limb.CFrame*cf else cf
 p.Anchored=limb==nil; p.Massless=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=model
 if limb then local w=Instance.new("Weld"); w.Part0=limb; w.Part1=p; w.C0=cf; w.Parent=p end
 return p
end
local function shell(model,limb,name,size,at,col,angle)
 return component(model,limb,name,size,CFrame.new(at)*CFrame.Angles(0,0,angle or 0),col)
end
local function boot(model,limb,basis,size)
 local w,h,d=size.X,math.max(size.Y,size.X*.65),size.Z
 local base=-size.Y*.5
 local function p(name,x,y,z,sx,sy,sz,col,mat,shape)
  return component(model,limb,name,Vector3.new(w*sx,h*sy,d*sz),basis*CFrame.new(w*x,base+h*y,d*z),col,mat,shape)
 end
 local sole=p("RubberTread",0,.08,-.09,1.20,.16,1.28,rubber,Enum.Material.SmoothPlastic)
 p("FurMidsole",0,.24,-.09,1.22,.22,1.28,fur)
 p("Toe",0,.48,-.23,1.12,.47,1.03,blue,Enum.Material.Fabric,Enum.PartType.Ball)
 p("Heel",0,.49,.27,1.04,.49,.53,navy)
 p("AnkleShaft",0,.92,.16,1.09,.76,.79,blue)
 p("AnkleCuff",0,1.33,.16,1.16,.17,.88,navy)
 p("Tongue",0,.93,-.25,.66,.71,.16,pale)
 for j=0,2 do
  p("Lace",0,.76+j*.18,-.36,.65,.047,.065,fur)
 end
 for _,side in ipairs({-1,1}) do
  p("SidePanel",side*.53,.79,.13,.075,.60,.55,navy)
  p("Eyelet",side*.34,1.13,-.36,.085,.09,.08,metal,Enum.Material.Metal)
  for j=0,3 do
   p("FurTuft",side*.54,.24,-.51+j*.27,.23,.23,.28,fur,Enum.Material.Fabric,Enum.PartType.Ball)
  end
 end
 for j=-2,2 do p("FrontFur",j*.21,.23,-.67,.25,.24,.24,fur,Enum.Material.Fabric,Enum.PartType.Ball) end
 if limb then
  local a=Instance.new("Attachment"); a.Name="TrailLeft"; a.Position=Vector3.new(-sole.Size.X*.43,0,sole.Size.Z*.42); a.Parent=sole
  local b=Instance.new("Attachment"); b.Name="TrailRight"; b.Position=Vector3.new(sole.Size.X*.43,0,sole.Size.Z*.42); b.Parent=sole
  local trail=Instance.new("Trail"); trail.Name="BootSpeedTrail"; trail.Attachment0=a; trail.Attachment1=b; trail.Enabled=false; trail.FaceCamera=true; trail.Lifetime=.23; trail.MinLength=.06; trail.LightEmission=.68
  trail.Color=ColorSequence.new(Color3.fromRGB(212,247,255),Color3.fromRGB(63,153,236)); trail.WidthScale=NumberSequence.new({
   NumberSequenceKeypoint.new(0,.32),NumberSequenceKeypoint.new(.16,.82),NumberSequenceKeypoint.new(1,0)
  }); trail.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.35),NumberSequenceKeypoint.new(.3,.24),NumberSequenceKeypoint.new(1,1)}); trail.Parent=sole
  local emit=Instance.new("ParticleEmitter"); emit.Name="TrailBootDust"; emit.Enabled=false; emit.Rate=16; emit.Lifetime=NumberRange.new(.22,.4); emit.Speed=NumberRange.new(3,6); emit.SpreadAngle=Vector2.new(32,28); emit.EmissionDirection=Enum.NormalId.Back; emit.LightEmission=.65; emit.Drag=2
  emit.Color=ColorSequence.new(Color3.fromRGB(232,247,255),Color3.fromRGB(75,166,236)); emit.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,.23),NumberSequenceKeypoint.new(.55,.15),NumberSequenceKeypoint.new(1,0)}); emit.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.04),NumberSequenceKeypoint.new(.55,.25),NumberSequenceKeypoint.new(1,1)}); emit.Parent=sole
 end
 return sole
end
local function glove(model,limb,basis,size,side)
 local w,h,d=size.X,size.Y,size.Z
 local teal=Color3.fromRGB(72,139,155)
 local function p(name,x,y,z,sx,sy,sz,col,mat,shape,roll)
  return component(model,limb,name,Vector3.new(w*sx,h*sy,d*sz),basis*CFrame.new(w*x,h*y,d*z)*CFrame.Angles(0,0,roll or 0),col,mat,shape)
 end
 local palm=p("Palm",0,.04,0,1.10,.80,1.10,teal)
 p("WristCuff",0,.53,0,1.18,.28,1.16,navy)
 p("WristBand",0,.54,-.61,1.13,.12,.13,leather)
 p("Clasp",side*.29,.54,-.69,.23,.18,.13,metal,Enum.Material.Metal)
 for j=0,3 do
  local x=-.39+j*.26; local len=if j==0 or j==3 then .31 else .39
  p("Finger",x,-.39,0,.26,len,1.01,teal,Enum.Material.Fabric,Enum.PartType.Ball)
  p("KnuckleGuard",x,-.25,-.57,.22,.24,.20,metal,Enum.Material.Slate,Enum.PartType.Ball)
 end
 p("Thumb",side*.59,-.09,0,.32,.51,.83,teal,Enum.Material.Fabric,Enum.PartType.Ball,side*.42)
 p("BackGuard",0,.06,-.59,.82,.36,.16,Color3.fromRGB(48,81,106),Enum.Material.Slate)
 p("GuardRidge",0,.06,-.69,.17,.35,.12,metal,Enum.Material.Metal)
 return palm
end
function A.icon(kind)
 local m=Instance.new("Model"); m.Name=kind
 for _,side in ipairs({-1,1}) do
  local basis=CFrame.new(side*.57,0,0)*CFrame.Angles(0,side*.15,0)
  if kind=="trail_boots" then boot(m,nil,basis,Vector3.new(.78,.64,1.03))
  else glove(m,nil,basis*CFrame.Angles(0,0,side*.14),Vector3.new(.81,.98,.45),side) end
 end
 m.PrimaryPart=m:FindFirstChildWhichIsA("BasePart")
 m.PrimaryPart.PivotOffset=m.PrimaryPart.CFrame:ToObjectSpace(CFrame.identity)
 return m
end
function A.apply(c,boots,gloves,cloak)
 local old=c:FindFirstChild("WildsAccessories")
 local limbs={}
 for _,side in ipairs({"Left","Right"}) do
  limbs[side.."Foot"]=c:FindFirstChild(side.."Foot") or c:FindFirstChild(side.." Leg")
  limbs[side.."Hand"]=c:FindFirstChild(side.."Hand") or c:FindFirstChild(side.." Arm")
 end
 local torso=c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso")
 local signature=tostring(boots)..tostring(gloves)..tostring(cloak)
 for _,name in ipairs({"LeftFoot","RightFoot","LeftHand","RightHand"}) do local limb=limbs[name]; signature..=if limb then tostring(limb.Size) else "-" end
 if torso then signature..=tostring(torso.Size) end
 if old and old:GetAttribute("Fit")==signature then return end
 if old then old:Destroy() end
 local m=Instance.new("Model"); m.Name="WildsAccessories"; m:SetAttribute("Fit",signature)
 for _,side in ipairs({"Left","Right"}) do
  local foot=limbs[side.."Foot"]; local hand=limbs[side.."Hand"]
  if boots and foot then
   local size=foot.Size; local r6=foot.Name:find(" Leg")~=nil
   boot(m,foot,CFrame.new(0,if r6 then -size.Y*.29 else 0,0),Vector3.new(size.X,if r6 then size.Y*.42 else size.Y,size.Z))
  end
  if gloves and hand then
   local size=hand.Size; local r6=hand.Name:find(" Arm")~=nil
   glove(m,hand,CFrame.new(0,if r6 then -size.Y*.33 else 0,0),Vector3.new(size.X,if r6 then size.Y*.34 else size.Y,size.Z),if side=="Left" then -1 else 1)
  end
 end
 if cloak and torso then
  local size=torso.Size; local length=size.Y*2.0
  for i=-2,2 do
   local width=size.X*.23
   shell(m,torso,"CloakFold",Vector3.new(width+.045,length-math.abs(i)*.12,.10),Vector3.new(i*width,-length*.5+size.Y*.43,size.Z*.5+.17+math.abs(i)*.07),Color3.fromRGB(30+math.abs(i)*5,53+math.abs(i)*5,94+math.abs(i)*6),i*.035)
  end
  shell(m,torso,"MantleCollar",Vector3.new(size.X+.15,.22,size.Z*.45),Vector3.new(0,size.Y*.43,size.Z*.36),Color3.fromRGB(43,67,110))
 end
 -- Finish setting properties before parenting, so stealth records the real original alpha.
 m.Parent=c
end
-- Strong per-character snapshot for the lifetime of a stealth activation. Weak
-- instance keys can disappear while Roblox still owns the actual descendant.
local active={}
local function eligible(p) return p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture") end
local function hide(state,p)
 if not eligible(p) or state.original[p]~=nil then return end
 local alpha=p.Transparency; state.original[p]=alpha
 p.Transparency=Items.cloakAlpha(alpha)
end
local function restore(state,p)
 local alpha=state.original[p]
 if alpha==nil then return end
 state.original[p]=nil
 pcall(function() p.Transparency=alpha end)
end
function A.clear(c)
 local state=active[c]; if not state then return end
 active[c]=nil
 for _,conn in ipairs(state.connections) do conn:Disconnect() end
 for p in pairs(state.original) do restore(state,p) end
end
local function begin(c)
 if active[c] then return end
 local state={original={},connections={}}; active[c]=state
 for _,p in ipairs(c:GetDescendants()) do hide(state,p) end
 table.insert(state.connections,c.DescendantAdded:Connect(function(p)
  -- Some equipment constructors assign the remaining properties after parenting.
  task.defer(function() if active[c]==state and p:IsDescendantOf(c) then hide(state,p) end end)
 end))
 table.insert(state.connections,c.DescendantRemoving:Connect(function(p) restore(state,p) end))
 table.insert(state.connections,c.Destroying:Connect(function() A.clear(c) end))
end
function A.effects(c,boost,stealth)
 local m=c:FindFirstChild("WildsAccessories")
 if m and m:GetAttribute("BoostOn")~=boost then
  m:SetAttribute("BoostOn",boost)
  for _,p in ipairs(m:GetDescendants()) do
   if p:IsA("Trail") or p:IsA("ParticleEmitter") then
    p.Enabled=boost
    if boost and p:IsA("ParticleEmitter") then p:Emit(6) end
    if not boost and p:IsA("Trail") then p:Clear() end
   end
  end
 end
 if stealth then begin(c) else A.clear(c) end
end
return A
