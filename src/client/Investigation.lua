return function(L,rows,docs,config)
    local db={known={},notes={{},{},{},{}},queue={},version=0,rows=rows,strain={0,0,0},tried={},blocked={},photos={},solved=false}
    db.config=config
    db.docs=docs
    local titles={"01 • 23:18","02 • 23:24","08 • 23:19","09 • 23:21"}
    local captions={L("Roteiro no balcão.","Script at the desk."),L("Roteiro ausente.","Script missing."),"CAM 02 / 08","CAM 02 / 09"}
    function db:sources(exclude)
        local evidence={}
        for _,r in ipairs(rows) do
            if r~=exclude and self.known[r.id] and not self.known[r.id.."+"] then
                local name=docs[3][r.who][1]:match("^%S+")
                table.insert(evidence,{id=r.id,title=r.exhibit and (config and not config.tutorial and r.topic or L("Registro de chaves","Key log")) or name.." • "..r.topic})
            end
        end
        return evidence
    end
    for i=1,4 do
        local folder=i<=2 and 1 or 2
        local j=(i-1)%2+1
        db.photos[i]={id=docs[folder][j][2],title=config and not config.tutorial and docs[folder][j][1] or titles[i],folder=folder,page=j}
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
            if r and r.proof and not self.known[r.id.."+"] then result[#result+1]={row=r,press=not r.exhibit} end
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
            if self.send and not self.known[p[2]] then
                if not self.started then self.started=true self.send("start",config.id) end
                self.send("read",i,j)
            end
            local n=(i-1)*2+j
            return self:record(p[2],4,p[3],config and not config.tutorial and (p[1].." • "..p[4].." "..p[5]) or captions[n])
        end
        return self:record(p[2],j,p[3],p[5].." "..p[4])
    end
    function db:challenge(r,proof)
        if self.solved or not self.known[r.id] or self.known[r.id.."+"] then return false end
        local valid=false
        for _,p in ipairs(self.photos) do if p.id==proof and self.known[proof] then valid=true end end
        for _,p in ipairs(self:sources()) do if p.id==proof and proof~=r.id then valid=true end end
        if not valid then return false end
        local i=r.who
        if self.blocked[i] or self.tried[r.id..proof] then return false end
        if self.send then self.send("answer",r.id,proof) end
        if proof~=r.proof then
            self.tried[r.id..proof]=true
            self.strain[i]=self.strain[i]+1
            if self.strain[i]>=3 then self.blocked[i]=true end
            return false
        end
        self.strain[i]=0
        return true
    end
    function db:reply(r,k)
        local i=r.who
        if self.blocked[i] then return L("Chega. A conversa acabou. Volte quando tiver investigado melhor.","Enough. We're done. Come back when you've done your homework.") end
        local line
        if config and not config.tutorial then
            line=L("Essa prova não contradiz o que acabei de dizer.","That evidence does not contradict what I just said.")
            if self.strain[i]>=2 then line=line..L(" Mostre algo concreto."," Show me something relevant.") end
            return line
        end
        if k=="early" and r.id=="door" then line=L("Mas a porta está fechada. É exatamente o que eu disse.","But the door is shut. That's exactly what I said.")
        elseif k=="before" or k=="after" then line=L("É uma foto do balcão. Onde é que eu apareço aí?","That's the counter. Where do you see me?")
        elseif k=="early" or k=="late" then line=L("Vejo um corredor. Como você sabe quem passou por lá?","I see a hallway. How do you know who went through it?")
        elseif k=="list" then line=L("É uma assinatura. O que isso prova sobre o que eu disse?","A signature? How does that disprove my story?")
        else
            for _,v in ipairs(rows) do
                if v.id==k then line=L("Você citou o depoimento sobre ","You quoted the statement about ")..v.topic..L(". Onde isso desmente o que falei?",". How does that disprove my answer?") end
            end
        end
        if self.strain[i]>=2 then return line..L(" Chega de perguntas. Mostre algo concreto."," No more questions. Show me something concrete.") end
        return line
    end
    function db:answer(r,press,proof)
        if self.solved or not self:ready(r) or self.blocked[r.who] then return false end
        if press then
            if not r.p or not self.known[r.id] or proof~=r.proof or not self.known[proof] then return false end

            return self:record(r.id.."+",r.who,L("Admitiu","Admission"),r.p)
        end
        if self.send then self.send("answer",r.id) end
        return self:record(r.id,r.who,r.q,r.a,r)
    end
    function db:readyReport()
        local k=self.known
        if config and not config.tutorial then
            if self:nextPhoto() then return false end
            for _,id in ipairs(config.required) do if not k[id] then return false end end
            return true
        end
        return self.consulted and not self:nextPhoto() and k.door and k.key and k["door+"] and k.list and k.watch and k.deadline and k["key+"] and k.sew
    end
    function db:closeCase(suspect)
        if self.solved or not self:readyReport() then return false end
        if self.send then self.send("close",suspect) end
        if config and not config.tutorial and suspect~=config.culprit then return false end
        self.solved=true
        return true
    end
    return db
end
