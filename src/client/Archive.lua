local S=require(script.Parent.Set)
local printPage=require(script.Parent.Print)

local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local function ease(x)
    x=math.clamp(x,0,1)
    return x*x*(3-2*x)
end
return function(room,files,L,cast,db)
    local data=db.docs or require(script.Parent.Case)(L)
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
            local image=printPage(sheet,page,i,j,#list,L,cast,false,db.config)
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
        db.paperFolder=i db.paperIndex=j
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
            dir=0 leaf=nil zoom=0 db.paperFolder=nil db.paperIndex=nil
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
    local input=game:GetService("UserInputService")
    local start,pointer
    local function began(o,processed)
        if processed or not camera or not db.deskInput or dir~=0 or pointer then return end
        local kind=o.UserInputType
        if kind~=Enum.UserInputType.Touch and kind~=Enum.UserInputType.MouseButton1 then return end
        pointer=o
        start=o.Position
    end
    local function ended(o)
        if not pointer or (pointer~=o and not (pointer.UserInputType==Enum.UserInputType.MouseButton1 and o.UserInputType==pointer.UserInputType)) then return end
        pointer=nil
        if not camera or not db.deskInput or dir~=0 then return end
        local dx,dy=o.Position.X-start.X,o.Position.Y-start.Y
        local threshold=math.clamp(camera.ViewportSize.Y*.055,22,52)
        if math.max(math.abs(dx),math.abs(dy))>=threshold then
            if not leaf then return end
            if math.abs(dy)>math.abs(dx) then putAway()
            else putAway((index-1+(dx<0 and 1 or -1))%#sheets[active]+1) end
        elseif not leaf then
            local ray=camera:ViewportPointToRay(start.X,start.Y)
            if ray.Direction.Y>=-.001 then return end
            for i,f in ipairs(files) do
                local hit=ray.Origin+ray.Direction*((f.Position.Y+.13-ray.Origin.Y)/ray.Direction.Y)
                local point=f:PointToObjectSpace(hit)
                if math.abs(point.X)<=.88 and math.abs(point.Z)<=1.36 then pick(i,1) return end
            end
        end
    end
    local down=input.InputBegan:Connect(began)
    local up=input.InputEnded:Connect(ended)
    return update,function() down:Disconnect() up:Disconnect() end,function()
        if not leaf then return false end
        if dir~=0 or target~=0 then return "moving" end
        if index<#sheets[active] or active==1 then return "next" end
        return "last"
    end,openFolder
end
