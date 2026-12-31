-- An answer is a claim. Only a conflicting photo warrants a challenge.
return function(L)
    local rows={}
    local function add(id,who,needs,acting,q,a,topic,proof,p)
        rows[#rows+1]={id=id,who=who,needs=needs,acting=acting,q=q,a=a,topic=topic,proof=proof,p=p}
    end
    add("key",1,{},{answer={emotion="cautious",turn="anxious"}},
        L("Por que saiu do balcão?","Why leave the desk?"),
        L("Um hóspede perdeu a chave. Fui buscar a reserva… só por um minuto.","A guest lost his key. I went to get the spare… just for a minute."),
        L("A chave","The key"))
    add("sound",1,{},{answer={emotion="anxious",sigh=true,turn="cautious"}},
        L("Viu alguém sair?","Did you see anyone leave?"),
        L("Não vi o rosto. Ouvi rodas indo para a lavanderia. O Rui estava lá.","I missed the face. I heard wheels heading to the laundry. Rui was there."),
        L("As rodas","The wheels"))
    add("cash",1,{"accounts"},{answer={emotion="weary",turn="firm"}},
        L("Quem confere o dinheiro?","Who checks the cash?"),
        L("Eu anoto cada pagamento no livro. Amanhã o dono vai comparar o total com o caixa do Caio.","I write down each payment. Tomorrow the owner will check the total against Caio’s till."),
        L("O caixa","The till"))
    add("found",2,{},{answer={emotion="firm",turn="startled",at=.61}},
        L("Como achou o livro?","How did you find the book?"),
        L("Vi o carrinho parar na porta. Levantei a toalha e… lá estava o livro verde.","I saw the cart stop at the door. I lifted the towel and… there was the green book."),
        L("O livro","The book"))
    add("uniform",2,{},{answer={emotion="calm",turn="firm"}},
        L("Como reconhecer a equipe?","How can I tell staff apart?"),
        L("Cada cargo tem um uniforme. A Lia usa lenço, eu uso distintivo. Só o gerente usa gravata.","Each job has a uniform. Lia wears a scarf, I wear a badge. Only the manager wears a tie."),
        L("Uniformes","Uniforms"))
    add("noise",2,{"sound"},{answer={emotion="cautious",turn="firm"}},
        L("Lia ouviu rodas. Quantos carrinhos passaram?","Lia heard wheels. How many carts went by?"),
        L("Só um. O amarelo. Ninguém chegou perto dele antes de mim.","Just one. The yellow one. Nobody got near it before I did."),
        L("O trajeto","The route"))
    add("accounts",3,{},{answer={emotion="cautious",sigh=true,turn="anxious"}},
        L("Para que serve o livro?","What is the book for?"),
        L("É o registro de pagamentos. A Lia escreve nele. Amanhã tem uma conferência… de rotina.","It records payments. Lia writes in it. Tomorrow there’s a check… just routine."),
        L("Os pagamentos","Payments"))
    add("alibi",3,{},{answer={emotion="firm",turn="cautious"},press={emotion="startled",turn="anxious"}},
        L("Empurrou o carrinho?","Did you push the cart?"),
        L("Não. Às 23h21 eu estava no escritório. Nem toquei naquele carrinho.","No. At 23:21 I was in my office. I never touched that cart."),
        L("O carrinho","The cart"),"camera",
        L("Essa gravata… é minha. Está bem, levei o carrinho até a lavanderia.","That tie… it’s mine. All right, I took the cart to the laundry."))
    add("cargo",3,{"alibi+"},{answer={emotion="anxious",turn="firm"},press={emotion="startled",sigh=true,turn="weary",at=.26}},
        L("O que havia no carrinho?","What was in the cart?"),
        L("Só toalhas. Tenho certeza de que entreguei o carrinho sem nenhum livro.","Just towels. I’m sure there was no book in the cart I delivered."),
        L("As toalhas","The towels"),"towels",
        L("Você achou o livro… Eu o escondi. Tirei dinheiro do caixa e amanhã iam conferir os pagamentos.","You found the book… I hid it. I took money from the till. Tomorrow they were going to check the payments."))
    return rows
end
