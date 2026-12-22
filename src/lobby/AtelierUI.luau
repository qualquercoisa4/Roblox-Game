-- Client presentation only. The server has already committed the draw before reveal.
local RS=game:GetService("ReplicatedStorage")
local Style=require(RS:WaitForChild("WildsUI"))
local Players=game:GetService("Players")
local me=Players.LocalPlayer
local A=require(RS:WaitForChild("Atelier"))
local Skins=require(RS:WaitForChild("CosmeticVisuals"))
local View=require(RS:WaitForChild("AtelierView"))
local S=require(RS:WaitForChild("WildsSFX"))
local remote=RS:WaitForChild("WildsAccount")
local Run=game:GetService("RunService")
local input=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local preferences=game:GetService("GuiService")
local reduced=preferences.ReducedMotionEnabled
preferences:GetPropertyChangedSignal("ReducedMotionEnabled"):Connect(function()
 reduced=preferences.ReducedMotionEnabled
end)
local UI={}
local H=Color3.fromHex
local ink,tile,cream,mint,gold,muted=Style.ink,Style.tile,Style.cream,H("A6CBA2"),Style.brass,Style.muted
local palette={H("C6D4DC"),H("6FFF98"),H("60BAFF"),H("CD8BFF"),H("FFCB43"),H("FF5178")}
local trims={H("F2A55F"),H("D4E8F7"),gold}
local U=UDim2.fromOffset
-- Declare before button() so its callbacks close over this local state.
local phase="idle"
local function rect(parent,x,y,w,h,color,r,class)
 local q=Instance.new(class or "Frame")
 q.Position=U(x,y); q.Size=U(w,h); q.BorderSizePixel=0
 q.BackgroundTransparency=if color then 0 else 1
 q.BackgroundColor3=color or ink
 -- Flat silhouettes: reserve geometry for the actual 3D showcases.
 q.Parent=parent
 return q
end
local function rim(obj,col,opacity)
 local s=Instance.new("UIStroke"); s.Color=col; s.Transparency=opacity or .5
 s.ApplyStrokeMode=Enum.ApplyStrokeMode.Border; s.Parent=obj
end
local function fade(obj,a,b,angle)
 local g=Instance.new("UIGradient"); g.Color=ColorSequence.new(a,b); g.Rotation=angle or 90; g.Parent=obj
 return g
end
local function label(p,str,x,y,w,h,sz,col,left)
 local l=rect(p,x,y,w,h,nil,nil,"TextLabel")
 l.Text=str; l.Font=if sz>=22 then Style.title else Style.action; l.TextColor3=col or cream; l.TextScaled=true
 l.TextXAlignment=if left then Enum.TextXAlignment.Left else Enum.TextXAlignment.Center
 local lim=Instance.new("UITextSizeConstraint"); lim.MaxTextSize=sz; lim.Parent=l
 return l
end
local function button(p,str,x,y,w,h,bg,fg,fn,allowDuringPreview)
 local b=rect(p,x,y,w,h,bg,10,"TextButton"); b.Text=""
 if str~="" then label(b,str,6,2,w-12,h-4,16,fg) end
 b.Activated:Connect(function()
  -- A hidden list row can still receive Activated under an animated preview.
  -- Gate the action itself, regardless of which GuiButton Roblox hit-tested.
  if b.Parent and b.Active and (phase=="idle" or allowDuringPreview==true) then S.play("click"); fn() end
 end)
 return b
end
local function anim(o,d,props)
 local tw=Tween:Create(o,TweenInfo.new(d,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
 tw:Play()
 return tw
end
local function pct(n)
 return (string.format("%.2f",n/100):gsub("0+$",""):gsub("%.$",""):gsub("%.",",")).."%"
end
local function timing(duration,fn)
 local start=os.clock()
 repeat
  local t=math.min(1,(os.clock()-start)/duration)
  fn(t)
  if t>=1 then break end
  Run.RenderStepped:Wait()
 until false
end
local gui=Instance.new("ScreenGui")
gui.Name="Atelier"; gui.ResetOnSpawn=false; gui.Enabled=false; gui.DisplayOrder=38
gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling; gui.Parent=me:WaitForChild("PlayerGui")
local shade=rect(gui,0,0,1,1,ink)
shade.Size=UDim2.fromScale(1,1); shade.BackgroundTransparency=.17; shade.Active=true
local paper=rect(shade,0,0,1,1,ink,18)
paper.AnchorPoint=Vector2.new(.5,.5); paper.Position=UDim2.fromScale(.5,.5)
local scale=Instance.new("UIScale"); scale.Parent=paper
Style.rule(paper,U(0,0),UDim2.new(1,0,0,3),gold)
local root=rect(paper,0,0,1,1)
local data,onExit,pack
local category,boxIndex,bag=1,nil,false
local W,B,portrait
local pending
local render
local wearPending
local function active(item)
 return data and data.equipped and data.equipped[A.slot(item)]==item.id
end
local function resize()
 local size=gui.AbsoluteSize
 if size.X<1 or size.Y<1 then return end
 if phase=="idle" then
  portrait=size.Y>size.X
  W,B=if portrait then 396 else 740,if portrait then 604 else 404
  paper.Size=U(W,B)
 end
 if W then scale.Scale=math.min(1.4,(size.X-16)/W,(size.Y-16)/B) end
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
 if gui.Enabled then resize(); if phase=="idle" then render() end end
end)
local function close()
 if phase~="idle" then return end
 gui.Enabled=false; root:ClearAllChildren()
 if onExit then onExit() end
end
local function art(parent,x,y,size,spec)
 local holder=rect(parent,x,y,size,size)
 local frame,pose=View.new(holder,spec)
 return holder,pose,frame
end
local function header()
 label(root,if bag then "Coleção" else "Ateliê",17,8,111,40,24,gold,true)
 label(root,"♦ "..tostring(data and data.balance or "…"),W-276,12,89,32,17,mint)
 pack=button(root,if bag then "Loja" else "Inventário",W-181,8,116,40,tile,mint,function()
  bag=not bag; boxIndex=nil; render()
 end)
 
 button(root,"×",W-56,8,40,40,tile,cream,close)
end
local function sky(parent,color)
 local bg=rect(parent,0,0,W,B,H("FFFFFF"),18)
 bg.ClipsDescendants=true; bg.Active=true
 fade(bg,ink,color:Lerp(ink,.57),60)
 return bg
end
local function burst(stage,color,rank)
 if reduced then return end
 local center=Vector2.new(W/2,B*.44)
 for j=1,12+6*rank do
  local a=j*2.4
  local d=math.min(W,B)*(.24+.42*((j*17)%31)/31)
  local p=rect(stage,center.X,center.Y,3+j%5,if j%3==0 then 19 else 5,if j%4==0 then cream else color,2)
  p.Rotation=math.deg(a)+90
  anim(p,.44+j%7*.09,{Position=U(center.X+math.cos(a)*d,center.Y+math.sin(a)*d),BackgroundTransparency=1,Rotation=p.Rotation+135})
  game:GetService("Debris"):AddItem(p,1.15)
 end
end
local function backdrop(stage,color,rank)
 local rays=rect(stage,W/2,B*.44,0,0)
 for j=1,12 do
  local ray=rect(rays,0,0,W*1.6,if rank>4 then 22 else 12,color)
  ray.AnchorPoint=Vector2.new(.5,.5); ray.Rotation=j*15; ray.BackgroundTransparency=.83
  local g=Instance.new("UIGradient")
  g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.5,.12),NumberSequenceKeypoint.new(1,1)})
  g.Parent=ray
 end
 if not reduced then
  local spin=Tween:Create(rays,TweenInfo.new(32,Enum.EasingStyle.Linear,Enum.EasingDirection.In,-1),{Rotation=360})
  spin:Play()
 end
end
local pieceNames={foundation="Fundação",wall="Parede",window="Janela",door="Porta",roof="Piso / teto",ramp="Rampa",stairs="Escada",triangle="Parede triangular",pillar="Pilar",doorframe="Batente",fence="Cerca",gate="Portão"}
local function inspectBuild(item,paid)
 phase="inspect"
 root:ClearAllChildren()
 local color=palette[item.rank]
 local panel=rect(root,0,0,W,B,ink)
 local owned=data.cosmetics[item.id]~=nil
 label(panel,item.name,18,10,W-90,36,26,color,true)
 label(panel, A.ranks[item.rank].." · "..(if owned then "Receitas liberadas na bancada" else "Prévia do conjunto"),19,48,W-38,22,15,muted,true)
 button(panel,"×",W-56,10,40,40,tile,cream,function() phase="idle"; resize(); render() end,true)
 rect(panel,18,76,W-36,2,color)
 local scroll=rect(panel,14,86,W-28,B-158,nil,nil,"ScrollingFrame")
 scroll.ScrollBarThickness=5; scroll.ScrollBarImageColor3=color; scroll.CanvasSize=UDim2.new()
 local pieces=Skins.pieces(item)
 local cols=if portrait then 3 else 4
 local cellW=math.floor((W-42)/cols)
 local cellH=if portrait then 108 else 119
 for j,kind in ipairs(pieces) do
  local x=(j-1)%cols*cellW; local y=math.floor((j-1)/cols)*cellH
  local card=rect(scroll,x,y,cellW-6,cellH-6,tile)
  local spec=table.clone(item); spec.piece=kind
  local side=math.min(cellW-14,cellH-28)
  local holder,pose,frame=art(card,(cellW-6-side)/2,2,side,spec)
  if paid then
   frame.ImageTransparency=1
   local start=holder.Position
   if not reduced then holder.Position=start+U(0,14) end
   task.delay(if reduced then 0 else (j-1)*.045,function()
    if not card.Parent then return end
    anim(frame,.32,{ImageTransparency=0})
    anim(holder,.34,{Position=start})
   end)
  end
  local angle=0
  local tap=rect(card,0,0,cellW-6,cellH-6,nil,nil,"TextButton"); tap.Text=""
  tap.Activated:Connect(function()
   S.play("click"); angle+=math.pi/2; pose(angle,1)
  end)
  label(card,pieceNames[kind:match("^[^_]+_(.+)$")] or kind,3,cellH-27,cellW-12,20,13,cream)
 end
 scroll.CanvasSize=U(0,math.ceil(#pieces/cols)*cellH)
 label(panel,"Peças reais · toque para girar",12,B-67,W-24,20,13,muted)
 button(panel,if paid then "Guardar" else "Voltar",W/2-100,B-42,200,34,color,ink,function()
  phase="idle"; if paid then S.play("pickup") end; resize(); render()
 end,true)
 if paid then S.play("discover"); S.play("gem"..math.min(5,item.rank)) end
end
local function inspect(item,paid)
 if item.category==1 then inspectBuild(item,paid); return end
 phase="inspect"
 root:ClearAllChildren()
 local color=palette[item.rank]
 local reveal=sky(root,color)
 backdrop(reveal,color,item.rank)
 local modelTop=if portrait then 92 else 63
 local modelBottom=B-135
 local size=math.floor(math.min(W*.87,modelBottom-modelTop))
 local center=Vector2.new(W/2,(modelTop+modelBottom)/2)
 local holder,pose,frame=art(reveal,center.X,center.Y,size,item)
 holder.AnchorPoint=Vector2.new(.5,.5)
 local caption=if paid then (if data.cosmetics[item.id]>1 then "REPETIDO   ×"..data.cosmetics[item.id] else "NOVO") else "PRÉVIA"
 label(reveal,caption,14,10,100,20,13,cream,true)
 local rankY=if portrait then 52 else 19
 label(reveal,string.upper(A.ranks[item.rank]),W/2-135,rankY,270,32,27,color)
 for j=1,item.rank do
  local gem=rect(reveal,W/2+(j-(item.rank+1)/2)*14-3,rankY+36,6,6,color)
  gem.Rotation=45
 end
 label(reveal,item.name,14,B-130,W-28,35,28,cream)
 label(reveal,item.target,12,B-95,W-24,23,16,color)
 local slot=rect(reveal,W-181,8,116,40,ink,10)
 rim(slot,mint); label(slot,"Inventário",0,0,116,40,16,mint)
 if not paid then slot.Visible=false end
 local yaw,drag=0,nil
 local track=input.InputBegan:Connect(function(io)
  if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch then drag=io.Position.X end
 end)
 local move=input.InputChanged:Connect(function(io)
  if drag and (io.UserInputType==Enum.UserInputType.MouseMovement or io.UserInputType==Enum.UserInputType.Touch) then
   yaw-=(io.Position.X-drag)*.014; drag=io.Position.X
  end
 end)
 local stop=input.InputEnded:Connect(function(io)
  if io.UserInputType==Enum.UserInputType.MouseButton1 or io.UserInputType==Enum.UserInputType.Touch then drag=nil end
 end)
 frame.ImageTransparency=1
 anim(frame,.32,{ImageTransparency=0})
 local started=os.clock()
 pose(yaw,if reduced then 1 else .05)
 local idle=Run.RenderStepped:Connect(function()
  local t=os.clock()-started
  local ease=if reduced then 1 else math.min(1,t/.55)
  local zoom=1-(1-ease)^3+.12*math.sin(math.pi*ease)
  pose(yaw+(if reduced then 0 else .18*math.sin(t*1.5)-2.4*(1-ease)^3),math.max(.05,zoom))
  holder.Position=U(center.X,center.Y+(if reduced then 0 else 4*math.sin(t*2)+32*(1-ease)^2))
 end)
 if paid then
  S.play(if item.rank>=5 then "heavy" else "discover")
  S.play("gem"..math.min(5,item.rank))
  burst(reveal,color,item.rank)
  if item.rank>=4 then task.delay(.26,function() if reveal.Parent then S.play("gem5"); burst(reveal,color,2) end end) end
 end
 local collect
 collect=button(reveal,if paid then "Guardar" else "Voltar",W/2-102,B-62,204,47,color,ink,function()
  if phase~="inspect" then return end
  phase="flight"; collect.Active=false
  track:Disconnect(); move:Disconnect(); stop:Disconnect(); idle:Disconnect()
  if paid then
   S.play("bow")
   if not reduced then
    holder.ZIndex=10
    local nextSpark=0
    timing(.56,function(t)
     local pos=center:Lerp(Vector2.new(W-123,28),t*t)+Vector2.new(36,-86)*math.sin(t*math.pi)
     if t>=nextSpark then
      nextSpark=t+.055
      local spark=rect(reveal,pos.X,pos.Y,8,8,color,1)
      spark.Rotation=45
      anim(spark,.16,{BackgroundTransparency=1,Size=U(2,2)})
     end
     holder.Position=U(pos.X,pos.Y)
     local side=size*(1-.87*t*t)
     holder.Size=U(side,side); pose(yaw+2*t,1)
    end)
   end
   holder.Visible=false; S.play("pickup"); slot.BackgroundColor3=mint
   task.wait(.18)
  end
  phase="idle"; resize(); render()
 end,true)
end
local function openLid(item)
 local stage=pending.stage
 local pose=pending.pose
 local color=palette[item.rank]
 local rank=item.rank
 local display=pending.holder
 local center=pending.center
 display.Position=center
 pose(0,1)
 if rank==6 then
  local veil=rect(stage,0,0,W,B,H("060412"),16)
  veil.BackgroundTransparency=1
  if not reduced then anim(veil,.38,{BackgroundTransparency=.08}); task.wait(.52) end
  if not reduced then
   veil.Visible=false
   for j=-2,2 do
    for k=1,3 do
     local dx=j*17*k
     local crack=rect(stage,W/2+dx,B/2+23*k-58,3,30,color,1)
     crack.Rotation=-j*24+(-1)^k*18
    end
   end
   task.wait(.24)
  end
  S.play("crystalBreak")
  veil:Destroy()
 end
 local pulses=if reduced then 1 else math.min(rank+1,5)
 for j=1,pulses do
  S.play("gem"..j)
  display.BackgroundTransparency=1
  timing(if reduced then .12 else .21,function(t)
   if not reduced then
    pose(math.sin(t*math.pi*2)*.035*j,1+.06*math.sin(t*math.pi))
    display.Position=center+U(0,-j*1.6*math.sin(t*math.pi))
   end
  end)
 end
 S.play("chestOpen")
 -- A quiet opening still shows the hinge and the rarity tint.
 local frame=pending.frame
 local light=frame.Ambient
 local tint=color:Lerp(cream,.45)
 local emitted=false
 timing(if reduced then .38 else .66,function(t)
  local lift=1-(1-t)^3
  local glow=math.sin(math.pi*t)
  frame.Ambient=light:Lerp(tint,glow)
  if reduced then
   pose(0,1-.17*lift,lift)
  else
   pose(-.26*lift,1-.27*lift+.055*glow,lift+.055*math.sin(2*math.pi*t))
   display.Position=center+U(0,12*lift)
   if not emitted and t>=.22 then
    emitted=true
    burst(stage,color,rank)
   end
  end
 end)
 local flash=rect(stage,0,0,W,B,color,15); flash.BackgroundTransparency=1
 anim(flash,.18,{BackgroundTransparency=if reduced then .88 else .54})
 anim(frame,.19,{ImageTransparency=1})
 task.wait(.2)
 pending=nil
 inspect(item,true)
end
local function buy(index)
 if phase~="idle" or data.balance<A.boxes[index].cost then return end
 phase="wait"
 root:ClearAllChildren()
 local box=A.boxes[index]
 local stage=sky(root,trims[box.tier])
 local side=math.min(W*.84,B*.77)
 local holder,pose,frame=art(stage,(W-side)/2,(B-side)/2,side,box)
 label(stage,A.categories[box.category].."  /  "..A.tiers[box.tier],10,B-57,W-20,36,18,gold)
 local center=holder.Position
 pending={stage=stage,holder=holder,pose=pose,frame=frame,center=center}
 frame.ImageTransparency=1
 anim(frame,.22,{ImageTransparency=0})
 -- Keep the chest alive during the server round trip, without predicting a drop.
 task.spawn(function()
  local start=os.clock()
  while stage.Parent and phase=="wait" and not reduced do
   local t=os.clock()-start
   local rise=math.sin(t*3)
   holder.Position=center+U(0,-6*rise)
   pose(.11*rise,1+.035*rise)
   Run.RenderStepped:Wait()
  end
 end)
 S.play("equip")
 remote:FireServer("box",index)
 task.delay(9,function()
  if stage.Parent and phase=="wait" then
   label(stage,"Confirmando a compra…",10,14,W-20,28,15,cream)
   button(stage,"Fechar",W/2-54,B-55,108,43,tile,cream,function()
    if phase=="wait" then pending=nil; phase="idle"; close() end
   end,true)
  end
 end)
end
local function offer()
 local box=A.boxes[boxIndex]
 local color=trims[box.tier]
 local left=if portrait then 16 else 22
 local size=if portrait then 136 else 227
 local top=if portrait then 64 else 103
 button(root,"‹  Caixas",if portrait then 153 else left,59,108,37,tile,cream,function() boxIndex=nil; render() end)
 art(root,left,top,size,box)
 label(root,"Caixa de "..A.tiers[box.tier],if portrait then 150 else 10,if portrait then 100 else 301,if portrait then W-160 else 249,26,18,color)
 local ok=data.balance>=box.cost
 button(root,if ok then "Abrir   ♦ "..box.cost else "Faltam ♦ "..(box.cost-data.balance),if portrait then 151 else 25,if portrait then 138 else 338,if portrait then W-169 else 216,46,if ok then color else tile,if ok then ink else muted,function() buy(boxIndex) end)
 local x=if portrait then 14 else 274
 local y=if portrait then 205 else 59
 local width=W-x-15
 local step=if portrait then 60 else 51
 label(root,A.categories[category],x+4,y,width*.46,23,15,muted,true)
 label(root,"Toque para ver em 3D",x+width*.46,y,width*.54,23,13,mint)
 for j,item in ipairs(box.drops) do
  local col=if j==6 then muted else palette[j]
  local row=button(root,"",x,y+28+(j-1)*step,width,step-5,tile,col,function()
   if j<6 then inspect(item,false) end
  end)
  rect(row,1,7,4,step-19,col,2)
  if j<6 then
   label(row,item.name.."   ›",13,3,width-115,(step-9)*.51,16,cream,true)
   label(row,item.target,13,(step-6)*.51,width-110,(step-9)*.46,13,muted,true)
   label(row,A.ranks[j],width-95,4,88,17,13,col)
  else
   row.Active=false; row.AutoButtonColor=false
   label(row,"???",14,0,width-120,step-5,18,muted,true)
  end
  label(row,pct(item.weight),width-96,if j==6 then 0 else 20,89,if j==6 then step-5 else step-27,15,col)
 end
end
local function tabs()
 local step=(W-24)/5
 for j,name in ipairs(A.categories) do
  button(root,name,14+(j-1)*step,60,step-4,42,if category==j then mint else tile,if category==j then ink else cream,function()
   category=j; render()
  end)
 end
end
local function cards()
 local width=if portrait then W-28 else (W-48)/3
 local height=if portrait then 151 else 265
 for t,name in ipairs(A.tiers) do
  local id=(category-1)*3+t
  local box=A.boxes[id]
  local accent=trims[t]
  local card=button(root,"",14+(if portrait then 0 else (t-1)*(width+10)),115+(if portrait then (t-1)*(height+9) else 0),width,height,tile,cream,function()
   boxIndex=id; render()
  end)
  local bg=rect(card,1,1,width-2,height-2,Style.paper)
  rect(bg,0,0,width-2,3,accent)
  local side=if portrait then 150 else 182
  local x=if portrait then 151 else 0
  art(card,if portrait then 0 else (width-side)/2,if portrait then 0 else -3,side,box)
  label(card,name,x,if portrait then 24 else 170,width-x,29,22,accent)
  label(card,"♦ "..box.cost.."   ·   Ver itens  ›",x,if portrait then 70 else 211,width-x,31,16,cream)
 end
end
local function inventory()
 local scroll=rect(root,13,116,W-26,B-130,nil,nil,"ScrollingFrame")
 scroll.ScrollBarThickness=5; scroll.CanvasSize=UDim2.new(); scroll.ScrollBarImageColor3=mint
 local items={}
 for id,count in pairs(data.cosmetics) do
  local item=A.items[id]
  if item and item.category==category and count>0 then table.insert(items,item) end
 end
 table.sort(items,function(a,b)
  if a.rank==b.rank then return a.name<b.name end
  return a.rank>b.rank
 end)
 if #items==0 then label(scroll,"Coleção vazia nesta categoria",6,50,W-42,38,17,muted) end
 for j,item in ipairs(items) do
  local row=button(scroll,"",0,(j-1)*64,W-36,58,tile,cream,function()
   if not item.legacy then inspect(item,false) end
  end)
  row.Active=not item.legacy; row.AutoButtonColor=row.Active
  local col=palette[item.rank]
  local supported=A.supported(item)
  local isActive=supported and active(item)
  local target=if item.category==1 then "Conjunto de construção" else item.target
  label(row,item.name,14,4,W-183,25,17,col,true)
  label(row,target.."  ×"..data.cosmetics[item.id],14,29,W-183,21,13,muted,true)
  if supported then
   local btn=button(scroll,if wearPending==item.id then "Salvando…" elseif isActive then "Desativar" else "Ativar",W-153,(j-1)*64+8,108,42,if isActive then mint else Style.paper,if isActive then ink else cream,function()
    if wearPending then return end
    wearPending=item.id; remote:FireServer("wear",item.id,not isActive); render()
    task.delay(10,function() if wearPending==item.id then wearPending=nil; if gui.Enabled and phase=="idle" then render() end end end)
   end)
   btn.Active=wearPending==nil
  else
   label(row,if item.legacy then "Original" elseif item.category==1 then "Receitas" else "Prévia",W-154,6,110,42,14,muted)
  end
 end
 scroll.CanvasSize=U(0,#items*64)
end
render=function()
 root:ClearAllChildren()
 root.Size=U(W,B)
 header()
 if not data then label(root,"Carregando…",0,112,W,30,17,mint); return end
 if boxIndex then offer() else
  tabs()
  if bag then inventory() else cards() end
 end
end
function UI.show(collection,callback)
 if gui.Enabled then return end
 onExit=callback; bag=collection; boxIndex=nil
 gui.Enabled=true; resize()
 if W then render() end
end
function UI.update(view,kind,receipt)
 data=view
 if kind=="wear" then wearPending=nil; if receipt and receipt.error then S.play("invalid") else S.play("equip") end end
 if not gui.Enabled then return end
 if kind=="box" and pending and phase=="wait" then
  local item=A.items[receipt.id]
  if item then
   phase="opening"
   local ok,err=pcall(openLid,item)
   if ok then return end
   warn("Atelier presentation",err)
   bag=true; boxIndex=nil
  else S.play("invalid") end
  phase="idle"; pending=nil
  resize(); render()
  local message=label(root,"Consulte o inventário e o saldo.",12,8,W-24,38,16,cream)
  message.BackgroundTransparency=0
  game:GetService("Debris"):AddItem(message,1.6)
 elseif phase=="idle" and W then render() end
end
return UI
