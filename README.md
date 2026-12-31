# Eletromania — versão 0.9.8.1 beta

Jogo de tiro original para **Apple II Plus e Apple IIe** (64K), com versões para o **Microdigital TK2000**, o **MSX1** e o **ZX Spectrum / TK90X**. Escrito em assembly 6502 e, no MSX e no Spectrum, Z80.

(C) 2026 Tabajara Labs — [www.tabalabs.com.br](https://www.tabalabs.com.br)

**Veja o jogo rodando:** [vídeo no YouTube](https://www.youtube.com/watch?v=s9lG2udFANA) · [o anúncio no blog](https://tabajara-labs.blogspot.com/2026/12/eletromania-um-jogo-novo-pro-apple-ii-e.html)

[![Vídeo do Eletromania no YouTube](imagens/capa.png)](https://www.youtube.com/watch?v=s9lG2udFANA)

**Testou? Conte o que achou:** alexandre.tabajara@gmail.com

![Menu](imagens/menu.png)

| Ondas | Chefão |
|---|---|
| ![Jogo](imagens/jogo.png) | ![Chefão Z80](imagens/chefe.png) |

![Fim de jogo](imagens/fim.png)

*Estas imagens são da versão Apple II, geradas no simulador, em preto e branco. Num monitor colorido o Apple mostra cores.*

**No ZX Spectrum e no TK90X:**

![Telas da versão ZX Spectrum e TK90X](imagens/spectrum.png)

## Baixar e jogar

| Micro | Arquivo | Situação |
|---|---|---|
| Apple II Plus e IIe | apple2/disco/ELETROMANIA_AppleII_v0.9.8beta.po | jogado no IIe de verdade; a versão do II Plus foi experimentada em um IIe, **não em um II Plus de verdade** |
| TK2000 | tk2000/disco/ELETROMANIA_TK2000_v0.9.8beta.dsk (ou .po) | **testado só em simulador** |
| MSX1 | msx/eletromania_msx32_v1.04.rom (cartucho de 32K) | **testado só em emulador** (openMSX) |
| ZX Spectrum, TK90X e TK95 (48K ou mais) | fita: spectrum/fita/ELETROMANIA_Spectrum_v1.04.tap (ou .tzx); disco: spectrum/disco/ELETROMANIA_Spectrum_v1.04.dsk (+3), .trd ou .scl (TR-DOS) | **testado só em emulador** (Fuse); a fala não foi ouvida |

Tudo isso também está na [página de downloads](https://github.com/TabajaraLabs/Eletromania/releases).

### Apple II e TK2000

É só dar o boot pela imagem. No Apple, também dá para copiar ELETRO.SYSTEM, ELETRO, ELETRO2P, SOM, SOM2P, DADOS e TITULO para uma pasta do seu volume ProDOS e rodar o ELETRO.SYSTEM.

Precisa de um Apple II Plus com 64K (placa de linguagem) ou de um Apple IIe, sem expansão de memória. O mesmo disco serve para os dois: o programa de partida testa o hardware (chaves do IIe e sincronismo vertical), sem olhar o byte de identificação, e por isso funciona com clones. O IIc roda a versão do II Plus. A Mockingboard é opcional: com ela há música, efeitos e fala (SSI263); sem ela, o som sai no alto-falante.

### MSX1

Use a ROM como cartucho de 32K no Slot 1 e ligue o micro.

### ZX Spectrum, TK90X e TK95

O mesmo programa serve para todos, mas precisa de 48K: o TK90X de 16K não serve.

| Micro | Arquivo | Como carregar |
|---|---|---|
| Spectrum 48K | .tap ou .tzx | `LOAD ""` e ENTER |
| TK90X e TK95 | .tap ou .tzx (**use a fita**) | aperte uma tecla para sair da tela de cores, depois `LOAD ""` e ENTER |
| Spectrum 128K e +2 | .tap ou .tzx | Tape Loader |
| Spectrum +3 | .dsk | Loader |
| Spectrum com TR-DOS | .trd ou .scl | `RUN` e ENTER |

Os controles e os detalhes estão no [LEIA-ME do Spectrum](spectrum/LEIA-ME_v1.04.md).

### Manual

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

Os desenhos são descritos em Python (comum/gera_desenhos_v1.50.py), que escreve as tabelas em assembly. Os testes rodam o jogo num 6502 simulado (py65), e a versão Apple também foi testada numa placa MasterEMU, que emula a CFFA e recebe o disco por Wi-Fi.

### A versão TK2000

O TK2000 não tem modo texto, sincronismo vertical, joystick nem Mockingboard. A versão dele lê o teclado como matriz (dá para andar e atirar ao mesmo tempo), desenha os textos na alta resolução, usa só o alto-falante, tem ajuste de velocidade no menu e sai com CTRL+Q. Roda sobre o TKProDOS, o porte do ProDOS para o TK2000.

### A versão ZX Spectrum e TK90X

Nasceu da versão MSX. O Spectrum não tem sprites e só aceita duas cores em cada quadrado de 8 x 8 pontos, então tudo é desenhado pelo programa. O jogo descobre sozinho se está num Spectrum (50 Hz) ou num TK90X (60 Hz) e mantém o mesmo ritmo nos dois. O som sai no chip AY, quando existe, ou no alto-falante. Há fala para o Currah µSpeech, o Cheetah Sweet Talker e o Fuller Orator, mas só os comandos enviados foram conferidos, em aparelhos simulados: ninguém ouviu o resultado ainda.

## A versão do Apple II Plus

O II Plus não tem sincronismo vertical, minúsculas nem aviso de tecla solta. Por isso, na versão dele:

- cada toque na seta (ou A / D) anda um trecho e para; segurando a seta junto com **REPT**, o ferro segue andando; o joystick funciona como no IIe;
- **V** no menu escolhe a velocidade, de 1 a 5 (o padrão é 4);
- menu e ajuda aparecem só em maiúsculas.


## Compilar

Precisa de ca65/ld65 (pacote cc65) e Python 3.

- Apple: dentro de apple2/, rode bash compila.sh (usa o cadius para montar o disco).
- TK2000: dentro de tk2000/, rode bash compila.sh (usa o AppleCommander, comando ac).
- MSX1: dentro de msx/, rode sh compila.sh (usa o sjasmplus; não precisa do cc65).
- ZX Spectrum e TK90X: dentro de spectrum/, rode sh compila.sh (também só com o sjasmplus).

Os desenhos e a capa das quatro versões saem de comum/ (veja [comum/LEIA-ME.md](comum/LEIA-ME.md)). A capa já vem pronta na pasta dados/ de cada versão; a do Spectrum é feita a partir da capa do MSX.

## O que falta para a 1.0

- Testar o TK2000, o MSX, o ZX Spectrum e o TK90X em micros de verdade.
- Ouvir a fala do Spectrum num aparelho de verdade.
- Testar o joystick em hardware.
- Escolher a música definitiva da capa.
- Modo para dois jogadores.

## Licença

Creative Commons Atribuição-NãoComercial 4.0 (CC BY-NC 4.0): pode copiar e adaptar citando o Tabajara Labs, sem uso comercial. Veja [LICENCA.md](LICENCA.md) ([English](LICENCA_en.md)).

A licença vale para o que é de autoria do Tabajara Labs. O ProDOS (Apple) e o TKProDOS presentes nas imagens de disco são de terceiros e continuam com os direitos dos seus titulares.
