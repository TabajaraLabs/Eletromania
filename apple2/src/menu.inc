; ---- menu (tela de texto) depois da capa: historinha, comandos e moldura rodando ----
; (usado so uma vez: pode ficar acima de $B000, que o fim de jogo sobrescreve depois)
MT = $FA
s_menu: bit $C010
.if .not PLUS
        sta $C00F           ; conjunto alternativo: minusculas em video inverso
.endif
m_des_: jsr m_tela
        jsr borda
        bit $C054
        bit $C051
m_esp:  jsr V_vbl
        dec bor_c
        bne m_bt
        lda #7              ; a moldura anda um passo a cada 7 quadros
        sta bor_c
        inc bor_t
        lda bor_t
        cmp #31
        bcc :+
        lda #0
        sta bor_t
:       jsr borda
m_bt:
.if PLUS
        jsr V_botao
.else
        lda $C061
        ora $C062
.endif
        bpl :+              ; botao do joystick = jogar
        jmp m_jogar
:
        lda $C000
        bpl m_esp
        bit $C010
        cmp #$E1            ; minuscula -> maiuscula
        bcc :+
        and #$DF
:       cmp #$C5            ; E = english
        bne :+
        lda #$80
        sta lingua
        bne m_des_
:       cmp #$D0            ; P = portugues
        bne :+
        lda #0
        sta lingua
        beq m_des_
:
.if PLUS
        cmp #$D6            ; V = velocidade (1 a 5)
        bne :+
        ldx vel
        inx
        cpx #5
        bcc m_v1
        ldx #0
m_v1:   stx vel
        lda t_vel,x
        sta V_atraso
        jmp m_des_
vel:    .byte 3
t_vel:  .byte 7,5,3,2,1
:
.endif
        cmp #$C3            ; C = controle
        bne :+
        lda V_so_tec
        eor #1
        sta V_so_tec
        jmp m_des_
:       cmp #$D3            ; S = slot da Mockingboard (4, 5, 2) e testa o som
        bne m_n2b
        lda slot
        beq m_s4
        jsr s_cala
        lda slot
        cmp #$C4
        beq m_s5
        cmp #$C5
        beq m_s2
m_s4:   lda #$C4
        bne m_sn
m_s5:   lda #$C5
        bne m_sn
m_s2:   lda #$C2
m_sn:   jsr achou
        sta V_mb
        jsr m_tela
        jsr borda
        lda #0
        jsr s_fala
        lda #0
        jsr s_mus
        jmp m_esp
m_n2b:  cmp #$9B            ; ESC = sair
        bne m_n3
        bit $C050
        sta $C00E
        sec
        rts
m_n3:   cmp #$8D
        beq m_jogar
        cmp #$A0
        beq m_jogar
        jmp m_esp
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
m_fim:  bit $C050
        sta $C00E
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
.if PLUS
        lda vel             ; velocidade do jogo
        clc
        adc #'1'
        sta m_vd
        sta m_vde
        lda lingua
        asl
        rol
        tax
        lda m_vl,x
        sta m_ler2+1
        lda m_vh,x
        sta m_ler2+2
        jsr m_bloco
.endif
        lda #'-'            ; slot da placa de som
        ldx slot
        beq :+
        txa
        and #7
        ora #'0'
:       sta m_sl
        sta m_sle
        ldx #0
        lda lingua
        bpl :+
        inx
:       lda m_sm_l,x
        sta m_ler2+1
        lda m_sm_h,x
        sta m_ler2+2
        jsr m_bloco
        ; estado do controle
        lda lingua
        asl
        rol
        asl
        ora V_so_tec
        tax
        lda m_cl,x
        sta m_ler2+1
        lda m_ch,x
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
.if PLUS
        cmp #$60
        bcc m_mai
        and #$DF
m_mai:
.endif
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
; telas: codigos de video inverso = o proprio ASCII para minusculas, ponto, espaco e asterisco
.if PLUS
url:    .byte $17,$17,$17,$2E,$14,$01,$02,$01,$0C,$01,$02,$13,$2E,$03,$0F,$0D,$2E,$02,$12,$20,$20,$2A,$20,$2A,$20,$2A,$20,$2A,$20,$2A,$20
.else
url:    .byte "www.tabalabs.com.br  * * * * * "
.endif
m_tl:   .byte <mt_pt,<mt_en
m_th:   .byte >mt_pt,>mt_en
m_cl:   .byte <mc_pj,<mc_pt,<mc_ej,<mc_et
m_ch:   .byte >mc_pj,>mc_pt,>mc_ej,>mc_et
.if PLUS
m_vl:   .byte <mv_pt,<mv_en
m_vh:   .byte >mv_pt,>mv_en
mv_pt:  .byte 17,8,"(V)elocidade: "
m_vd:   .byte "3  (1 a 5)",0,$FF
mv_en:  .byte 17,9,"(V) Speed: "
m_vde:  .byte "3  (1 to 5)",0,$FF
.endif
mt_pt:
        .byte 1,9,"E L E T R O M A N I A",0
.if PLUS
        .byte 2,9,"v0.9.4 beta - II Plus",0
.else
        .byte 2,14,"v0.9.4 beta",0
.endif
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
        .byte 20,5,"ESPACO, RETURN ou botao: JOGAR",0
        .byte 21,6,"H no jogo: ajuda   ESC: sair",0
        .byte $FF
mt_en:
        .byte 1,9,"E L E T R O M A N I A",0
.if PLUS
        .byte 2,9,"v0.9.4 beta - II Plus",0
.else
        .byte 2,14,"v0.9.4 beta",0
.endif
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
        .byte 20,6,"SPACE, RETURN or button: PLAY",0
        .byte 21,7,"H in game: help    ESC: quit",0
        .byte $FF
m_sm_l: .byte <ms_ps,<ms_es
m_sm_h: .byte >ms_ps,>ms_es
ms_ps:  .byte 22,7,"(S)lot MB: "
m_sl:   .byte "4    (E)nglish",0,$FF
ms_es:  .byte 22,6,"(S)lot MB: "
m_sle:  .byte "4    (P)ortugues",0,$FF
mc_pj:  .byte 18,5,"(C)ontrole: teclado e joystick",0,$FF
mc_pt:  .byte 18,6,"(C)ontrole: somente teclado",0,$FF
mc_ej:  .byte 18,4,"(C)ontrols: keyboard + joystick",0,$FF
mc_et:  .byte 18,7,"(C)ontrols: keyboard only",0,$FF
