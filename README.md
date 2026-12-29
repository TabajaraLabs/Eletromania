# Eletromania — versão 0.9 beta

Jogo de tiro original para **Apple IIe** (64K), com uma versão para o **Microdigital TK2000**. Escrito em assembly 6502.

(C) 2026 Tabajara Labs — [www.tabalabs.com.br](https://www.tabalabs.com.br)

**Testou? Conte o que achou:** alexandre.tabajara@gmail.com

| Capa | Menu |
|---|---|
| ![Capa](imagens/capa.png) | ![Menu](imagens/menu.png) |

| Ondas | Chefão |
|---|---|
| ![Jogo](imagens/jogo.png) | ![Chefão Z80](imagens/chefe.png) |

![Fim de jogo](imagens/fim.png)

*As imagens foram geradas no simulador, em preto e branco. Num monitor colorido o Apple mostra cores.*

## Baixar e jogar

| Micro | Arquivo | Situação |
|---|---|---|
| Apple IIe | apple2/disco/ELETROMANIA_AppleII_v0.9beta.po | jogado em um Apple de verdade |
| TK2000 | tk2000/disco/ELETROMANIA_TK2000_v0.9beta.dsk (ou .po) | **testado só em simulador** |

É só dar o boot pela imagem. No Apple, também dá para copiar ELETRO.SYSTEM, ELETRO, SOM, DADOS e TITULO para uma pasta do seu volume ProDOS e rodar o ELETRO.SYSTEM.

Precisa de um Apple IIe com 64K, sem expansão de memória. A Mockingboard é opcional: com ela há música, efeitos e fala (SSI263); sem ela, o som sai no alto-falante.

As regras, os controles e a ficha dos chefões estão no [manual](manual/Manual_Eletromania_v1.03.pdf).

## A história

Numa terça-feira qualquer na bancada do Tabajara Labs, alguém encosta um fio solto na gaveta de sucata. Um resistor de 4k7 abre os olhos, a gaveta inteira se levanta querendo vingança, e atrás dela vêm os processadores, ofendidos por terem sido trocados. Só sobrou uma ferramenta: você, o ferro de soldar.

## Como o jogo foi desenvolvido

O Eletromania é uma ideia de Alexandre Tabajara, desenvolvida em conversa com o Claude (assistente de IA da Anthropic): o Alexandre dirigiu o jogo, testou e apontou o que mudar; o Claude escreveu o código, os geradores de gráficos e os testes.

### A ideia

Um ferro de soldar atira pingos de solda em componentes eletrônicos. A bateria é, ao mesmo tempo, munição e energia. A disposição da tela foi inspirada no Megamania, do Atari.

### As etapas

1. **A base:** ferro, tiro, ondas e barra de bateria na alta resolução do Apple.
2. **Movimento:** os inimigos passaram a descer uma linha de pixels por vez, e cada família ganhou o seu jeito (senoide para os capacitores, onda triangular para os resistores, onda quadrada para os integrados).
3. **Componentes:** mais tipos e desenhos refeitos até ficarem reconhecíveis. Os integrados perdem uma perninha a cada acerto. Uma EPROM, uma memória Dallas e um display passam no alto valendo bônus.
4. **Desafio:** a cada três ondas, uma chuva de peças que só dá para desviar.
5. **Chefões:** processadores gigantes que despejam as próprias instruções (o Z80 joga NOP). São doze, um a cada volta completa.
6. **Dificuldade:** raios soltos pelos componentes e um ajuste que aperta quando o jogador vai bem e alivia quando apanha.
7. **Finais:** três animações de fim de jogo, sorteadas.
8. **Capa:** caricatura do autor segurando o ferro, gerada por um script.
9. **Som:** música, efeitos e fala pela Mockingboard. Cada chefe tem a sua frase. Os gemidos falados não ficaram bons e viraram um bzzz de curto-circuito.
10. **Acabamento:** tela de ajuda, versão bilíngue, menu com a história e o endereço rodando em volta, joystick calibrado na partida.

### Problemas que apareceram no caminho

- Segurar o espaço fazia o ferro andar sem parar, porque o teclado do Apple não avisa quando uma tecla é solta.
- O ESC caía no Monitor em vez de voltar ao ProDOS.
- A memória apertou várias vezes. Os dados foram para páginas baixas, o módulo de som virou um arquivo separado e a área do BASIC.SYSTEM foi aproveitada.
- A primeira fala saía como "eletromânia": foi preciso mexer na duração dos fonemas.

### Por dentro

| Parte | Onde fica |
|---|---|
| Jogo | carregado em $4000 |
| Dados (desenhos) | $0900 |
| Sprites deslocados, gerados na partida | $9600 |
| Som, fala e menu (arquivo SOM) | $A100 |
| Capa (arquivo TITULO) | página 1 da alta resolução |

Os desenhos são descritos em Python (gera_*.py), que escreve as tabelas em assembly. Os testes rodam o jogo num 6502 simulado (py65), e a versão Apple também foi testada numa placa MasterEMU, que emula a CFFA e recebe o disco por Wi-Fi.

### A versão TK2000

O TK2000 não tem modo texto, sincronismo vertical, joystick nem Mockingboard. A versão dele lê o teclado como matriz (dá para andar e atirar ao mesmo tempo), desenha os textos na alta resolução, usa só o alto-falante, tem ajuste de velocidade no menu e sai com CTRL+Q. Roda sobre o TKProDOS, o porte do ProDOS para o TK2000.

## Compilar

Precisa de ca65/ld65 (pacote cc65) e Python 3.

- Apple: dentro de apple2/, rode bash compila.sh (usa o cadius para montar o disco).
- TK2000: dentro de tk2000/, rode bash compila.sh (usa o AppleCommander, comando ac).

A capa já vem pronta em dados/; o script que a desenha é apple2/ferramentas/capa_v1.33.py.

## O que falta para a 1.0

- Testar o TK2000 em um micro de verdade.
- Testar o joystick em hardware.
- Escolher a música definitiva da capa.
- Modo para dois jogadores.

## Licença

Creative Commons Atribuição-NãoComercial 4.0 (CC BY-NC 4.0): pode copiar e adaptar citando o Tabajara Labs, sem uso comercial. Veja [LICENCA.md](LICENCA.md) ([English](LICENCA_en.md)).

A licença vale para o que é de autoria do Tabajara Labs. O ProDOS (Apple) e o TKProDOS presentes nas imagens de disco são de terceiros e continuam com os direitos dos seus titulares.
