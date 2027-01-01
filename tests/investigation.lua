for _,pt in ipairs({true,false}) do
 local function L(a,b) if pt then return a else return b end end
 local rows=dofile("src/client/Lines.lua")(L)
 local docs=dofile("src/client/Case.lua")(L)
 local db=dofile("src/client/Investigation.lua")(L,rows,docs)
 local by={}
 for _,r in ipairs(rows) do by[r.id]=r end
 local answers={3,1,2}
 local proofs={"watch","sew","key+"}
 assert(not db:submit(answers,proofs))
 for _,p in ipairs(db.photos) do db:read(p.folder,p.page) end
 for _,id in ipairs({"watch","key","door"}) do db:answer(by[id],false) end
 assert(not db:challenge(by.key,"list"))
 assert(not db:challenge(by.door,"early"))
 assert(db:challenge(by.door,"late"))
 db:answer(by.door,true,"late")
 db:answer(by.list,false)
 assert(db:challenge(by.key,"list"))
 db:answer(by.key,true,"list")
 assert(not db:readyReport())
 db:answer(by.sew,false)
 assert(db:readyReport() and not db.solved)
 for i=1,3 do
  local k=proofs[i] proofs[i]=nil assert(not db:submit(answers,proofs))
  proofs[i]="list" assert(not db:submit(answers,proofs)) proofs[i]=k
 end
 for a=1,3 do for b=1,3 do for c=1,3 do
  if a~=3 or b~=1 or c~=2 then assert(not db:submit({a,b,c},proofs)) end
 end end end
 assert(db:submit(answers,proofs) and db.solved)
end
print("Report validation OK")
