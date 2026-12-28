-- Local warnings use the server's frozen geometry. The stationary perimeter
-- is the hit boundary. Inner light fills it as the impact deadline approaches.
local RS=game:GetService("ReplicatedStorage")
local event=RS:WaitForChild("WildsEnemyCast")
local Geo=require(RS:WaitForChild("FacetedGeometry"))
local player=game:GetService("Players").LocalPlayer
local Gui=game:GetService("GuiService")
local Run=game:GetService("RunService")
local V,F,A=Vector3.new,CFrame.new,CFrame.Angles
local Y=Vector3.yAxis
local active={}
-- Shadow, rim, and a silhouette for each element.
local colors={
 sap={"30813F","CAFF6A","splash"},ore={"704137","FFC58C","crag"},
 abyss={"442875","F082FF","spire"},sand={"963818","FFBB50","crag"},
 bone={"704A42","FFF1B9","fang"},ice={"2871BA","95F5FF","spire"},
 vine={"276346","99FF6F","thorn"},amber={"913A15","FF911F","fang"},
 echo={"453884","A8ADFF","pulse"},venom={"583578","CEFF43","fang"},
 honey={"A9550A","FFDC58","splash"},sun={"B44A17","FFDD71","obelisk"},
 bark={"66432E","A5F979","thorn"},
}
local function part(parent,cf,size,color,alpha)
 local p=Instance.new("Part")
 p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.CastShadow=false
 p.Material=Enum.Material.Neon; p.Color=color; p.Transparency=alpha
 p.Size=size; p.CFrame=cf; p.Parent=parent
 return p
end
local function band(parent,a,b,color,width)
 local mid=(a+b)*.5
 return part(parent,CFrame.lookAt(mid,b),V(width,.085,(a-b).Magnitude+.05),color,.13)
end
local function warning(c,z)
 local root=c.group
 local cf,size
 if z.radius then
  cf=F(z.at)*A(0,0,math.pi/2); size=V(.065,2*z.radius,2*z.radius)
  local n=if c.simple then 8 else 12
  local prev=z.at+Vector3.xAxis*z.radius
  for i=1,n do
   local a=i*math.pi*2/n
   local nextAt=z.at+V(math.cos(a),0,math.sin(a))*z.radius
   band(root,prev,nextAt,c.rim,.15)
   prev=nextAt
  end
 else
  cf=CFrame.lookAt(z.at,z.at+z.dir); size=V(z.width,.065,z.length)
  for _,sign in ipairs({-1,1}) do
   part(root,cf*F(sign*z.width/2,0,0),V(.14,.1,z.length),c.rim,.14)
   part(root,cf*F(0,0,sign*z.length/2),V(z.width,.1,.14),c.rim,.14)
  end
 end
 local base=part(root,cf,size,c.dark,.39)
 local glow=part(root,cf+Y*.05,size,c.rim,.86)
 if z.radius then base.Shape=Enum.PartType.Cylinder; glow.Shape=Enum.PartType.Cylinder end
 table.insert(c.fills,{glow=glow,size=size,circle=z.radius~=nil})
end
-- A low-poly pointed shaft with alternating lit and shaded faces. Its root
-- stays at the hit surface while the point punches up through the warning.
local function spike(c,at,angle,height,radius,bend)
 local sides=if c.shape=="obelisk" then 4 else 3
 local tip=at+V(math.cos(angle)*bend,height,math.sin(angle)*bend)
 local function foot(i)
  local a=angle+math.pi*2*i/sides
  return at+V(math.cos(a)*radius,-.12,math.sin(a)*radius)
 end
 for i=1,sides do
  local tri=Geo.triangle(c.group,foot(i-1),foot(i),tip,c.dark:Lerp(c.rim,if i==1 then .85 elseif i==2 then .48 else .18))
  if tri then
   for j=4,5 do
    local p=tri[j]
    table.insert(c.pieces,{part=p,cf=p.CFrame,offset=-Y*height})
   end
  end
 end
end
local function impact(c)
 c.hit=workspace:GetServerTimeNow()
 if c.simple then return end
 local heights={splash=1.6,crag=2.2,spire=4.1,fang=2.7,thorn=3.4,obelisk=5.4}
 for i,z in ipairs(c.zones) do
  local count=if z.radius then (if #c.zones>3 then 1 else 3) else math.clamp(math.floor(z.length/5),3,7)
  for j=1,count do
   local a=(j/count*math.pi*2)+i
   local at=if z.radius then z.at+V(math.cos(a),0,math.sin(a))*(if count==1 then 0 else z.radius*.52)
    else z.at+z.dir*z.length*((j-.5)/count-.5)
   if c.shape=="pulse" then
    local p=part(c.group,F(at)*A(0,a,.6),V(.18,2,.18),c.rim,0)
    table.insert(c.pieces,{part=p,cf=p.CFrame,offset=Y*2})
   else
    local h=heights[c.shape]*(.8+.2*math.sin(i*3+j)+.07*c.tier)
    local bend=if c.shape=="obelisk" then 0 elseif c.shape=="thorn" then 1.65 elseif c.shape=="splash" then 1.25 else .45
    spike(c,at,a,h,if c.shape=="crag" then 1.3 else .65,bend)
   end
   local shard=part(c.group,F(at+Y*.3)*A(a,.5,.8),V(.13,.57,.18),c.rim,.08)
   table.insert(c.sparks,{part=shard,cf=shard.CFrame,velocity=V(math.cos(a)*5,8+j%4,math.sin(a)*5)})
  end
 end
end
local function clear(id)
 local c=active[id]
 if c then c.group:Destroy(); active[id]=nil end
end
event.OnClientEvent:Connect(function(action,id,style,zones,deadline,duration,origin,tier,layer)
 if action=="cancel" then clear(id); return end
 if action=="impact" then
  local c=active[id]
  if c and not c.hit then impact(c) end
  return
 end
 local spec=colors[style]
 if not spec or action~="warn" then return end
 local hr=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 if not hr then return end
 local distance=(hr.Position-zones[1].at).Magnitude
 local detailed=0
 for _,cast in pairs(active) do if not cast.simple then detailed+=1 end end
 local c={group=Instance.new("Folder"),zones=zones,deadline=deadline,duration=duration,layer=layer,
  simple=Gui.ReducedMotionEnabled or distance>65 or detailed>=2,shape=spec[3],tier=tier,origin=origin,
  dark=Color3.fromHex(spec[1]),rim=Color3.fromHex(spec[2]),fills={},pieces={},sparks={},runes={}}
 c.group.Name="WildsWarning"; c.group.Parent=workspace
 for _,z in ipairs(zones) do warning(c,z) end
 if not c.simple then
  for i=1,tier+2 do
   c.runes[i]=part(c.group,F(origin),V(.28,.82,.28),c.rim,.1)
  end
 end
 active[id]=c
end)
Run.RenderStepped:Connect(function()
 if not next(active) then return end
 local now=workspace:GetServerTimeNow()
 for id,c in pairs(active) do
  if (player:GetAttribute("WildsLayer") or "surface")~=c.layer or player:GetAttribute("WildsTransition")
   or now>c.deadline+1.5 or (c.hit and now-c.hit>.48) then clear(id); continue end
  local progress=math.clamp(1-(c.deadline-now)/c.duration,0,1)
  local age=if c.hit then math.max(0,now-c.hit) else 0
  for _,f in ipairs(c.fills) do
   local t=if c.simple then 1 else .06+.94*progress
   f.glow.Size=f.size*(if f.circle then V(1,t,t) else V(t,1,1))
   f.glow.Transparency=if c.hit then .42+age else .88-.35*progress
  end
  for i,p in ipairs(c.runes) do
   local a=math.pi*2*i/#c.runes+progress*4
   p.CFrame=F(c.origin)*A(0,a,0)*F(1.8-progress,1+progress,0)*A(.3,0,.65)
   p.Transparency=if c.hit then 1 else .12
  end
  if c.hit then
   local fade=math.clamp((age-.16)/.32,0,1)
   for _,r in ipairs(c.pieces) do
    r.part.CFrame=r.cf+r.offset*(math.max(0,1-age/.12)^2+fade*.35)
    r.part.Transparency=fade
   end
   for _,s in ipairs(c.sparks) do
    s.part.CFrame=s.cf*A(age*8,age*5,0)+s.velocity*age-Y*(19*age*age)
    s.part.Transparency=fade
   end
  end
 end
end)
