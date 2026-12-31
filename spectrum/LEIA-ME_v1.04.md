# Eletromania para ZX Spectrum e TK90X (v1.04, 31/12/2026)

Porte do Eletromania em Z80, feito a partir da versão MSX1 1.04 (que segue o Apple II 1.54). Um programa só serve para as duas famílias de micro.

**Precisa de 48K.** O TK90X de 16K não serve.

## Arquivos

| Arquivo | Para |
|---|---|
| fita/ELETROMANIA_Spectrum_v1.04.tap | fita, emuladores, DivMMC e parecidos |
| fita/ELETROMANIA_Spectrum_v1.04.tzx | fita, emuladores e TZXDuino |
| disco/ELETROMANIA_Spectrum_v1.04.dsk | Spectrum +3 |
| disco/ELETROMANIA_Spectrum_v1.04.trd e .scl | TR-DOS (Beta 128, Pentagon) |

## Como carregar

| Micro | O que fazer |
|---|---|
| Spectrum 48K | `LOAD ""` e ENTER, e tocar a fita (3 min 25 s) |
| TK90X e TK95 | apertar uma tecla para sair da tela de cores, depois `LOAD ""` e ENTER |
| Spectrum 128K e +2 | escolher Tape Loader |
| Spectrum +3 | pôr o disco e escolher Loader |
| Com TR-DOS | `RUN` e ENTER |

## Controles

| Tecla | Função |
|---|---|
| A / D, O / P ou setas (CAPS+5 e CAPS+8) | mover |
| Espaço | atirar |
| Joystick Kempston, Sinclair 1 e 2, Fuller | mover e atirar |
| H | ajuda |
| SYMBOL+Q | volta para a capa |
| No menu: E / P | inglês / português |
| No menu: S | troca o som: AY, alto-falante, desligado |

## O que o jogo descobre sozinho

O menu mostra o resultado, por exemplo "TK90X 60 Hz, beeper".

| Item | Como |
|---|---|
| 50 ou 60 Hz | mede quanto tempo passa entre duas interrupções |
| Spectrum, 128K ou TK90X/TK95 | tempo do quadro e uma assinatura na ROM do TK |
| AY (128K, +2, +3 ou caixa Fuller) | escreve e lê de volta um registro; sem AY, toca no alto-falante |
| Voz | Currah µSpeech, Cheetah Sweet Talker e Fuller Orator |
| Joystick Kempston e Fuller | lê a porta antes de começar |

Nada disso trava quando o aparelho não existe. O jogo não chama rotinas nem usa as letras da ROM, por isso as diferenças entre as ROMs não atrapalham.

## Voz

As frases são as do Apple II, convertidas para os sons do SP0256. O Currah fala durante o jogo. O Sweet Talker e o Orator param o Z80 enquanto falam; por isso só falam na capa, nos chefões e no fim de jogo. No meio da ação a frase só aparece escrita.

## Velocidade

O jogo anda pelo relógio do vídeo, então o ritmo é o mesmo a 50 e a 60 Hz: o desafio dura 19,4 s nos dois.

| Dificuldade máxima | 50 Hz (Spectrum) | 60 Hz (TK90X) |
|---|---|---|
| Quadros perdidos nas 17 ondas, em média | 0,6% | 1,5% |
| Pior onda | 1,6% | 2,6% |

No desafio difícil a 60 Hz, de 1/4 a metade das voltas leva dois quadros. O jogo compensa andando em dobro, e o movimento fica menos liso.

## Testes: só em emulador (Fuse 1.6)

- Fita TAP e TZX no 48K, 128K e +2, no tempo real de carga; TAP em seis ROMs de TK90X/TK95 a 60 Hz; DSK no +3; TRD e SCL num 48K com TR-DOS 5.03.
- Um robô jogou mais de 200 ondas, com os 12 chefões, sem travar (com vidas infinitas; as primeiras 128 ondas no TK90X, da 134 à 206 no 128K).
- Desafio: parado em qualquer lugar, o ferro é sempre atingido.
- Teclas, Kempston e Fuller; som gravado e notas conferidas; vozes com aparelhos simulados, sem ouvir o resultado.

**Ainda não testado**

- Nada em micro de verdade.
- Discos no TK90X. A ROM do TR-DOS 5.03 e a da CBI-95 não funcionaram no emulador junto com a ROM do TK90X. No TK, usar a fita.
- O tempo exato do vídeo do TK90X: foi usado o modo de 60 Hz do emulador (59136 ciclos por quadro). Se o real for um pouco diferente, a detecção tem folga.

## Limites do Spectrum

- Duas cores por quadrado de 8 x 8 pontos: cada componente tem uma cor no corpo e outra nos terminais, e dois que se cruzam trocam de cor por um instante.
- No painel aparece só o número da fase, sem a palavra WAVE.
- No alto-falante a música toca enquanto o jogo não está desenhando; é mais áspera que no AY.

## Como montar

Precisa de sjasmplus e python3:

    SJASMPLUS=/caminho/sjasmplus sh compila.sh

Os desenhos vêm de `comum/`; textos, chefões, música e capa, do gerador do MSX; as falas, do Apple II.
