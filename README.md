# Zuspicious • Hotel Íris

[Experiência](https://www.roblox.com/games/89716374545148/Zuspicious)

A cena mantém o rig e os acessórios do avatar local. O elenco R15 é carregado antes de jogar. As fichas mostram cópias estáticas dos mesmos modelos em ViewportFrames.

## Caso 01 • O livro sumiu

O livro de pagamentos do Hotel Íris desapareceu do balcão. Quem o levou?

Use **Ver foto** e **Próxima** para examinar quatro imagens. Toque no centro do papel para ampliar e fora dele para guardar. A primeira pasta usa as duas fotos superiores de `art/HotelIris.jpg`. A segunda traz dois quadros da câmera 02, de `art/IrisCorridor.jpg`. As fichas da terceira mostram o elenco da partida.

Compare os horários na aba **Caso**. Os depoimentos e documentos entram no caderno após a fala terminar. Você pode pedir que um suspeito mostre novamente um documento sobre a mesa. O **!** marca perguntas liberadas.

Use **Contrariar** para escolher uma fotografia ou toque em **Anotações** para consultar as demais provas descobertas. Erros repetidos deixam o suspeito desconfiado. Uma prova válida pode recuperar a cooperação antes que ele encerre a conversa. A mesma combinação errada não pode ser tentada novamente. O progresso dura até sair do jogo.

Abra `Zuspicious.rbxlx` no Studio ou use Rojo com `default.project.json`. Para testar a partida sem renderização, execute `texlua tests/archive.lua`, `texlua tests/interview.lua` e `texlua tests/investigation.lua`. A publicação usa a branch `zavolution`.

## Caderno e depoimentos

Use **Caderno** ou **N**. O botão **×**, **Fechar** e **Backspace** guardam o caderno. Na mesa, os atalhos abrem as pastas diretamente. Na sala de espera, escolha um nome. Durante a conversa, a leitura e os gestos continuam enquanto o caderno estiver aberto. Toque no texto ou em **Mostrar tudo** para ouvir a resposta até o ponto atual e revelar o restante de uma vez. **Voltar** interrompe a fala e permite fazer a pergunta depois.

Em `src/client/Lines.lua`, o quarto argumento de `add` define a interpretação da resposta e, quando houver, da contestação.

```lua
{
    answer={emotion="firm", turn="cautious", at=.20},
    press={emotion="anxious", sigh=true, turn="weary"}
}
```

Os estados são `calm`, `cautious`, `anxious`, `firm`, `weary` e `startled`. A mudança para `turn` começa na fração `at` do texto, por padrão 55%. Use `speed` para ajustar os caracteres por segundo. A pontuação acrescenta pausas e `sigh` inclui um suspiro antes da fala. A boca e os bipes acompanham o mesmo relógio.
