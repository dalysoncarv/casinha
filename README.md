# Casinha

Um cantinho em pixel art para montar, com moradores que você inventa e a sua música tocando.

**[Experimente no navegador e baixe](https://dalysoncarv.github.io/casinha/)**

![A casinha no fim da tarde, com dois moradores](imagens/casinha.gif)

## O que dá para fazer

**Decorar.** Móveis, pisos, paredes e cômodos novos. Dá para provar tudo na sala antes de comprar.

![Colocando uma poltrona e provando parede e piso](imagens/decorar.gif)

**Ver o dia passar.** Hora, clima e luzes mudam a casinha inteira.

![Um dia inteiro na casinha](imagens/dia.gif)

**Brincar.** Quatro minijogos e uma horta, quando der vontade.

| Chuva de caju | Pescaria |
| --- | --- |
| ![Morador pegando cajus com o cesto](imagens/caju.gif) | ![Moradora pescando no píer](imagens/pescaria.gif) |

**Juntar fuxicos.** O fuxico é a moeda da casinha. Você ganha ficando nela, ouvindo música, jogando e fazendo missões. Com o jogo fechado, ela continua juntando.

| Loja de móveis | Roupas e cabelos | Missões |
| --- | --- | --- |
| ![Loja de móveis](imagens/loja_moveis.png) | ![Loja de roupas e cabelos](imagens/loja_visual.png) | ![Missões do dia](imagens/missoes.png) |

**Começar de uma casinha pronta.**

| Estúdio da madrugada | Casinha do sertão | Jardim da fogueira |
| --- | --- | --- |
| ![Estúdio com neon](imagens/estudio.png) | ![Casinha do sertão](imagens/sertao.png) | ![Jardim com fogueira](imagens/jardim.png) |

**Ouvir a sua música.** O jogo conversa com o aplicativo do Spotify aberto no computador, com conta grátis ou Premium: toca, pausa, pula e mostra a música.

## Como jogar

**[Baixar o Casinha.exe](https://github.com/dalysoncarv/casinha/releases/latest/download/Casinha.exe)** (Windows, 102 MB)

É um arquivo só, sem instalação. Se o Windows mostrar um aviso azul, é porque o jogo não tem assinatura digital: clique em Mais informações e em Executar assim mesmo. Controles e dúvidas estão no [LEIA-ME.txt](LEIA-ME.txt).

O progresso fica em `%LOCALAPPDATA%\Casinha`, separado do jogo. Trocar o `Casinha.exe` por um mais novo não mexe nele.

## Para abrir o projeto

Feito em Godot 4.8. Abra `fontes/jogo/project.godot` no editor.

| Pasta | O que tem |
| --- | --- |
| `fontes/jogo` | O jogo: cenas, código, desenhos e testes |
| `fontes/arte` | Os programas em Python que desenham a arte |
| `fontes/ponte` | A ligação com os controles de mídia do Windows |

`fontes/testar.sh`, `fontes/foto.sh` e `fontes/exportar.sh` testam, fotografam e geram o executável. Eles procuram o Godot numa pasta `Ferramentas`; veja `fontes/ferramentas.sh`.

## Créditos

Projeto pessoal. A ideia veio do [Deskmates](https://github.com/crazyjimmy0623/deskmates), mas desenhos, sons e código foram feitos do zero. Sem ligação com o Spotify. As licenças do Godot estão em [licencas](licencas).
