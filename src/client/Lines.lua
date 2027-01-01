return function(L)
 local rows={}
 local function add(id,who,needs,topic,q,a,mood,proof,p,exhibit)
    rows[#rows+1]={id=id,who=who,needs=needs,topic=topic,q=q,a=a,proof=proof,p=p,exhibit=exhibit,
      acting={answer={emotion=mood,sigh=id=="deadline"},press={emotion="startled",turn="weary"}}}
 end
 add("door",2,{},L("Porta","Door"),L("A porta ficou fechada?","Did the door stay shut?"),L("Fechada desde as onze. Aposto meu salário.","Shut since eleven. Bet my salary on it."),"firm","late",L("Ah… emprestei a chave 7. É a única que abre essa passagem. O nome está no registro.","Ah… I lent out key 7. The only one that opens that passage. The name is in the log."))
 add("list",2,{"door+"},L("Registro","Log"),L("Mostre o registro.","Show the log."),L("Chave 7 retirada às 23h20, devolvida às 23h23. A assinatura está aí.","Key 7 out at 23:20, back at 23:23. There's the signature."),"weary",nil,nil,"list")
 add("watch",1,{},L("Testemunho","Witness"),L("O que viu da coxia?","What did you see from the wings?"),L("Vi Davi sair da bilheteria com o roteiro debaixo do braço. Achei que fosse um ensaio!","I saw Davi leave the box office with the script under his arm. I thought it was a rehearsal!"),"anxious")
 add("deadline",1,{},L("Ensaio","Rehearsal"),L("Como foi o ensaio?","How was rehearsal?"),L("Sem figurino de novo! O diretor disse que só adiaria a estreia se faltasse o roteiro.","No costumes again! The director said only a missing script would delay opening night."),"weary")
 add("key",3,{},L("Chave","Key"),L("Pegou alguma chave?","Did you borrow a key?"),L("Eu? Nem encostei no chaveiro hoje.","Me? I never touched a key today."),"skeptical","list",L("Certo, usei a 7 na passagem. Só queria ganhar uma noite de trabalho…","Fine, I used number 7 in the passage. I just needed one more night to work…"))
 add("sew",3,{"key+"},L("Prazo","Deadline"),L("Por que mais uma noite?","Why another night?"),L("Rasguei o traje da Bia. Se a estreia fosse amanhã, daria tempo de consertar antes que me demitissem.","I tore Bia’s costume. If opening night moved to tomorrow, I could mend it before they fired me."),"anxious")
 return rows
end
