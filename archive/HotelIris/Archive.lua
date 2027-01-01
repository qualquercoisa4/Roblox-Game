local S=require(script.Parent.Set)
local printPage=require(script.Parent.Print)
local input=game:GetService("UserInputService")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local function ease(x)
    x=math.clamp(x,0,1)
    return x*x*(3-2*x)
end
local function intersect(ray,cf)
    local o=cf:PointToObjectSpace(ray.Origin)
    local d=cf:VectorToObjectSpace(ray.Direction)
    if math.abs(d.Z)<.0001 or o.Z*d.Z>=0 then return end
    return o-d*(o.Z/d.Z)
end
return function(room,files,L,cast,db)
    local data=require(script.Parent.Case)(L)
    local sheets={}
    local preload={}
    local function flat(i,height)
        return files[i]*C(0,height,0)*A(-pi/2,pi,0)
    end
    for i,list in ipairs(data) do
        sheets[i]={}
        for j,page in ipairs(list) do
            local sheet=S.part(room,"001-"..i.."-"..j,flat(i,.022+j*.011),V(1.56,2.145,.01),"f6efdb")
            sheet.CastShadow=false
            local image=printPage(sheet,page,i,j,#list,L,cast)
            if image then preload[#preload+1]=image end
            sheets[i][j]=sheet
        end
    end
    if #preload>0 then
        task.spawn(function()
            pcall(function() game:GetService("ContentProvider"):PreloadAsync(preload) end)
        end)
    end
    local camera,active,index,leaf,pending
    local t,dir,zoom,target=0,0,0,0
    local function pick(i,j)
        active,index,leaf=i,j,sheets[i][j]
        dir=1
    end
    local function putAway(nextIndex)
        pending=nextIndex
        target=0 dir=-1
    end
    local function advance()
        if dir~=0 or not leaf then return end
        if index<#sheets[active] then putAway(index+1)
        elseif active==1 then putAway({2,1})
        else putAway() end
    end
    local function turn(step)
        if dir~=0 or not leaf then return end
        if step==1 then advance()
        elseif index>1 then putAway(index-1)
        elseif active==2 then putAway({1,2})
        else putAway() end
    end
    local function tap(pos)
        if not camera or dir~=0 then return end
        local ray=camera:ViewportPointToRay(pos.X,pos.Y)
        if leaf then
            local p=intersect(ray,leaf.CFrame)
            if not p or math.abs(p.X)>.78 or math.abs(p.Y)>1.073 then putAway() return end
            if target~=0 then
                target=target==1 and 2 or 0
            elseif p.X>.26 then turn(-1)
            elseif p.X<-.26 then turn(1)
            else target=1 end
        else
            for i=1,3 do
                local p=intersect(ray,flat(i,.14))
                if p and math.abs(p.X)<.88 and math.abs(p.Y)<1.23 then pick(i,1) return end
            end
        end
    end
    local mouse=input.InputBegan:Connect(function(key,used)
        if used or not camera or dir~=0 then return end
        if key.UserInputType==Enum.UserInputType.MouseButton1 then tap(input:GetMouseLocation())
        elseif key.KeyCode==Enum.KeyCode.Left then turn(-1)
        elseif key.KeyCode==Enum.KeyCode.Right then turn(1)
        elseif key.KeyCode==Enum.KeyCode.Backspace and leaf then putAway() end
    end)
    local touch=input.TouchTap:Connect(function(points,used)
        if not used and #points==1 then tap(points[1]) end
    end)
    local function update(dt,cam)
        camera=cam
        if not leaf or not cam then return end
        t=math.clamp(t+dt*dir/(dir==1 and .72 or .48),0,1)
        zoom=zoom+(target-zoom)*(1-math.exp(-dt*17))
        local origin=flat(active,.022+index*.011)
        local extracted=origin*C(0,2.31*ease(t/.45),0)
        local size=cam.ViewportSize
        local ratio=size.X/size.Y
        local magnify=math.min(zoom,1)
        local height=math.max(2.96-1.61*magnify,(1.81-.19*magnify)/ratio)
        local dist=height/(2*math.tan(math.rad(cam.FieldOfView/2)))
        local offset=height*.078*(1-magnify)+(zoom-1.5)*2*math.max(0,1.11-height/2)*magnify
        local held=cam.CFrame*C(0,offset,-dist)*A(0,pi,0)
        local lift=ease((t-.45)/.55)
        leaf.CFrame=extracted:Lerp(held,lift)*A(0,0,.09*math.sin(pi*lift))
        if t==1 then
            if dir==1 then db:read(active,index) end
            dir=0 elseif t==0 then
            dir=0 leaf=nil zoom=0
            if pending then
                if type(pending)=="table" then pick(pending[1],pending[2]) else pick(active,pending) end
                pending=nil
            end
        end
    end
    local function openFolder(i,j)
        if i=="close" then
            if leaf and dir==0 then putAway() end
            return
        elseif i=="next" then advance() return end
        if camera and not leaf and dir==0 and sheets[i] then pick(i,j or 1) end
    end
    return update,function() mouse:Disconnect() touch:Disconnect() end,function()
        if not leaf then return false end
        if dir~=0 or target~=0 then return "moving" end
        if index<#sheets[active] or active==1 then return "next" end
        return "last"
    end,openFolder
end
