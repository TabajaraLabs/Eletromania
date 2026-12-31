; Eletromania v1.39 - 12 bosses, desafio 4x, raios nas ondas, dados em $0900 (arquivo DADOS)
; Eletromania v1.10 - 13 componentes + 4 CIs em ondas; sprites gerados em RAM (Apple IIe).
; Setas (ou A/D) movem, MACA ABERTA/FECHADA (botoes do joystick) ou ESPACO atiram, ESC sai.
SPR  = $06          ; tabela de 7 deslocamentos
SRC  = $08
DST  = $EB
XP   = $ED
YP   = $EE
H    = $EF
PL   = $FA
PH   = $FC
NRES = 15
TESTE = 0            ; 1 = teclas de teste (setas trocam de fase, F fim, B boss)
FERRO_Y = 144
PASSO_DESCE = 10        ; passos para descer 1 linha (menor = mais rapido)
PASSO_CI8 = 7
Z_LO = $B000         ; tabelas de linha usadas no fim de jogo
Z_HI = $B100
Z_LIXO = $B200
ZK = 77              ; custo dos 4 passos, em voltas de "meio"
BUF = $9600          ; sprites gerados em RAM: area do BASIC.SYSTEM ($9600-$BDFF), que o jogo nao usa mais
perna = $0800        ; pernas dos CIs (120) e pinos do chefe (64): na pagina $08, livre, e nao
pino = $0878         ; dentro do programa; os dois sao preenchidos antes de cada uso
NONDAS = 17
NBOSS = 12
NRAIO = 4
ZM = 4              ; meia zona morta do joystick (cerca de 2% do curso)
NQ = 16              ; pecas caindo no desafio
SOM = $A100          ; modulo da Mockingboard (arquivo SOM)
.ifndef PLUS
PLUS = 0             ; 1 = Apple II Plus: sem VBL, sem minusculas, sem repeticao de tecla
.endif

        cld
        lda $BE00           ; com BASIC.SYSTEM: liga CSW/KSW direto nos dispositivos
        cmp #$4C            ; (a area dele vai virar memoria do jogo; ESC cai no Monitor)
        bne sembas
        ldx #3
:       lda $BE30,x
        sta $36,x
        dex
        bpl :-
sembas: lda $3F3            ; estraga o byte de partida: o proximo RESET da boot
        eor #$5A
        sta $3F4
        sta $C000           ; 80STORE off
        sta $C00C           ; 40 colunas
        bit $C050           ; graficos
        bit $C052           ; tela cheia
        bit $C054           ; pagina 1
        bit $C057           ; hi-res
        bit $C010
.if PLUS
        lda $C061           ; botao ja "apertado" na partida = nao existe
        eor #$FF
        sta bm1
        lda $C062
        eor #$FF
        sta bm2
.endif
        jsr som_carga
        lda #0              ; "Eletromania!" e a musica da capa
        jsr fala
        lda #170            ; a musica da capa so entra ~1,5 s depois da fala
        sta esp_mus
titulo: jsr vbl
        lda esp_mus
        beq tit_tec
        dec esp_mus
        bne tit_tec
        lda #0
        jsr musica
tit_tec:
        lda $C000           ; a capa ja esta na tela (BLOAD no STARTUP): espera tecla ou botao
        cmp #$C8            ; 'H'
        beq tit_aj
        cmp #$E8            ; 'h'
        bne tit_nao
tit_aj: jsr ajuda
        jmp titulo
tit_nao:
.if PLUS
        jsr botao
        ora $C000
        bpl titulo
.else
        ora $C061
        ora $C062
        bpl titulo
.endif
tit_ok: bit $C010
        bit modulo          ; menu de idioma e controle (vem no arquivo SOM)
        bpl :+
        jsr SOM+20
        bcc :+
        jmp sair
:       jsr cala

novo_jogo:
        lda #1
        sta adapt
        lda #0
        sta limpas
        sta apanhou
        lda #0
        sta DST
        lda #$20
        sta DST+1
        ldx #$20
        lda #0
        tay
:       sta (DST),y
        iny
        bne :-
        inc DST+1
        dex
        bne :-
        ldx #5
:       sta pts,x
        dex
        bpl :-
        lda #126
        sta ferro_x
        lda #0
        sta dir
        sta tiro_on
        sta preso
        sta passo
        sta ult
        sta calor
        sta quente
        sta desafio
        sta som_len
        sta quadro
        lda #$A7
        sta rnd
        lda #0
        sta onda
        lda #3
        sta vidas
        lda #28
        sta bat
        jsr ve_joy
        jsr painel
        jsr nova_onda

laco:
.if PLUS
        lda #1              ; quadro de jogo: espera curta
        sta no_laco
.endif
        jsr vbl
        inc quadro
        ; ---- botoes (linhas separadas do teclado) ----
.if PLUS
        jsr botao
.else
        lda $C061
        ora $C062
.endif
        bpl :+
        jsr atira
:       inc ult             ; quadros desde a ultima seta (satura em 255)
        bne :+
        dec ult
:
        ; ---- teclado ----
        lda $C000
        bmi :+
        jmp semnova
:
        and #$7F
        cmp #$1B
        bne :+
        jmp sair
:       cmp #'h'
        beq tecla_h
        cmp #'H'            ; H = ajuda (o jogo fica parado; a tela grafica nao e tocada)
        bne :+
tecla_h: jsr cala
        jsr ajuda
        lda #0
        sta dir
        sta preso
        sta passo
        jmp laco
:
.if TESTE                   ; TEMPORARIO - tirar na versao final (TESTE = 0)
        cmp #'f'
        beq tecla_f
        cmp #'F'            ; F = fim de jogo na hora (ver as animacoes)
        bne :+
tecla_f: jmp perdeu
:       cmp #'b'
        beq tecla_b
        cmp #'B'            ; B = direto para o boss
        bne nao_b
tecla_b: bit $C010
        lda #0
        sta tiro_on
        ldx prox_ch
        lda ondas_b,x
        sta onda
        inx
        cpx #NBOSS
        bcc :+
        ldx #0
:       stx prox_ch
        jsr chefe_ini
        jmp laco
nao_b:  cmp #$0B            ; seta para cima: proxima fase
        beq fase_mais
        cmp #$0A            ; seta para baixo: fase anterior
        bne fase_ok
        lda onda
        sec
        sbc #2
        bcs :+
        lda #0
:       sta onda
        lda #1
        sta desafio          ; descendo: vai direto para a fase
fase_mais:
        bit $C010
        lda #0
        sta calor
        sta quente
        sta tiro_on
        jsr limpa_campo
        lda chefe
        bne :+
        lda desafio         ; no teste, a seta p/ cima tambem passa pelo desafio
        bne :+
        jsr proxima
        jmp laco
:       jsr nova_onda
        jmp laco
fase_ok:
.endif
.if PLUS
:       cmp #$60            ; IIe sem CAPS LOCK manda minusculas
        bcc km_u
        and #$DF
km_u:   cmp #' '
        bne :+
        jsr atira           ; um tiro por toque; o ferro continua andando
        jmp leu
:       cmp #$08
        beq esq
        cmp #'A'
        beq esq
        cmp #$15
        beq dirt
        cmp #'D'
        beq dirt
        cmp #'S'            ; S = parar
        bne leu
        lda #0
        beq seta
esq:    lda #$FF
        bne seta
dirt:   lda #1
seta:   sta dir             ; cada toque anda um trecho e para (o II+ nao avisa quando
        lda #TRECHO         ; a tecla solta); com REPT, os toques emendam
        sta curso
leu:    bit $C010
semnova:
.else
:       cmp #' '
        bne :+
        jsr atira
        lda #0              ; espaco preso esconde quando a seta e solta
        sta dir
        sta passo
        lda #1
        sta preso
        jmp leu
:       cmp #$08
        beq esq
        cmp #'A'
        beq esq
        cmp #'a'
        beq esq
        cmp #$15
        beq dirt
        cmp #'D'
        beq dirt
        cmp #'d'
        beq dirt
        jmp leu
esq:    lda #$FF
        bne seta
dirt:   lda #1
seta:   ldx preso
        bne curto
        sta dir             ; normal: anda enquanto a tecla estiver apertada
        jmp leu
curto:  ldx ult             ; com espaco preso: um passo curto por toque
        cpx #8              ; (ignora a repeticao automatica, mais rapida que isso)
        bcc :+
        sta dir
        lda #12
        sta passo
:       lda #0
        sta ult
leu:    bit $C010
        jmp mover
semnova:
        lda $C010           ; bit 7 = alguma tecla apertada (IIe)
        bmi segura
        lda #0
        sta dir
        sta preso
        sta passo
        jmp mover
segura: lda passo
        beq mover
        dec passo
        bne mover
        lda #0
        sta dir
.endif
        ; ---- ferro ----
mover:  jsr resfria
.if PLUS
        jsr le_joy          ; o joystick manda quando sai do centro
        cmp #0
        beq mv_tec
        ldx #0
        stx dir
        beq mv1
mv_tec: lda curso
        beq mv_par
        dec curso
        lda dir
        jmp mv1
mv_par: sta dir             ; A = 0
.else
        lda dir
        bne mv1
        jsr le_joy
.endif
mv1:    cmp #0
        beq desf
        bmi me
        lda ferro_x
        cmp #252
        bcs desf
        adc #2
        sta ferro_x
        jmp desf
me:     lda ferro_x
        beq desf
        sec
        sbc #2
        sta ferro_x
desf:   lda ferro_x
        sta XP
        lda #FERRO_Y
        sta YP
        lda #16
        sta H
        lda #<spr_iron
        ldx #>spr_iron
        jsr desenha
        ; ---- pingo ----
        lda tiro_on
        beq inimigos
        lda tiro_y
        cmp #8
        bcs sobe
        jsr apaga_tiro
        jmp inimigos
sobe:   sec
        sbc #4
        sta tiro_y
        jsr pos_tiro
        lda #<spr_drop
        ldx #>spr_drop
        jsr desenha
        ; ---- inimigos ----
inimigos:
        lda chefe
        beq :+
        jmp chefe_q
:       lda desafio
        beq :+
        jmp chuva
:       jsr raios
        jsr eprom
        lda quadro
        and #1
        sta par
        bne :+
        inc andou           ; descida: cada tipo tem seu ritmo
        ldx passo_d
        lda tipo
        cmp #3
        bne vdesc
        ldx passo_c8        ; CI de 8: desce mais depressa
vdesc:  stx tmp
        lda andou
        cmp tmp
        bcc :+
        jsr descer
:       lda tipo
        cmp #3
        bcc pequenos
        jmp chips
pequenos:
        inc terco           ; 0,1,2: os capacitores (altos) andam em tres turmas
        lda terco
        cmp #3
        bcc :+
        lda #0
        sta terco
:       lda turmas
        cmp #3
        bne :+
        lda terco
        sta par
:       jsr vel_base        ; pixels por vez (mais depressa a cada boss vencido)
        sta vel
        lda onda            ; a partir da segunda volta: para, arranca, normal
        cmp #8
        bcc :++
        lda quadro
        and #$C0
        bne :+
        sta vel             ; parado
:       cmp #$40
        bne :+
        lda #2
        sta vel
:       ldx par
prox:   stx idx
        lda vivo,x
        bne :+
        jmp seg
:       lda vel
        sta nv
        cmp #2              ; 2 pontos de uma vez podem deixar rastro: apaga antes
        bcc mv_
        jsr na_borda
        bcc mv_
        jsr apaga_res
        ldx idx
mv_:    ldx idx
        lda nv
        beq desr
        dec nv
        jsr sentido         ; C=1: este anda para a esquerda
        bcc direita
esquerda:
        lda res_x,x
        bne :+
        jsr apaga_res
        ldx idx
        lda #251
        sta res_x,x
        jmp mv_
:       dec res_x,x
        jmp mv_
direita:
        lda res_x,x
        cmp #251
        bcc avanca
        jsr apaga_res       ; saiu pela direita: volta pela esquerda
        ldx idx
        lda #0
        sta res_x,x
        jmp mv_
avanca: inc res_x,x
        jmp mv_
desr:   ldx idx
        lda tab_y,x
        clc
        adc desce
        jsr onda_y          ; ondulacao, conforme o movimento
        jsr volta_y         ; saiu por baixo: reaparece em cima
        pha
        sec
        sbc res_y,x
        bcs vy1
        eor #$FF
        adc #1
vy1:    cmp #20
        bcc vy2
        jsr apaga_res       ; pulou: apaga no lugar antigo
        ldx idx
vy2:    pla
        sta res_y,x
        sta YP
        lda res_x,x
        sta XP
        ldy comp
        lda c_h,y
        sta H
        lda comp
        cmp #3
        bne acende
        lda idx             ; vizinhos alternados, troca a cada meio segundo
        lsr
        lda quadro
        bcc :+
        eor #$20
:       and #$20
        beq acende
        lda #<spr_off
        ldx #>spr_off
        bne pinta
acende: ldy comp
        lda idx
        jsr escolhe_cor
        ldx XP
        lda div7,x
        and #1
        sta k_t
        ldx k_cor
        beq :+              ; branco: copia 0
        dex
        txa
        eor k_t
        tax
:       lda v_lo,x
        pha
        lda v_hi,x
        tax
        pla
pinta:  jsr desenha
        jsr bate_peca       ; encostou no ferro?
        ; ---- acerto ----
        ldx idx
        lda tiro_on
        beq seg
        ldy comp
        lda res_y,x
        clc
        adc c_alvo,y
        cmp tiro_y
        bcc seg             ; pingo abaixo
        lda tiro_y
        clc
        adc #4
        cmp res_y,x
        bcc seg             ; pingo acima
        lda tiro_x
        clc
        adc #5
        sec
        sbc res_x,x
        cmp #14
        bcs seg
        lda #0
        sta vivo,x
        dec restam
        jsr apaga_res
        jsr acertou
seg:    ldx idx
        inx
        inx
        lda turmas
        cmp #3
        bne :+
        inx
:
        cpx #NRES
        bcs fim
        jmp prox
fim:    lda restam
        bne fim_b
        jsr bonus
        jsr subir
        jsr esponja
        jsr limpa_campo
        jsr proxima
        lda #0
        sta bateu
fim_b:  lda bateu
        beq :+
        jmp colisao
:       lda bat
        bne volta
        lda tiro_on
        bne volta
        dec vidas           ; bateria acabou: gasta um ferro de reserva
        beq perdeu
        jsr descer_nivel
        lda #28
        sta bat
        lda #0
        sta calor
        sta quente
        jsr barra
        jsr vidas_des
        lda #160            ; morreu: estouro
        ldx #30
        ldy #60
        jsr som
        lda #60             ; descarregou: desce
        ldx #30
        ldy #5
        jsr som
volta:  jmp laco

; ---- fim de jogo: ferro grande e triste, 3 animacoes sorteadas sem repetir ----
; z_tipo: 0 = o ferro murcha, 1 = fumaca magica, 2 = danca dos componentes
perdeu: jsr vidas_des
        jsr limpa_campo
        jsr cala
        lda #6              ; "Fim de jogo"
        jsr fala
        ldx #110
        jsr espera_q
        jsr cala
        lda #<txt_fim
        sta SRC
        lda #>txt_fim
        sta SRC+1
        lda #14
        sta XP
        lda #2
        sta YP
        lda #11        ; "FIM DE JOGO"
        jsr texto
        lda z_tipo          ; proxima = anterior + 1 ou + 2 (nunca a mesma)
        sta tmp
        jsr sorteia
        and #1
        sec
        adc tmp
:       cmp #3
        bcc :+
        sbc #3
        bcs :-
:       sta z_tipo
        lda #0
        sta som_len
        sta z_est
        sta z_fase
        sta z_jp
        sta j_rem
        sta j_est
        lda #7
        sta z_ji
        ldx #7              ; posicoes iniciais dos componentes e da fumaca
:       lda z_y0,x
        sta z_y,x
        txa
        asl
        asl
        clc
        adc #14
        sta z_py,x
        txa
        and #3
        clc
        adc #17
        sta z_px,x
        dex
        bpl :-
        jsr z_prep
        jsr ferro_g
        jsr z_passo
        ldx #45             ; silencio antes, para o primeiro nao se perder
        jsr espera_q
        lda #1
        jsr z_murcha
        lda #112            ; fue...
        ldx #22
        ldy #0
        jsr fue
        ldx #18
        jsr espera_q
        lda #2
        jsr z_murcha
        lda #128            ; fue...
        ldx #22
        ldy #0
        jsr fue
        ldx #18
        jsr espera_q
        lda #3
        jsr z_murcha
        lda #148            ; fueeeeeeeeeee (com tremido)
        ldx #150
        ldy #1
        jsr fue
        jsr z_resto
        bit $C010
z_laco: ldx #6
        jsr espera_q
        jsr z_passo
        lda $C000
        bpl z_laco
        bit $C010
        and #$7F
        cmp #$1B
        bne :+
        jmp sair
:       jmp novo_jogo

z_murcha:                   ; antes de cada fue: murcha mais um pouco ou mexe
        pha
        jsr z_resto
        pla
        sta tmp
        lda z_tipo
        bne z_passo
        lda tmp
        sta z_est
        jmp ferro_g

z_passo:                    ; um quadro da animacao
        inc z_fase
        lda z_tipo
        bne :+
        lda z_est           ; a fumacinha so sai depois de murchar de vez
        cmp #3
        bcs :+
        rts
:       lda z_tipo
        cmp #2
        beq z_comps
        jsr z_fuma
        lda z_tipo
        cmp #1
        beq z_comps
        rts

; --- componentes dancando (tipo 2) ou despencando (tipo 1) ---
z_comps:
        ldx #7
zc1:    stx z_i
        lda z_col,x
        sta z_bx
        lda z_y,x
        sta YP
        lda z_n,x
        tay
        lda c_h,y
        clc
        adc #4
        sta z_bh
        jsr z_apaga         ; limpa a caixa (5 colunas)
        ldx z_i
        lda z_y,x
        sta YP
        lda z_tipo
        cmp #2
        beq zc2
        lda z_y,x           ; despenca de 3 em 3 e volta la para cima
        clc
        adc #3
        cmp #154
        bcc :+
        lda #14
:       sta z_y,x
        sta YP
        jmp zc4
zc2:    txa                 ; danca: um passo para o lado, um pulinho
        clc
        adc z_fase
        sta tmp
        and #1
        clc
        adc z_bx
        sta z_bx
        lda tmp
        and #2
        asl
        adc YP
        sta YP
zc4:    ldy z_n,x
        lda c_artl,y
        sta SRC
        lda c_arth,y
        sta SRC+1
        lda c_h,y
        sta z_bh
        cpx #2              ; o LED pisca: aceso (cheio) e apagado (contorno)
        bne zc8
        lda z_fase
        and #4
        beq zc8
        lda #<c13
        sta SRC
        lda #>c13
        sta SRC+1
zc8:    ldx z_i
        ldy z_n,x
        lda #0
        jsr escolhe_cor
        lda #0
        sta k_lin
        lda SRC+1           ; LED apagado: branco
        cmp #>c13
        bne :+
        lda SRC
        cmp #<c13
        bne :+
        lda #0
        sta k_cor
:       jsr z_blit
zc9:    ldx z_i
        dex
        bmi zc10
        jmp zc1
zc10:   rts

z_blit:                     ; SRC = arte de 4 bytes por linha, z_bx, YP, z_bh
        ldx YP
        cpx #162
        bcs zb9
        lda ylo,x
        clc
        adc z_bx
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        ldy #3
:       lda (SRC),y
        sta (DST),y
        dey
        bpl :-
        lda z_bx
        and #1
        jsr pinta4
        lda SRC
        clc
        adc #4
        sta SRC
        bcc :+
        inc SRC+1
:       inc YP
        dec z_bh
        bne z_blit
zb9:    rts

z_apaga:                    ; zera 5 colunas a partir de z_bx, z_bh linhas
        ldx YP
        cpx #162
        bcs za9
        lda ylo,x
        clc
        adc z_bx
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        ldy #4
        lda #0
:       sta (DST),y
        dey
        bpl :-
        inc YP
        dec z_bh
        bne z_apaga
za9:    rts

; --- fumaca: 8 bolinhas que sobem da ponta ---
z_fuma: ldx #7
:       stx z_i
        jsr z_uma
        ldx z_i
        dex
        bpl :-
        rts
z_uma:  stx z_i             ; anda a bolinha X
        lda #0
        jsr z_bola          ; apaga
        ldx z_i
        lda z_py,x
        sec
        sbc #3
        cmp #14
        bcs zf2
        lda z_tipo          ; renasce na ponta (entortada: mais a direita)
        bne :+
        ldy z_est
        lda z_ponta,y
        jmp zf0
:       lda #19
zf0:    sta z_px,x
        lda #40
        bne zf3
zf2:    pha
        jsr sorteia
        and #3
        clc
        adc z_px,x
        sec
        sbc #1
        cmp #13
        bcc :+
        cmp #28
        bcs :+
        sta z_px,x
:       pla
zf3:    sta z_py,x
        lda #1
        jmp z_bola

z_bola:                     ; A = 1 desenha, 0 apaga; bolinha X em (z_px, z_py)
        sta z_on
        lda z_px,x
        sta z_bx
        lda z_py,x
        sta YP
        lda #0
        sta z_bh
zl1:    ldx z_bh
        lda z_puf,x
        ldy z_on
        bne :+
        lda #0
:       pha
        ldx YP
        lda ylo,x
        clc
        adc z_bx
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        pla
        ldy #0
        sta (DST),y
        inc YP
        inc z_bh
        lda z_bh
        cmp #6
        bcc zl1
        rts

; --- o ferro grande: colunas 11..33, linhas 48..161; z_est = quanto murchou ---
ferro_g:
        lda #0
        sta z_i             ; linha 0..113
        sta z_seg
        lda fs_n
        sta z_bh            ; linhas que faltam no trecho
fg1:    ldx #22
        lda #0
:       sta z_lb,x
        dex
        bpl :-
        sta z_off
        lda z_i             ; deslocamento: a ponta entorta, o fio faz curva
        cmp #46
        bcs fg2
        lsr
        lsr
        sta tmp
        lda z_est
        asl
        asl
        sta z_off
        asl
        adc z_off           ; estagio x 12
        adc tmp
        tax
        lda fr_curva,x
        sta z_off
        jmp fg3
fg2:    cmp #105
        bcc fg3
        sbc #105
        asl
        sta z_off
fg3:    ldx z_seg           ; o corpo: faixa branca centrada
        lda #63
        clc
        adc z_off
        sec
        sbc fs_hw,x
        sta z_bx
        lda fs_hw,x
        asl
        sta z_on
fg4:    ldx z_bx
        ldy div7,x
        lda mod7,x
        tax
        lda z_bit,x
        ora z_lb,y
        sta z_lb,y
        inc z_bx
        dec z_on
        bne fg4
        ldx #NRISCO-1       ; os tracos pretos desta linha (rosto, fendas)
fg5:    lda z_i             ; cada traco tem linha inicial e altura
        sec
        sbc fr_l,x
        cmp fr_a,x
        bcs fg7
        stx tmp
        lda fr_n,x
        sta z_on
        lda fr_x,x
        clc
        adc z_off
        sta z_bx
fg6:    ldx z_bx
        ldy div7,x
        lda mod7,x
        tax
        lda z_bit,x
        eor #$7F
        and z_lb,y
        sta z_lb,y
        inc z_bx
        dec z_on
        bne fg6
        ldx tmp
fg7:    dex
        bpl fg5
        lda z_i
        clc
        adc #48
        tax
        lda ylo,x
        clc
        adc #11
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        jsr fg_cor
        inc z_i
        dec z_bh
        bne fg8
        inc z_seg
        ldx z_seg
        lda fs_n,x
        beq fg9
        sta z_bh
fg8:    jmp fg1
fg9:    rts

; copia a linha do ferro grande com a cor do trecho (coluna 11 + y)
fg_cor: ldx #0              ; 0 = branco (metal)
        lda z_i
        cmp #12
        bcs :+
        ldx #1              ; ponta: laranja
        bne fc_go
:       cmp #51
        bcc fc_go
        cmp #99
        bcs :+
        ldx #1              ; cabo: laranja cheio
        bne fc_go
:       cmp #105
        bcc fc_go
        ldx #2              ; fio: azul
fc_go:  txa
        beq fc_br
        asl
        asl
        tax                 ; 4 mascaras por cor, conforme y & 3
        ldy #22
:       tya
        and #3
        stx k_t
        ora k_t
        stx k_t
        tax
        lda z_lb,y
        and fc_m-4,x
        ora #$80
        sta (DST),y
        ldx k_t
        dey
        bpl :-
        lda z_i             ; linhas dos olhos: devolve o branco
        sbc #OLHO_1-1       ; (os ASL acima deixam C=0)
        cmp #OLHO_N
        bcs fc_f
        ldy #10
:       lda z_lb,y
        and fr_olho-7,y
        ora (DST),y
        sta (DST),y
        dey
        cpy #7
        bcs :-
fc_f:   rts
fc_br:  ldy #22
:       lda z_lb,y
        sta (DST),y
        dey
        bpl :-
        rts

; --- animacao durante o som: chamada a cada pulso do "fue" (preserva X) ---
z_fatia:                    ; no lugar de uma espera do "fue": 4 passos curtos e quase iguais
        stx z_sx
        lda #4
        sta z_nl
:       jsr z_un
        dec z_nl
        bne :-
        lda som_per         ; completa o tempo, para o tom ficar o mesmo
        sec
        sbc #ZK
        tay
:       nop
        nop
        dey
        bne :-
        ldx z_sx
        rts

; um passo: grava UMA linha na tela, ou prepara a proxima caixa
z_un:   lda j_rem
        beq z_job
        ldx j_y
        lda Z_LO,x
        clc
        adc j_col
        sta DST
        lda Z_HI,x
        adc #0
        sta DST+1
        lda j_w
        bne zu5
        ldy #4
:       lda (SRC),y
        sta (DST),y
        dey
        bpl :-
        bmi zu7
zu5:    ldy #0              ; fumaca: 1 byte, com espera para durar o mesmo que 5
        lda (SRC),y
        sta (DST),y
        ldy #13
:       dey
        bne :-
zu7:    lda SRC
        clc
        adc j_pas
        sta SRC
        lda SRC+1
        adc #0
        sta SRC+1
        inc j_y
        dec j_rem
        rts

z_job:  lda j_est
        beq zj_comp
        cmp #1
        bne :+
        jmp zj_apaga
:
        jmp zj_fuma

zj_comp:
        lda z_tipo
        bne zj_peca
        lda z_est           ; tipo 0: sem componentes; fumaca so no ultimo "fue"
        cmp #3
        bcc zj_nada
        lda #1
        sta j_est
        ldy #23
:       dey
        bne :-
        rts
zj_nada:
        ldy #24
:       dey
        bne :-
        rts
zj_peca:
        ldx z_ji
        inx
        cpx #8
        bcc :+
        inc z_fase
        ldx #0
:       stx z_ji
        lda z_col,x
        sta j_col
        lda #0
        sta j_w
        lda #5
        sta j_pas
        ldy z_n,x
        lda c_h,y
        clc
        adc #4
        sta j_rem
        lda z_y,x
        sta j_y
        ldy #0              ; y = numero da caixa
        txa
        asl
        tay
        cpx #2              ; LED piscando
        bne :+
        lda z_fase
        and #4
        beq :+
        ldy #16
:       lda z_tipo
        cmp #2
        beq zj_danca
        lda z_y,x           ; despencando
        clc
        adc #3
        cmp #154
        bcs :+
        sta z_y,x
        lda #5              ; a arte entra 3 linhas abaixo do topo da caixa
        bne zj_src
:       lda #14
        sta z_y,x
        ldy #18             ; so apaga; reaparece la em cima na proxima volta
        lda #0
        beq zj_src
zj_danca:
        txa
        clc
        adc z_fase
        sta tmp
        and #1              ; um passo para o lado
        beq :+
        iny
:       lda tmp
        and #2              ; um pulinho
        beq :+
        lda #0
        beq zj_src
:       lda #20
zj_src: clc
        adc z_cxl,y
        sta SRC
        lda z_cxh,y
        adc #0
        sta SRC+1
        lda z_tipo
        cmp #1
        bne :+
        lda #1              ; despencando: uma bolinha de fumaca depois de cada peca
        sta j_est
:       rts

zj_apaga:                   ; apaga a bolinha j_p
        ldx z_jp
        lda #<z_zero
        sta SRC
        lda #>z_zero
        sta SRC+1
        lda #2
        sta j_est
        ldy #16             ; para durar o mesmo que os outros passos
:       dey
        bne :-
zj_caixa:
        lda z_px,x
        sta j_col
        lda z_py,x
        sta j_y
        lda #6
        sta j_rem
        lda #1
        sta j_w
        sta j_pas
        rts

zj_fuma:                    ; anda a bolinha e desenha no lugar novo
        ldx z_jp
        jsr z_anda
        lda #<z_puf
        sta SRC
        lda #>z_puf
        sta SRC+1
        ldx z_jp
        jsr zj_caixa
        lda z_jp
        clc
        adc #1
        and #7
        sta z_jp
        lda #0
        sta j_est
        rts

z_resto:                    ; termina o que o "fue" deixou pela metade
        lda j_rem
        bne :+
        lda j_est
        cmp #2
        bne zr9
:       jsr z_un
        jmp z_resto
zr9:    rts

z_prep:                     ; antes da musica: caixas prontas (5 bytes por linha) e tabela de linhas
        ldx #0
        txa
zp0:    .repeat 11,k
        sta BUF+256*k,x
        .endrepeat
        inx
        bne zp0
zp1:    cpx #162
        bcs :+
        lda ylo,x
        sta Z_LO,x
        lda yhi,x
        sta Z_HI,x
        jmp zp2
:       lda #<Z_LIXO        ; abaixo do painel: joga fora
        sta Z_LO,x
        lda #>Z_LIXO
        sta Z_HI,x
zp2:    inx
        cpx #200
        bcc zp1
        lda #0
        sta z_i             ; caixa 0..17 (par = no lugar, impar = 1 byte ao lado)
zp3:    lda z_i
        lsr
        tax
        cpx #8
        bcc :+
        lda #13             ; LED apagado
        bne zp4
:       lda z_n,x
zp4:    tay
        lda c_h,y
        sta z_bh
        ldx z_i
        cpx #16             ; LED apagado: branco
        bcs :+
        lda #0
        jsr escolhe_cor
        jmp :++
:       lda #0
        sta k_cor
:       lda #0
        sta k_lin
        ldy z_i
        cpy #16
        bcs :+
        tya
        lsr
        tax
        ldy z_n,x
        jmp :++
:       ldy #13
:       lda c_artl,y
        sta SRC
        lda c_arth,y
        sta SRC+1
        ldx z_i
        lda z_i
        and #1
        clc
        adc #20             ; 4 linhas em branco em cima
        adc z_cxl,x
        sta DST
        lda z_cxh,x
        adc #0
        sta DST+1
zp5:    ldy #3
:       lda (SRC),y
        sta (DST),y
        dey
        bpl :-
        lda z_i             ; coluna na tela: z_col (impar) + 1 nas caixas impares
        and #1
        eor #1
        jsr pinta4
        lda SRC
        clc
        adc #4
        sta SRC
        bcc :+
        inc SRC+1
:       lda DST
        clc
        adc #5
        sta DST
        bcc :+
        inc DST+1
:       dec z_bh
        bne zp5
        inc z_i
        lda z_i
        cmp #18
        bcs :+
        jmp zp3
:       rts

z_anda:                     ; nova posicao da bolinha X (mesma regra de z_uma)
        lda z_py,x
        sec
        sbc #3
        cmp #14
        bcs za2
        lda z_tipo
        bne :+
        ldy z_est
        lda z_ponta,y
        jmp za0
:       lda #19
za0:    sta z_px,x
        lda #40
        bne za3
za2:    pha
        stx z_i
        jsr sorteia
        ldx z_i
        and #3
        clc
        adc z_px,x
        sec
        sbc #1
        cmp #13
        bcc :+
        cmp #28
        bcs :+
        sta z_px,x
:       pla
za3:    sta z_py,x
        rts

.segment "DADOS"
z_cxl:  .repeat 19,k
        .byte <(BUF+135*k)
        .endrepeat
z_cxh:  .repeat 19,k
        .byte >(BUF+135*k)
        .endrepeat
.code
z_zero: .byte 0,0,0,0,0,0
z_sx:    .res 1
z_nl:    .res 1
z_ji:    .res 1
z_jp:    .res 1
j_rem:   .res 1
j_y:     .res 1
j_col:   .res 1
j_w:     .res 1
j_pas:   .res 1
j_est:   .res 1
z_ponta: .byte 20,21,23,25  ; coluna da ponta em cada estagio
z_bit:   .byte 1,2,4,8,16,32,64
z_seg:   .res 1
z_off:   .res 1
z_puf:   .byte $1C,$3E,$7F,$7F,$3E,$1C
z_n:     .byte 0,1,3,4,10,12,7,6          ; res cap led rf disco pot cristal TO92
z_col:   .byte 3,3,3,3,33,33,33,33
z_y0:    .byte 20,55,90,125,20,55,90,125
z_tipo:  .byte 0
z_est:   .res 1
z_fase:  .res 1
z_i:     .res 1
z_bx:    .res 1
z_bh:    .res 1
z_on:    .res 1
z_y:     .res 8
z_px:    .res 8
z_py:    .res 8
z_lb:    .res 23

sair:   bit $C010           ; ESC: volta ao ProDOS (QUIT: seletor / Bitsy Bye)
        jsr cala
        ldx #$FF
        txs
        bit $C054
        jsr $FB2F           ; texto, janela cheia
        jsr $FE89           ; teclado
        jsr $FE93           ; video
        jsr $FC58           ; limpa a tela
        lda $BF00
        cmp #$4C            ; sem ProDOS: Monitor
        bne sair_m
        jsr $BF00
        .byte $65
        .word q_par
sair_m: jmp $FF69
q_par:  .byte 4,0,0,0,0,0,0

atira:  lda tiro_on
        ora quente
        ora desafio
        bne :+
        lda bat
        beq :+
        dec bat
        lda #1
        sta tiro_on
        lda ferro_x
        sta tiro_x
        lda #FERRO_Y-6
        sta tiro_y
        jsr barra
        lda #30             ; som do tiro: "piu" descendo
        ldx #6
        ldy #6
        jsr som
        lda calor
        clc
        adc #8
        sta calor
        cmp #40
        bcc :+
        lda #40
        sta calor
        lda #1
        sta quente
        lda #9
        jsr fala
        lda #150            ; superaqueceu: zumbido grave
        ldx #30
        ldy #3
        jsr som
:       rts

; esfria 1 ponto a cada 6 quadros; volta a atirar com calor <= 10
resfria:
        dec t6
        bne termo
        lda #6
        sta t6
        lda calor
        beq termo
        dec calor
        lda calor
        cmp #11
        bcs termo
        lda #0
        sta quente
; barra de calor: 8 blocos (colunas 24..31), so redesenha quando muda
termo:  ldx #0
        lda calor
:       cmp #5
        bcc :+
        sbc #5
        inx
        bne :-
:       stx col_t
        txa
        ldy quente
        beq :+
        ora #$80
:       cmp termo_ant
        beq tfim
        sta termo_ant
        lda #0
        sta lin
tl:     lda lin
        clc
        adc #178
        tax
        lda ylo,x
        clc
        adc #24
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        ldy #7
tc:     lda #0
        cpy col_t
        bcs tg
        lda quente
        beq tbr
        tya
        and #1
        tax
        lda laranja,x
        bne tg
tbr:    lda #$7F
tg:     sta (DST),y
        dey
        bpl tc
        inc lin
        lda lin
        cmp #7
        bcc tl
tfim:   rts

; A = periodo, X = duracao em quadros, Y = variacao do periodo por quadro
som:    sta som_per
        stx som_len
        sty som_dlt
        bit mb
        bpl :+
        jmp SOM+6
:       rts
fala:   bit mb              ; A = frase
        bpl :+
        jmp SOM+9
:       rts
musica: bit mb              ; A = musica
        bpl :+
        jmp SOM+12
:       rts
cala:   bit mb
        bpl :+
        jmp SOM+15
:       rts
mb:     .byte 0
modulo: .byte 0
so_tec: .byte 0
esp_mus: .byte 0

; le o arquivo SOM para $A100 (area do BASIC.SYSTEM) e procura a placa
som_carga:
        lda $BF00
        cmp #$4C
        bne sc_ver
        lda #0              ; libera as paginas no mapa do ProDOS
        sta $BF6C
        sta $BF6D
        sta $BF6E
        lda #1              ; $B800-$BEFF tambem livres (buffer em $BB00)
        sta $BF6F
        jsr $BF00
        .byte $C8           ; OPEN
        .word sc_op
        bcs sc_ver
        lda sc_op+5
        sta sc_rd+1
        jsr $BF00
        .byte $CA           ; READ
        .word sc_rd
        php
        jsr $BF00
        .byte $CC           ; CLOSE (todos)
        .word sc_cl
        plp
        bcs sc_nao
sc_ver: lda SOM+18          ; assinatura "SM"
        cmp #'S'
        bne sc_nao
        lda SOM+19
        cmp #'M'
        bne sc_nao
        lda #$80
        sta modulo
        jsr SOM
        sta mb
sc_nao: rts
sc_op:  .byte 3
        .word sc_nome, $BB00
        .byte 0
sc_rd:  .byte 4,0
        .word SOM, $1700, 0
sc_cl:  .byte 1,0
.if PLUS
sc_nome: .byte 5,"SOM2P"
.else
sc_nome: .byte 3,"SOM"
.endif

pausa:  ldx #7
espera_q:                   ; espera X quadros
:       jsr vbl
        dex
        bne :-
        rts

; nota de "trombone": A = periodo, X = blocos de 4 pulsos, Y = 1 para tremer
fue:    sta base_n
        stx cont_n
        sty trem
        lda #0
        sta bloco
fu1:    ldy bloco           ; ataque "fu-e": comeca grave e sobe ate a nota
        lda base_n
        cpy #6
        bcs fu2
        adc ataque,y
        bcc fu3
fu2:    ldy trem
        beq fu3
        lda bloco
        lsr
        and #7
        tay
        lda base_n
        clc
        adc vibra,y
fu3:    sta som_per
        ldx #4
fu4:    bit $C030           ; pulso estreito: timbre mais "de metal"
        jsr meio
        bit $C030
        jsr meio
        jsr z_fatia         ; no lugar de uma espera: desenha um pedacinho
        jsr meio
        dex
        bne fu4
        inc bloco
        lda bloco
        cmp cont_n
        bcc fu1
        rts
meio:   ldy som_per
:       nop
        nop
        dey
        bne :-
        rts

; nota bloqueante: A = periodo, X = numero de meias ondas
bip:    sta som_per
b1:     bit $C030
        ldy som_per
b2:     dey
        bne b2
        dex
        bne b1
        rts

; fase vencida: a carga vira pontos (descendo) e a bateria recarrega (subindo)
bonus:  lda #8
        jsr fala
        lda tiro_on
        beq :+
        jsr apaga_tiro
:       lda #0
        sta som_len
        sta calor
        sta quente
        jsr termo
        ldx #30
:       jsr vbl
        dex
        bne :-
bo1:    lda bat
        beq bo2
        dec bat
        jsr barra
        jsr pontua
        lda #140            ; 140 - 4*carga: o tom vai descendo
        sec
        sbc bat
        sbc bat
        sbc bat
        sbc bat
        ldx #24
        jsr bip
        jsr vbl
        jsr vbl
        jmp bo1
bo2:    ldx #25
:       jsr vbl
        dex
        bne :-
bo3:    lda bat
        cmp #28
        bcs bo4
        inc bat
        jsr barra
        lda #150            ; 150 - 4*carga: o tom vai subindo
        sec
        sbc bat
        sbc bat
        sbc bat
        sbc bat
        ldx #20
        jsr bip
        jsr vbl
        jmp bo3
bo4:    ldx #25
:       jsr vbl
        dex
        bne :-
        bit $C010
        rts

; ---- joystick ----
le_pdl: bit $C070           ; X = eixo; devolve Y = tempo do paddle
        ldy #0
lp1:    lda $C064,x
        bpl lp2
        iny
        cpy limite
        bne lp1
lp2:    rts

ve_joy: lda #0              ; sem joystick os dois eixos estouram (255)
        sta joy
        lda so_tec          ; escolhido "so teclado" no menu
        bne vj
        lda #255
        sta limite
        ldx #0
        jsr le_pdl
        cpy #250
        bcs vj
        sty joy_min         ; leitura de X no inicio da partida = centro
        jsr vbl
        ldx #1
        jsr le_pdl
        cpy #250
        bcs vj
        inc joy
        lda joy_min         ; zona morta: centro - ZM .. centro + ZM
        clc
        adc #ZM+1
        sta joy_max         ; >= joy_max = direita
        lda joy_min
        sec
        sbc #ZM
        bcs :+
        lda #0
:       sta joy_min         ; < joy_min = esquerda
vj:     lda joy_max         ; a leitura pode parar assim que passar da zona morta
        sta limite
        rts

; A = -1, 0 ou 1
le_joy: lda joy
        beq lj0
        ldx #0
        jsr le_pdl
        cpy joy_min
        bcc ljE
        cpy joy_max
        bcs ljD
lj0:    lda #0
        rts
ljE:    lda #$FF
        rts
ljD:    lda #1
        rts

pos_tiro:
        lda tiro_x
        sta XP
        lda tiro_y
        sta YP
        lda #10
        sta H
        rts
apaga_tiro:
        lda #0
        sta tiro_on
        jsr pos_tiro
        lda #<spr_nada
        ldx #>spr_nada
        jmp desenha

apaga_res:
        ldx idx
        lda res_x,x
        sta XP
        lda res_y,x
        sta YP
        ldy comp
        lda c_h,y
        sta H
        lda #<spr_nada
        ldx #>spr_nada
        jmp desenha

sentido:                    ; X = idx. C=1: esquerda
        lda mov
        cmp #1
        bne se1
        lda quadro          ; todos juntos, trocando de lado
        asl
        rts
se1:    cmp #3
        bne se2
        cpx #5              ; fileira do meio ao contrario
        bcc se0
        cpx #10
        bcs se0
        sec
        rts
se2:    cmp #5              ; todos para a esquerda
        beq se3
se0:    clc
        rts
se3:    sec
        rts

onda_y:                     ; A = altura do inimigo; X = idx
        sta tmp
        lda mov
        beq oy0
        cmp #1
        beq oy1
        cmp #2
        beq oy2
        cmp #4
        beq oy4
        lda tmp
        rts
oy0:    jsr fase            ; resistores: onda triangular
        lda tab_tri,y
        jmp oy9
oy1:    jsr fase            ; capacitores: senoide
        lda tab_sen,y
        jmp oy9
fase:   lda res_x,x
        lsr
        and #31
        tay
        rts
oy2:    lda res_x,x         ; ondulacao curta (0 a 3)
        lsr
        lsr
        and #7
        tay
        lda ondula,y
        jmp oy9
oy4:    lda res_x,x         ; ondulacao funda (0 a 8)
        lsr
        lsr
        and #15
        tay
        lda ondula2,y
oy9:    clc
        adc tmp
        rts

calc_tam:                   ; gtam = gw * gh
        lda #0
        sta gtam
        sta gtam+1
        ldx gh
ct1:    lda gtam
        clc
        adc gw
        sta gtam
        bcc :+
        inc gtam+1
:       dex
        bne ct1
        rts

; gera os 7 deslocamentos: arte em SRC (gw x gh), destino DST. Na saida DST = fim.
gera:   lda gtam            ; copia o deslocamento 0
        sta cont
        lda gtam+1
        sta cont+1
        ldy #0
ge1:    lda (SRC),y
        sta (DST),y
        inc SRC
        bne :+
        inc SRC+1
:       inc DST
        bne :+
        inc DST+1
:       lda cont
        bne :+
        dec cont+1
:       dec cont
        lda cont
        ora cont+1
        bne ge1
        lda DST             ; os outros 6: cada um e o anterior andado 1 pixel
        sec
        sbc gtam
        sta SRC
        lda DST+1
        sbc gtam+1
        sta SRC+1
        lda #6
        sta gvez
ge2:    lda gh
        sta glin
ge3:    lda #0
        sta gcy
        tay
        ldx gw
ge4:    lda (SRC),y
        pha
        asl
        ora gcy
        and #$7F
        sta (DST),y
        pla
        asl
        asl
        lda #0
        rol
        sta gcy
        iny
        dex
        bne ge4
        lda SRC
        clc
        adc gw
        sta SRC
        bcc :+
        inc SRC+1
:       lda DST
        clc
        adc gw
        sta DST
        bcc :+
        inc DST+1
:       dec glin
        bne ge3
        dec gvez
        bne ge2
        rts

nova_onda:
        inc onda
        jsr onda_des
        jsr velocidade
        lda #0
        sta chefe
        sta desafio
        sta ep_on
        sta ep_msg
        sta andou
        sta desce
        sta bateu
        lda onda            ; (onda - 1) resto NONDAS
        sec
        sbc #1
:       cmp #NONDAS
        bcc :+
        sbc #NONDAS
        bcs :-
:       tax
        lda ondas,x
        bpl pequena
        and #$7F            ; CI
        clc
        adc #3
        sta tipo
        ldx #0
        stx mov
        jmp prepara_chips
pequena:
        sta comp
        tay
        lda #0
        sta tipo
        lda c_tur,y
        sta turmas
        lda c_mov,y
        sta mov
        lda #155            ; volta = 155 - altura (a base chega ate a linha 161)
        sec
        sbc c_h,y
        sta lim_d
        lda #4
        sta gw
        lda c_h,y
        sta gh
        jsr calc_tam
        ; que paletas este componente usa?
        lda #0
        sta k_pal
        cpy #3
        bne :+
        lda #3              ; LED: as duas
        sta k_pal
        bne nv_v
:       tya
        asl
        sta k_t
        tya
        clc
        adc k_t
        tax
        ldy #3
nv_p:   lda cor_comp,x
        beq nv_q
        cmp #3              ; 1,2 = paleta 0; 3,4 = paleta 1
        lda #1
        bcc :+
        lda #2
:       ora k_pal
        sta k_pal
nv_q:   inx
        dey
        bne nv_p
nv_v:   lda #<BUF
        sta acc
        lda #>BUF
        sta acc+1
        lda #0
        sta k_v
nv_l:   lda k_pal
        bne :+
        lda k_v             ; branco: uma copia so, as 4 tabelas apontam para ela
        beq nv_g
        ldy k_v
        lda v_off,y
        tay
        ldx #0
nv_c:   lda spr_v,x
        sta spr_v,y
        iny
        inx
        cpx #14
        bcc nv_c
        jmp nv_n
:       lda k_v
        lsr
        tax
        lda k_pal
        and v_bit,x
        beq nv_n
nv_g:   ldy comp
        lda c_artl,y
        sta SRC
        lda c_arth,y
        sta SRC+1
        lda acc
        sta DST
        sta k_ini0
        lda acc+1
        sta DST+1
        sta k_ini0+1
        jsr gera
        ldy k_v
        ldx v_off,y
        jsr tabela          ; 7 ponteiros em spr_v,x ; acc avanca
        lda k_pal
        beq nv_n
        ldy comp
        lda #0
        jsr escolhe_cor
        ldx k_v
        inx
        stx k_cor
        lda k_ini0
        sta DST
        lda k_ini0+1
        sta DST+1
        lda #0
        jsr tinge
nv_n:   inc k_v
        lda k_v
        cmp #4
        bcs :+
        jmp nv_l
:       lda comp            ; LED: o apagado fica branco
        cmp #3
        bne nvp
        lda #<c13
        sta SRC
        lda #>c13
        sta SRC+1
        lda acc
        sta DST
        lda acc+1
        sta DST+1
        jsr gera
        ldx #0
tb2:    lda acc
        sta spr_off,x
        clc
        adc gtam
        sta acc
        lda acc+1
        sta spr_off+1,x
        adc gtam+1
        sta acc+1
        inx
        inx
        cpx #14
        bcc tb2
nvp:
        ldx #NRES-1
:       lda tab_x,x
        sta res_x,x
        lda tab_y,x
        sta res_y,x
        lda #1
        sta vivo,x
        dex
        bpl :-
        lda #NRES
        sta restam
        rts

descer: lda #0
        sta andou
        inc desce
        lda desce
        cmp lim_d           ; lim_d = tamanho da volta, em linhas
        bcc :+
        lda #0
        sta desce
:       rts

volta_y:                    ; A = altura "corrida"; devolve 8 + ((A - 8) resto lim_d)
        sec
        sbc #8
        cmp lim_d
        bcc :+
        sbc lim_d
:       clc
        adc #8
        rts

bate_peca:                  ; peca idx encostou no ferro?
        ldx idx
        ldy comp
        lda res_y,x
        clc
        adc c_h,y
        cmp #FERRO_Y+4
        bcc bp9
        lda res_x,x
        sec
        sbc ferro_x
        bcs bp1
        cmp #$F5            ; ate 11 pontos a esquerda
        bcs bp2
        rts
bp1:    cmp #10             ; ate 9 pontos a direita
        bcs bp9
bp2:    lda #1
        sta bateu
bp9:    rts

bate_ci:                    ; CI idx encostou no ferro?
        ldx idx
        lda res_y,x
        clc
        adc chh
        cmp #FERRO_Y+4
        bcc bc9
        lda ferro_x
        sec
        sbc res_x,x
        bcs bc1
        cmp #$F5
        bcs bc2
        rts
bc1:    clc
        adc #4
        bcs bc9
        cmp largp
        bcs bc9
bc2:    lda #1
        sta bateu
bc9:    rts

; bateu: o ferro pisca, gasta um ferro de reserva e a onda volta para o alto
colisao:
        lda #0
.if PLUS
        sta dir             ; bateu: o ferro para
.endif
        sta bateu
        sta tiro_on
        lda #160            ; morreu: estouro
        ldx #30
        ldy #60
        jsr som
        lda #60
        ldx #50
        ldy #3
        jsr som
        lda #6
        sta piscas
co1:    lda ferro_x
        sta XP
        lda #FERRO_Y
        sta YP
        lda #16
        sta H
        lda piscas
        and #1
        bne co2
        lda #<spr_nada
        ldx #>spr_nada
        jsr desenha
        jmp co3
co2:    lda #<spr_iron
        ldx #>spr_iron
        jsr desenha
co3:
        ldx #9
        jsr espera_q
        dec piscas
        bne co1
        dec vidas
        bne :+
        jmp perdeu
:       jsr descer_nivel
        lda #28
        sta bat
        lda #0
        sta calor
        sta quente
        sta desce
        sta andou
        jsr limpa_campo
        jsr barra
        jsr vidas_des
        lda tipo
        cmp #3
        bcs co5
        ldx #NRES-1
:       lda tab_x,x
        sta res_x,x
        lda tab_y,x
        sta res_y,x
        dex
        bpl :-
        bmi co7
co5:    ldx nchip
        dex
:       lda tab_cx,x
        sta res_x,x
        lda tab_cd,x
        sta cdir,x
        lda cyt,x
        sta res_y,x
        lda #0
        sta ny,x
        dex
        bpl :-
co7:    ldx #30
        jsr espera_q
        bit $C010
        jmp laco

pontua: ldx #4              ; +10 pontos
pt1:    inc pts,x
        lda pts,x
        cmp #10
        bcc pt2
        lda #0
        sta pts,x
        dex
        bpl pt1
        ldx #0
pt2:    stx dig             ; redesenha so do digito mais alto que mudou ate as dezenas
        lda #5
        sta digfim
        jmp pl
placar: lda #0
        sta dig
        lda #6
        sta digfim
pl:     ldx dig
        lda pts,x
        asl
        asl
        asl
        clc
        adc #<digitos
        sta SRC
        lda #>digitos
        adc #0
        sta SRC+1
        lda dig
        clc
        adc #10             ; seis digitos seguidos, sem ponto
        sta XP
        lda #178
        sta YP
        lda #1
        jsr texto
        inc dig
        lda dig
        cmp digfim
        bcc pl
        rts

vidas_des:                  ; ferros de reserva (vidas - 1)
        ldx #0
vd:     stx dig
        lda #<icone
        sta SRC
        lda #>icone
        sta SRC+1
        txa
        clc
        adc #1
        cmp vidas
        bcc :+
        lda #<spr_vazio
        sta SRC
        lda #>spr_vazio
        sta SRC+1
:       lda dig
        clc
        adc #1
        sta XP
        lda #178
        sta YP
        lda #1
        jsr texto
        ldx dig
        inx
        cpx #2
        bcc vd
        rts

; A = numero de letras; SRC = glifos de 8 bytes; XP = coluna (0-39); YP = linha
texto:  sta tmp
tx1:    ldy #0
tx2:    tya
        clc
        adc YP
        tax
        lda ylo,x
        clc
        adc XP
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        lda (SRC),y
        sty sy
        ldy #0
        sta (DST),y
        ldy sy
        iny
        cpy #8
        bcc tx2
        lda SRC
        clc
        adc #8
        sta SRC
        bcc :+
        inc SRC+1
:       inc XP
        dec tmp
        bne tx1
        rts

painel: lda #0
        sta cor_ant         ; forca o desenho completo da barra
        lda #3
        sta lin
ml:     ldx lin
        ldy moldura,x
        lda ylo,y
        sta DST
        lda yhi,y
        sta DST+1
        ldy #39
mo:     tya
        and #1
        tax
        lda azul,x
        sta (DST),y
        dey
        bpl mo
        dec lin
        bpl ml
        lda #<txt_bat
        sta SRC
        lda #>txt_bat
        sta SRC+1
        lda #2
        sta XP
        lda #168
        sta YP
        lda #7
        jsr texto
        jsr barra
        lda #<txt_sco
        sta SRC
        lda #>txt_sco
        sta SRC+1
        lda #4
        sta XP
        lda #178
        sta YP
        lda #6
        jsr texto
        jsr placar
        jsr caixa
        lda #<txt_cal
        sta SRC
        lda #>txt_cal
        sta SRC+1
        lda #17
        sta XP
        lda #178
        sta YP
        lda #6
        jsr texto
        lda #$FF
        sta termo_ant
        lda #1
        sta t6
        jsr termo
        lda #<txt_wav
        sta SRC
        lda #>txt_wav
        sta SRC+1
        lda #33
        sta XP
        lda #178
        sta YP
        lda #5
        jsr texto
        jsr onda_des
        jmp vidas_des

; numero da fase (2 digitos) depois do WAVE:
onda_des:
        ldx #0
        lda onda
od_c:   cmp #100
        bcc od_d
        sbc #100
        bcs od_c
od_d:   cmp #10
        bcc od_f
        sbc #10
        inx
        bne od_d
od_f:   sta od_u
        lda #38
        sta XP
        txa
        jsr od_um
        lda od_u            ; XP ja esta na coluna 39
od_um:  asl
        asl
        asl
        clc
        adc #<digitos
        sta SRC
        lda #>digitos
        adc #0
        sta SRC+1
        lda #178
        sta YP
        lda #1
        jmp texto
od_u:   .res 1

caixa:  ldx #176            ; moldura do medidor de calor (colunas 23..32)
cx1:    lda ylo,x
        sta DST
        lda yhi,x
        sta DST+1
        cpx #176
        beq cxh
        cpx #187
        beq cxh
        ldy #23             ; lados
        lda #$30
        sta (DST),y
        ldy #32
        lda #$06
        sta (DST),y
        bne cxn
cxh:    ldy #23             ; tampa e fundo
        lda #$70
        sta (DST),y
        iny
        lda #$7F
:       sta (DST),y
        iny
        cpy #32
        bcc :-
        lda #$07
        sta (DST),y
cxn:    inx
        cpx #188
        bcc cx1
        rts

barra:  ldx #$7F            ; 28 blocos, colunas 10..37: verde (bit 7 = 0)
        lda bat
        cmp #6              ; 20% de 28 = 5,6: com 5 ou menos fica laranja
        bcs :+
        ldx #$FF
:       stx cor
        cpx cor_ant
        bne btudo
        lda bat             ; mesma cor: so o trecho entre o valor antigo e o novo
        cmp bat_ant
        beq bfim
        bcc bmenor
        sta col_ate         ; cresceu
        lda bat_ant
        sta col_de
        jmp bdes
bmenor: sta col_de          ; diminuiu
        lda bat_ant
        sta col_ate
        jmp bdes
btudo:  lda #0
        sta col_de
        lda #28
        sta col_ate
bdes:   lda cor
        sta cor_ant
        lda bat
        sta bat_ant
        lda #0
        sta lin
bl:     lda lin
        clc
        adc #168
        tax
        lda ylo,x
        clc
        adc #10
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        ldy col_ate
        dey
bb:     lda #0
        cpy bat
        bcs :+
        tya
        and #1
        tax
        lda laranja,x
        and cor
:       sta (DST),y
        cpy col_de
        beq :+
        dey
        jmp bb
:       inc lin
        lda lin
        cmp #7
        bcc bl
bfim:   rts

moldura: .byte 162,163,190,191
azul:    .byte $D5,$AA
laranja: .byte $AA,$D5
spr_vazio: .res 8
; pecas do desafio: resistor, capacitor, LED e disco, em tamanho normal
qpl:     .byte <q_ram, <(q_ram+14), <(q_ram+28), <(q_ram+42), <(q_ram+56)
qph:     .byte >q_ram, >(q_ram+14), >(q_ram+28), >(q_ram+42), >(q_ram+56)
q_comp:  .byte 0,1,3,10,13          ; o ultimo e o LED apagado
q_off:   .byte 0,14,28,42,56
qh:      .byte 10,19,19,19          ; altura de cada uma
qhit:    .byte 138,128,128,128      ; linha em que ela alcanca o ferro
q_ram:   .res 70

q_gera:                     ; gera os 7 deslocamentos das 4 pecas na pagina 2
        lda #<BUF
        sta acc
        lda #>BUF
        sta acc+1
        lda #0
        sta z_i
qg1:    ldy z_i
        ldx q_comp,y
        lda c_artl,x
        sta SRC
        lda c_arth,x
        sta SRC+1
        lda c_h,x
        sta gh
        lda #4
        sta gw
        jsr calc_tam
        lda acc
        sta DST
        sta k_ini0
        lda acc+1
        sta DST+1
        sta k_ini0+1
        jsr gera
        ldx z_i
        ldy q_comp,x
        cpy #13
        beq :+
        lda #0
        jsr escolhe_cor
        lda k_ini0
        sta DST
        lda k_ini0+1
        sta DST+1
        lda #0
        jsr tinge
:       ldx z_i
        ldy q_off,x
        ldx #7
qg2:    lda acc
        sta q_ram,y
        clc
        adc gtam
        sta acc
        lda acc+1
        sta q_ram+1,y
        adc gtam+1
        sta acc+1
        iny
        iny
        dex
        bne qg2
        inc z_i
        lda z_i
        cmp #5
        bcc qg1
        rts
quem:    .byte 0,0,0,0,0,1,1,1   ; 0 = EPROM, 1 = DALLAS (o 6502 saiu: grande demais)
ondula:  .byte 0,1,2,3,3,2,1,0
ondula2: .byte 0,1,2,3,4,5,6,7,8,8,7,6,5,4,3,2
tab_tri: .byte 0,1,2,2,3,4,5,5,6,7,8,8,9,10,11,11,12,11,11,10,9,8,8,7,6,5,5,4,3,2,2,1
tab_sen: .byte 6,7,8,9,10,11,12,12,12,12,12,11,10,9,8,7,6,5,4,3,2,1,0,0,0,0,0,1,2,3,4,5
cyt_t:   .byte 8,38,68, 8,46,0, 8,0,0, 8,0,0
; ondas: 0..12 = componente (res cap dio led rf fusivel TO92 cristal indutor TO220 disco valvula pot), $80+n = CI
ondas:   .byte 0,1,2,$80, 3,4,5,$81, 6,7,8,$82, 9,10,11,12,$83
dano:    .byte 6,5,6,5,6
ch_h:    .byte 17,25,25,25
ch_q:    .byte 3,2,1,1
ch_w:    .byte 4,6,10,13
ch_n:    .byte 4,8,14,20
art_lo:  .byte <chip0, <chip1, <chip2, <chip3
art_hi:  .byte >chip0, >chip1, >chip2, >chip3
dirs:    .byte 1,$FF,0,1
tab_cx:  .byte 20,150,80
tab_cd:  .byte 1,$FF,1
tab_cyt: .byte 8,30,52
base:    .byte 0,40,80
mascara: .byte $FE,$FD,$FB,$F7,$EF,$DF,$BF
ataque:  .byte 34,26,19,12,7,3
vibra:   .byte 0,3,5,3,0,$FD,$FB,$FD
tab_x:  .byte 0,50,100,150,200, 25,75,125,175,225, 0,50,100,150,200
tab_y:  .byte 8,8,8,8,8, 30,30,30,30,30, 52,52,52,52,52

sorteia:                    ; numero pseudoaleatorio em A
        lda rnd
        asl
        bcc :+
        eor #$1D
:       sta rnd
        rts

; passantes la de cima: EPROM (500), memoria DALLAS (800) e displays "6502" (900)
eprom:  lda ep_msg
        beq ep0
        dec ep_msg
        bne ep9b
        ldx #3              ; apaga o numero
ep_l:   stx dig
        lda #<spr_vazio
        sta SRC
        lda #>spr_vazio
        sta SRC+1
        jsr ep_um
        ldx dig
        dex
        bne ep_l
ep9b:   rts
ep0:    lda ep_on
        bne ep1
        lda quadro          ; a cada 64 quadros sorteia se aparece alguem
        and #$3F
        bne ep9
        jsr sorteia
        cmp #44
        bcs ep9
        jsr sorteia
        and #7
        tax
        lda quem,x
        sta ep_tipo
        lda #1
        sta ep_on
        lda #0
        sta ep_x
ep9:    rts
ep1:    inc ep_x
        lda ep_x
        cmp #224
        bcs ep_apaga
        lda #0
        jsr voa
        lda tiro_on
        beq ep9
        lda tiro_y
        cmp #15             ; y = 14, 10 e 6
        bcs ep9
        ldx ep_tipo
        lda voa_w,x
        clc
        adc #4
        sta tmp
        lda tiro_x
        clc
        adc #11             ; centro do pingo, com 2 pixels de folga de cada lado
        bcs ep9
        sec
        sbc ep_x
        bcc ep9
        cmp tmp
        bcs ep9
        jsr apaga_tiro
        lda #100            ; sirene subindo
        ldx #24
        ldy #<-3
        jsr som
        ldx ep_tipo
        lda voa_v,x
        jsr soma_cent
        jsr ep_apaga
        jmp ep_num
ep_apaga:
        lda #0
        sta ep_on
        lda #1
; A=0 desenha o passante em ep_x; A=1 apaga (8 bytes x 9 linhas)
voa:    sta apagando
        ldx ep_tipo
        lda voa_l,x
        sta SPR
        lda voa_h,x
        sta SPR+1
        ldx ep_x
        lda mod7,x
        asl
        tay
        lda (SPR),y
        sta SRC
        iny
        lda (SPR),y
        sta SRC+1
        lda div7,x
        sta col4
        ldx #0
vo1:    lda ylo,x
        clc
        adc col4
        sta DST
        lda yhi,x
        sta DST+1
        ldy #7
        lda apagando
        bne vo3
vo2:    lda (SRC),y
        sta (DST),y
        dey
        bpl vo2
        bmi vo4
vo3:    lda #0
:       sta (DST),y
        dey
        bpl :-
vo4:    lda SRC
        clc
        adc #8
        sta SRC
        bcc :+
        inc SRC+1
:       inx
        cpx #9
        bcc vo1
        rts
; escreve o valor (500, 800 ou 900) onde o passante estava
ep_num: ldx ep_x
        inx
        inx
        lda div7,x
        sta ep_col
        lda #60
        sta ep_msg
        lda ep_col
        sta XP
        ldx ep_tipo
        lda voa_v,x
        asl
        asl
        asl
        clc
        adc #<digitos
        sta SRC
        lda #>digitos
        adc #0
        sta SRC+1
        jsr ep_txt
        lda #<digitos
        sta SRC
        lda #>digitos
        sta SRC+1
        jsr ep_txt
        lda #<digitos
        sta SRC
        lda #>digitos
        sta SRC+1
ep_txt: lda #0
        sta YP
        lda #1
        jmp texto
; apaga a letra X (3..1) do numero
ep_um:  txa
        clc
        adc ep_col
        sec
        sbc #1
        sta XP
        jmp ep_txt

; depois de uma fase vencida: a cada 3 vem o desafio
proxima:
        lda onda
        bne ch_r
        jmp nova_onda
ch_r:   cmp #NONDAS         ; depois da ultima onda de cada volta: boss
        bcc ch_s
        sbc #NONDAS
        bcs ch_r
ch_s:   cmp #0
        bne ch_t
        jmp chefe_ini
ch_t:   lda onda
:       cmp #3
        bcc :+
        sbc #3
        bcs :-
:       cmp #0
        bne nova
        lda #7
        jsr fala
        lda #2
        jsr musica
        lda #1
        sta desafio
        lda #0
        sta tiro_on
        sta ep_on
        sta ep_msg
        sta batidas
        lda #28
        sta bat
        jsr barra
        lda #1
        sta espera
        lda #0              ; nenhuma peca caindo no comeco
        ldx #NQ-1
:       sta q_on,x
        dex
        bpl :-
        lda #<1100          ; duracao em quadros
        sta resta
        lda #>1100
        sta resta+1
        ldx #1              ; a primeira peca abre um ciclo
        stx q_ciclo
        lda #0
        sta q_ate
        jsr q_gera
        lda #<txt_des
        sta SRC
        lda #>txt_des
        sta SRC+1
        lda #16
        sta XP
        lda #80
        sta YP
        lda #7
        jsr texto
        ldx #90
:       jsr vbl
        dex
        bne :-
        jmp limpa_campo
nova:   jmp nova_onda

; um quadro do desafio: pecas caindo, so desviar
chuva:  lda resta
        ora resta+1
        bne :+
        jmp ch0
:       lda resta
        bne :+
        dec resta+1
:       dec resta
        lda resta+1         ; no finalzinho nao nasce mais nada
        bne :+
        lda resta
        cmp #170
        bcs :+
        jmp ch0
:       dec espera          ; uma peca a cada 5 ou 6 quadros, em 8 raias
        beq :+
        jmp ch0
:       jsr sorteia
        and #1
        ldy forca
        clc
        adc tb_q,y
        sta espera
        ldx #NQ-1
:       lda q_on,x
        beq nasce
        dex
        bpl :-
        jmp ch0
; Regra: as pecas nascem em ciclos de 4. A terceira cai na coluna em que o ferro estava no
; comeco do ciclo; as outras tres ficam a 40 pontos ou mais dela, e assim sobra uma passagem de
; cada lado (junto da borda, a faixa livre e maior do lado de dentro). Parado, passam 3 e a 4a pega.
nasce:  stx idx
        dec q_ciclo
        bne na1
        lda #4
        sta q_ciclo
        lda q_de            ; a faixa do ciclo anterior ainda vale para a 1a peca
        sta q_de+1
        lda q_ate
        sta q_ate+1
        lda ferro_x         ; centro da peca = centro do ferro
        sec
        sbc #3
        bcs :+
        lda #0
:       jsr col_par
        sta q_alvo
        ldx #40
        cmp #222            ; perto da borda direita: as duas passagens a esquerda
        bcc :+
        ldx #68
:       stx tmp
        sec
        sbc tmp
        bcs :+
        lda #0
:       sta q_de
        ldx #40
        lda q_alvo
        cmp #25             ; perto da borda esquerda: as duas a direita
        bcs :+
        ldx #68
:       stx tmp
        clc
        adc tmp
        bcc :+
        lda #255
:       sta q_ate
na1:    lda q_alvo
        ldy q_ciclo
        cpy #2
        beq na6
        lda #20             ; as outras: lugar sorteado, ate achar um que sirva
        sta raias
        jsr sorteia
na2:    sta col
        jsr col_par
        sta tmp
        ldy #0
        ldx q_ciclo
        cpx #4
        bne na3
        iny
na3:    lda tmp
        cmp q_de,y
        bcc :+
        cmp q_ate,y
        bcc na5
:       dey
        bpl na3
        ldx #NQ-1           ; outra peca logo abaixo?
na4:    lda q_on,x
        beq :+
        lda q_y,x
        cmp #24
        bcs :+
        lda tmp
        sbc q_x,x           ; C=0: tmp - x - 1
        adc #28             ; |diferenca| < 28 = encosta
        cmp #56
        bcc na5
:       dex
        bpl na4
        lda tmp
        jmp na6
na5:    lda col
        clc
        adc #37
        dec raias
        bne na2
        jmp ch0
col_par:                    ; A = x numa coluna par (cor certa)
        tax
        lda div7,x
        lsr
        txa
        bcc :+
        sbc #7
:       rts
na6:    sta tmp
        ldx idx
        lda tmp
        sta q_x,x
        lda #0
        sta q_y,x
        jsr sorteia
        and #3
        ldx idx
        sta q_t,x
        lda #1
        sta q_on,x
ch0:    lda quadro
        and #1
        tax                 ; metade das pecas por quadro, 4 linhas de cada vez
ch1:    stx idx
        lda q_on,x
        bne ch1a
        jmp ch8
ch1a:   lda q_y,x
        clc
        adc #4
        cmp #142
        bcc :+
        jmp ch5
:       sta q_y,x
        ldy q_t,x           ; na altura do ferro?
        cmp qhit,y
        bcc ch3
        lda q_x,x
        clc
        adc #3              ; centro da peca - centro do ferro
        sec
        sbc ferro_x
        bcs :+
        eor #$FF
        adc #1
:       cmp #13
        bcs ch3
        inc batidas         ; acertou o ferro
        inc apanhou
        lda #120            ; atingido: bzzz de curto-circuito
        ldx #12
        ldy #$80
        jsr som
        ldx batidas
        lda bat
        sec
        sbc dano-1,x
        bcs :+
        lda #0
:       sta bat
        jsr barra
        lda bat
        bne ch5
        jmp morreu
ch3:    ldx idx
        ldy q_t,x
        cpy #2              ; LED caindo tambem pisca
        bne :+
        lda quadro
        and #$20
        beq :+
        ldy #4
:       lda qpl,y
        pha
        lda qph,y
        pha
        jsr q_pos
        ldx XP              ; apaga direto as 2 linhas que sobram em cima (rapido)
        ldy div7,x
        ldx YP
        lda ylo-2,x
        sta DST
        lda yhi-2,x
        sta DST+1
        lda ylo-1,x
        sta PL
        lda yhi-1,x
        sta PL+1
        lda #0
        sta (DST),y
        sta (PL),y
        iny
        sta (DST),y
        sta (PL),y
        iny
        sta (DST),y
        sta (PL),y
        iny
        sta (DST),y
        sta (PL),y
        pla
        tax
        pla
        jsr desenha
        jmp ch8
ch5:    ldx idx             ; chegou embaixo (ou bateu): apaga
        lda #0
        sta q_on,x
        jsr q_pos
        lda #<spr_nada
        ldx #>spr_nada
        jsr desenha
ch8:    ldx idx
        inx
        inx
        cpx #NQ
        bcs ch8b
        jmp ch1
ch8b:
        lda resta           ; acabou o tempo e nao sobrou peca?
        ora resta+1
        bne ch9
        ldx #NQ-1
:       lda q_on,x
        bne ch9
        dex
        bpl :-
        jsr bonus
        jsr subir
        jsr limpa_campo
        jsr nova_onda
ch9:    jmp laco


; ---- raios: os componentes atiram curto-circuito no ferro ----
raio_zera:
        ldx #NRAIO-1
        lda #0
:       sta ra_on,x
        dex
        bpl :-
        sta ra_inv
        lda #90
        sta ra_esp
        rts

raios:  lda ra_inv
        beq :+
        dec ra_inv
:       ldx #NRAIO-1
ra_l:   stx ra_i
        lda ra_on,x
        beq ra_prox
        lda #1              ; apaga
        jsr ra_des
        ldx ra_i
        lda ra_y,x
        clc
        adc #3
        sta ra_y,x
        cmp #150
        bcs ra_fim
        cmp #139            ; altura do ferro
        bcc ra_pinta
        lda ra_inv
        bne ra_pinta
        lda ra_x,x
        sec
        sbc ferro_x
        bcs :+
        cmp #$FD
        bcs ra_dano
        bcc ra_pinta
:       cmp #14
        bcs ra_pinta
ra_dano:
        lda #0
        sta ra_on,x
        lda #30
        sta ra_inv
        sta apanhou
        lda #120            ; atingido: bzzz de curto-circuito
        ldx #12
        ldy #$80
        jsr som
        lda bat
        sec
        sbc #4
        bcs :+
        lda #0
:       sta bat
        jsr barra
        jmp ra_prox
ra_fim: lda #0
        sta ra_on,x
        beq ra_prox
ra_pinta:
        lda #0
        jsr ra_des
ra_prox:
        ldx ra_i
        dex
        bpl ra_l
        ; ---- nasce um novo ----
        dec ra_esp
        bne ra_ret
        ldx #0              ; quantos ao mesmo tempo: 1, depois 2 e 3
        lda forca
        beq :+
        lda onda
        cmp #6
        bcc :+
        inx
        cmp #18
        bcc :+
        inx
:       lda ra_on,x
        beq ra_quem
        dex
        bpl :-
        inc ra_esp          ; todos no ar: tenta no proximo quadro
ra_ret: rts
ra_quem:
        stx ra_i
        lda ferro_x         ; alvo = meio do ferro
        clc
        adc #8
        bcc :+
        lda #255
:       sta ra_alvo
        lda chefe
        beq ra_q0
        lda ra_alvo         ; boss: o raio sai de baixo dele, se o ferro estiver sob o chip
        cmp b_x0
        bcc ra_q3
        cmp b_x1
        bcs ra_q3
        lda b_base
        cmp #119
        bcc :+
        lda #119
:       tay
        lda ra_alvo
        jmp ra_cria
ra_q3:  lda #4
        sta ra_esp
        rts
ra_q0:
        jsr sorteia
        and #15
        sta ra_t            ; comeca a procurar num componente qualquer
        lda #16
        sta ra_n
ra_q1:  inc ra_t
        lda ra_t
        and #15
        tax
        lda tipo
        cmp #3
        bcs :+
        cpx #NRES
        bcs ra_q2
        bcc :++
:       cpx nchip
        bcs ra_q2
:       lda vivo,x
        beq ra_q2
        lda tipo
        cmp #3
        bcs ra_ci
        ldy comp
        lda res_y,x
        clc
        adc c_h,y
        tay
        lda res_x,x
        clc
        adc #7
        bcs ra_q2
        jsr ra_perto
        bcs ra_q2
        bcc ra_cria
ra_ci:  lda largp
        lsr
        clc
        adc res_x,x
        bcs ra_q2
        sta ra_c
        lda res_y,x
        clc
        adc chh
        tay
        lda ra_c
        sec                 ; o CI e largo: atira do ponto em cima do ferro
        sbc ra_alvo
        bcs :+
        eor #$FF
        adc #1
:       lsr
        cmp largp
        bcs ra_q2
        asl
        cmp largp
        bcs ra_q2
        lda ra_alvo
        jmp ra_cria
ra_q2:  dec ra_n
        bne ra_q1
        lda #4              ; ninguem em cima: tenta de novo ja ja
        sta ra_esp
        rts
ra_perto:                   ; C=0 se A esta a ate 10 pontos do meio do ferro
        sta ra_c
        sec
        sbc ra_alvo
        bcs :+
        eor #$FF
        adc #1
:       cmp #11
        lda ra_c
        rts
ra_cria:
        cpy #120
        bcs ra_q2
        sec
        sbc #3
        bcs :+
        lda #0
:       cmp #250
        bcc :+
        lda #249
:       ldx ra_i
        sta ra_x,x
        tya
        sta ra_y,x
        lda #1
        sta ra_on,x
        jsr sorteia         ; proximo disparo
        and #15
        ldx forca
        clc
        adc tb_ra,x
        sta ra_esp
        lda #20             ; estalo do curto
        ldx #1
        ldy #5
        jsr som
        rts

; desenha (A=0) ou apaga (A=1) o raio ra_i: 2 bytes x 10 linhas, sobre o que houver
ra_des: sta ra_m
        ldx ra_i
        ldy ra_x,x
        lda div7,y
        sta col4
        lda mod7,y          ; indice no desenho = deslocamento * 20
        asl
        asl
        sta ra_k
        asl
        asl
        clc
        adc ra_k
        sta ra_k
        lda ra_y,x
        sta lin
        ldx ra_k
        lda #10
        sta ra_k
rd1:    ldy lin
        lda ylo,y
        sta DST
        lda yhi,y
        sta DST+1
        ldy col4
        lda ra_m
        bne rd3
        lda ra_spr,x
        ora (DST),y
        sta (DST),y
        iny
        lda ra_spr+1,x
        ora (DST),y
        sta (DST),y
        jmp rd4
rd3:    lda ra_spr,x
        eor #$FF
        and (DST),y
        sta (DST),y
        iny
        lda ra_spr+1,x
        eor #$FF
        and (DST),y
        sta (DST),y
rd4:    inx
        inx
        inc lin
        dec ra_k
        bne rd1
        rts
ra_on:  .res NRAIO
ra_x:   .res NRAIO
ra_y:   .res NRAIO
ra_i:   .res 1
ra_t:   .res 1
ra_n:   .res 1
ra_c:   .res 1
ra_alvo: .res 1
raias:  .res 1
q_ciclo: .res 1             ; 4,3,2,1: a 2 e a peca que cai em cima do ferro
q_alvo: .res 1              ; x dessa peca
q_de:   .res 2              ; faixa proibida para as outras: ciclo atual e anterior
q_ate:  .res 2
ra_m:   .res 1
ra_k:   .res 1
ra_esp: .res 1
ra_inv: .res 1

q_pos:  ldx idx
        ldy q_t,x
        lda qh,y
        sta H
        lda q_y,x
        cmp #142
        bcc :+
        lda #142
:       sta YP
        lda q_x,x
        sta XP
        rts

; bateria esgotada no desafio: perde um ferro e segue para a proxima fase
morreu: ldx #40
:       jsr vbl
        dex
        bne :-
        lda #90
        ldx #30
        ldy #5
        jsr som
        ldx #40
:       jsr vbl
        dex
        bne :-
        dec vidas
        bne :+
        jmp perdeu
:       jsr descer_nivel
        lda #28
        sta bat
        jsr barra
        jsr vidas_des
        jsr limpa_campo
        jsr nova_onda
        jmp laco

soma_cent:                  ; soma A x 100 pontos (A de 0 a 9)
        clc
        adc pts+3
        ldx #3
sc1:    cmp #10
        bcc sc2
        sbc #10
        sta pts,x
        dex
        bmi sc3
        lda pts,x
        clc
        adc #1
        bne sc1
sc2:    sta pts,x
sc3:    jmp placar

; efeitos comuns de um acerto
acertou:
        jsr apaga_tiro
        lda #90             ; som do acerto: sobe
        ldx #5
        ldy #<-14
        jsr som
        lda bat
        clc
        adc #2
        cmp #29
        bcc :+
        lda #28
:       sta bat
        jsr barra
        jmp pontua

limpa_campo:
        jsr raio_zera                ; apaga as linhas 0 a 161 (tudo acima do painel)
        ldx #0
lc1:    lda ylo,x
        sta DST
        lda yhi,x
        sta DST+1
        lda #0
        ldy #39
:       sta (DST),y
        dey
        bpl :-
        inx
        cpx #162
        bcc lc1
        rts

; ---- boss: Z80 parado no meio; a vida dele sao as 40 perninhas ----
CH_COL = 11                 ; corpo nas colunas 11..28, linhas 40..87
chefe_ini:
        lda #0
        sta desafio
        sta ep_on
        sta ep_msg
        sta tiro_on
        sta bateu
        sta andou
        sta desce
        sta calor
        sta quente
        ldx #7
:       sta q_on,x
        dex
        bpl :-
        lda #1
        sta chefe
        lda #28
        sta bat
        jsr barra
        jsr limpa_campo
        lda #1
        jsr musica
        lda onda            ; qual boss: (volta - 1) resto 7
        ldy #0
ni1:    cmp #NONDAS
        bcc ni2
        sbc #NONDAS
        iny
        bne ni1
ni2:    dey
        bpl ni3
        ldy #0
ni3:    tya
ni4:    cmp #NBOSS
        bcc ni5
        sbc #NBOSS
        bcs ni4
ni5:    tax
        stx boss
        txa                 ; cada boss tem a sua fala
        clc
        adc #11
        jsr fala
        lda tb_col,x
        sta b_col
        lda tb_wb,x
        sta b_wb
        lda tb_top,x
        sta b_top
        sec
        sbc #8
        sta b_pt            ; topo das pernas de cima
        lda tb_h,x
        sta b_h
        clc
        adc b_top
        sta b_fim           ; 1a linha depois do corpo
        adc #12
        sta b_base          ; abaixo das pernas + 4
        lda tb_npp,x
        sta b_npp
        asl
        sta pinos_n
        lda tb_pga,x
        sta b_pga
        lda tb_niv,x
        sta nivel
        lda tb_vida,x
        sta vida
        sta vida_tot
        lda #0
        sta acum
        lda tb_off,x
        sta p_off
        lda tb_lim,x
        sta p_lim
        lda tb_larg,x
        sta p_larg
        lda tb_ll,x
        sta PL
        lda tb_lh,x
        sta PL+1
        lda tb_hl,x
        sta PH
        lda tb_hh,x
        sta PH+1
        lda b_col           ; limites em pontos: x0 = col*7, x1 = x0 + largura
        asl
        asl
        asl
        sec
        sbc b_col
        sta b_x0
        lda b_wb
        asl
        asl
        asl
        sec
        sbc b_wb
        clc
        adc b_x0
        sta b_x1
        lda tb_px0,x        ; posicao de cada perna
        ldy #0
ni6:    sta pinx,y
        clc
        adc tb_sp,x
        iny
        cpy b_npp
        bcc ni6
        lda tb_tl,x
        sta SRC
        lda tb_th,x
        sta SRC+1
        lda #40             ; texto centrado
        sec
        sbc tb_txn,x
        lsr
        sta XP
        lda #80
        sta YP
        lda tb_txn,x
        jsr texto
        ldx #90
:       jsr vbl
        dex
        bne :-
        jsr limpa_campo
        jsr gera_pal
        lda #24
        sta espera
        ldx #63
        lda #1
:       sta pino,x
        dex
        bpl :-
        lda b_top           ; corpo, linha a linha
        sta lin
co_l:   lda lin
        sec
        sbc b_top
        tay
        lda (PL),y
        sta SRC
        lda (PH),y
        sta SRC+1
        jsr lin_corpo
        ldy b_wb
        dey
:       lda (SRC),y
        sta (DST),y
        dey
        bpl :-
        inc lin
        lda lin
        cmp b_fim
        bcc co_l
        lda pinos_n         ; perninhas
        sta cont_p
pp_l:   dec cont_p
        ldx cont_p
        sec
        jsr pino_px
        lda cont_p
        bne pp_l
        rts

lin_corpo:
        ldx lin
        lda ylo,x
        clc
        adc b_col
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        rts

; perna X (0..19 embaixo, 20..39 em cima). C=1 desenha, C=0 apaga
pino_px:
        lda #0
        ror
        sta modo
        ldy b_fim
        cpx b_npp
        bcc pn1
        txa
        sbc b_npp
        tax
        ldy b_pt
pn1:    sty lin
        lda pinx,x
        sta px0
        lda #8
        sta nlin
pn2:    lda b_pga         ; grade de pinos: dois pontos em vez de perna
        beq pn3
        lda nlin
        cmp #5
        beq pn4
pn3:    ldx lin
        lda ylo,x
        sta DST
        lda yhi,x
        sta DST+1
        ldx px0
        jsr um_px
        ldx px0
        inx
        jsr um_px
pn4:    inc lin
        dec nlin
        bne pn2
        rts
um_px:  ldy div7,x
        lda mod7,x
        tax
        lda mascara,x
        bit modo
        bpl um_a
        eor #$FF            ; liga o ponto
        and #$7F
        ora (DST),y
        sta (DST),y
        rts
um_a:   and (DST),y
        sta (DST),y
        rts

; arranca a perna mais proxima do pingo (primeiro as de baixo)
tira_pino:
        lda #0
        sta base_p
tp_de:  lda #255
        sta melhor
        ldx b_npp
        dex
tp_l:   txa
        clc
        adc base_p
        tay
        lda pino,y
        beq tp_n
        lda pinx,x
        clc
        adc #1
        sec
        sbc centro
        bcs tp_p
        eor #$FF
        adc #1
tp_p:   cmp melhor
        bcs tp_n
        sta melhor
        sty qual
tp_n:   dex
        bpl tp_l
        lda melhor
        cmp #255
        bne tp_ok
        lda base_p
        bne tp_fim
        lda b_npp
        sta base_p
        bne tp_de
tp_ok:  ldx qual
        lda #0
        sta pino,x
        clc
        jsr pino_px
tp_fim: rts

nop_pos:
        ldx idx
        lda q_x,x
        sta XP
        lda q_y,x
        sta YP
        lda #15
        sta H
        rts
nop_apaga:
        ldx idx
        lda #0
        sta q_on,x
        jsr nop_pos
        ldx XP
        lda div7,x
        sta col4
apw:    ldx YP
        lda ylo,x
        clc
        adc col4
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        lda #0
        ldy #5
:       sta (DST),y
        dey
        bpl :-
        inc YP
        dec H
        bne apw
        rts

; como o "desenha", mas com 6 bytes por linha (as instrucoes dos bosses)
desenha_w:
        sta SPR
        stx SPR+1
        ldx XP
        lda mod7,x
        asl
        tay
        lda (SPR),y
        sta SRC
        iny
        lda (SPR),y
        sta SRC+1
        ldx XP
        lda div7,x
        sta col4
        lda SRC
        sec
        sbc col4
        sta SRC
        bcs lw
        dec SRC+1
lw:     ldx YP
        lda ylo,x
        sta DST
        lda yhi,x
        sta DST+1
        ldy col4
        .repeat 5
        lda (SRC),y
        sta (DST),y
        iny
        .endrepeat
        lda (SRC),y
        sta (DST),y
        lda SRC
        clc
        adc #6
        sta SRC
        bcc :+
        inc SRC+1
:       inc YP
        dec H
        bne lw
        rts

; monta em BUF os 7 deslocamentos dos 2 quadros da instrucao do boss atual
gera_pal:
        lda #6
        sta gw
        lda #15
        sta gh
        lda #90
        sta gtam
        lda #0
        sta gtam+1
        lda #<BUF
        sta DST
        lda #>BUF
        sta DST+1
        ldx boss
        lda tb_p0l,x
        sta SRC
        lda tb_p0h,x
        sta SRC+1
        jsr gera
        ldx boss
        lda tb_p1l,x
        sta SRC
        lda tb_p1h,x
        sta SRC+1
        jsr gera
        lda #<BUF
        sta acc
        lda #>BUF
        sta acc+1
        ldx #0
gp1:    lda acc
        sta w_tab,x
        clc
        adc #90
        sta acc
        lda acc+1
        sta w_tab+1,x
        adc #0
        sta acc+1
        inx
        inx
        cpx #28
        bcc gp1
        rts

; um quadro do boss
chefe_q:
        lda tiro_on         ; o pingo chegou na altura do Z80?
        beq cq_nasc
        lda tiro_y
        cmp b_base
        bcs cq_nasc
        ldx tiro_x
        lda div7,x
        clc
        adc #3
        sec
        sbc b_col
        bcc cq_nasc
        sbc #3
        bcc cq_dentro
        cmp b_wb
        bcs cq_nasc
cq_dentro:
        jsr apaga_tiro      ; para antes de riscar o chip
        lda tiro_x
        clc
        adc #8
        bcs cq_nasc
        sta centro
        cmp b_x0
        bcc cq_nasc
        cmp b_x1
        bcs cq_nasc
        lda acum
        clc
        adc b_npp
        adc b_npp
        cmp vida_tot
        bcc cq_so_t
        sbc vida_tot
        sta acum
        jsr tira_pino
        dec pinos_n
        jmp cq_hit
cq_so_t:
        sta acum
cq_hit: jsr acertou
        dec vida
        bne cq_nasc
        jmp chefe_morre
cq_nasc:
        lda boss
        cmp #11             ; o 6502 bravo tambem solta raios
        bne :+
        jsr raios
:       dec espera
        beq cq_novo
        jmp cq_mv
cq_novo:
        jsr sorteia
        and #15
        clc
        adc #24
        sec
        sbc nivel
        sbc nivel
        ldy forca
        clc
        adc tb_b,y
        sta espera
        ldx #5
:       lda q_on,x
        beq nn
        dex
        bpl :-
        bmi cq_mv
nn:     stx idx
        jsr sorteia
        and #3
        cmp #2
        bcc nn_ventre
        beq nn_canto
        jsr sorteia         ; das laterais
        tay
        and #7
        clc
        adc b_base
        pha
        tya
        and #$10
        beq :+
        lda #238
:       ldy #2
        bne nn_poe
nn_ventre:
        jsr sorteia         ; da barriga do Z80
        and #127
        clc
        adc #70
        tay
        lda b_base
        sec
        sbc #4
        pha
        tya
        ldy #0
        beq nn_poe
nn_canto:
        lda #8              ; dos cantos de cima (fora do chip)
        pha
        jsr sorteia
        tay
        and #31
        cpy #128
        bcc :+
        and #15
        clc
        adc #214
:       ldy #1
nn_poe: ldx idx
        sta q_x,x
        pha
        tya
        pha
        jsr sorteia         ; 1 em cada 3 cai reto, 2 em 3 vao no ferro
:       cmp #3
        bcc :+
        sbc #3
        bcs :-
:       ldx idx
        sta n_v,x
        pla
        tay
        pla
        tya
        sta q_t,x
        pla
        sta q_y,x
        lda nivel
        sta n_h,x
        lda #1
        sta q_on,x
cq_mv:  lda quadro
        and #1
        tax                 ; metade dos NOPs por quadro
cq_l:   stx idx
        lda q_on,x
        bne cq_a
        jmp cq_px
cq_a:   lda q_t,x
        beq cq_v
        cmp #2
        beq cq_lado
        lda q_y,x           ; canto: desce reto ate passar do chip
        cmp b_base
        bcs cq_lado
        adc #2
        sta q_y,x
        jmp cq_ferro
cq_lado:
        lda #2
        bne cq_h
cq_v:   lda #1
cq_h:   sta passo_n
        inc q_y,x
        lda n_v,x
        beq cq_ferro
        lda ferro_x         ; persegue o ferro
        sec
        sbc p_off
        bcs :+
        lda #0
:       cmp #238
        bcc :+
        lda #238
:       sta alvo
        sec
        sbc q_x,x
        beq cq_ferro
        bcc cq_esq
        cmp passo_n
        bcc cq_ig
        lda q_x,x
        clc
        adc passo_n
        sta q_x,x
        jmp cq_ferro
cq_esq: eor #$FF
        clc
        adc #1
        cmp passo_n
        bcc cq_ig
        lda q_x,x
        sec
        sbc passo_n
        sta q_x,x
        jmp cq_ferro
cq_ig:  lda alvo
        sta q_x,x
cq_ferro:
        lda q_y,x
        cmp #146
        bcc :+
        jsr nop_apaga       ; passou por baixo
        jmp cq_px
:       cmp #131
        bcc cq_des
        lda q_x,x           ; encostou no ferro?
        clc
        adc p_off
        sec
        sbc ferro_x
        bcs cq_ab
        eor #$FF
        adc #1
cq_ab:  cmp p_lim
        beq cq_toca
        bcs cq_des
cq_toca:
        jsr nop_apaga
        lda #120            ; atingido: bzzz de curto-circuito
        ldx #12
        ldy #$80
        jsr som
        lda bat
        sec
        sbc #6
        bcs :+
        lda #0
:       sta bat
        inc apanhou
        jsr barra
        jmp cq_px
cq_des: jsr nop_pos
        lda quadro          ; balanca: troca de desenho a cada 8 quadros
        and #8
        bne :+
        lda #<w_tab
        ldx #>w_tab
        bne cq_pin
:       lda #<(w_tab+14)
        ldx #>(w_tab+14)
cq_pin: jsr desenha_w
cq_px:  ldx idx
        inx
        inx
        cpx #6
        bcs cq_tiro
        jmp cq_l
cq_tiro:
        lda tiro_on         ; o NOP engole o pingo
        beq cq_fim
        ldx #7
cq_t:   lda q_on,x
        beq cq_n
        lda tiro_y
        sec
        sbc q_y,x
        clc
        adc #3
        cmp #19
        bcs cq_n
        lda tiro_x
        sec
        sbc q_x,x
        clc
        adc #6
        cmp p_larg
        bcs cq_n
        stx idx
        jsr apaga_tiro
        ldx idx
        dec n_h,x
        bne cq_so
        jsr nop_apaga
        jsr pontua
cq_so:  lda #60
        ldx #4
        ldy #9
        jsr som
        jmp cq_fim
cq_n:   dex
        bpl cq_t
cq_fim: jmp fim_b

chefe_morre:
        lda #4
        jsr fala
        ldx #7
cm_n:   stx idx
        lda q_on,x
        beq :+
        jsr nop_apaga
:       ldx idx
        dex
        bpl cm_n
        lda #9              ; pisca e chia
        sta cont_p
cm_p:   lda b_top
        sta lin
cm_l:   jsr lin_corpo
        ldy b_wb
        dey
:       lda (DST),y
        eor #$7F
        sta (DST),y
        dey
        bpl :-
        inc lin
        lda lin
        cmp b_fim
        bcc cm_l
        lda #90
        ldx #6
        ldy #23
        jsr som
        ldx #9
:       jsr vbl
        dex
        bne :-
        dec cont_p
        bne cm_p
        lda #9
        jsr soma_cent
        lda #9
        jsr soma_cent
        jsr bonus
        jsr subir
        jsr limpa_campo
        jsr nova_onda
        jmp laco
prox_ch: .byte 0
ondas_b: .byte NONDAS,NONDAS*2,NONDAS*3,NONDAS*4,NONDAS*5,NONDAS*6,NONDAS*7,NONDAS*8,NONDAS*9,NONDAS*10,NONDAS*11,NONDAS*12

; ---- tela de ajuda (texto 40 colunas; o HGR fica intacto) com dois letreiros ----
TXT = $06                   ; ponteiro emprestado do SPR
ajuda:  bit $C010
        lda #0
        sta som_len
        sta aj_t
        sta aj_cima
        sta aj_baixo
        ldx #23
aj_l:   jsr aj_linha
        lda #$A0
        ldy #39
:       sta (TXT),y
        dey
        bpl :-
        dex
        bpl aj_l
aj_ini: lda #<aj_dados
        sta SRC
        lda #>aj_dados
        sta SRC+1
aj_s:   ldy #0
        lda (SRC),y
        bmi aj_pronto
        tax
        jsr aj_linha
        iny
        lda (SRC),y         ; coluna
        clc
        adc TXT
        sta TXT
        bcc :+
        inc TXT+1
:       lda SRC
        clc
        adc #2
        sta SRC
        bcc :+
        inc SRC+1
:       ldy #0
aj_c:   lda (SRC),y
        beq aj_fc
.if PLUS
        jsr maiusc
.endif
        ora #$80
        sta (TXT),y
        iny
        bne aj_c
aj_fc:  tya
        sec
        adc SRC
        sta SRC
        bcc aj_s
        inc SRC+1
        bne aj_s
aj_pronto:
        jsr letreiros
        bit $C054
        bit $C051           ; texto
aj_esp: jsr vbl
        inc aj_t
        lda aj_t
        cmp #8
        bcc aj_tec
        lda #0
        sta aj_t
        ldx aj_cima         ; em cima: da direita para a esquerda
        inx
        cpx #AJ_N
        bcc :+
        ldx #0
:       stx aj_cima
        ldx aj_baixo        ; embaixo: da esquerda para a direita
        dex
        bpl :+
        ldx #AJ_N-1
:       stx aj_baixo
        jsr letreiros
aj_tec: lda $C000
        bpl aj_esp
        bit $C010
        bit $C050           ; volta para o grafico
        rts

aj_linha:                   ; TXT = inicio da linha X
        lda aj_lo,x
        sta TXT
        lda aj_hi,x
        sta TXT+1
        rts

letreiros:
        ldx #0
        jsr aj_linha
        ldx aj_cima
        jsr aj_fita
        ldx #23
        jsr aj_linha
        ldx aj_baixo
aj_fita:
        ldy #0
:       lda aj_msg,x
.if PLUS
        jsr maiusc
.endif
        ora #$80
        sta (TXT),y
        inx
        cpx #AJ_N
        bcc :+
        ldx #0
:       iny
        cpy #40
        bcc :--
        rts

aj_lo:  .repeat 24,k
        .byte <($400 + (k .mod 8)*128 + (k/8)*40)
        .endrepeat
aj_hi:  .repeat 24,k
        .byte >($400 + (k .mod 8)*128 + (k/8)*40)
        .endrepeat
aj_msg: .byte "(C) 2026 Tabajara Labs - www.tabalabs.com.br  ***  "
AJ_N = * - aj_msg
aj_dados:
        .byte 2,9,"E L E T R O M A N I A",0
        .byte 3,15,"- AJUDA -",0
        .byte 5,2,"Voce e o ferro de soldar. Acerte os",0
        .byte 6,1,"componentes antes que cheguem em voce.",0
.if PLUS
        .byte 8,3,"<- -> A / D (+REPT)  mover",0
.else
        .byte 8,6,"Setas ou A / D    mover    ",0
.endif
        .byte 9,6,"Joystick          mover    ",0
.if PLUS
        .byte 10,6,"Espaco ou botoes  atirar   ",0
.else
        .byte 10,6,"Espaco ou macas   atirar   ",0
.endif
        .byte 11,6,"H  ajuda          ESC  sair",0
        .byte 12,6,"Desvie dos raios e das pecas!",0
        .byte 13,1,"Cada tiro gasta bateria; acerto repoe.",0
        .byte 14,3,"Atirar demais superaquece o ferro.",0
        .byte 15,3,"Acerte o que passa no alto: BONUS!",0
        .byte 16,2,"A cada 3 ondas, DESAFIO: so desvie.",0
        .byte 18,1,"Depois de 17 ondas vem um CHEFE (CPU).",0
        .byte 19,1,"As instrucoes dele engolem seus tiros",0
        .byte 20,3,"e drenam a bateria se encostarem.",0
        .byte 21,6,"Aperte uma tecla para voltar",0
        .byte $FF
aj_t:     .byte 0
aj_cima:  .byte 0
aj_baixo: .byte 0

; ---- circuitos integrados ----
prepara_chips:
        sec
        sbc #3
        tax
        lda ch_q,x
        sta nchip
        sta restam
        lda ch_w,x
        sta cw
        sta gw
        lda ch_h,x
        sta chh
        sta gh
        lda #155
        sec
        sbc ch_h,x
        sta lim_d
        txa
        sta tmp
        asl
        clc
        adc tmp
        tay
        lda cyt_t,y
        sta cyt
        lda cyt_t+1,y
        sta cyt+1
        lda cyt_t+2,y
        sta cyt+2
        lda #0
        sta ny
        sta ny+1
        sta ny+2
        lda ch_n,x
        sta cn
        asl
        sta pernas2
        lda cn
        asl
        asl
        sta largp
        lda #253            ; 255 - largura - 2
        sec
        sbc largp
        sta xmax
        lda art_lo,x
        sta arte
        lda art_hi,x
        sta arte+1
        jsr calc_tam
        lda #0              ; deslocamentos: s * gtam
        sta acc
        sta acc+1
        tax
pc1:    lda acc
        sta off_lo,x
        clc
        adc gtam
        sta acc
        lda acc+1
        sta off_hi,x
        adc gtam+1
        sta acc+1
        inx
        cpx #7
        bcc pc1
        lda #<BUF           ; buffers dos CIs em BUF, um por CI
        sta DST
        lda #>BUF
        sta DST+1
        lda #0
        sta idx
        lda DST             ; fim do buffer anterior (desenha_chip reusa DST)
        sta prox_buf
        lda DST+1
        sta prox_buf+1
pc2:    lda prox_buf
        sta DST
        lda prox_buf+1
        sta DST+1
        ldx idx
        lda DST
        sta buf_lo,x
        lda DST+1
        sta buf_hi,x
        lda arte
        sta SRC
        lda arte+1
        sta SRC+1
        jsr gera
        ldx idx
        lda tab_cx,x
        sta res_x,x
        lda tab_cd,x
        sta cdir,x
        lda cyt,x
        sta res_y,x
        lda #1
        sta vivo,x
        lda pernas2
        sta falta,x
        ldy base,x          ; todas as pernas presentes
        ldx #40
        lda #1
:       sta perna,y
        iny
        dex
        bne :-
        ldx idx
        lda DST
        sta prox_buf
        lda DST+1
        sta prox_buf+1
        jsr desenha_chip
        inc idx
        lda idx
        cmp nchip
        bcs :+
        jmp pc2
:       rts

chips:
cm0:    ldx par             ; anda metade dos CIs por quadro
cm1:    cpx nchip
        bcc nr1
        jmp ca0
nr1:
        stx idx
        lda vivo,x
        bne :+
        jmp cm4
:       lda res_x,x         ; onda quadrada: nivel alto ou baixo a cada 32 px
        and #$20
        beq :+
        lda #12
:       sta tmp
        lda ny,x
        cmp tmp
        beq plano
        bcc :+
        dec ny,x            ; na borda, anda so na vertical
        jmp cm3
:       inc ny,x
        jmp cm3
plano:  lda forca           ; vai andar 2 pontos e pode mudar de byte: apaga antes
        cmp #2
        bcc :+
        jsr na_borda
        bcc :+
        jsr apaga_chip
        ldx idx
:       jsr ci_passo
        lda forca           ; forca alta: passos extras de lado
        cmp #2
        bcc cm3
        bne :+
        lda quadro
        and #4
        beq cm3
:       jsr ci_passo
        jmp cm3
cm3:    lda cyt,x
        clc
        adc desce
        adc ny,x
        jsr volta_y
        pha
        sec
        sbc res_y,x
        bcs vc1
        eor #$FF
        adc #1
vc1:    cmp #20
        bcc vc2
        jsr apaga_chip
        ldx idx
vc2:    pla
        ldy res_y,x
        sty linha_velha
        sta res_y,x
        jsr desenha_chip
        jsr zera_sobra
        jsr bate_ci
cm4:    ldx idx
        inx
        inx
        jmp cm1
ca0:    ldx #0              ; acerto: testa todos, todo quadro
ca1:    cpx nchip
        bcs cafim
        stx idx
        lda tiro_on
        beq cafim
        lda vivo,x
        beq ca9
        lda res_y,x
        clc
        adc chh
        sec
        sbc #2
        cmp tiro_y
        bcc ca9
        lda tiro_y
        clc
        adc #5
        cmp res_y,x
        bcc ca9
        lda tiro_x
        clc
        adc #9              ; centro do pingo
        bcs ca9
        sec
        sbc res_x,x
        bcc ca9
        cmp largp
        bcs ca9
        lsr
        lsr
        sta col             ; coluna da perna mais proxima
        jsr tira_perna
        jsr acertou
        ldx idx
        dec falta,x
        bne :+
        lda #0
        sta vivo,x
        dec restam
        jsr apaga_chip
        lda #4              ; "E morreu..."
        jsr fala
        jsr pontua
        jmp ca9
:       jsr desenha_chip
ca9:    ldx idx
        inx
        jmp ca1
cafim:  jmp fim

; tira a perna mais proxima da coluna "col" do CI idx (primeiro as de baixo)
tira_perna:
        lda #0
        sta lado
tp1:    lda #0
        sta dist
tp2:    lda col
        sec
        sbc dist
        bcc tp3
        jsr tem
        bne achou
tp3:    lda col
        clc
        adc dist
        cmp cn
        bcs tp4
        jsr tem
        bne achou
tp4:    inc dist
        lda dist
        cmp cn
        bcc tp2
        inc lado
        lda lado
        cmp #2
        bcc tp1
        rts
tem:    sta kk              ; A = coluna; Z=0 se a perna existe
        ldy lado
        beq :+
        clc
        adc cn
:       ldx idx
        clc
        adc base,x
        tay
        sty iperna
        lda perna,y
        rts
achou:  ldy iperna
        lda #0
        sta perna,y
        lda chh             ; linha inicial: baixo = altura - 4, cima = 1
        sec
        sbc #4
        ldy lado
        beq :+
        lda #2
:       sta lini
        lda #0              ; deslocamento da linha = lini * cw (16 bits)
        sta linoff
        sta linoff+1
        ldx lini
ml1:    lda linoff
        clc
        adc cw
        sta linoff
        bcc :+
        inc linoff+1
:       dex
        bne ml1
        lda #0
        sta ss
ap1:    lda kk              ; pixel = 2 + coluna*4 + deslocamento
        asl
        asl
        clc
        adc #2
        adc ss
        sta pix
        jsr apaga_pix
        inc pix
        jsr apaga_pix
        inc ss
        lda ss
        cmp #7
        bcc ap1
        rts
apaga_pix:
        ldx idx
        ldy ss
        lda buf_lo,x
        clc
        adc off_lo,y
        sta DST
        lda buf_hi,x
        adc off_hi,y
        sta DST+1
        lda DST
        clc
        adc linoff
        sta DST
        lda DST+1
        adc linoff+1
        sta DST+1
:       ldx pix
        ldy mod7,x
        lda mascara,y
        sta msk
        ldx #3
ap2:    ldy pix
        lda div7,y
        tay
        lda (DST),y
        and msk
        sta (DST),y
        lda DST
        clc
        adc cw
        sta DST
        bcc :+
        inc DST+1
:       dex
        bne ap2
        rts

ci_passo:
        lda cdir,x
        beq cp9
        bmi cm2
        lda res_x,x
        cmp xmax
        bcs cmv
        inc res_x,x
cp9:    rts
cmv:    lda #$FF
        sta cdir,x
        rts
cm2:    lda res_x,x
        beq cmd
        dec res_x,x
        rts
cmd:    lda #1
        sta cdir,x
        rts
vel_base:                   ; forca 0-1: 1 ponto; 2: alterna 1 e 2; acima: sempre 2
        lda forca
        cmp #2
        bcc vb1
        bne vb2
        lda quadro
        and #4
        beq vb1
vb2:    lda #2
        rts
vb1:    lda #1
        rts
velocidade:                 ; nvolta = (onda-1)/NONDAS; forca = nvolta + adapt (0..5)
        ldx #0
        lda onda
        sec
        sbc #1
        bcc :++
:       cmp #NONDAS
        bcc :+
        sbc #NONDAS
        inx
        bne :-
:       stx nvolta
        txa
        clc
        adc adapt
        cmp #6
        bcc :+
        lda #5
:       sta forca
        tax
        lda tb_pd,x
        sta passo_d
        lda tb_pc,x
        sta passo_c8
        rts
subir:  lda apanhou         ; fase vencida: duas seguidas sem apanhar sobem um degrau
        bne su8
        inc limpas
        lda limpas
        cmp #2
        bcc su9
        lda adapt
        cmp #4
        bcs su8
        inc adapt
su8:    lda #0
        sta limpas
su9:    lda #0
        sta apanhou
        jmp velocidade
descer_nivel:               ; perdeu um ferro: alivia um degrau
        lda adapt
        beq :+
        dec adapt
:       lda #0
        sta limpas
        sta apanhou
        jmp velocidade
tb_pd:  .byte 13,PASSO_DESCE,8,7,5,4
tb_pc:  .byte 9,PASSO_CI8,6,5,4,3
tb_ra:  .byte 80,42,36,32,28,24      ; quadros entre raios
tb_q:   .byte 8,5,5,4,4,4            ; quadros entre pecas do desafio
tb_b:   .byte 12,0,253,251,249,247   ; ajuste entre palavras dos bosses (sinal)
nvolta:   .res 1
passo_d:  .res 1
passo_c8: .res 1
forca:    .res 1
adapt:    .res 1
limpas:   .res 1
apanhou:  .res 1

zera_sobra:                 ; andou na vertical: apaga a linha que ficou para tras
        ldx idx
        lda res_y,x
        cmp linha_velha
        beq zs9
        bcc zs_sobe
        sec                 ; descendo: linha logo acima
        sbc #1
        jmp zs_l
zs_sobe:
        clc                 ; subindo: linha logo abaixo
        adc chh
zs_l:   cmp #162
        bcs zs9
        tay
        lda ylo,y
        sta DST
        lda yhi,y
        sta DST+1
        ldy res_x,x
        lda div7,y
        clc
        adc DST
        sta DST
        ldy cw
        dey
        lda #0
zs_b:   sta (DST),y
        dey
        bpl zs_b
zs9:    rts
linha_velha: .res 1
na_borda:                   ; C=1 se res_x,x esta perto de mudar de byte
        ldy res_x,x
        lda mod7,y
        cmp #5
        bcs nb9
        cmp #2
        bcc nb1
        clc
        rts
nb1:    sec
nb9:    rts
desenha_chip:               ; CI idx, da memoria
        ldx idx
        ldy res_x,x
        lda mod7,y
        tay
        lda buf_lo,x
        clc
        adc off_lo,y
        sta SRC
        lda buf_hi,x
        adc off_hi,y
        sta SRC+1
        lda #0
        beq chip_blit
apaga_chip:
        lda #1
chip_blit:
        sta apagando
        ldx idx
        lda res_y,x
        sta YP
        lda res_x,x
        sta XP
        lda chh
        sta H
cb1:    ldx YP
        ldy XP
        lda div7,y
        clc
        adc ylo,x
        sta DST
        lda yhi,x
        adc #0
        sta DST+1
        ldy cw
        dey
        lda apagando
        bne cb3
cb2:    lda (SRC),y
        sta (DST),y
        dey
        bpl cb2
        lda SRC
        clc
        adc cw
        sta SRC
        bcc cb4
        inc SRC+1
        bne cb4
cb3:    lda #0
:       sta (DST),y
        dey
        bpl :-
cb4:    inc YP
        dec H
        bne cb1
        rts

; ---- esponja: limpa a ponta do ferro entre as fases ----
esponja:
        lda ferro_x
        cmp #20
        bcs :+
        lda #20
        sta ferro_x
:       cmp #232
        bcc :+
        lda #232
        sta ferro_x
:       jsr limpa_campo
        lda ferro_x
        sta XP
        lda #FERRO_Y
        sta YP
        lda #16
        sta H
        lda #<spr_iron
        ldx #>spr_iron
        jsr desenha
        lda ferro_x
        sec
        sbc #12
        sta ex
        lda #2
        sta edir
        lda #72
        sta econt
es1:    jsr vbl
        lda ex
        clc
        adc edir
        sta ex
        sta XP
        lda #135
        sta YP
        lda #10
        sta H
        lda #<spr_esp
        ldx #>spr_esp
        jsr desenha
        ldx #40             ; chiado "tsss": pausas irregulares (bytes da ROM)
es2:    bit $C030
        ldy $F800,x
        tya
        and #31
        tay
        iny
:       dey
        bne :-
        dex
        bne es2
        dec econt
        lda econt
        and #15
        cmp #12
        bne es3
        lda edir
        eor #$FF
        clc
        adc #1
        sta edir
es3:    lda econt
        bne es1
        ldx #20
:       jsr vbl
        dex
        bne :-
        rts

.if PLUS
; sem sincronismo vertical (II+): espera um tempo fixo, 12 ciclos por volta e
; 128 voltas por unidade; fora do jogo a espera e de um quadro inteiro (11)
vbl:    bit mb
        bpl :+
        jsr SOM+3
:       pha
        txa
        pha
        tya
        pha
        ldx #0              ; $C000 = sem som
        lda som_len
        beq :+
        dec som_len
        lda som_per
        clc
        adc som_dlt
        sta som_per
        ldx #$30
        bit mb
        bpl :+
        ldx #0
:       stx v1+1
        lda no_laco
        beq vb_ch
        lda #0
        sta no_laco
        lda atraso
        ldy chefe           ; contra chefe o quadro tem menos trabalho
        beq vb_go
        clc
        adc #4
        bne vb_go
vb_ch:  lda #11
vb_go:  sta v_cnt
        ldx som_per
v5:     ldy #128
v0:     dex
        bne v2
        ldx som_per
v1:     bit $C030
v2:     nop
        dey
        bne v0
        dec v_cnt
        bne v5
        pla
        tay
        pla
        tax
        pla
        rts
v_cnt:   .byte 0
no_laco: .byte 0
TRECHO = 14               ; quadros por toque (2 pixels cada)
curso:   .byte 0
atraso:  .byte 2             ; menu: velocidade (2 = perto do ritmo do IIe)
bm1:     .byte 0
bm2:     .byte 0
btmp:    .byte 0
botao:  lda $C061           ; N = 1 se algum botao que existe esta apertado
        and bm1
        sta btmp
        lda $C062
        and bm2
        ora btmp
        rts
maiusc: cmp #$60
        bcc :+
        and #$DF
:       rts

.else
; espera o VBL; o tempo ocioso faz o som no alto-falante
vbl:    bit mb
        bpl :+
        jsr SOM+3
:       txa
        pha
        ldx #0              ; byte baixo do endereco tocado: $C000 = mudo
        lda som_len
        beq :+
        dec som_len
        lda som_per
        clc
        adc som_dlt
        sta som_per
        ldx #$30
        bit mb
        bpl :+
        ldx #0
:       stx v1+1
        stx v3+1
        ldx som_per
v0:     dex
        bne v2
        ldx som_per
v1:     bit $C030
v2:     bit $C019
        bpl v0
v4:     dex
        bne v5
        ldx som_per
v3:     bit $C030
v5:     bit $C019
        bmi v4
        pla
        tax
        rts

.endif
; copia um sprite de 4 bytes x H linhas. A/X = tabela do sprite
desenha:
        sta SPR
        stx SPR+1
        ldx XP
        lda mod7,x
        asl
        tay
        lda (SPR),y
        sta SRC
        iny
        lda (SPR),y
        sta SRC+1
        ldx XP
        lda div7,x
        sta col4
        lda SRC             ; SRC -= coluna: o mesmo Y serve para os dois
        sec
        sbc col4
        sta SRC
        bcs linha
        dec SRC+1
linha:  ldx YP
        lda ylo,x
        sta DST
        lda yhi,x
        sta DST+1
        ldy col4
        lda (SRC),y
        sta (DST),y
        iny
        lda (SRC),y
        sta (DST),y
        iny
        lda (SRC),y
        sta (DST),y
        iny
        lda (SRC),y
        sta (DST),y
        lda SRC
        clc
        adc #4
        sta SRC
        bcc :+
        inc SRC+1
:       inc YP
        dec H
        bne linha
        rts

; ---- cor (HGR): 1 violeta, 2 verde, 3 azul, 4 laranja; 0 = branco ----
; Y = componente, A = indice da peca (define a fileira e a cor de cada LED)
escolhe_cor:
        sta k_i
        cpy #3              ; LED: quatro cores
        bne :+
        lsr                 ; os LEDs acesos sao os impares
        and #3
        tax
        lda cor_led,x
        bpl ec_c
:       tya
        asl
        sta k_t
        tya
        clc
        adc k_t             ; 3 * componente
        tax
        lda k_i
        cmp #5
        bcc :+
        inx
        cmp #10
        bcc :+
        inx
:       lda cor_comp,x
ec_c:   sta k_cor
        lda cor_ini,y
        sta k_ini
        lda cor_fim,y
        sta k_fim
        rts

; pinta os 4 bytes em DST se a linha k_lin esta na faixa; A = paridade da 1a coluna
pinta4: sta k_p
        lda k_lin
        inc k_lin
        cmp k_ini
        bcc p4_r
        cmp k_fim
        bcs p4_r
        ldx k_cor
        beq p4_r
        lda cor_m,x
        ldy k_p
        beq :+
        eor #$7F
:       sta k_a
        eor #$7F
        sta k_b
        ldy #0
:       lda (DST),y
        and k_a
        ora cor_h,x
        sta (DST),y
        iny
        lda (DST),y
        and k_b
        ora cor_h,x
        sta (DST),y
        iny
        cpy #4
        bcc :-
p4_r:   rts

; pinta os 7 deslocamentos (gh linhas cada) a partir de DST; A = paridade
tinge:  sta k_q
        lda #7
        sta k_n
ti_s:   lda #0
        sta k_lin
        lda gh
        sta k_m
:       lda k_q
        jsr pinta4
        lda DST
        clc
        adc #4
        sta DST
        bcc :+
        inc DST+1
:       dec k_m
        bne :--
        dec k_n
        bne ti_s
        rts

; 7 ponteiros (acc, acc+gtam, ...) em spr_v+X; acc termina depois do ultimo
tabela: ldy #7
:       lda acc
        sta spr_v,x
        clc
        adc gtam
        sta acc
        lda acc+1
        sta spr_v+1,x
        adc gtam+1
        sta acc+1
        inx
        inx
        dey
        bne :-
        rts

k_i:    .res 1
k_t:    .res 1
k_cor:  .res 1
k_ini:  .res 1
k_fim:  .res 1
k_lin:  .res 1
k_p:    .res 1
k_q:    .res 1
k_a:    .res 1
k_b:    .res 1
k_m:    .res 1
k_n:    .res 1
k_v:    .res 1
k_pal:  .res 1
k_ini0: .res 2
fc_m:   .byte 85,42,85,42,42,85,42,85
v_off:  .byte 0,14,28,42
v_bit:  .byte 1,2
v_lo:   .byte <spr_v, <(spr_v+14), <(spr_v+28), <(spr_v+42)
v_hi:   .byte >spr_v, >(spr_v+14), >(spr_v+28), >(spr_v+42)
.segment "DADOS"
cor_m:  .byte 0,$55,$2A,$55,$2A     ; mascara em coluna par
cor_h:  .byte 0,0,0,$80,$80         ; bit 7: paleta azul/laranja
cor_led: .byte 2,4,3,1
; 3 fileiras por componente: res cap dio led rf fus TO92 xtal ind TO220 disco valv pot
cor_comp: .byte 4,4,4, 3,4,3, 4,4,4, 2,2,2, 1,1,1, 0,0,0, 2,1,2, 0,0,0, 2,2,2, 1,3,1, 4,4,4, 4,4,4, 3,3,3
; faixa de linhas coloridas de cada um (o resto, terminais e vidro, fica branco)
cor_ini:  .byte 2, 2, 3, 2, 6, 0, 2, 0, 2, 6, 2, 6, 6
cor_fim:  .byte 8,14, 9,12,14, 0,11, 0, 8,12,14,12,14

.code
ferro_x: .res 1
dir:     .res 1
tiro_on: .res 1
tiro_x:  .res 1
tiro_y:  .res 1
quadro:  .res 1
onda:    .res 1
bat:     .res 1
restam:  .res 1
idx:     .res 1
tmp:     .res 1
vidas:   .res 1
pts:     .res 6
dig:     .res 1
sy:      .res 1
lin:     .res 1
par:     .res 1
andou:   .res 1
desce:   .res 1
cor:     .res 1
cor_ant: .res 1
bat_ant: .res 1
col_de:  .res 1
col_ate: .res 1
digfim:  .res 1
preso:   .res 1
passo:   .res 1
ult:     .res 1
calor:   .res 1
quente:  .res 1
t6:      .res 1
termo_ant: .res 1
col_t:   .res 1
som_len: .res 1
som_per: .res 1
som_dlt: .res 1
joy:     .res 1
limite:  .res 1
joy_min: .byte 0
joy_max: .byte 255

tipo:    .res 1
nchip:   .res 1
cw:      .res 1
tam:     .res 1
cn:      .res 1
pernas2: .res 1
largp:   .res 1
xmax:    .res 1
arte:    .res 2
acc:     .res 2
cont:    .res 2
off_lo:  .res 7
off_hi:  .res 7
buf_lo:  .res 3
buf_hi:  .res 3
cdir:    .res 3
falta:   .res 3
col:     .res 1
lado:    .res 1
dist:    .res 1
kk:      .res 1
iperna:  .res 1
lini:    .res 1
linoff:  .res 2
ss:      .res 1
pix:     .res 1
msk:     .res 1
apagando: .res 1
ex:      .res 1
edir:    .res 1
econt:   .res 1
vel:     .res 1
nv:      .res 1
rnd:     .res 1
desafio: .res 1
batidas: .res 1
premios: .res 1
resta:   .res 2
q_on:    .res NQ
q_x:     .res NQ
q_y:     .res NQ
q_t:     .res NQ
prox_buf: .res 2
base_n:  .res 1
cont_n:  .res 1
trem:    .res 1
bloco:   .res 1
ep_on:   .res 1
ep_msg:  .res 1
ep_col:  .res 1
terco:   .res 1
comp:    .res 1
mov:     .res 1
turmas:  .res 1
chh:     .res 1
gw:      .res 1
gh:      .res 1
gtam:    .res 2
gvez:    .res 1
glin:    .res 1
gcy:     .res 1
spr_v:   .res 56
spr_off: .res 14
espera:  .res 1
ux:      .res 1
ep_tipo: .res 1
lim_d:   .res 1
bateu:   .res 1
piscas:  .res 1
cyt:     .res 3
ny:      .res 3
ep_x:    .res 1
col4:    .res 1
res_x:   .res NRES
res_y:   .res NRES
vivo:    .res NRES

        .include "sprites.inc"
chefe:   .res 1
nivel:   .res 1
pinos_n: .res 1
n_h:     .res 8
n_v:     .res 8
cont_p:  .res 1
modo:    .res 1
px0:     .res 1
nlin:    .res 1
base_p:  .res 1
melhor:  .res 1
qual:    .res 1
centro:  .res 1
passo_n: .res 1
alvo:    .res 1
boss:    .res 1
b_col:   .res 1
b_wb:    .res 1
b_h:     .res 1
b_fim:   .res 1
b_base:  .res 1
b_npp:   .res 1
b_pga:   .res 1
b_x0:    .res 1
b_x1:    .res 1
pinx:    .res 32
b_top:   .res 1
b_pt:    .res 1
vida:     .res 1
vida_tot: .res 1
acum:     .res 1
p_off:    .res 1
p_lim:    .res 1
p_larg:   .res 1
w_tab:    .res 28
