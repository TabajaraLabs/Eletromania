; ---- menu (tela de texto) depois da capa; textos e graficos em ingles ----
MT = $FA
lingua: .byte 0             ; $80 = ingles
s_menu: jsr V_kclr
m_des_: jsr m_tela
        jsr borda
        jsr m_mostra
m_esp:  jsr V_vbl
        dec bor_c           ; a moldura anda um passo a cada 15 esperas
        bne m_bt
        lda #15
        sta bor_c
        inc bor_t
        lda bor_t
        cmp #31
        bcc :+
        lda #0
        sta bor_t
:       jsr borda
        jsr txt_fitas
        lda #39             ; dos lados, so as colunas 0 e 39
        sta tl_pas
        ldx #22
:       txa
        jsr txt_linha
        dex
        bne :-
        lda #1
        sta tl_pas
m_bt:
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

; moldura: o endereco roda no sentido horario; cada lado se le normalmente
borda:  ldx #39
bo_h:   txa                 ; cima anda para a direita, baixo para a esquerda
        clc
        adc #31
        sec
        sbc bor_t
        jsr mod31
        tay
        lda url,y
        sta $400,x
        txa
        clc
        adc bor_t
        jsr mod31
        tay
        lda url,y
        sta $7D0,x
        dex
        bpl bo_h
        ldx #22
bo_v:   txa
        jsr m_linha         ; MT = linha X (X preservado)
        txa                 ; esquerda sobe
        clc
        adc bor_t
        jsr mod31
        tay
        lda url,y
        ldy #0
        sta (MT),y
        txa                 ; direita desce
        clc
        adc #31
        sec
        sbc bor_t
        jsr mod31
        tay
        lda url,y
        ldy #39
        sta (MT),y
        dex
        bne bo_v
        rts
mod31:  cmp #31
        bcc :+
        sbc #31
        bcs mod31
:       rts
bor_t:  .byte 0
bor_c:  .byte 7
url:    .byte "www.tabalabs.com.br  * * * * * "
m_tl:   .byte <mt_pt,<mt_en
m_th:   .byte >mt_pt,>mt_en

mt_pt:
        .byte 1,9,"E L E T R O M A N I A",0
        .byte 3,3,"Terca-feira na bancada do Tabajara",0
        .byte 4,3,"Labs. Alguem encosta um fio solto",0
        .byte 5,5,"na gaveta de sucata... ESTALO!",0
        .byte 6,3,"Um resistor de 4k7 abre os olhos.",0
        .byte 7,3,"Logo a gaveta inteira esta de pe,",0
        .byte 8,4,"querendo vinganca! E atras dela",0
        .byte 9,3,"vem os chefoes: os processadores,",0
        .byte 10,3,"ofendidos por terem sido trocados.",0
        .byte 11,7,"So sobrou uma ferramenta:",0
        .byte 12,8,"VOCE, o ferro de soldar.",0
        .byte 13,4,"Boa sorte. E nao queime o dedo!",0
        .byte 15,7,"Conte o que achou do jogo:",0
        .byte 16,6,"alexandre.tabajara@gmail.com",0
        .byte 2,11,"TK2000 v0.9.8 beta",0
        .byte 17,7,"1 - Idioma: PORTUGUES",0
        .byte 20,8,"ESPACO ou RETURN: JOGAR",0
        .byte 21,4,"H no jogo: ajuda  CTRL+Q: sair",0
        .byte $FF
mt_en:
        .byte 1,9,"E L E T R O M A N I A",0
        .byte 3,5,"A Tuesday at the Tabajara Labs",0
        .byte 4,4,"workbench. A loose wire touches",0
        .byte 5,8,"the junk drawer... ZAP!",0
        .byte 6,5,"A 4k7 resistor opens its eyes.",0
        .byte 7,6,"Soon the whole drawer is up,",0
        .byte 8,4,"looking for revenge! Behind them",0
        .byte 9,4,"come the bosses: the processors,",0
        .byte 10,6,"upset about being replaced.",0
        .byte 11,9,"Only one tool is left:",0
        .byte 12,8,"YOU, the soldering iron.",0
        .byte 13,3,"Good luck. Don't burn your finger!",0
        .byte 15,6,"Tell me what you think of it:",0
        .byte 16,6,"alexandre.tabajara@gmail.com",0
        .byte 2,11,"TK2000 v0.9.8 beta",0
        .byte 17,7,"1 - Language: ENGLISH",0
        .byte 20,9,"SPACE or RETURN: PLAY",0
        .byte 21,5,"H in game: help  CTRL+Q: quit",0
        .byte $FF
m_vl:   .byte <mv_pt,<mv_en
m_vh:   .byte >mv_pt,>mv_en
mv_pt:  .byte 18,7,"2 - Velocidade: "
m_vd:   .byte "3  (1 a 5)",0,$FF
mv_en:  .byte 18,7,"2 - Speed: "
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
