-- Cinematic copies only. Solve each link from its original pair of pivots,
-- independent of physics ownership, joint implementation and Animator timing.
local C=CFrame.new
local function key(name)
    return (name:gsub(" ",""):gsub("RigAttachment$",""))
end
return function(model)
    local root=model.HumanoidRootPart
    local graph,parts,anchors={}, {}, {}
    local function edge(a,b,x,y,name)
        if not a or not b or a==b then return end
        graph[a]=graph[a] or {}
        graph[b]=graph[b] or {}
        table.insert(graph[a],{b,x,y,name,false})
        table.insert(graph[b],{a,y,x,name,true})
    end
    for _,p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then
            parts[#parts+1]=p
            p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false
        elseif p:IsA("JointInstance") then
            edge(p.Part0,p.Part1,p.C0,p.C1,p:IsA("Motor6D") and key(p.Name) or nil)
        elseif p:IsA("AnimationConstraint") then
            local a,b=p.Attachment0,p.Attachment1
            if a and b then
                local name=a.Name:match("RigAttachment$") and key(a.Name) or key(p.Name)
                edge(a.Parent,b.Parent,a.CFrame,b.CFrame,name)
            end
        elseif p:IsA("WeldConstraint") and p.Part0 and p.Part1 then
            edge(p.Part0,p.Part1,p.Part0.CFrame:ToObjectSpace(p.Part1.CFrame),C())
        elseif p:IsA("Attachment") and p.Parent.Parent==model then
            anchors[p.Name]=anchors[p.Name] or {}
            table.insert(anchors[p.Name],p)
        elseif p:IsA("LuaSourceContainer") or p:IsA("Animator") then p:Destroy() end
    end
    for name,list in pairs(anchors) do
        if #list==2 and name:match("RigAttachment$") then
            local a,b=list[1],list[2]
            -- Traversal from root determines direction for attachment-only links.
            edge(a.Parent,b.Parent,a.CFrame,b.CFrame,key(name))
            graph[b.Parent][#graph[b.Parent]][5]=false
        end
    end
    for _,p in ipairs(parts) do
        if p.Parent:IsA("Accessory") then
            for _,a in ipairs(p:GetChildren()) do
                local pair=anchors[a.Name]
                if a:IsA("Attachment") and pair and pair[1] then
                    local b=pair[1]
                    edge(b.Parent,p,b.CFrame,a.CFrame)
                    break
                end
            end
        end
    end
    local order,seen,names={root},{[root]=true},{}
    local links={}
    local i=1
    while i<=#order do
        local parent=order[i]
        for _,v in ipairs(graph[parent] or {}) do
            local child,x,y,name,reverse=table.unpack(v,1,5)
            if not seen[child] then
                seen[child]=true order[#order+1]=child
                if name then names[name]=true end
                links[#links+1]={parent,child,C(x.Position),x.Rotation*y:Inverse(),name,reverse}
            end
        end
        i=i+1
    end
    for _,p in ipairs(parts) do
        if not seen[p] then
            assert(p.Parent~=model,"Disconnected body part: "..p.Name)
            local owner=model.Head
            links[#links+1]={owner,p,C(),owner.CFrame:ToObjectSpace(p.CFrame)}
        end
    end
    for _,name in ipairs({"Neck","RightShoulder","LeftShoulder","RightHip","LeftHip"}) do
        assert(names[name],"Missing joint "..name)
    end
    return function(base,rotations)
        root.CFrame=base
        for _,v in ipairs(links) do
            local r=rotations[v[5]] or C()
            v[2].CFrame=v[1].CFrame*v[3]*(v[6] and r:Inverse() or r)*v[4]
        end
    end
end
