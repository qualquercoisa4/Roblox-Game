# Zuspicious • Hotel Íris

[Experiência](https://www.roblox.com/games/89716374545148/Zuspicious)

A cena mantém o rig e os acessórios do avatar local. O elenco R15 é carregado antes de jogar. As fichas mostram cópias estáticas dos mesmos modelos em ViewportFrames.

## Caso 01 • O livro sumiu

O livro de pagamentos do Hotel Íris desapareceu do balcão. Quem o levou?

Use **Ver foto** e **Próxima** para examinar quatro imagens. Toque no centro do papel para ampliar e fora dele para guardar. As pastas **Balcão** e **Câmeras** usam os quatro quadrantes de `art/HotelIris.jpg`, importado como imagem Roblox 104638496852653. As fichas da terceira pasta mostram o elenco da partida.

Depois das quatro fotos, escolha **Ver suspeitos**. Compare uniformes e depoimentos com a linha do tempo na aba **Caso**. O **!** indica que uma nova pergunta foi liberada. O caderno só registra falas que chegaram ao fim e fotos que já foram vistas.

Use **Pressionar** quando uma foto contradisser uma declaração. Escolha a foto ou cancele. A confiança começa em dois pontos. Cada prova incompatível custa um ponto. Ao chegar a zero, volte à mesa e reveja uma foto para recuperar um ponto. O contador de erros continua no relatório final. Provar duas contradições encerra o caso. O progresso é local e dura até sair do jogo.

Abra `Zuspicious.rbxlx` no Studio ou use Rojo com `default.project.json`. Para testar a partida sem renderização, execute `texlua tests/archive.lua`, `texlua tests/interview.lua` e `texlua tests/investigation.lua`. A publicação usa a branch `zavolution`.

## Caderno e depoimentos

Use **Caderno** ou **N**. O botão **×**, **Fechar** e **Backspace** guardam o caderno. Na mesa, os atalhos abrem as pastas diretamente. Na sala de espera, escolha um nome. Durante a conversa, a leitura e os gestos continuam enquanto o caderno estiver aberto. Toque no texto ou em **Mostrar tudo** para ouvir a resposta até o ponto atual e revelar o restante de uma vez. **Voltar** interrompe a fala e permite fazer a pergunta depois.

Em `src/client/Lines.lua`, o quarto argumento de `add` define a interpretação da resposta e, quando houver, da pressão.

```lua
{
    answer={emotion="firm", turn="cautious", at=.20},
    press={emotion="anxious", sigh=true, turn="weary"}
}
```

Os estados são `calm`, `cautious`, `anxious`, `firm`, `weary` e `startled`. A mudança para `turn` começa na fração `at` do texto, por padrão 55%. Use `speed` para ajustar os caracteres por segundo. A pontuação acrescenta pausas e `sigh` inclui um suspiro antes da fala. A boca e os bipes acompanham o mesmo relógio.
