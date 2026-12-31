# Eletromania para MSX1 (v1.02, 30/12/2026)

Porte do Eletromania do Apple II (fontes 1.51) para MSX1, em Z80, SCREEN 2, cartucho ROM.

## ROM

Agora há **uma ROM só**: `eletromania_msx32_v1.02.rom` (32 KB, endereços 4000h-BFFFh), com a capa desenhada igual à do Apple II.
No emulador, inserir no Slot 1. A versão do menu mostra 1.02.

A de 16 KB saiu: o jogo já ocupava 16346 dos 16384 bytes, e a capa original não cabe junto.

## O que foi corrigido na 1.02

| Problema | Causa e correção |
|---|---|
| Travava no desafio, com um tom contínuo | Duas das cinco peças eram montadas fora da RAM do jogo, por cima da memória do sistema. Erro de endereço, corrigido. |
| Jogo e tiro lentos | Quando a volta do laço leva dois quadros, tudo passa a andar o dobro (peças até 3 pontos por vez). O pingo sobe a 5 pontos por quadro (atravessa a tela em 0,5 s). |
| Música demorava a começar | Havia a espera da fala, que no MSX não existe. |
| Capa diferente | Voltou a capa original. |
| Opção teclado/joystick no menu | Removida; os dois funcionam sempre. |
| EPROM/DALLAS mostravam lixo no lugar do último zero | Agora mostram 500, 800 e 900 (displays). |

## Controles

| Tecla | Função |
|---|---|
| Setas ou A / D | mover |
| Espaço | atirar |
| Joystick (porta 1 ou 2) | mover e atirar |
| H | ajuda |
| ESC | volta para a capa |
| No menu: E / P | inglês / português |
| No menu: S | liga e desliga o som |

## O que muda em relação ao Apple II

- Mais cor nos componentes, integrados, chefões e palavras.
- Sem fala sintetizada (o MSX não tem o chip da Mockingboard); as frases aparecem escritas.
- Som e música pelo PSG.

## Testes (openMSX)

Com uma BIOS de MSX2 (a do seu blueMSX) e com a C-BIOS de MSX1: capa, menu, música, jogo automático até a fase 8 com dois desafios completos, queda das peças, pontos de EPROM, DALLAS e display, integrados e o chefão Z80.

Não repetidos nesta versão: os outros 11 chefões, ajuda, fim de jogo e ESC (testados na 1.01).

Ainda não testado: blueMSX, MSX de verdade, joystick, som de ouvido e o ritmo jogado por uma pessoa.

## Como montar

Precisa de sjasmplus e python3:

    SJASMPLUS=/caminho/sjasmplus sh compila.sh
