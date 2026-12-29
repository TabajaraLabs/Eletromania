# ELETROMANIA

**Manual de instruções** · versão 0.9 beta · Apple IIe (64K) · (C) 2026 Tabajara Labs · www.tabalabs.com.br

---

## A história

Era uma terça-feira como outra qualquer na bancada do Tabajara Labs. O café estava morno, o osciloscópio piscava e, como sempre, alguém tinha deixado o ferro de soldar ligado.

Ninguém sabe ao certo quem encostou o fio desencapado na gaveta de sucata. O que se sabe é que houve um estalo, um cheiro de baquelite e um silêncio comprido. Depois, um resistor de 4k7 abriu os olhos.

Em poucos minutos a gaveta inteira estava de pé: capacitores, diodos, transistores, LEDs piscando de raiva e uma fileira de integrados marchando em formação. Décadas jogados no escuro, misturados com parafuso e porca. Eles queriam vingança. E atrás deles vinham os chefões: **os processadores**, ofendidos por terem sido trocados por modelos mais novos.

Só sobrou uma ferramenta para defender a bancada. **Você. O ferro de soldar.**

Seu tiro é um pingo de solda. Sua vida é a bateria. Seu maior inimigo, além de todos os outros, é o superaquecimento.

Boa sorte. E não queime o dedo.

## Como carregar

- **Pelo disco do jogo:** é só dar o boot.
- **No seu volume ProDOS:** copie para a mesma pasta os arquivos `ELETRO.SYSTEM`, `ELETRO`, `DADOS`, `TITULO` e `SOM`. Abra o `ELETRO.SYSTEM` pelo Bitsy Bye ou pelo seu lançador (no BASIC: `-ELETRO.SYSTEM`).

Precisa de um Apple IIe com 64K. Mockingboard é opcional: com ela há música, efeitos e fala; sem ela, o alto-falante do Apple dá conta.

## Capa e menu

Na capa, aperte uma tecla ou um botão. O menu conta a história do jogo, com o endereço do Tabajara Labs rodando em volta da tela.

| Tecla | O que faz |
|---|---|
| E / P | English / Português |
| C | Teclado e joystick (automático) / somente teclado |
| S | Troca o slot da Mockingboard (4, 5, 2) e testa o som |
| Espaço, Return ou botão | Jogar |
| ESC | Sair |

Achou um defeito ou tem uma ideia? Escreva para alexandre.tabajara@gmail.com.

## Controles

| Ação | Teclado | Joystick |
|---|---|---|
| Mover | Setas ou A / D | Manche |
| Atirar | Espaço ou teclas Maçã | Botões |
| Ajuda (pausa) | H | |
| Sair para o ProDOS | ESC | |

## Como se joga

- **Bateria:** é a sua munição e a sua energia. Cada tiro gasta um pouco; cada acerto devolve. Zerou, lá se vai um ferro de reserva.
- **Calor:** atirar sem parar enche a caixa de calor. Encheu, o ferro trava até esfriar.
- **Ferros de reserva:** aparecem no canto de baixo. Perdeu todos, fim de jogo.
- **Ondas:** os componentes descem se mexendo, cada família do seu jeito. Os integrados perdem uma perninha a cada pingo.
- **Raios:** componentes em curto soltam faíscas em cima de você. Desvie, porque custam bateria.
- **Sons de dano:** atingido, o ferro faz um bzzz de curto-circuito; quando morre, um estouro.
- **Bônus voador:** de vez em quando passa lá no alto uma EPROM, uma memória DALLAS ou um display "6502". Acerte.
- **Bônus de fase:** a carga que sobrou vira pontos.
- **Desafio:** a cada 3 ondas, uma chuva de peças. Não adianta atirar: só desvie.
- **Dificuldade:** o jogo observa você. Se está indo bem, aperta; se está apanhando, alivia.

## Os chefões

Depois de 17 ondas aparece um chefão. Ele fica no meio da tela e despeja instruções em cima de você. As instruções engolem seus pingos e drenam a bateria se encostarem. Cada volta traz o chefe seguinte, mais rápido.

| # | Chefe | Arma | Ficha na bancada |
|---|---|---|---|
| 1 | Zilog Z80 | Nop | Nunca superou ter perdido o trono do 8 bits. |
| 2 | National NSC800 | DJNZ | O primo econômico e desconhecido. Quer ser notado. |
| 3 | Intel 8088 | HLT | Ganhou na loteria do IBM PC e não deixa ninguém esquecer. |
| 4 | Motorola 68000 | TRAP | Grandão, de cerâmica, com um currículo cheio de computadores famosos. |
| 5 | Texas TMS9900 | BLWP | Enorme e esquecido. Literalmente: guarda os registradores na RAM. |
| 6 | DEC Alpha | UNOP | 64 bits, dois parafusos e nenhuma modéstia. |
| 7 | Intel Pentium Pro | HCF | Aguenta 100 pingos. Não peça para ele dividir. |
| 8 | RCA 1802 | IDL | Veterano espacial. Sem pressa. |
| 9 | Intel 4004 | JUN | O vovô de todos. Pequeno e ranzinza. |
| 10 | Inmos Transputer | STOPP | Veio do futuro dos anos 80 para paralelizar a sua derrota. |
| 11 | Signetics 25120 | ??? | Memória só de escrita. Ninguém nunca conseguiu ler o que ela pensa. |
| 12 | MOS 6502 | JAM | A dona da casa. Está enfezada e, além de travar você, solta raios. |

## Dicas do ferreiro

- Fique embaixo de quem solta raio só o tempo de dar o pingo.
- Contra chefão, atire entre uma instrução e outra. Espalhar solta só alimenta o Nop.
- Guarde bateria no fim da onda: ela vira ponto.

---


## Atenção: spoiler! O que os chefões falam

Só leia se não aguentar de curiosidade (e só vale com Mockingboard).

| Chefe | Em português | Em inglês |
|---|---|---|
| Z80 | O mundo cabe em 64K | The world fits in 64K |
| NSC800 | Eu sou mais econômico | I am more economical |
| 8088 | Seiscentos e quarenta K dá e sobra | 640K ought to be enough |
| 68000 | Eu sou um Mac, um Amiga e um Atari | I am a Mac, an Amiga and an Atari |
| TMS9900 | Cadê meus registradores? | Where are my registers? |
| Alpha | Sessenta e quatro bits, bebê | Sixty four bits, baby |
| Pentium Pro | Pentium inside, cannot divide | Pentium inside, cannot divide |
| 1802 | Eu já fui pro espaço | I have been to space |
| 4004 | Respeita o vovô | Respect your grandpa |
| T800 | Hasta la vista, baby | Hasta la vista, baby |
| 25120 | Só escrevo, nunca leio | I only write, never read |
| 6502 | Nesta casa mando eu | In this house, I rule |
