# Zuspicious • Hotel Íris

[Experiência](https://www.roblox.com/games/89716374545148/Zuspicious)

A cena mantém o rig e os acessórios do avatar local. O elenco R15 é carregado antes de jogar. As fichas mostram cópias estáticas dos mesmos modelos em ViewportFrames.

Toque numa pasta da mesa para ler. As bordas trocam a página, o centro amplia e o toque fora guarda o documento. Escolha Ver suspeitos, toque numa pessoa e confirme na ficha. As respostas são escritas para o caso 014. Voltar permite ouvir outra pessoa ou consultar a mesa. Ainda não há acusação final.

Abra Zuspicious.rbxlx no Studio ou use Rojo com default.project.json. Para testar o fluxo sem renderização, rode texlua tests/interview.lua na raiz. A publicação usa a branch histórica zavolution.

## Investigação

Cada partida começa com o caderno vazio. As abas Lia, Rui, Caio e Caso guardam as páginas examinadas e as respostas completas, com a fonte. As anotações mais recentes vêm primeiro. O símbolo ! no diálogo indica uma nova pergunta. Na sala de espera, ele indica um suspeito com perguntas ou pedidos de esclarecimento disponíveis. O botão Pressionar permite aprofundar uma resposta uma vez, inclusive em outra visita.

O estado é local e dura até sair do jogo. Os efeitos de escrita usam os áudios 9117286784 e 9117277530. O botão de página alterna grupos de quatro opções. Os testes de progressão em português e inglês rodam com texlua tests/investigation.lua.
