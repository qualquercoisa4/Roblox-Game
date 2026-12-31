return function(L)
    local function page(title,image,a,b,c)
        return {title,image,a,b,c}
    end
    return {
        {
            page(L("O livro desaparecido","The missing ledger"),"shelf",
                L("BOLETIM  •  14 NOV   /   23h32","REPORT  •  14 NOV   /   23:32"),
                L("Hotel Íris, térreo, arquivo B. A recepcionista Lia chamou a polícia. Sumiu o livro de visitas que seria auditado amanhã.","Iris Hotel, ground floor, archive B. Lia at reception called police. The guest ledger due for audit tomorrow is missing."),
                L("O vigia viu a capa verde às 23h17. Ao voltar às 23h26 encontrou a estante vazia.","The guard saw the green cover at 23:17. On returning at 23:26 he found the shelf empty.")),
            page(L("Perícia da fechadura","Lock examination"),"lock",
                L("FURTO   /   23h17 — 23h26","THEFT   /   23:17 — 23:26"),
                L("Sem marcas de alavanca. A única porta exige chave eletrônica para entrar. A saída é livre. A janela estava travada por dentro.","No pry marks. The only door requires an electronic key to enter. Exit is free. The window was latched inside."),
                L("Uma fibra azul ficou presa no cilindro. A capa do livro solta partículas de tinta verde.","A blue thread caught in the cylinder. The book cover sheds green paint.")),
            page(L("Material apreendido","Seized evidence"),"receipt",
                L("LACRE 07   /   RECOLHA ÀS 23h41","SEAL 07   /   COLLECTED 23:41"),
                L("01   Recibo amassado no cesto do arquivo.\n02   Fibra azul na fechadura.\n03   Fragmento de capa junto à saída.","01   Crumpled receipt in archive bin.\n02   Blue thread in lock.\n03   Cover fragment near exit."),
                L("O perito fotografou o verso do recibo antes de embalá-lo. Compare com os extratos.","The examiner photographed the back of the receipt before sealing it. Compare with bank records.")),
        },{
            page(L("Portaria e câmeras","Security log"),"clock",
                L("14 NOV   /   RELÓGIOS SINCRONIZADOS","14 NOV   /   CLOCKS SYNCHRONIZED"),
                L("22h54   Chave principal devolvida.\n23h17   Rui sai do arquivo.\n23h19–25   Rui visível na garagem.","22:54   Main key returned.\n23:17   Rui leaves archive.\n23:19–25   Rui on garage camera."),
                L("23h20–24   Lia atende um casal no balcão, sem sair de quadro.\n23h21   Reserva B-2 abre o arquivo.","23:20–24   Lia checks in a couple without leaving the frame.\n23:21   Spare B-2 opens archive.")),
            page(L("Chamadas e mensagens","Calls and messages"),"phone",
                L("CELULAR DE CAIO   /   RECUPERAÇÃO","CAIO’S PHONE   /   RECOVERY"),
                L("22h49   Diretoria → Caio\n“Amanhã vamos comparar as diárias em dinheiro com os nomes do livro.”","22:49   Management → Caio\n“Tomorrow we match the cash payments to the names in the ledger.”"),
                L("23h16   Ligação para a lavanderia, 8 s.\n23h25   Rascunho apagado\n“Preciso tirar a tinta do punho.”","23:16   Call to laundry, 8 sec.\n23:25   Deleted draft\n“I need to get paint off my cuff.”")),
            page(L("Movimentações","Transactions"),"card",
                L("BANCO SUL   /   DÉBITO PRESENCIAL","SOUTH BANK   /   IN PERSON"),
                L("22h57   Lia •••• 1803   R$ 12\n23h12   Caio •••• 0471   R$ 18\n23h29   Rui •••• 8536   R$ 9","22:57   Lia •••• 1803   R$ 12\n23:12   Caio •••• 0471   R$ 18\n23:29   Rui •••• 8536   R$ 9"),
                L("Café Íris, térreo. A máquina imprime no verso os quatro últimos dígitos do cartão.","Iris Café, ground floor. The terminal prints the last four card digits on the back.")),
            page(L("Planta do térreo","Ground floor"),"map",
                L("LEVANTAMENTO   /   HOTEL ÍRIS","SITE SURVEY   /   IRIS HOTEL"),
                L("A  Arquivo     B  Balcão     C  Café\nD  Garagem     E  Lavanderia\nVermelho = tranca. Azul = janela.","A  Archive     B  Desk     C  Café\nD  Garage     E  Laundry\nRed = lock. Blue = window."),
                L("Do balcão até A são 12 m. Da garagem até A são 48 m. A câmera de B não cobre a porta de A.","From B to A is 12 m. From D to A is 48 m. Camera B cannot see the door of A.")),
        },{
            page("Lia Prado","lia",
                L("28  /  Recepção • 1,64 m • destra","28  /  Reception • 1.64 m • right"),
                L("Sem antecedentes. Advertida por perder uma chave. Trazia o molho principal, um lenço azul e o celular.","No record. Warned over a lost key. Carried the main key ring, a blue scarf and a phone."),
                L("“Fiquei no balcão com dois hóspedes. O último visitante devolveu a chave antes das onze.”","“I stayed at the desk with two guests. The last visitor returned the key before eleven.”")),
            page("Rui Alves","rui",
                L("46  /  Vigia • 1,82 m • canhoto","46  /  Guard • 1.82 m • left"),
                L("Condenação por receptação em 2017. Deve duas diárias ao hotel. Portava rádio, lanterna e luvas pretas.","Convicted of handling stolen goods in 2017. Owes two nights’ rent. Carried a radio, torch and black gloves."),
                L("“Fui à garagem às 23h17. Deixei a reserva no gancho do corredor. Quando voltei, o livro tinha sumido.”","“I went to the garage at 23:17. Left the spare on the hall hook. The book was gone when I got back.”")),
            page("Caio Luz","caio",
                L("35  /  Gerente • 1,75 m • destro","35  /  Manager • 1.75 m • right"),
                L("Sem antecedentes. Responde pelo caixa, com déficit de R$ 860. Portava cartão, celular e casaco azul com punho desfiado.","No record. Responsible for a till short by R$ 860. Carried a card, phone and blue coat with a frayed cuff."),
                L("“Às 23h15 entrei na lavanderia. Saí às 23h30. Não entro no arquivo há uma semana.”","“I went into the laundry at 23:15. Left at 23:30. I haven’t entered the archive in a week.”")),
        }
    }
end
