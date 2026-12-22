local RS=game:GetService("ReplicatedStorage")
local Selection=require(RS:WaitForChild("CosmeticSelection"))
local Cosmetics=require(RS:WaitForChild("CreatureCosmetics"))
-- The server places the tree warrior and confirms each action. Articulate
-- only its anchored, non-queryable scenery, leaving the pivot untouched.
local Run=game:GetService("RunService")
local Gui=game:GetService("GuiService")
local Shards=require(game:GetService("ReplicatedStorage"):WaitForChild("LocalShards"))
local folder=workspace:WaitForChild("AncestralEffects")
local rigs={}
local V,CF,rotate=Vector3.new,CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
local leaves={colors={Color3.fromRGB(122,183,69),Color3.fromRGB(192,220,93)},size=V(.055,.19,.31),speed=4,gravity=16,life=.61}
local function bind(m)
 if m.Name~="AncestralTreeWarrior" or not m:IsA("Model") or rigs[m] then return end
 local root=m.PrimaryPart
 if not root then return end
 local r={root=root,parts={},rest={},frames={},phase=0,move=0}
 for _,p in ipairs(m:GetChildren()) do
  if p~=root and p:IsA("BasePart") then
   table.insert(r.parts,p)
   table.insert(r.rest,root.CFrame:ToObjectSpace(p.CFrame))
  end
 end
 r.baseCount=#r.parts
 rigs[m]=r
end
folder.ChildAdded:Connect(bind)
folder.ChildRemoved:Connect(function(m) rigs[m]=nil end)
for _,m in ipairs(folder:GetChildren()) do bind(m) end

local function about(x,y,z,pitch,yaw,roll)
 return CF(x,y,z)*rotate(pitch,yaw,roll)*CF(-x,-y,-z)
end
local function smooth(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
local function pulse(age)
 return smooth(age/.085)*(1-smooth((age-.085)/.34))
end
local function pose(m,r,now,dt,base)
 local distance=if r.base then (base.Position-r.base.Position).Magnitude else 0
 -- Filter the uneven spacing of replicated positions before advancing gait.
 if distance>5 then r.base=nil; r.move=0; distance=0 end
 r.base=if r.base then r.base:Lerp(base,1-math.exp(-dt*28)) else base
 local moving=math.min(1,distance/(dt*12))
 r.move+=(moving-r.move)*(1-math.exp(-dt*13))
 r.phase=(r.phase+dt*15*r.move)%(2*math.pi)
 local stride=sin(r.phase)*r.move
 local breath=sin(now*2.8)
 local accent=if Gui.ReducedMotionEnabled then 0 else 1
 local birth=now-(m:GetAttribute("SproutAt") or 0)
 local grow=sin(math.clamp(birth/.54,0,1)*math.pi*2)*(1-smooth(birth/.54))*accent
 local punch=pulse(now-(m:GetAttribute("PunchAt") or 0))
 local spore=pulse(now-(m:GetAttribute("SporeAt") or 0))
 if not r.sprouted and birth>=0 then
  r.sprouted=true
  if birth<.33 then Shards.emit(base.Position+V(0,.5,0),leaves,7,V(0,4,0)) end
 end
 local height=.065*stride*stride+.022*breath*accent+.16*grow
 local trunk=r.base*CF(0,height,0)*about(0,.69,0,-.10*r.move-.24*punch+.12*spore,.11*stride+.31*punch,-.073*stride)
 local glance=sin(now*1.27)*.17*(1-r.move)*accent
 local head=trunk*about(0,1.92,0,.08*r.move+.14*punch+.17*spore,glance-.22*punch,.045*breath*accent)
 local fan=(.04*breath+.09*stride+.27*grow+.26*spore)*accent
 for i,p in ipairs(r.parts) do
  local rest=r.rest[i]
  local side=if rest.X<0 then -1 else 1
  local group=trunk
  if p.Name=="Leg" or p.Name=="RootFoot" then
   local swing=side*stride
   local lift=math.max(0,side*cos(r.phase))*r.move
   group=r.base*CF(0,.16*lift,-.37*swing)
   if p.Name=="Leg" then
    group=r.base*CF(0,.065*lift,0)*about(.38*side,.73,0,.57*swing,0,0)
   end
  elseif p.Name=="Bough" or p.Name=="Fist" then
   local press=if side>0 then 1.48*punch else -.43*punch
   group=trunk*about(side*.79,1.88,0,press-.52*stride*side+.33*spore,0,side*(.04*breath+.42*spore))
  elseif p.Name=="Head" or p.Name=="Eye" then
   group=head
  elseif p.Name=="Leaf" or p.Name=="Crown" then
   group=head*about(0,2.65,0,.7*fan,0,if p.Name=="Leaf" then side*fan else -.47*fan)
  end
  r.frames[i]=group*rest
 end
 workspace:BulkMoveTo(r.parts,r.frames,Enum.BulkMoveMode.FireCFrameChanged)
end

Run.RenderStepped:Connect(function(dt)
 local camera=workspace.CurrentCamera
 if not camera or not next(rigs) or dt<=0 then return end
 local now=workspace:GetServerTimeNow()
 for m,r in pairs(rigs) do
  if not r.root.Parent or m.Parent~=folder then rigs[m]=nil; continue end
  local skin=Selection.creature(m,"warrior"); local id=skin and skin.id
  if r.skin~=id then
   -- Keep the original rest pose even when equipping mid-stride.
   if r.ornaments then
    r.ornaments:Destroy()
    r.ornaments=nil
    for i=#r.parts,r.baseCount+1,-1 do
     r.parts[i],r.rest[i],r.frames[i]=nil,nil,nil
    end
   end
   Cosmetics.paint(m,skin)
   if skin then
    local ornaments=Instance.new("Folder")
    ornaments.Name="CompanionSkin"
    Cosmetics.decorate(ornaments,skin)
    for _,p in ipairs(ornaments:GetChildren()) do
     table.insert(r.parts,p)
     table.insert(r.rest,p.CFrame)
     p.CFrame=r.root.CFrame*p.CFrame
    end
    ornaments.Parent=m
    r.ornaments=ornaments
   end
   r.skin=id
  end
  local base=r.root.CFrame
  if (camera.CFrame.Position-base.Position).Magnitude<100 then
   pose(m,r,now,math.min(.1,dt),base)
  elseif r.base then
   for i,rest in ipairs(r.rest) do r.frames[i]=base*rest end
   workspace:BulkMoveTo(r.parts,r.frames,Enum.BulkMoveMode.FireCFrameChanged)
   r.base=nil; r.move=0
  end
 end
end)

