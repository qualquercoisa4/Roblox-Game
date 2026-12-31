-- Per-player, per-case knowledge. A line is committed only after it is displayed.
return function(L,rows,docs)
    local db={known={},notes={{},{},{},{}},queue={},version=0,rows=rows}
    local names={docs[3][1][1],docs[3][2][1],docs[3][3][1]}
    function db:ready(row)
        for _,key in ipairs(row.needs) do if not self.known[key] then return false end end
        return true
    end
    function db:options(i)
        local result={}
        for _,r in ipairs(rows) do
            if r.who==i and self:ready(r) and not self.known[r.id] then
                result[#result+1]={row=r,press=false}
            end
        end
        for _,r in ipairs(rows) do
            if r.who==i and r.p and self.known[r.id] and not self.known[r.id.."+"] then
                result[#result+1]={row=r,press=true}
            end
        end
        return result
    end
    function db:record(key,subjects,title,body)
        if self.known[key] then return false end
        local before={}
        for _,r in ipairs(rows) do before[r.id]=self:ready(r) end
        self.known[key]=true self.version=self.version+1 self.latest=subjects[1]
        local note={title=title,body=body,key=key}
        for _,i in ipairs(subjects) do table.insert(self.notes[i],1,note) end
        table.insert(self.queue,note)
        for _,r in ipairs(rows) do
            if not before[r.id] and self:ready(r) then return true end
        end
        return false
    end
    function db:answer(r,press)
        if not self:ready(r) then return false end
        if press and not (r.p and self.known[r.id]) then return false end
        local who={r.who}
        for _,id in ipairs(r.others) do who[#who+1]=id end
        local title=names[r.who]..(press and L(" • Pressão"," • Pressed") or "")
        return self:record(r.id..(press and "+" or ""),who,title,r.q.."\n“"..(press and r.p or r.a).."”")
    end
    local tags={shelf={4,1,2},lock={4},receipt={4},clock={4,1,2},phone={3},card={4,1,2,3},map={4},lia={1},rui={2},caio={3}}
    function db:read(i,j)
        local page=docs[i][j]
        local id=page[2]
        if self.known[id] then return end
        local extra=({receipt=" • 23:12 / 0471",clock=" • B-2 23:21:08 – 23:22:51"})[id] or ""
        return self:record(id,tags[id],L("Arquivo • ","File • ")..page[1],page[3]..extra.."\n"..page[4].."\n"..page[5])
    end
    return db
end
