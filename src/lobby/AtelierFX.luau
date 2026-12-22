local RS=game:GetService("ReplicatedStorage")
local GuiService=game:GetService("GuiService")
local Effects=require(RS:WaitForChild("CosmeticEffects"))
local avatar=require(RS:WaitForChild("AtelierAvatar"))
local V,F,R=Vector3.new,CFrame.new,CFrame.Angles

local FX={}
function FX.preview(model,item)
 local renderer=Effects.renderer(model,52)
 model.Destroying:Connect(function() renderer:destroy() end)
 local animate=avatar(model)
 local kind=item.base
 local walk,run=kind=="step",kind=="run"
 local face=R(0,if run then 2.03 elseif walk then 2.58 else math.pi,0)
 local start,last=os.clock(),0
 local lastBurst=-1
 local period=if kind=="hit" then 1.55 else 2.55
 local time=0
 return function()
  local now=os.clock()-start
  local reduced=GuiService.ReducedMotionEnabled
  local dt=math.min(.1,now-last)*(if reduced then .55 else 1)
  last=now
  time+=dt
  local phase=time%period
  local u=math.clamp((phase-.45)/1.32,0,1)
  local fade,lift,lean=0,0,0
  if kind=="hit" then
   lean=if phase<.45 then 0 else math.exp(-12*(phase-.45))*(if reduced then .3 else 1)
  elseif kind=="spawn" then
   fade=1-math.min(1,u*2)
   lift=fade*1.25
  elseif kind=="death" then
   fade=math.min(1,u*3)*(1-math.clamp((phase-2)*3,0,1))
   lift=-fade*.75
  end
  renderer:update(dt)
  local foot,groundY=animate(time,face,walk,run,fade,lift,lean,reduced)
  if walk or run then
   if foot then renderer:emit(item,foot) end
  else
   local cycle=math.floor(time/period)
   if phase>=.45 and cycle~=lastBurst then
    lastBurst=cycle
    local at=if kind=="spawn" then V(0,groundY or -3,0)
     elseif kind=="hit" then V(0,.4,1) else Vector3.zero
    renderer:emit(item,F(at))
   end
  end
 end
end
return FX
