-- Fitted to the avatar's actual limb dimensions. No physics or collision on cosmetics.
local A={}
local function shell(model,limb,name,size,at,col,angle)
 local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Color=col; p.Material=Enum.Material.Fabric
 p.CFrame=limb.CFrame*CFrame.new(at)*CFrame.Angles(0,0,angle or 0)
 p.Anchored=false; p.Massless=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false; p.Parent=model
 local w=Instance.new("Weld"); w.Part0=limb; w.Part1=p; w.C0=limb.CFrame:ToObjectSpace(p.CFrame); w.Parent=p
 return p
end
local blue=Color3.fromRGB(54,112,184); local fur=Color3.fromRGB(202,224,235)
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
 local m=Instance.new("Model"); m.Name="WildsAccessories"; m:SetAttribute("Fit",signature); m.Parent=c
 for _,side in ipairs({"Left","Right"}) do
  local foot=limbs[side.."Foot"]; local hand=limbs[side.."Hand"]
  if boots and foot then
   local size=foot.Size; local r6=foot.Name:find(" Leg")~=nil; local y=if r6 then -size.Y*.32 else 0; local height=if r6 then size.Y*.42 else size.Y+.18
   shell(m,foot,"BlueBoot",Vector3.new(size.X+.18,height,size.Z+.24),Vector3.new(0,y,-.06),blue)
   local sole=shell(m,foot,"FurSole",Vector3.new(size.X+.25,.18,size.Z+.3),Vector3.new(0,-size.Y*.5+.05,-.06),fur)
   for j=-1,1 do local tuft=shell(m,foot,"FurTuft",Vector3.new(size.X*.34,.17,.22),Vector3.new(j*size.X*.34,-size.Y*.5+.02,-size.Z*.5-.08),fur); tuft.Shape=Enum.PartType.Ball end
   local emit=Instance.new("ParticleEmitter"); emit.Name="TrailBootDust"; emit.Enabled=false; emit.Rate=14; emit.Lifetime=NumberRange.new(.25,.5); emit.Speed=NumberRange.new(1,3); emit.SpreadAngle=Vector2.new(35,35); emit.EmissionDirection=Enum.NormalId.Back; emit.Color=ColorSequence.new(fur,blue); emit.Size=NumberSequence.new(.17,0); emit.Transparency=NumberSequence.new(.15,1); emit.Parent=sole
  end
  if gloves and hand then
   local size=hand.Size; local r6=hand.Name:find(" Arm")~=nil; local y=if r6 then -size.Y*.34 else 0; local h=if r6 then size.Y*.35 else size.Y+.1
   shell(m,hand,"BlueGlove",Vector3.new(size.X+.12,h,size.Z+.12),Vector3.new(0,y,0),Color3.fromRGB(83,139,188))
   shell(m,hand,"GloveCuff",Vector3.new(size.X+.18,.14,size.Z+.18),Vector3.new(0,y+h*.45,0),Color3.fromRGB(42,78,125))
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
end
local original=setmetatable({},{__mode="k"})
local active=setmetatable({},{__mode="k"})
function A.effects(c,boost,stealth)
 local m=c:FindFirstChild("WildsAccessories")
 if m then for _,p in ipairs(m:GetDescendants()) do if p:IsA("ParticleEmitter") and p.Enabled~=boost then p.Enabled=boost end end end
 -- Replicate actual transparency to all clients and preserve every original alpha.
 if not stealth and not active[c] then return end
 active[c]=if stealth then true else nil
 for _,p in ipairs(c:GetDescendants()) do
  if p:IsA("BasePart") or p:IsA("Decal") or p:IsA("Texture") then
   if stealth then
    if original[p]==nil then original[p]=p.Transparency end
    local alpha=original[p]+(1-original[p])*.7; if p.Transparency~=alpha then p.Transparency=alpha end
   elseif original[p]~=nil then p.Transparency=original[p]; original[p]=nil end
  end
 end
end
return A
