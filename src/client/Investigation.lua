return function(L,rows,docs)
    local db={known={},notes={{},{},{},{}},queue={},version=0,rows=rows,trust=2,errors=0,photos={},solved=false}
    local titles={L("Balcão com livro","Book on desk"),L("Balcão vazio","Empty desk"),L("Câmera do saguão","Lobby camera"),L("Sob as toalhas","Under the towels")}
    local captions={
        L("Livro verde no balcão.","Green book on the counter."),
        L("O livro desapareceu.","The book disappeared."),
        L("Gravata vermelha. Carrinho amarelo.","Red tie. Yellow cart."),
        L("Rui encontra o livro sob as toalhas.","Rui finds the book under the towels.")}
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
            if r and not self.known[r.id.."+"] then result[#result+1]={row=r,press=true} end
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
            if r.id=="cargo" then self.solved=true end
            return self:record(r.id.."+",r.who,L("Admitiu","Admission"),r.p)
        end
        return self:record(r.id,r.who,r.q,r.a,r)
    end
    function db:goal()
        if self.solved then return L("Caso encerrado • Caio escondeu o livro para encobrir um desvio.","Case closed • Caio hid the book to cover up missing cash.") end
        if self.trust==0 then return L("Confiança esgotada. Reveja uma foto na mesa para recuperar 1 ponto.","Out of trust. Review a photo at the desk to regain 1 point.") end
        local p=self:nextPhoto()
        if p then return L("Quem levou o livro verde?  •  Veja as quatro fotos.","Who took the green book?  •  Inspect the four photos.") end
        if self.known["alibi+"] then return L("O que foi transportado? Confira a versão de Caio.","What was being carried? Check Caio’s story.") end
        return L("Quem empurrou o carrinho? Compare a roupa com a foto.","Who pushed the cart? Compare outfits with the photo.")
    end
    return db
end
