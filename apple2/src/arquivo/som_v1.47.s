; SOM da Eletromania: Mockingboard (slot 4, 5 ou 2): AY-3-8910 e fala no SSI263
; carregado em $A100 pelo jogo (arquivo SOM), ligado em endereco fixo.
; Todas as rotinas preservam A, X e Y (menos s_init, que devolve A).
        jmp s_init          ; A=$80 se achou a placa, 0 se nao
        jmp s_quadro        ; uma vez por quadro
        jmp s_efx           ; A=periodo X=quadros Y=variacao (os mesmos do speaker)
        jmp s_fala          ; A=frase
        jmp s_mus           ; A=musica
        jmp s_cala
        .byte "SM"          ; assinatura em $A112
        jmp s_menu          ; SOM+20: C=1 = sair do jogo

        .include "jogo.inc"   ; enderecos do programa principal
.ifndef PLUS
PLUS = 0
.endif

PT   = $FA                  ; ponteiro zp emprestado (salvo e devolvido)
; ---------------------------------------------------------------
s_init: sta $C006           ; paginas $Cn00 sao das placas
        ldx #0
acha:   lda slots,x
        beq nada
        sta t1r+2
        sta t2r+2
        ldy #8              ; o contador T1 do 6522 anda sozinho: 6 de 8 leituras certas
        lda #0
        sta d1
conf:
t1r:    lda $C404
        sec
t2r:    sbc $C404
        cmp #5
        bcc c_nao
        cmp #9
        bcs c_nao
        inc d1
c_nao:  dey
        bne conf
        lda d1
        cmp #6
        bcc prox_s
        lda slots,x
        bne achou
prox_s: inx
        bne acha
nada:   lda #0
        rts
achou:  ldx #0              ; poe o slot em todos os enderecos $C4xx
        sta d0
        sta slot
aj:     lda lista,x
        sta PT
        lda lista+1,x
        beq aj_fim
        sta PT+1
        ldy #0
        lda d0
        sta (PT),y
        inx
        inx
        bne aj
aj_fim: lda #$07
a1:     sta $C402           ; DDRB
a2:     sta $C482
        lda #$FF
a3:     sta $C403           ; DDRA
a4:     sta $C483
        lda #$7F            ; sem interrupcoes
a5:     sta $C40E
a6:     sta $C48E
        lda #0
a7:     sta $C48C           ; CA1 na borda de descida (pedido do SSI263)
a8:     sta $C400           ; reset dos AY
a9:     sta $C480
        lda #4
a10:    sta $C400
a11:    sta $C480
        jsr s_cala
        lda #$80
        rts
slots:  .byte $C4,$C5,$C2,0
lista:  .word a1+2,a2+2,a3+2,a4+2,a5+2,a6+2,a7+2,a8+2,a9+2,a10+2,a11+2
        .word w1a+2,w1b+2,w1c+2,w1d+2,w1e+2,w1f+2,w2a+2,w2b+2,w2c+2,w2d+2,w2e+2,w2f+2
        .word f_ifr+2,f_ack+2,f_ack2+2,f_r0+2,f_r0b+2,f_r0c+2,f_r1+2,f_r2+2,f_r3+2,f_r3b+2,f_r3c+2,f_r4+2,f_ddb+2,f_dda+2
        .word 0

; ---- escreve o valor A no registrador X dos dois AY (so se mudou) ----
ay:     cmp sombra,x
        beq ay_r
        sta sombra,x
        pha
w1a:    stx $C401
        lda #7
w1b:    sta $C400
        lda #4
w1c:    sta $C400
w2a:    stx $C481
        lda #7
w2b:    sta $C480
        lda #4
w2c:    sta $C480
        pla
w1d:    sta $C401
w2d:    sta $C481
        lda #6
w1e:    sta $C400
w2e:    sta $C480
        lda #4
w1f:    sta $C400
w2f:    sta $C480
ay_r:   rts

; ---- silencio total ----
s_cala: pha
        txa
        pha
        lda #0
        sta ea_n
        sta eb_n
        sta mus_on
        sta f_on
        sta rep_id
        jsr f_cala
        ldx #13             ; forca a reescrita de todos os registradores
:       lda #$AA
        sta sombra,x
        lda #0
        cpx #7
        bne :+
        lda #$3F
:       jsr ay
        dex
        bpl :--
        pla
        tax
        pla
        rts

; ---- efeitos: canal A = tom, canal B = ruido ----
s_efx:  sta d0
        pha
        tya
        pha
        cpy #$80            ; $80 = bzzz (no speaker o periodo alterna sozinho)
        beq zumbe
        cpy #5              ; 5 (curto) e 20..127 (pancadas) sao de ruido
        beq ruido
        cpy #20
        bcc tom
        cpy #128
        bcc ruido
tom:    lda #0
        sta bz
        lda d0              ; periodo do AY = 1,5 x o do speaker
        lsr
        clc
        adc d0
        sta ea_p
        lda #0
        adc #0
        sta ea_p+1
        tya                 ; variacao por quadro, com sinal
        sta ea_d
        cmp #$80
        ror
        clc
        adc ea_d
        sta ea_d
        ldy #0
        cmp #0
        bpl :+
        dey
:       sty ea_d+1
        stx ea_n
        jmp efx_r
zumbe:  stx ea_n
        stx eb_n
        lda #8
        sta eb_p
        sta bz
        lda #<560           ; onda quadrada de ~110 Hz
        sta ea_p
        lda #>560
        sta ea_p+1
        lda #0
        sta ea_d
        sta ea_d+1
        jmp efx_r
ruido:  stx eb_n
        lda d0
        lsr
        lsr
        lsr
        and #31
        ora #6
        sta eb_p
efx_r:  pla
        tay
        pla
        rts

; ---- musica: canal C = melodia, canal A = baixo (quando nao ha efeito) ----
s_mus:  sta mus_id
        pha
        txa
        pha
        tsx
        lda $102,x
        asl
        tax
        lda tb_mus,x
        sta m_ler+1
        lda tb_mus+1,x
        sta m_ler+2
        lda #1
        sta mus_on
        sta mus_t
        pla
        tax
        pla
        rts

m_byte:
m_ler:  lda $FFFF
        inc m_ler+1
        bne :+
        inc m_ler+2
:       cmp #0
        rts

; ---- um quadro ----
s_quadro:
        pha
        txa
        pha
        tya
        pha
        lda mus_on
        bne :+
        jmp sq_efx
:       dec mus_t
        bne sq_efx
        jsr m_byte          ; duracao; 0 = fim
        bne sq_toca
        sta mus_on
        ldx #10
        jsr ay              ; volume C = 0
        lda mus_id          ; a da capa (0) recomeca
        bne sq_parou
        jsr s_mus
sq_parou:
        jmp sq_efx
sq_toca:
        sta mus_t
        jsr m_byte          ; melodia (indice de nota; 0 = pausa)
        jsr nota
        ldx #4
        lda np
        jsr ay
        ldx #5
        lda np+1
        jsr ay
        ldx #10
        lda nv
        jsr ay
        jsr m_byte          ; baixo
        jsr nota
        lda np
        sta bx_p
        lda np+1
        sta bx_p+1
        lda nv
        beq :+
        lda #9
:       sta bx_v
sq_efx: lda ea_n
        beq sq_baixo
        dec ea_n
        lda bz
        beq :+
        lda ea_p            ; treme entre dois tons
        eor #$40
        sta ea_p
:       ldx #0
        lda ea_p
        jsr ay
        ldx #1
        lda ea_p+1
        and #$0F
        jsr ay
        lda ea_p
        clc
        adc ea_d
        sta ea_p
        lda ea_p+1
        adc ea_d+1
        sta ea_p+1
        lda ea_n
        beq sq_va           ; ultimo: volume 0
        ldx bz
        beq :+
        lda #15
        bne sq_va
:
        clc
        adc #7
        cmp #15
        bcc sq_va
        lda #14
sq_va:  ldx #8
        jsr ay
        jmp sq_b
sq_baixo:
        lda mus_on
        beq sq_a0
        ldx #0
        lda bx_p
        jsr ay
        ldx #1
        lda bx_p+1
        jsr ay
        lda bx_v
        jmp sq_va
sq_a0:  lda #0
        ldx #8
        jsr ay
sq_b:   lda eb_n
        beq sq_b0
        dec eb_n
        lda eb_p
        ldx #6
        jsr ay
        lda eb_n
        and #1
        bne :+
        lda eb_p
        cmp #31
        bcs :+
        inc eb_p
:       lda eb_n
        beq sq_b0
        clc
        adc #6
        cmp #16
        bcc :+
        lda #15
:       ldx #9
        jsr ay
        jmp sq_mix
sq_b0:  lda #0
        ldx #9
        jsr ay
sq_mix: lda #$28            ; tom em A e C, ruido so em B
        ora #$02
        ldx #7
        jsr ay
        jsr f_passo
        lda rep_id
        beq sq_fim
        lda f_on
        bne sq_fim
        dec rep_t
        bne sq_fim
        dec rep_t+1
        bne sq_fim
        lda rep_id
        jsr s_fala
sq_fim: pla
        tay
        pla
        tax
        pla
        rts

; indice de nota em A -> np (periodo) e nv (volume)
nota:   tax
        bne :+
        stx nv
        stx np
        stx np+1
        rts
:       lda #11
        sta nv
        ldy #0              ; oitava
        dex
:       cpx #12
        bcc :+
        txa
        sec
        sbc #12
        tax
        iny
        bne :-
:       txa
        asl
        tax
        lda notas,x
        sta np
        lda notas+1,x
        sta np+1
:       dey
        bmi :+
        lsr np+1
        ror np
        jmp :-
:       rts
; oitava 2 (do a si), relogio de 1,023 MHz
notas:  .word 978,923,871,822,776,732,691,652,616,581,549,518

; ---- fala ----
s_fala: sta d1
        pha
        txa
        pha
        lda d1
        cmp #1              ; dor (1) nao corta o que esta sendo dito
        bne fa_1
        lda f_on
        beq :+
        jmp fa_r
:       inc sorte           ; e varia entre tres
        lda sorte
        and #3
        cmp #3
        bcc :+
        lda #0
:       clc
        adc #1
        sta d1
fa_1:   lda d1
        cmp #4              ; "E morreu" encerra a provocacao do boss
        bne :+
        lda #0
        sta rep_id
        beq fa_2
:       cmp #11             ; falas dos bosses voltam de tempos em tempos
        bcc fa_2
        sta rep_id
        lda #0
        sta rep_t
        lda #3              ; 3 x 256 quadros = 13 s
        sta rep_t+1
fa_2:   lda d1
        bit lingua
        bpl :+
        clc
        adc #23
:       asl
        tax
        lda tb_fr,x
        sta f_ler+1
        lda tb_fr+1,x
        sta f_ler+2
        lda #$80
f_r3b:  sta $C443           ; CTL=1
        lda #$C0            ; duracao 11 (modo: pede o proximo fonema) + pausa
f_r0b:  sta $C440
        jsr f_byte          ; primeiro byte da frase = entonacao
f_r1:   sta $C441
        lda #$A8            ; velocidade
f_r2:   sta $C442
        lda #$E7            ; filtro
f_r4:   sta $C444
        lda #$02
f_ack:  sta $C48D           ; limpa o pedido antigo
        lda #$5C            ; CTL=0, articulacao 5, volume 12: comeca
f_r3:   sta $C443
        lda #$07            ; num SSI263 de verdade essas escritas tocam no 1o 6522
f_ddb:  sta $C402
        lda #$FF
f_dda:  sta $C403
        lda #1
        sta f_on
        lda #60
        sta f_t
fa_r:   pla
        tax
        pla
        rts

f_byte:
f_ler:  lda $FFFF
        inc f_ler+1
        bne :+
        inc f_ler+2
:       cmp #$FF
        rts

f_passo:
        lda f_on
        beq fp_r
f_ifr:  lda $C48D
        and #$02
        bne fp_pede
        dec f_t             ; sem resposta por 1 s: desiste (placa sem SSI263)
        bne fp_r
        beq fp_fim
fp_pede:
        lda #60
        sta f_t
        lda #$02
f_ack2: sta $C48D
        lda f_on
        cmp #2
        beq fp_fim          ; a pausa final ja tocou
        jsr f_byte
        bne f_r0
        inc f_on            ; fim: uma pausa e cala
        lda #0
f_r0:   sta $C440
        rts
fp_fim: lda #0
        sta f_on
f_cala: lda #$00
f_r0c:  sta $C440
        lda #$80
f_r3c:  sta $C443
fp_r:   rts

; ---- dados ----
tb_fr:  .word fr0,fr1,fr2,fr3,fr4,fr5,fr6,fr7,fr8,fr9,fr10
        .word b0,b1,b2,b3,b4,b5,b6,b7,b8,b9,b10,b11
        .word fr0,e1,e2,e3,e4,e5,e6,e7,fr8,e9,fr10
        .word c0,c1,c2,c3,c4,c5,b6,c7,c8,b9,c10,c11
; entonacao, fonemas..., $FF
fr0:    .byte $50, $01,$20,$4A,$28,$1E,$11,$37,$CE,$38,$01,$01,$4E,$FF       ; Eletromania (tonica no NI: ma curto, i longo)
fr1:    .byte $78, $0E,$0E,$01,$FF                                            ; Ai!
fr2:    .byte $28, $18,$18,$26,$FF                                            ; Ugh!
fr3:    .byte $90, $16,$16,$16,$01,$01,$FF                                    ; Uuui
fr4:    .byte $38, $01,$00,$37,$11,$2C,$0A,$16,$16,$FF                        ; E morreu...
fr5:    .byte $60, $29,$16,$01,$25,$0E,$0E,$25,$16,$FF                        ; Cuidado!
fr6:    .byte $30, $34,$01,$39,$00,$25,$01,$00,$31,$11,$11,$26,$16,$FF        ; Fim de jogo
fr7:    .byte $60, $25,$01,$2F,$0E,$0E,$34,$01,$11,$FF                        ; Desafio
fr8:    .byte $70, $24,$11,$11,$38,$16,$30,$FF                                ; Bonus!
fr9:    .byte $68, $28,$0E,$00,$29,$0A,$0A,$38,$28,$01,$FF                    ; Ta quente!
fr10:   .byte $58, $0E,$0E,$0E,$01,$01,$01,$FF                                ; Aiiii

; bosses (11 + numero)
b0:     .byte $40, $16,$00,$37,$16,$38,$25,$16,$00,$29,$0E,$24,$01,$00,$08,$39,$00,$30,$08,$30,$0A,$38,$28,$0E,$01,$29,$23,$0E,$28,$1E,$16,$00,$29,$0E,$0E,$FF   ; O mundo cabe em 64K
b1:     .byte $68, $08,$16,$00,$30,$11,$16,$00,$37,$0E,$01,$30,$00,$01,$29,$11,$38,$11,$11,$37,$01,$29,$16,$FF   ; Eu sou mais economico
b2:     .byte $38, $30,$08,$01,$30,$0A,$38,$28,$16,$2F,$01,$29,$23,$0E,$1E,$0A,$38,$28,$0E,$00,$29,$0E,$0E,$00,$25,$0E,$01,$30,$12,$12,$24,$1E,$0E,$FF   ; Seiscentos e quarenta K da e sobra
b3:     .byte $58, $08,$16,$00,$30,$11,$00,$16,$39,$00,$37,$0C,$29,$00,$16,$39,$00,$0E,$37,$01,$01,$26,$0E,$00,$01,$00,$16,$39,$00,$0E,$28,$0E,$1E,$01,$FF   ; Eu sou um Mac, um Amiga e um Atari
b4:     .byte $50, $29,$0E,$25,$08,$08,$00,$37,$08,$16,$30,$00,$2C,$08,$31,$01,$30,$28,$1E,$0E,$25,$11,$11,$1E,$01,$30,$FF   ; Cade meus registradores?
b5:     .byte $88, $30,$08,$30,$0A,$38,$28,$0E,$01,$29,$23,$0E,$28,$1E,$16,$00,$24,$07,$28,$30,$00,$24,$08,$24,$08,$08,$FF   ; Sessenta e quatro bits, bebe
b6:     .byte $30, $27,$0A,$38,$28,$01,$18,$37,$00,$00,$07,$38,$30,$0E,$05,$25,$00,$00,$29,$0C,$38,$0E,$28,$00,$25,$07,$33,$0E,$05,$05,$25,$FF   ; Pentium inside, cannot divide
b7:     .byte $60, $08,$16,$00,$31,$0E,$0E,$00,$34,$16,$01,$00,$27,$1E,$16,$00,$01,$30,$27,$0E,$0E,$30,$16,$FF   ; Eu ja fui pro espaco
b8:     .byte $20, $2C,$08,$30,$27,$08,$01,$28,$0E,$00,$16,$00,$33,$11,$33,$12,$12,$FF   ; Respeita o vovo
b9:     .byte $18, $0E,$0E,$30,$28,$0E,$00,$20,$0E,$00,$33,$01,$01,$30,$28,$0E,$00,$24,$08,$01,$24,$01,$FF   ; Hasta la vista, baby
b10:    .byte $70, $30,$10,$10,$00,$01,$30,$29,$1E,$08,$33,$16,$00,$00,$38,$16,$39,$29,$0E,$00,$20,$08,$04,$16,$FF   ; So escrevo, nunca leio
b11:    .byte $48, $38,$0A,$30,$28,$0E,$00,$29,$0E,$0E,$2F,$0E,$00,$37,$0E,$39,$25,$16,$00,$08,$08,$16,$FF   ; Nesta casa mando eu

; ---- ingles ----
e1:     .byte $78, $0F,$0F,$16,$32,$FF                                      ; Ouch!
e2:     .byte $28, $18,$18,$26,$FF
e3:     .byte $80, $11,$11,$38,$11,$16,$FF                                  ; Oh no
e4:     .byte $38, $0C,$38,$25,$00,$07,$28,$30,$00,$25,$0A,$0A,$25,$FF      ; And it is dead
e5:     .byte $60, $23,$0E,$28,$32,$00,$0F,$16,$28,$FF                      ; Watch out!
e6:     .byte $30, $26,$08,$01,$37,$00,$11,$16,$33,$1C,$FF                  ; Game over
e7:     .byte $60, $32,$0C,$20,$0A,$38,$31,$FF                              ; Challenge
e9:     .byte $68, $28,$16,$16,$00,$2C,$0E,$28,$FF                          ; Too hot!
c0:     .byte $40, $36,$0A,$00,$23,$1C,$20,$25,$00,$34,$07,$28,$30,$00,$07,$38,$00,$30,$07,$29,$30,$28,$01,$00,$34,$11,$1D,$00,$29,$08,$FF   ; The world fits in 64K
c1:     .byte $68, $05,$00,$0E,$37,$00,$37,$11,$1D,$00,$01,$29,$0E,$38,$0E,$37,$07,$29,$0C,$20,$FF   ; I am more economical
c2:     .byte $38, $30,$07,$29,$30,$00,$34,$11,$1D,$28,$01,$00,$29,$08,$00,$0E,$28,$00,$28,$16,$00,$24,$01,$00,$01,$38,$0E,$34,$FF   ; 640K ought to be enough
c3:     .byte $58, $05,$00,$0E,$37,$00,$18,$00,$37,$0C,$29,$00,$0C,$38,$00,$0E,$37,$01,$26,$0E,$00,$0C,$38,$25,$00,$0C,$38,$00,$0E,$28,$0E,$1D,$01,$FF   ; I am a Mac, an Amiga and an Atari
c4:     .byte $50, $23,$0A,$1D,$00,$0E,$1D,$00,$37,$05,$00,$1D,$0A,$31,$07,$30,$28,$1C,$2F,$FF   ; Where are my registers?
c5:     .byte $88, $30,$07,$29,$30,$28,$01,$00,$34,$11,$1D,$00,$24,$07,$28,$30,$00,$24,$08,$24,$01,$FF   ; Sixty four bits, baby
c7:     .byte $60, $05,$00,$2C,$0C,$33,$00,$24,$07,$38,$00,$28,$16,$00,$30,$27,$08,$30,$FF   ; I have been to space
c8:     .byte $20, $1D,$01,$30,$27,$0A,$29,$28,$00,$3E,$11,$1D,$00,$26,$1D,$0C,$38,$27,$0E,$FF   ; Respect your grandpa
c10:    .byte $70, $05,$00,$11,$38,$20,$01,$00,$1D,$05,$28,$00,$38,$0A,$33,$1C,$00,$1D,$01,$25,$FF   ; I only write, never read
c11:    .byte $48, $07,$38,$00,$36,$07,$30,$00,$2C,$0F,$16,$30,$00,$05,$00,$1D,$16,$20,$FF   ; In this house, I rule


tb_mus: .word m_tit,m_boss,m_des
; duracao (quadros), melodia, baixo ... 0 = fim.  Nota: 1=do2; +12 por oitava
do4=25
re4=27
mi4=29
fa4=30
sol4=32
la4=34
si4=36
do5=37
re5=39
mi5=41
sol5=44
dob=13
sol=8
fab=6
lab=10
m_tit:  .byte 9,sol4,dob, 9,do5,0, 9,mi5,sol, 18,sol5,dob, 9,mi5,0, 18,sol5,sol
        .byte 9,0,0, 9,la4,fab, 9,do5,0, 9,mi5,dob, 18,re5,sol, 9,si4,0, 18,re5,sol
        .byte 9,0,0, 9,sol4,dob, 9,do5,0, 9,mi5,sol, 18,sol5,dob, 9,mi5,0, 9,re5,fab, 9,mi5,0
        .byte 9,re5,sol, 9,si4,0, 27,do5,dob, 0
m_boss: .byte 12,13,1, 12,14,0, 12,13,1, 12,14,0, 12,13,1, 12,14,0, 36,19,7, 0
m_des:  .byte 6,do4,dob, 6,mi4,0, 6,sol4,0, 6,do5,sol, 6,sol4,0, 24,do5,dob, 0

; ---- variaveis ----
d0:     .byte 0
slot:   .byte 0             ; byte alto do slot da placa; 0 = sem placa
d1:     .byte 0
sorte:  .byte 0
rep_id: .byte 0
rep_t:  .word 0
sombra: .res 14,$AA
ea_n:   .byte 0
ea_p:   .word 0
ea_d:   .word 0
eb_n:   .byte 0
eb_p:   .byte 0
mus_on: .byte 0
mus_id: .byte 0
mus_t:  .byte 0
np:     .word 0
nv:     .byte 0
bx_p:   .word 0
bx_v:   .byte 0
bz:     .byte 0
f_on:   .byte 0
f_t:    .byte 0

lingua: .byte 0             ; $80 = ingles
        .include "en.inc"
aj_en:  .byte 2,9,"E L E T R O M A N I A",0
        .byte 3,16,"- HELP -",0
        .byte 5,3,"You are the soldering iron. Shoot",0
        .byte 6,1,"the components before they get to you.",0
.if PLUS
        .byte 8,3,"<- -> or A / D     move (S stops)",0
.else
        .byte 8,6,"Arrows or A / D   move     ",0
.endif
        .byte 9,6,"Joystick          move     ",0
.if PLUS
        .byte 10,6,"Space or buttons  shoot    ",0
.else
        .byte 10,6,"Space or apples   shoot    ",0
.endif
        .byte 11,6,"H  help           ESC  quit",0
        .byte 12,6,"Dodge the sparks and parts!",0
        .byte 13,1,"Each shot drains battery; hits refill.",0
        .byte 14,4,"Too much shooting overheats you.",0
        .byte 15,3,"Hit what flies on top: BONUS!",0
        .byte 16,2,"Every 3 waves, SURVIVE: just dodge.",0
        .byte 18,2,"After 17 waves comes a BOSS (a CPU).",0
        .byte 19,2,"Its instructions eat your shots",0
        .byte 20,3,"and drain your battery on touch.",0
        .byte 21,9,"Press a key to go back",0
        .byte $FF
fim_jogo_ok:                ; tudo que o jogo usa termina aqui (tem de ficar abaixo de $B000)
        .assert * <= $B000, lderror, "parte do jogo passou de $B000"

        .include "menu.inc"
