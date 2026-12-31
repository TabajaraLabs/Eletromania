; Modulo extra do TK2000 (arquivo SOM, em $A100): menu e telas de texto desenhadas no HGR.
; Mantem a mesma tabela de entrada do modulo da Mockingboard da versao Apple.
        jmp nada            ; +0 init: A=0 = sem placa de som
        jmp nada
        jmp nada
        jmp nada
        jmp nada
        jmp nada
        .byte "SM"          ; +18
        jmp s_menu          ; +20: C=1 = sair do jogo
        jmp txt_abre        ; +23: guarda a tela e mostra o texto de $400
        jmp txt_fitas       ; +26: redesenha as linhas 0 e 23
        jmp txt_fecha       ; +29: devolve a tela

        .include "jogo.inc"

nada:   lda #0
        rts

FONTE = $F200               ; fonte 8x8 da ROM do TK2000: (codigo & $3F) * 8

; desenha a linha de texto A (0..23) no HGR. A mesma conta de linha do texto em $400
; vale no HGR: basta somar $1C00, e $400 a cada linha de pontos.
txt_linha:
        pha
        txa
        pha
        tya
        pha
        tsx
        lda $103,x          ; A de entrada
        jsr m_linha         ; MT = $400 + desloc.
        lda MT
        sta tl_le+1
        sta tl_gr+1
        lda MT+1
        sta tl_le+2
        clc
        adc #$1C
        sta tl_base
        ldy #39
tl_col: sty tl_c
tl_le:  lda $FFFF,y
        and #$7F
        cmp #$60            ; minusculas viram maiusculas
        bcc :+
        sec
        sbc #$20
:       and #$3F
        sta tl_f+1
        lda #0
        asl tl_f+1
        rol
        asl tl_f+1
        rol
        asl tl_f+1
        rol
        clc
        adc #>FONTE
        sta tl_f+2
        lda tl_base
        sta tl_gr+2
        ldx #0
tl_f:   lda FONTE,x
        ldy tl_c
tl_gr:  sta $FFFF,y
        lda tl_gr+2
        clc
        adc #4
        sta tl_gr+2
        inx
        cpx #8
        bcc tl_f
        lda tl_c
        sec
        sbc tl_pas
        tay
        bcs tl_col
        pla
        tay
        pla
        tax
        pla
        rts
tl_c:    .byte 0
tl_pas:  .byte 1             ; 1 = linha inteira; 39 = so as duas pontas
tl_base: .byte 0

m_mostra:                   ; desenha as 24 linhas (modo monocromatico)
        bit $C051
        ldx #23
:       txa
        jsr txt_linha
        dex
        bpl :-
        rts

txt_fitas:
        lda #0
        jsr txt_linha
        lda #23
        jmp txt_linha

m_apaga:                    ; limpa a pagina 1
        lda #$20
        sta ap+2
        ldx #$20
        lda #0
        tay
ap:     sta $2000,y
        iny
        bne ap
        inc ap+2
        dex
        bne ap
        rts

; a tela do jogo e quase toda preta: guarda em RLE (0,n = n zeros) depois do modulo
txt_abre:
        lda #<copia
        sta g_st+1
        lda #>copia
        sta g_st+2
        lda #0
        sta g_le+1
        sta zc
        lda #$20
        sta g_le+2
g_le:   lda $2000
        beq g_zero
        pha
        jsr g_zeros
        pla
        jsr g_poe
        jmp g_prox
g_zero: inc zc
        lda zc
        cmp #255
        bne g_prox
        jsr g_zeros
g_prox: inc g_le+1
        bne g_le
        inc g_le+2
        lda g_le+2
        cmp #$40
        bne g_le
        jsr g_zeros
        jsr m_apaga
        jmp m_mostra
g_zeros:
        lda zc
        beq :+
        lda #0
        jsr g_poe
        lda zc
        jsr g_poe
        lda #0
        sta zc
:       rts
g_poe:  ldx g_st+2          ; nunca passa de $BDFF ($BE: pernas dos CIs e pinos do chefe)
        cpx #$BE
        bcs :+
g_st:   sta $FFFF
        inc g_st+1
        bne :+
        inc g_st+2
:       rts

txt_fecha:
        jsr m_apaga
        lda #<copia
        sta r_le+1
        lda #>copia
        sta r_le+2
        lda #0
        sta r_st+1
        lda #$20
        sta r_st+2
r_lp:   lda r_st+2
        cmp #$40
        bcs r_fim
        jsr r_byte
        beq r_zeros
r_st:   sta $2000
        lda #1
        bne r_anda
r_zeros:
        jsr r_byte
r_anda: clc                 ; A = quantos bytes avancar
        adc r_st+1
        sta r_st+1
        bcc r_lp
        inc r_st+2
        bne r_lp
r_fim:  bit $C050
        rts
r_byte:
r_le:   lda $FFFF
        php
        inc r_le+1
        bne :+
        inc r_le+2
:       plp
        rts
zc:     .byte 0

        .include "menu_tk.inc"
copia:
