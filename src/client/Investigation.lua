return function(L,rows,docs)
    local db={known={},notes={{},{},{},{}},queue={},version=0,rows=rows,trust=2,errors=0,photos={},solved=false}
    local titles={"01 • 23:18","02 • 23:24","08 • 23:19","09 • 23:21"}
    local captions={L("Livro no balcão.","Book at the desk."),L("Livro ausente.","Book missing."),"CAM 02 / 08","CAM 02 / 09"}
    function db:sources(exclude)
        local evidence={}
        for _,r in ipairs(rows) do
            if r~=exclude and self.known[r.id] and not self.known[r.id.."+"] then
                local name=docs[3][r.who][1]:match("^%S+")
                table.insert(evidence,{id=r.id,title=r.exhibit and (r.id=="list" and L("Escala do turno","Shift roster") or L("Fita do leitor","Reader slip")) or name.." • "..r.topic})
            end
        end
        return evidence
    end
    for i=1,4 do
        local folder=i<=2 and 1 or 2
        local j=(i-1)%2+1
        db.photos[i]={id=docs[folder][j][2],title=titles[i],folder=folder,page=j}
    end
    function db:nextPhoto()
        for _,p in ipairs(self.photos) do if not self.known[p.id] then return p end end
    end
    function db:ready(r)
        for _,k in ipairs(r.needs) do if not self.known[k] then return false end end
        return true
    end
    function db:options(i)
        local result={}
        if self.solved then return result end
        for _,r in ipairs(rows) do
            if r.who==i and self:ready(r) and not self.known[r.id] then
                result[#result+1]={row=r,press=false}
            end
        end
        -- The most recent claim comes first. Earlier claims remain challengeable on return.
        for _,note in ipairs(self.notes[i]) do
            local r=note.row
            if r and not self.known[r.id.."+"] then result[#result+1]={row=r,press=not r.exhibit} end
        end
        return result
    end
    function db:record(key,i,title,body,row)
        if self.known[key] then return false end
        local before={}
        for _,r in ipairs(rows) do before[r.id]=self:ready(r) end
        self.known[key]=true self.version=self.version+1 self.latest=i
        local note={title=title,body=body,key=key,row=row}
        table.insert(self.notes[i],1,note)
        table.insert(self.queue,note)
        for _,r in ipairs(rows) do
            if not before[r.id] and self:ready(r) then return true end
        end
        return false
    end
    function db:read(i,j)
        local p=docs[i][j]
        if i<3 then
            local n=(i-1)*2+j
            if self.trust==0 then self.trust=1 end
            return self:record(p[2],4,p[3],captions[n])
        end
        return self:record(p[2],j,p[3],p[5].." "..p[4])
    end
    function db:challenge(r,proof)
        if self.solved or not self.known[r.id] or self.known[r.id.."+"] or self.trust==0 then return false end
        local valid=false
        for _,p in ipairs(self.photos) do if p.id==proof and self.known[proof] then valid=true end end
        for _,p in ipairs(self:sources()) do if p.id==proof and proof~=r.id then valid=true end end
        if not valid then return false end
        if proof~=r.proof then
            self.trust=self.trust-1 self.errors=self.errors+1
            return false
        end
        return true
    end
    function db:answer(r,press,proof)
        if self.solved or not self:ready(r) then return false end
        if press then
            if not r.p or not self.known[r.id] or proof~=r.proof or not self.known[proof] or self.trust==0 then return false end
            if r.id=="exit" then self.solved=true end
            return self:record(r.id.."+",r.who,L("Admitiu","Admission"),r.p)
        end
        return self:record(r.id,r.who,r.q,r.a,r)
    end
    function db:goal()
        if self.solved then return L("Caso encerrado • Livro recuperado no carrinho.","Case closed • Book recovered in the cart.") end
        if self.trust==0 then return L("Confiança esgotada. Reveja uma foto na mesa para recuperar 1 ponto.","Out of trust. Review a photo at the desk to regain 1 point.") end
        local p=self:nextPhoto()
        if p then return L("Quem levou o livro verde?  •  Veja as quatro fotos.","Who took the green book?  •  Inspect the four photos.") end
        return L("Cruze os horários, os depoimentos e os objetos.","Compare the times, statements and objects.")
    end
    return db
end
