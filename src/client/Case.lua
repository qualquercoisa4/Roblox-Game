-- Front/back photos and the two camera records are read in chronological order.
return function(L)
    return {{
        {L("O livro sumiu","The missing book"),"before",
        L("23h20   •   Recepção","23:20   •   Reception"),
        L("O livro verde registra os pagamentos do hotel. Alguém o tirou do balcão.","The green book lists hotel payments. Someone took it off the counter."),
        L("Quem levou o livro?","Who took the book?")},
        {L("Um minuto depois","One minute later"),"after",
        L("23h21   •   Recepção","23:21   •   Reception"),
        L("Lia voltou ao balcão. A campainha estava lá. O livro, não.","Lia came back. The bell was still there. The book was gone."),
        L("Quem saiu da recepção?","Who left reception?")},
    },{
        {L("A saída","The exit"),"camera",
        L("23h21   •   Câmera do saguão","23:21   •   Lobby camera"),
        L("Um carrinho amarelo sai da recepção. A câmera cortou o rosto.","A yellow cart leaves reception. The face is out of frame."),
        L("Observe a roupa de quem empurra.","Look at what the person is wearing.")},
        {L("Sob as toalhas","Under the towels"),"towels",
        L("23h22   •   Lavanderia","23:22   •   Laundry"),
        L("Rui abriu o carrinho assim que ele chegou. O livro estava escondido ali.","Rui checked the cart as soon as it arrived. The book was hidden inside."),
        L("Compare a foto anterior com os suspeitos.","Compare the last photo with the suspects.")},
    },{
        {"Lia Prado","lia",L("Recepcionista   •   28 anos","Receptionist   •   28"),
        L("“Saí para buscar uma chave. Quando voltei, o livro tinha sumido.”","“I went to fetch a key. When I came back, the book was gone.”"),
        L("Uniforme vinho e lenço azul.","Burgundy uniform and blue scarf.")},
        {"Rui Alves","rui",L("Vigia   •   46 anos","Security guard   •   46"),
        L("“Eu estava na lavanderia. Ouvi as rodas e fui olhar.”","“I was in the laundry. I heard wheels and went to check.”"),
        L("Jaqueta verde e distintivo.","Green jacket and badge.")},
        {"Caio Luz","caio",L("Gerente   •   35 anos","Manager   •   35"),
        L("“Passei a noite no escritório. Tinha contas para fechar.”","“I spent the evening in my office. I had accounts to settle.”"),
        L("Terno escuro e gravata vermelha.","Dark suit and red tie.")},
    }}
end
