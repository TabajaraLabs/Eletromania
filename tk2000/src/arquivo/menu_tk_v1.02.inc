; ---- menu (tela de texto) depois da capa; textos e graficos em ingles ----
MT = $FA
lingua: .byte 0             ; $80 = ingles
s_menu: jsr V_kclr
m_des_: jsr m_tela
        jsr m_mostra
m_esp:  jsr V_vbl
        jsr V_kread
        bpl m_esp
        jsr V_kclr
        cmp #$B1            ; 1 = idioma
        bne m_n1
        lda lingua
        eor #$80
        sta lingua
        jmp m_des_
m_n1:   cmp #$B2            ; 2 = velocidade (1 a 5)
        bne m_n2b
        ldx vel
        inx
        cpx #5
        bcc :+
        ldx #0
:       stx vel
        lda t_vel,x
        sta V_atraso
        jmp m_des_
m_n2b:  cmp #$9B            ; ESC = sair
        bne m_n3
        bit $C050
        sec
        rts
vel:    .byte 2
t_vel:  .byte 7,5,3,2,1
m_n3:   cmp #$8D
        beq m_jogar
        cmp #$A0
        bne m_esp
m_solta:
m_jogar:
        bit lingua
        bpl m_fim
        ; troca textos do painel e da ajuda pelo ingles
        ldx #en_bat_n-1
:       lda en_bat,x
        sta V_txt_bat,x
        dex
        bpl :-
        ldx #en_cal_n-1
:       lda en_cal,x
        sta V_txt_cal,x
        dex
        bpl :-
        ldx #en_des_n-1
:       lda en_des,x
        sta V_txt_des,x
        dex
        bpl :-
        ldx #en_fim_n-1
:       lda en_fim,x
        sta V_txt_fim,x
        dex
        bpl :-
        lda #<aj_en
        sta V_aj_ini+1
        lda #>aj_en
        sta V_aj_ini+5
m_fim:  jsr m_apaga
        bit $C050
        clc
        rts

m_tela: ldx #23             ; limpa
m_l:    txa
        jsr m_linha
        lda #$A0
        ldy #39
:       sta (MT),y
        dey
        bpl :-
        dex
        bpl m_l
        lda lingua
        asl
        rol
        tax                 ; 0 = portugues, 1 = ingles
        lda m_tl,x
        sta m_ler2+1
        lda m_th,x
        sta m_ler2+2
        jsr m_bloco
        lda vel
        clc
        adc #'1'
        sta m_vd
        sta m_vde
        ldx #0
        bit lingua
        bpl :+
        inx
:       lda m_vl,x
        sta m_ler2+1
        lda m_vh,x
        sta m_ler2+2
m_bloco:
        jsr m_pega          ; linha; $FF = fim
        cmp #$FF
        beq m_r
        jsr m_linha
        jsr m_pega          ; coluna
        clc
        adc MT
        sta MT
        bcc :+
        inc MT+1
:       ldy #0
:       jsr m_pega
        cmp #0
        beq m_bloco
        ora #$80
        sta (MT),y
        iny
        bne :-
m_r:    rts
m_pega:
m_ler2: lda $FFFF
        inc m_ler2+1
        bne :+
        inc m_ler2+2
:       rts
m_linha:                    ; MT = inicio da linha A do texto
        pha
        and #7
        lsr
        ora #4
        sta MT+1
        lda #0
        ror
        sta MT
        pla
        lsr
        lsr
        lsr
        tay
        lda m_40,y
        ora MT
        sta MT
        rts
m_40:   .byte 0,40,80
m_tl:   .byte <mt_pt,<mt_en
m_th:   .byte >mt_pt,>mt_en

mt_pt:  .byte 3,9,"E L E T R O M A N I A",0
        .byte 5,11,"TK2000  v0.9 beta",0
        .byte 9,5,"1 - Idioma:     PORTUGUES",0
        .byte 14,8,"ESPACO ou RETURN: JOGAR",0
        .byte 17,3,"SETAS ou A/D movem  ESPACO atira",0
        .byte 19,9,"H ajuda   CTRL+Q sair",0
        .byte 21,7,"Conte o que achou do jogo:",0
        .byte 22,6,"alexandre.tabajara@gmail.com",0
        .byte $FF
mt_en:  .byte 3,9,"E L E T R O M A N I A",0
        .byte 5,11,"TK2000  v0.9 beta",0
        .byte 9,5,"1 - Language:   ENGLISH",0
        .byte 14,9,"SPACE or RETURN: PLAY",0
        .byte 17,3,"ARROWS or A/D move  SPACE shoots",0
        .byte 19,9,"H help   CTRL+Q quit",0
        .byte 21,5,"Tell me what you think of it:",0
        .byte 22,6,"alexandre.tabajara@gmail.com",0
        .byte $FF
m_vl:   .byte <mv_pt,<mv_en
m_vh:   .byte >mv_pt,>mv_en
mv_pt:  .byte 11,5,"2 - Velocidade: "
m_vd:   .byte "3  (1 a 5)",0,$FF
mv_en:  .byte 11,5,"2 - Speed:      "
m_vde:  .byte "3  (1 to 5)",0,$FF

        .include "en.inc"
aj_en:  .byte 2,9,"E L E T R O M A N I A",0
        .byte 3,16,"- HELP -",0
        .byte 5,3,"You are the soldering iron. Shoot",0
        .byte 6,1,"the components before they get to you.",0
        .byte 8,6,"Arrows or A / D   move     ",0
        .byte 9,6,"Hold SPACE: keeps shooting ",0
        .byte 10,6,"Space             shoot    ",0
        .byte 11,6,"H  help      CTRL+Q  quit  ",0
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
