return function(L)
    local rows={}
    local function add(id,who,needs,topic,q,a,mood,proof,p,exhibit)
        local acting={answer={emotion=mood,turn=mood=="firm" and "cautious" or nil},
            press={emotion="startled",turn="weary",sigh=id=="exit"}}
        rows[#rows+1]={id=id,who=who,needs=needs,topic=topic,q=q,a=a,acting=acting,proof=proof,p=p,exhibit=exhibit}
    end
    add("desk",1,{},L("Turno","Shift"),L("Quem ficou no balcão?","Who was at the desk?"),
        L("Eu. Ninguém me substituiu entre 23h18 e 23h24.","I was. Nobody covered for me between 23:18 and 23:24."),"firm","cover",
        L("Certo… Caio ficou lá por uns minutos. Eu precisava resolver uma coisa.","Fine… Caio covered for a few minutes. I had an errand."))
    add("bill",1,{},L("Caixa","Till"),L("Faltou dinheiro?","Was cash missing?"),
        L("O hóspede do 302 pagou em dinheiro. Caio disse que o valor não batia.","Room 302 paid in cash. Caio said the totals were off."),"cautious")
    add("badge",1,{"desk+"},L("Crachá","Badge"),L("Qual era seu crachá hoje?","Which badge did you wear?"),
        L("O 31, como ontem. Não troco de crachá durante o turno.","31, same as yesterday. I never switch badges mid-shift."),"anxious","list",
        L("Confundi os dias. Era o 17. Ficou preso à minha blusa o tempo todo.","Wrong day. It was 17. It stayed pinned to my blouse the entire time."))
    add("exit",1,{"badge+","door+"},L("Saída","Exit"),L("Por onde saiu?","Which way did you leave?"),
        L("Pela frente. Meu crachá não abriu a porta de serviço essa noite.","Out front. My badge never opened the service door tonight."),"firm","slip",
        L("Abri, sim. Procurem sob as toalhas. Ele mandou arrancar a folha do 302… escondi o livro inteiro.","Yes, I opened it. Look under the towels. He told me to tear out the page for 302… I hid the whole book."))
    add("copy",2,{"exit+"},L("Via carbono","Carbon copy"),L("Mostre a página do 302.","Show the page for 302."),
        L("Achei o livro no carrinho. A folha de cima sumiu… mas ficou a segunda via. Olhe quem recebeu o envelope.","Found the book in the cart. The top sheet is missing… but the carbon copy remains. Look who received the envelope."),"startled",nil,nil,"copy")
    add("bag",3,{"cash","exit+"},L("Envelope","Envelope"),L("Quem recolheu o dinheiro do 302?","Who collected the cash from 302?"),
        L("A Lia guardou tudo. Não recebi nenhum envelope dela hoje.","Lia kept it all. I never received an envelope from her today."),"firm","copy",
        L("A segunda via… Eu assinei. Tirei os 180 e pedi que ela destruísse a folha. Quando o livro sumiu, achei que tinha conseguido.","The carbon copy… I signed it. I took the 180 and told her to destroy the page. When the book vanished I thought she had."))
    add("door",2,{},L("Porta","Door"),L("Como foi a ronda?","How was the patrol?"),
        L("Tranquei a porta de serviço às 23h15. Ela ficou fechada até meia-noite.","I locked the service door at 23:15. It stayed shut until midnight."),"firm","late",
        L("A porta abriu uma vez. Desliguei o alarme para descansar. O leitor ainda imprime os acessos.","It opened once. I silenced the alarm for a nap. The reader still prints access logs."))
    add("cart",2,{},L("Carrinho","Cart"),L("Quem usa o carrinho?","Who uses the cart?"),
        L("Qualquer funcionário. Ele fica no corredor até a coleta da meia-noite.","Any staff member. It stays in the corridor until the midnight pickup."),"calm")
    add("slip",2,{"door+"},L("Leitor","Reader"),L("Mostre a fita do leitor.","Show the reader slip."),
        L("Aqui. O único acesso foi às 23h20, crachá 17. Só imprime quando a fechadura abre.","Here. Only one entry, at 23:20 with badge 17. It only prints when the lock opens."),"weary",nil,nil,"slip")
    add("cover",3,{},L("Turno","Shift"),L("Onde estava às 23h20?","Where were you at 23:20?"),
        L("Cobri a Lia no balcão das 23h19 às 23h23. Atendi um casal enquanto ela saiu.","I covered for Lia at the desk from 23:19 to 23:23. I helped a couple while she was out."),"cautious")
    add("cash",3,{},L("Caixa","Till"),L("Por que queria o livro?","Why did you need the book?"),
        L("Faltavam 180 reais no caixa. Queria comparar os recibos com os lançamentos do livro.","The till was 180 reais short. I wanted to compare the receipts with the ledger."),"anxious")
    add("list",3,{},L("Escala","Roster"),L("Mostre a escala de hoje.","Show tonight’s roster."),
        L("Cada turno tem uma distribuição diferente. Hoje assinaram assim. Lia, 17. Rui, 31. Eu, 24.","Assignments change each shift. Tonight Lia signed for 17, Rui for 31 and I took 24."),"firm",nil,nil,"list")
    return rows
end
