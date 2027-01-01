-- Each investigation owns its documents, people, questions and solution.
-- Portraits are the same R15 models the player meets. New evidence is printed
-- as original police documents and technical logs, never unrelated CCTV images.
return function(L, tutorialDocs, tutorialRows)
    local function character(name,skin,female,hair,height,width,shape,voice,pose,mood,palette,style,hello,bye)
        return {name=name,skin=skin,female=female,hair=hair,height=height,width=width,shape=shape,voice=voice,pose=pose,
            mood=mood,palette=palette,style=style,hello=hello,bye=bye}
    end
    local function page(title,id,stamp,detail,foot)
        return {title,id,stamp,detail,foot}
    end
    local function row(id,who,needs,topic,q,a,mood,proof,admission,exhibit)
        return {id=id,who=who,needs=needs,topic=topic,q=q,a=a,proof=proof,p=admission,exhibit=exhibit,
            acting={answer={emotion=mood},press={emotion="weary",turn="anxious",at=.45}}}
    end
    local function setup(id,title,subtitle,docs,rows,people,required,culprit,summary,exhibit)
        return {id=id,title=title,subtitle=subtitle,docs=docs,rows=rows,people=people,required=required,
            culprit=culprit,summary=summary,exhibit=exhibit}
    end
    local tutorial=setup("aurora",L("A última cena","The final scene"),L("Treinamento • Teatro Aurora","Training • Aurora Theatre"),
        tutorialDocs,tutorialRows,{
        character("Bia Reis","e0a57b",true,15824170930,.85,.84,.5,0,1,"anxious",{"633880","30263b","f4c974"},1,L("A cortina sobe em uma hora!","Curtain in one hour!"),L("Espero que encontrem o roteiro.","I hope you find the script.")),
        character("Nilo Cruz","955738",false,376548738,.91,.91,.05,-24,2,"firm",{"364763","202736","deb869"},2,L("Vamos aos fatos.","Just the facts."),L("Se precisar do registro, estou ali.","If you need the log, I'll be outside.")),
        character("Davi Melo","ab704a",false,295456068,.87,.81,.62,-11.3,3,"skeptical",{"9b522a","202b40","1e4444"},3,L("Trouxe agulha e linha. Serve?","I brought a needle and thread. Will that do?"),L("Certo... vou esperar lá fora.","Right... I'll wait outside."))
        },{"door","door+","list","watch","deadline","key","key+","sew"},3,L("Bia viu Davi sair com o roteiro. O registro liga Davi à chave 7. Ele usou a passagem para adiar a estreia e consertar o traje.","Bia saw Davi leave with the script. The log ties him to key 7. He used the passage to delay opening night and fix the costume."))
    tutorial.tutorial=true
    local museum=setup("museum",L("O lacre azul","The blue seal"),L("Museu • desaparecimento de uma peça","Museum • missing artifact"),{
        {page(L("Laudo da vitrine","Display report"),"seal",L("18h05 • Sala norte","18:05 • North gallery"),L("A medalha original sumiu. O lacre azul foi substituído, sem vidro quebrado.","The original medal vanished. The blue seal was replaced, with no broken glass."),L("O lacre novo veio do lote B12.","The new seal came from batch B12.")),
         page(L("Guia de transporte","Shipping manifest"),"manifest",L("17h42 • Depósito","17:42 • Storage"),L("A caixa 14, declarada vazia, saiu pesando 1,8 kg. Tara da caixa: 1,2 kg.","Crate 14, declared empty, left weighing 1.8 kg. Empty crate: 1.2 kg."),L("Peso da medalha com suporte: 600 g.","Medal with stand: 600 g."))},
        {page(L("Inventário de lacres","Seal inventory"),"batch",L("17h10 • Almoxarifado","17:10 • Supplies"),L("Lote B12: entregue à mesa R2. Os outros lotes são verdes.","Batch B12: issued to station R2. Other batches are green."),L("Retirada registrada com assinatura.","Signed collection.")),
         page(L("Contrato de seguro","Insurance contract"),"insurance",L("Vencimento: hoje","Due today"),L("A coleção será auditada amanhã. A cobertura não inclui reparos sem autorização.","The collection will be audited tomorrow. Unauthorized repairs are not covered."),L("O laudo exige a medalha original.","The report requires the original medal."))},
        {page("Helena Moura","helena",L("Restauradora • 57 anos","Conservator • 57"),L("“Eu conheço aquela vitrine há décadas.”","“I've known that display for decades.”"),L("Responsável pela conservação.","In charge of conservation.")),
         page("Teresa Paiva","teresa",L("Curadora • 64 anos","Curator • 64"),L("“Não admito má organização.”","“I won't tolerate disorder.”"),L("Organizou a auditoria.","Arranged the audit.")),
         page("Otávio Vidal","otavio",L("Motorista • 46 anos","Driver • 46"),L("“Só movi caixas.”","“I just moved crates.”"),L("Transportou materiais.","Transported supplies."))}
    },{
        row("sealclaim",1,{"audit"},L("Lacre","Seal"),L("Trocou algum lacre?","Did you replace a seal?"),L("Não usei os azuis hoje. Só o material verde de rotina.","I didn't use blue seals today. Only regular green ones."),"firm","batch",L("Está bem. Troquei o lacre da vitrine. Coloquei o suporte na caixa 14 antes de Otávio levar.","Fine. I replaced the display seal. I put the stand in crate 14 before Otávio took it.")),
        row("delivery",3,{},L("Caixa","Crate"),L("O que levou no caminhão?","What did you load?"),L("A caixa 14. Parecia vazia, mas Helena pediu que eu não abrisse.","Crate 14. It looked empty, but Helena asked me not to open it."),"cautious"),
        row("audit",2,{},L("Auditoria","Audit"),L("O que seria auditado?","What was being audited?"),L("O estado da medalha. Helena trabalha na mesa R2. Ela assinou um laudo dizendo que a peça nunca fora reparada.","The medal’s condition. Helena works at station R2. She signed a report claiming it had never been repaired."),"weary"),
        row("crate",1,{"sealclaim+","delivery"},L("Transporte","Transport"),L("A caixa estava vazia?","Was the crate empty?"),L("Sim. Só o suporte de transporte, sem a medalha.","Yes. Only the transport support, no medal."),"anxious","manifest",L("Levei a medalha junto. Eu a danifiquei durante a limpeza e fiz uma solda escondida. Amanhã a inspeção descobriria.","I packed the medal too. I damaged it during cleaning and secretly soldered it. Tomorrow’s inspection would find out.")),
        row("destination",3,{"delivery"},L("Destino","Destination"),L("Onde ficou a caixa?","Where is the crate?"),L("Na oficina de Helena, com o recibo de entrega.","At Helena's workshop, with the delivery receipt."),"calm")
    },{
        character("Helena Moura","c99883",true,15449799254,.91,.98,.35,-3,2,"firm",{"506052","2b3530","d8a77d"},3,L("Espero que seja rápido.","I hope this is quick."),L("Não tenho mais nada a acrescentar.","I have nothing else to add.")),
        character("Teresa Paiva","744735",true,112581748125524,.83,.92,.25,-6,2,"weary",{"705f87","342a40","d9b897"},1,L("Que situação lamentável.","What a regrettable situation."),L("Vou aguardar lá fora.","I'll wait outside.")),
        character("Otávio Vidal","b98257",false,295456068,1.0,.83,.35,-24,1,"cautious",{"b08649","303c47","efdfb5"},2,L("Eu trouxe os recibos.","I brought the receipts."),L("Boa sorte encontrando a peça.","Good luck finding the piece."))
    },{"sealclaim+","delivery","audit","crate+","destination"},1,L("Helena substituiu o lacre B12, ocultou a medalha na caixa 14 e a enviou à própria oficina. O peso e o recibo confirmam o desvio. Queria esconder a certificação incorreta da auditoria.","Helena replaced seal B12, hid the medal in crate 14 and sent it to her workshop. The weight and delivery confirm it. She wanted to hide her false certification from the audit."))
    local radio=setup("radio",L("Frequência fantasma","Ghost frequency"),L("Rádio • transmissão falsificada","Radio • falsified broadcast"),{
        {page(L("Boletim da emissora","Station report"),"report",L("06h00 • Rádio Horizonte","06:00 • Horizon Radio"),L("Um anúncio falso de encerramento foi transmitido. A voz era uma gravação antiga.","A fake closure announcement aired. The voice was an old recording."),L("Sem acesso externo ao estúdio.","No external studio access.")),
         page(L("Mapa de sinais","Signal report"),"route",L("05h58 • Central técnica","05:58 • Control room"),L("O anúncio veio da mesa de edição local, canal 04, e não do microfone ao vivo.","The announcement came from the local editing desk, channel 04, not the live microphone."),L("O canal 04 foi liberado manualmente.","Channel 04 was enabled manually."))},
        {page(L("Registro de acesso","Access log"),"access",L("05h55 • Mesa 04","05:55 • Desk 04"),L("Perfil P2: operação local confirmada. A biometria é individual.","Profile P2: local operation confirmed. Biometrics are individual."),L("Sem tentativa remota no intervalo.","No remote attempt during the interval.")),
         page(L("Contrato de patrocínio","Sponsor contract"),"sponsor",L("Cláusula 8","Clause 8"),L("O patrocinador pagará bônus ao produtor se a audiência dobrar antes da renovação.","The sponsor will pay the producer a bonus if ratings double before renewal."),L("Renovação: hoje, 12h.","Renewal: today at noon."))},
        {page("Lucas Sena","lucas",L("Estagiário • 19 anos","Intern • 19"),L("“Eu nem tenho senha da mesa.”","“I don't even have a desk password.”"),L("Catalogava fitas antigas.","Catalogued old tapes.")),
         page("Edgar Nogueira","edgar",L("Produtor • 41 anos","Producer • 41"),L("“Não há tempo para drama.”","“There's no time for drama.”"),L("Supervisiona edição e contratos.","Supervises editing and contracts.")),
         page("Afonso Lima","afonso",L("Locutor • 68 anos","Host • 68"),L("“Era minha voz, de vinte anos atrás.”","“It was my voice, twenty years ago.”"),L("Apresentador aposentado.","Retired host."))}
    },{
        row("tape",3,{},L("Gravação","Recording"),L("Reconheceu a voz?","Did you recognize the voice?"),L("Minha, de uma despedida antiga. Entreguei a fita ao Edgar na semana passada.","Mine, from an old farewell. I gave the tape to Edgar last week."),"weary"),
        row("desk",2,{"witness"},L("Mesa","Desk"),L("Operou a mesa 04?","Did you operate desk 04?"),L("Não, só fiz a agenda. Qualquer pessoa podia entrar com minha conta remotamente.","No, I only did the schedule. Anyone could use my account remotely."),"skeptical","access",L("Usei a biometria. Coloquei o áudio antigo no canal, e o deixei pronto para tocar.","I used my biometrics. I put the old audio on the channel and queued it.")),
        row("witness",1,{},L("Estúdio","Studio"),L("Viu alguém no estúdio?","Did you see anyone in the studio?"),L("Edgar saiu às 05h59. Ele é o único cadastrado no perfil P2. Eu tinha acabado de atualizar as etiquetas.","Edgar left at 05:59. He is the only user registered to profile P2. I had just updated the labels."),"anxious"),
        row("live",2,{"desk+"},L("Transmissão","Broadcast"),L("Então foi um ensaio?","So it was a rehearsal?"),L("Sim, ali era só um teste sem transmissão.","Yes, it was only a test, it didn't go on air."),"firm","route",L("Eu liberei o canal para a transmissão real. Precisava de um escândalo para aumentar a audiência.","I routed the channel to the live broadcast. I needed a scandal to boost ratings.")),
        row("payment",2,{"live+","tape","witness"},L("Bônus","Bonus"),L("Por que aumentar a audiência?","Why boost ratings?"),L("O contrato me dava um prêmio pela meta. Eu achei que poderia desmentir tudo logo depois.","The contract gave me a reward for the target. I thought I could deny it all later."),"weary")
    },{
        character("Lucas Sena","e9c49d",false,376548738,.79,.76,.62,-9,3,"anxious",{"4d736c","3e454c","e6cf95"},2,L("Eu posso explicar.","I can explain."),L("Obrigado por me ouvir.","Thank you for listening.")),
        character("Edgar Nogueira","98674d",false,9243992729,1.01,.86,.32,-24,2,"skeptical",{"734854","222a3d","d8b591"},3,L("Temos uma emissora para salvar.","We have a station to save."),L("Já terminei? Vou esperar.","Are we done? I'll wait.")),
        character("Afonso Lima","d4ad8c",false,95217002181267,.88,1.04,.12,-30,1,"weary",{"a6a092","4c4441","765b3e"},1,L("Não trabalho mais lá.","I don't work there anymore."),L("Espero que resolvam isso.","I hope you sort it out."))
    },{"tape","desk+","witness","live+","payment"},2,L("Edgar usou sua biometria para inserir a gravação de Afonso no canal 04 e transmitir a falsa notícia. O contrato mostra o incentivo: dobrou a aposta na audiência para receber o bônus.","Edgar used his biometrics to insert Afonso's recording into channel 04 and air the false news. The contract shows the incentive: a ratings bonus."))
    local kitchen=setup("kitchen",L("A receita de meia-noite","The midnight recipe"),L("Confeitaria • sabotagem de concurso","Bakery • contest sabotage"),{
        {page(L("Laudo da massa","Dough report"),"lab",L("00h20 • Bancada 2","00:20 • Counter 2"),L("A massa do concurso recebeu sal em excesso. O pote de açúcar estava correto.","The contest dough contained excess salt. The sugar jar was correct."),L("O erro ocorreu na pesagem.","The error occurred during weighing.")),
         page(L("Memória da balança","Scale history"),"scale",L("23h46 • Balança digital","23:46 • Digital scale"),L("O perfil RECEITA-3 foi editado para trocar 30 g de açúcar por 30 g de sal. Perfil de acesso: C3.","Profile RECIPE-3 was edited to swap 30 g sugar for 30 g salt. Access profile: C3."),L("Não se trata de erro mecânico.","Not a mechanical fault."))},
        {page(L("Comprovante de acesso","Access receipt"),"badge",L("23h45 • Cozinha","23:45 • Kitchen"),L("O crachá C3 abriu a bancada 2. O crachá E1 só acessa o estoque.","Badge C3 opened counter 2. Badge E1 only opens storage."),L("Mirela estava na entrega até 00h03.","Mirela was delivering until 00:03.")),
         page(L("Regulamento da final","Final rules"),"rules",L("Concurso municipal","City contest"),L("Se a equipe de Mirela for desclassificada, a segunda colocada assume o contrato de fornecimento.","If Mirela's team is disqualified, the runner-up takes the supply contract."),L("Segunda equipe: Celina Mota.","Runner-up: Celina Mota."))},
        {page("Joana Prado","joana",L("Auxiliar • 22 anos","Assistant • 22"),L("“Eu segui as instruções da balança.”","“I followed the scale instructions.”"),L("Preparou a massa.","Prepared the dough.")),
         page("Mirela Costa","mirela",L("Confeiteira • 34 anos","Baker • 34"),L("“Minha receita nunca falhou.”","“My recipe has never failed.”"),L("Lidera a equipe favorita.","Leads the favored team.")),
         page("Celina Mota","celina",L("Empresária • 53 anos","Business owner • 53"),L("“O concurso precisa ser justo.”","“The contest must be fair.”"),L("Lidera a segunda equipe.","Leads the runner-up team."))}
    },{
        row("mix",1,{},L("Pesagem","Weighing"),L("Como pesou os ingredientes?","How did you weigh ingredients?"),L("Segui a receita digital. Ela mostrou sal onde normalmente aparecia açúcar. Achei que Mirela tivesse atualizado.","I followed the digital recipe. It showed salt where sugar normally appeared. I thought Mirela had updated it."),"anxious"),
        row("recipe",2,{},L("Receita","Recipe"),L("Mudou a receita digital?","Did you edit the digital recipe?"),L("Jamais. Fiquei na entrega. A receita tinha 30 g de açúcar. C3 é o crachá de Celina, E1 é de Joana.","Never. I was making deliveries. The recipe had 30 g sugar. C3 is Celina’s badge, E1 is Joana’s."),"firm"),
        row("badgeclaim",3,{"recipe"},L("Bancada","Counter"),L("Entrou na bancada 2?","Did you enter counter 2?"),L("Não passei da porta. Meu crachá nem abriu aquela bancada.","I didn't pass the door. My badge didn't even open that counter."),"skeptical","badge",L("Entrei para olhar a receita. Não toquei na balança.","I entered to look at the recipe. I didn't touch the scale.")),
        row("edit",3,{"badgeclaim+","mix","recipe"},L("Edição","Editing"),L("Quem alterou o perfil?","Who edited the profile?"),L("Eu não alterei nada. Deve ter sido um erro de Joana.","I didn't edit anything. It must have been Joana's mistake."),"firm","scale",L("Fui eu. Troquei a instrução de açúcar por sal. Sabia que Joana ia confiar na tela.","I did it. I swapped the sugar instruction for salt. I knew Joana would trust the display.")),
        row("contract",3,{"edit+"},L("Contrato","Contract"),L("O que ganharia com isso?","What would you gain?"),L("Sem a equipe de Mirela, o contrato seria meu. Minha empresa está devendo três meses de aluguel.","Without Mirela's team, the contract would be mine. My business owes three months of rent."),"weary")
    },{
        character("Joana Prado","bd875f",true,9203206513,.84,.81,.58,2,3,"anxious",{"e2c5a5","5c4d63","365f58"},4,L("Foi a receita que mandou!","The recipe told me to!"),L("Posso voltar para a cozinha?","Can I go back to the kitchen?")),
        character("Mirela Costa","5c3c30",true,6036049555,.96,.97,.38,0,2,"firm",{"356d68","302d36","f7d49f"},3,L("Quero saber quem fez isso.","I want to know who did this."),L("Obrigada. Vou esperar.","Thank you. I'll wait.")),
        character("Celina Mota","edc7a5",true,15441585577,.89,1.02,.21,-7,1,"skeptical",{"963d3f","44302d","e9b67d"},1,L("Acho um exagero chamar a polícia.","Calling the police seems excessive."),L("Já falei tudo o que sei.","I've said everything I know."))
    },{"mix","recipe","badgeclaim+","edit+","contract"},3,L("Celina entrou com seu crachá e editou a balança para trocar açúcar por sal. Joana seguiu a instrução adulterada. Celina queria que Mirela fosse desclassificada para assumir o contrato.","Celina used her badge and edited the scale to swap sugar for salt. Joana followed the altered instruction. Celina wanted Mirela disqualified so she would get the contract."))
    -- Other witnesses bring their own records to the interrogation table.
    museum.rows[5].exhibit="receipt"
    museum.exhibit={receipt={L("RECIBO DE ENTREGA","DELIVERY RECEIPT"),L("CAIXA 14 • 17h58","CRATE 14 • 17:58"),L("DESTINO: OFICINA MOURA","DESTINATION: MOURA WORKSHOP"),L("RECEBIDO: H. MOURA","SIGNED: H. MOURA")}}
    radio.rows[1].exhibit="tape"
    radio.exhibit={tape={L("FICHA DE GRAVAÇÃO","RECORDING CARD"),L("ARQUIVO 019 — DESPEDIDA","ARCHIVE 019 — FAREWELL"),L("LOCUTOR: AFONSO LIMA","HOST: AFONSO LIMA"),L("ENTREGUE A E. NOGUEIRA","GIVEN TO E. NOGUEIRA")}}
    kitchen.rows[2].exhibit="original"
    kitchen.exhibit={original={L("RECEITA ORIGINAL","ORIGINAL RECIPE"),L("AÇÚCAR: 30 g","SUGAR: 30 g"),L("SAL: 2 g","SALT: 2 g"),L("ASS.: M. COSTA","SIGNED: M. COSTA")}}
    return {tutorial,museum,radio,kitchen}
end
