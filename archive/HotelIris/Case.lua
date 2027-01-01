return function(L)
    return {{
        {L("O livro sumiu","The missing book"),"before",L("23h18   •   Recepção","23:18   •   Reception"),
        L("O livro verde registra pagamentos em dinheiro. Esta é a última foto dele no balcão.","The green book records cash payments. This is its last picture at the desk."),
        L("Quem o tirou dali?","Who took it?")},
        {L("Vistoria","Inspection"),"after",L("23h24   •   Recepção","23:24   •   Reception"),
        L("O livro sumiu. A única saída atrás do balcão dá para o corredor de serviço.","The book is missing. The only exit behind the desk leads to the service corridor."),
        L("O que aconteceu nesses seis minutos?","What happened in those six minutes?")},
    },{
        {L("Arquivo 08","File 08"),"early",L("23h19   •   CAM 02","23:19   •   CAM 02"),
        L("Corredor de serviço. A câmera registra um quadro a cada dois minutos.","Service corridor. The camera takes one frame every two minutes."),
        L("Áudio indisponível.","No audio.")},
        {L("Arquivo 09","File 09"),"late",L("23h21   •   CAM 02","23:21   •   CAM 02"),
        L("Mesma câmera. A gravação falhou logo depois deste quadro.","Same camera. The recording failed immediately after this frame."),
        L("Áudio indisponível.","No audio.")},
    },{
        {"Lia Prado","lia",L("Recepção   •   28 anos","Reception   •   28"),L("“Fui eu que avisei a polícia.”","“I called the police.”"),L("Registra os pagamentos.","Records payments.")},
        {"Rui Alves","rui",L("Segurança   •   46 anos","Security   •   46"),L("“Terminei a ronda às 23h15.”","“I finished my rounds at 23:15.”"),L("Controla os acessos.","Monitors access.")},
        {"Caio Luz","caio",L("Gerência   •   35 anos","Manager   •   35"),L("“Precisava daquele livro hoje.”","“I needed that book tonight.”"),L("Confere o caixa e distribui os crachás.","Checks cash and issues badges.")},
    }}
end
