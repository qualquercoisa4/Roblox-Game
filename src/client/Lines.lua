-- id, speaker, prerequisites, acting (answer/press), question, testimony, optional follow-up, other subjects
return function(L)
    local rows={}
    local function add(id,who,needs,acting,q,a,p,others)
        rows[#rows+1]={id=id,who=who,acting=acting,needs=needs,q=q,a=a,p=p,others=others or {}}
    end
    add("desk",1,{},{answer={emotion="cautious"},press={emotion="anxious"}},
        L("O que aconteceu no balcão?","What happened at reception?"),
        L("O casal do 302 pediu outro quarto. Enquanto eu procurava a reserva, ouvi o elevador de serviço.","Room 302 wanted to move. While looking up the booking I heard the service lift."),
        L("Ele estava desligado. Confundi o barulho com as rodas do carrinho de toalhas. Uma delas chia.","It was out of order. It must have been the linen cart. One wheel squeaks."))
    add("report",1,{},{answer={emotion="anxious"},press={emotion="weary",sigh=true}},
        L("Quem descobriu o furto?","Who noticed the theft?"),
        L("Rui voltou pálido às 23h26. Pediu que eu esperasse antes de chamar a polícia.","Rui came back pale at 23:26. He asked me to wait before calling the police."),
        L("Foram seis minutos. Ele procurou uma coisa no bolso do casaco e depois foi ao corredor.","Six minutes. He felt around in his coat pocket, then went into the hall."),{2})
    add("book",1,{},{answer={emotion="calm"},press={emotion="cautious"}},
        L("Quem usa o livro de visitas?","Who uses the ledger?"),
        L("Eu registro as diárias em dinheiro. O gerente assina a folha no fim do turno.","I enter cash payments. The manager signs the page at the end of each shift."),
        L("Ontem Caio me pediu que deixasse duas linhas em branco. Achei que fossem reservas de última hora.","Yesterday Caio asked me to leave two lines blank. I assumed they were late bookings."),{3})
    add("round",2,{},{answer={emotion="calm"},press={emotion="firm"}},
        L("Descreva sua ronda.","Walk me through your patrol."),
        L("Às 23h17 o livro estava lá. Desci para verificar um alarme na garagem.","The ledger was there at 23:17. I went down to check a garage alarm."),
        L("O painel não acendeu. Foi um aviso pelo rádio. A pessoa usou o código antigo, sete curto.","The panel never lit up. It was a radio call. They used the old code, short seven."))
    add("spare",2,{},{answer={emotion="firm"},press={emotion="cautious"}},
        L("Onde ficou a reserva?","Where was the spare?"),
        L("No gancho do corredor. A chave B-2 tem uma fita vermelha no aro.","On the hall hook. Key B-2 has a red ribbon on its ring."),
        L("Na volta a fita estava úmida e o nó tinha mudado. Eu sempre dou dois nós.","When I got back the ribbon was damp. The knot was different. I always tie it twice."))
    add("shift",2,{},{answer={emotion="calm"}},
        L("Quem fechou o turno?","Who closed the shift?"),
        L("Lia ficou com a caixa de recibos. Caio saiu do café com um copo e um papel dobrado.","Lia kept the receipt box. Caio left the café with a cup and a folded slip."),nil,{1,3})
    add("laundry",3,{},{answer={emotion="firm",turn="cautious",at=.20},press={emotion="anxious"}},
        L("Onde estava às 23h21?","Where were you at 23:21?"),
        L("Na lavanderia… das 23h15 às 23h30. Fiquei esperando meu casaco secar.","In the laundry… from 23:15 to 23:30. I was waiting for my coat to dry."),
        L("Não havia funcionário. Deixei o casaco no carrinho 6, perto da porta. Ninguém me viu.","No attendant was there. I left my coat on cart 6 by the door. Nobody saw me."))
    add("audit",3,{},{answer={emotion="cautious"},press={emotion="firm"}},
        L("Por que levariam o livro?","Why take the ledger?"),
        L("Amanhã há uma auditoria. O livro é a única via das diárias em dinheiro. Pelo menos era o que eu achava.","We have an audit tomorrow. The book is the only copy of the cash entries. Or so I thought."),
        L("Lia às vezes põe papel-carbono sob as páginas. É contra o regulamento.","Lia sometimes puts carbon paper under the pages. It's against policy."),{1})
    add("access",3,{},{answer={emotion="firm"},press={emotion="anxious",sigh=true}},
        L("Quando foi ao arquivo?","Last visit to the archive?"),
        L("Faz uma semana. Nem sei onde Rui deixa a chave reserva.","A week ago. I don't even know where Rui keeps the spare."),
        L("Sim, eu assino as folhas. Lia traz o livro até minha mesa. Hoje ela não trouxe.","Yes, I sign the pages. Lia brings the ledger to my desk. Today she didn't."),{1})
    add("delay",2,{"report"},{answer={emotion="weary",sigh=true},press={emotion="cautious"}},
        L("Por que pedir que Lia esperasse?","Why ask Lia to wait?"),
        L("Porque eu devia ter levado a B-2 comigo. Já tinha tomado uma advertência.","I was supposed to keep B-2 on me. I already had a warning."),
        L("Procurei no bolso por hábito. Às 23h29 fui comprar café para trocar uma nota. O caixa lembra.","I checked my pocket out of habit. At 23:29 I bought coffee for change. The cashier remembers."))
    add("code",1,{"round+"},{answer={emotion="cautious"}},
        L("Quem conhece o código sete?","Who knows code seven?"),
        L("Rui e Caio fizeram o treinamento antigo. Eu entrei depois. Há um rádio no escritório da gerência.","Rui and Caio took the old training. I joined later. There's a radio in the manager's office."),nil,{2,3})
    add("radio",3,{"code"},{answer={emotion="firm"},press={emotion="anxious",sigh=true,turn="weary"}},
        L("Quem usou seu rádio?","Who used your radio?"),
        L("O rádio fica carregando. Qualquer um poderia ter entrado na minha sala.","It's usually charging. Anyone could have gone into my office."),
        L("Eu… fui eu que chamei Rui. Queria cinco minutos sem ninguém no corredor. Não era para ele se prejudicar.","I… I called Rui. I wanted five minutes alone in the hall. I didn't mean to get him in trouble."),{2})
    add("cart",2,{"desk+"},{answer={emotion="calm"},press={emotion="cautious"}},
        L("Qual carrinho faz barulho?","Which cart squeaks?"),
        L("O seis. Uma roda travou no tapete da garagem ontem. Ficou uma marca em meia-lua.","Six. A wheel caught on the garage rug yesterday. It left a crescent mark."),
        L("Na volta vi outra meia-lua na saída do arquivo. O risco ia até a lavanderia.","On my way back I saw another crescent at the archive exit. The track led to the laundry."))
    add("wheel",2,{"cart"},{answer={emotion="firm"},press={emotion="cautious"}},
        L("Como sabe que era o seis?","How do you know it was six?"),
        L("Fui eu que amarrei um cordão amarelo no puxador. Era para ninguém usar até o conserto.","I tied yellow cord to its handle so nobody would use it until it was fixed."),
        L("Só contei ao gerente onde deixei o carrinho. Ele queria saber se ainda dava para empurrar.","I only told the manager where I left the cart. He wanted to know if it still rolled."),{3})
    add("cord",3,{"wheel+","laundry+"},{answer={emotion="cautious",turn="startled",at=.81}},
        L("Viu o cordão amarelo?","Did you see the yellow cord?"),
        L("Tirei porque prendia na porta. Amarrei de novo quando devolvi o carrinho… eu disse devolvi?","I took it off because it caught in the door. I tied it back when I returned the cart… did I say returned?"))
    add("linen",1,{"cart","laundry+"},{answer={emotion="cautious"},press={emotion="firm"}},
        L("Quem recolhe o carrinho 6?","Who collects cart 6?"),
        L("Ninguém. Ele está fora de serviço. A chave do fundo falso fica com a gerência.","Nobody. It's out of service. Management keeps the key to its hidden compartment."),
        L("Era usado para guardar valores. Levante a bandeja de toalhas e vai ver a fechadura.","We used it to store valuables. Lift the towel tray to see the lock."))
    add("blue",1,{"lock","lia"},{answer={emotion="anxious",sigh=true},press={emotion="firm"}},
        L("Posso ver seu lenço azul?","May I see your blue scarf?"),
        L("Pode. A barra está descosturada. Prendi na gaveta dos recibos esta manhã.","Sure. The hem is torn. It caught on the receipt drawer this morning."),
        L("É de seda. O casaco de Caio é de lã azul. Dá para sentir a diferença.","It's silk. Caio wears blue wool. You can feel the difference."),{3})
    add("debt",2,{"rui"},{answer={emotion="firm"},press={emotion="weary",sigh=true}},
        L("Por que deve duas diárias?","Why do you owe two nights?"),
        L("Meu irmão dormiu aqui. Pedi que descontassem do salário. Não tirei nada do caixa.","My brother stayed here. I asked for a payroll deduction. I took nothing from the till."),
        L("Foi no quarto 108, na semana passada. Lia guardou o formulário amarelo.","Room 108, last week. Lia kept the yellow form."),{1})
    add("form",1,{"debt+"},{answer={emotion="calm"}},
        L("E o formulário do 108?","What about the 108 form?"),
        L("Está no envelope da folha de pagamento. As diárias do Rui somam R$ 240, já autorizados.","It's in the payroll envelope. Rui's nights total R$ 240, already approved."),nil,{2})
    add("copy",1,{"audit+"},{answer={emotion="anxious",turn="firm"},press={emotion="cautious"}},
        L("Você fez uma cópia?","Did you make a copy?"),
        L("Fiz. Depois da advertência eu queria conseguir provar o que entregava ao gerente.","I did. After that warning I wanted proof of what I handed over to the manager."),
        L("Guardei o carbono na gaveta. As duas últimas entradas são de R$ 430 cada, quartos 204 e 205.","I kept the carbon copy in the drawer. The last two entries are R$ 430 each, rooms 204 and 205."))
    add("blank",3,{"book+"},{answer={emotion="cautious"},press={emotion="anxious"}},
        L("Por que deixar duas linhas?","Why leave two lines?"),
        L("Dois quartos iam ser cancelados. Pedi para não lançar nada antes da confirmação.","Two rooms were due to be cancelled. I asked her to wait for confirmation."),
        L("O 204 e o 205. Devolvi tudo em dinheiro. Não pedi assinatura de ninguém.","204 and 205. I refunded everything in cash. I didn't ask anyone to sign."))
    add("guests",1,{"blank+","copy+"},{answer={emotion="firm"},press={emotion="cautious"}},
        L("Os hóspedes foram embora?","Did those guests leave?"),
        L("Não. O casal do 302 queria o 204. Liguei para lá e o hóspede atendeu às 23h22.","No. The couple in 302 wanted 204. I called that room and the guest answered at 23:22."),
        L("Os dois quartos pagaram em dinheiro. Entreguei o envelope a Caio antes de fechar o caixa.","Both rooms paid cash. I handed Caio the envelope before closing the till."),{3})
    add("money",3,{"guests+","caio","phone"},{answer={emotion="weary",sigh=true,turn="anxious"}},
        L("Onde estão os R$ 860?","Where is the R$ 860?"),
        L("Eu usei o dinheiro… para cobrir uma dívida. Ia repor antes da auditoria. A diretoria adiantou a conferência.","I used the cash… to settle a debt. I meant to replace it before the audit. Management moved it up."))
    add("bin",2,{"receipt"},{answer={emotion="firm"}},
        L("Quando esvaziou o cesto?","When was the bin emptied?"),
        L("Às 23h. Troquei o saco. O que estava lá dentro foi jogado depois disso.","At eleven. I changed the bag. Anything inside went in after that."))
    add("slip",3,{"receipt","card","access","bin"},{answer={emotion="startled",turn="anxious"},press={emotion="weary",sigh=true}},
        L("Como o 0471 foi parar lá?","Why was 0471 in the bin?"),
        L("É meu cartão. Talvez eu tenha dado o recibo a alguém… não, espere.","That's my card. Maybe I gave the receipt to someone… no, wait."),
        L("Entrei, sim. Usei a B-2. Joguei o recibo no cesto por hábito.","Yes, I went in. I used B-2. I tossed the slip into the bin out of habit."))
    add("minute",2,{"clock","map","round"},{answer={emotion="firm"}},
        L("Dava para voltar às 23h21?","Could you return at 23:21?"),
        L("Não. Saí da garagem às 23h25. No caminho passei por Caio. Ele esfregava o punho.","No. I left the garage at 23:25. I passed Caio on my way back. He was rubbing his cuff."),nil,{3})
    add("paint",3,{"minute","phone","lock"},{answer={emotion="weary",sigh=true}},
        L("Que tinta era aquela?","What paint was it?"),
        L("Verde. Peguei na capa. Tentei lavar o punho e a fita da chave juntos.","Green. It came off the cover. I tried washing my cuff and the key ribbon together."))
    add("knot",2,{"paint","spare+"},{answer={emotion="cautious"}},
        L("A fita ainda estava no aro?","Was the ribbon still attached?"),
        L("Estava. Tinha um fiapo verde preso no nó novo. Guardei a fita na gaveta da portaria.","Yes. A green fleck was caught in the new knot. I put the ribbon in the gatehouse drawer."))
    add("route",3,{"linen","cart+","slip+","radio+","cord"},{answer={emotion="anxious"},press={emotion="weary",sigh=true}},
        L("O que levou no carrinho 6?","What did you move in cart 6?"),
        L("Um livro verde chama atenção no corredor. Sob as toalhas ninguém olha.","A green ledger stands out in the corridor. Nobody looks under the towels."),
        L("Abri o compartimento com a chave do escritório. Deixei o livro lá dentro e levei o carrinho até a lavanderia.","I opened the compartment with the office key. I left the ledger inside and wheeled the cart to the laundry."))
    add("tray",2,{"route+","wheel"},{answer={emotion="firm"}},
        L("O que havia sob a bandeja?","What was under the tray?"),
        L("Estava lacrada quando cheguei. A perícia acabou de abrir. É o livro do hotel, com duas folhas dobradas.","It was sealed when I arrived. The examiners just opened it. The hotel ledger was inside, two pages folded over."))
    add("end",3,{"tray","money","knot"},{answer={emotion="weary",sigh=true}},
        L("Por que esconder a capa e as folhas?","Why hide the whole ledger?"),
        L("Cada página tem número. Se arrancasse duas, a auditoria perceberia. Achei que sem o livro culpariam a troca de turno.","Each page is numbered. Two missing pages would stand out. I thought a missing book would be blamed on the shift change."))
    return rows
end
