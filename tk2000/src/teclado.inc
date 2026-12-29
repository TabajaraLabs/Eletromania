; Teclado do TK2000: matriz. Linha em $C000, colunas em $C010 (bits 0-5).
; CTRL: $C05F liga a leitura (bit 0), $C05E desliga.
;        0    1   2 3 4 5
;   0    -    B   V C X Z
;   1    SHFT G   F D S A
;   2    " "  T   R E W Q
;   3    <-   5   4 3 2 1
;   4    ->   6   7 8 9 0
;   5    baixo Y  U I O P
;   6    cima  H  J K L :
;   7    RET  N   M , . ?
; KB = ultima tecla nova, em ASCII, com o bit 7 ligado ate kclr.  CTRL+Q = ESC.
KB:     .byte 0
kh_l:   .byte 0             ; seta esquerda ou A apertada agora
kh_r:   .byte 0             ; seta direita ou D
kh_f:   .byte 0             ; espaco
k_cur:  .res 8
k_ant:  .res 8
k_ctrl: .byte 0
k_tab:  .byte 0,'B','V','C','X','Z'
        .byte 0,'G','F','D','S','A'
        .byte ' ','T','R','E','W','Q'
        .byte $08,'5','4','3','2','1'
        .byte $15,'6','7','8','9','0'
        .byte $0A,'Y','U','I','O','P'
        .byte $0B,'H','J','K','L',':'
        .byte $0D,'N','M',',','.','?'
k_bit:  .byte 1,2,4,8,16,32,64,128
k_six:  .byte 0,6,12,18,24,30,36,42

kini:   jsr kscan           ; o que ja esta apertado nao conta como tecla nova
        jmp kclr

; devolve A = KB (N = tecla nova pendente); preserva X e Y
kread:  jsr kscan
        lda KB
        rts

kclr:   php
        pha
        lda KB
        and #$7F
        sta KB
        pla
        plp
        rts

kscan:  txa
        pha
        tya
        pha
        sta $C05F           ; CTRL
        lda #0
        sta $C000
        jsr k_esp
        lda $C010
        and #1
        sta k_ctrl
        sta $C05E
        ldx #7
ks1:    lda k_bit,x
        sta $C000
        jsr k_esp
        lda $C010
        and #$3F
        sta k_cur,x
        dex
        bpl ks1
        lda #0
        sta $C000
        ; teclas seguradas
        ldx #0
        lda k_cur+3         ; <-
        and #1
        sta kh_l
        lda k_cur+1         ; A
        and #32
        ora kh_l
        sta kh_l
        lda k_cur+4         ; ->
        and #1
        sta kh_r
        lda k_cur+1         ; D
        and #8
        ora kh_r
        sta kh_r
        lda k_cur+2         ; espaco
        and #1
        sta kh_f
        ; teclas que acabaram de descer
        ldx #7
ks2:    lda k_ant,x
        eor #$FF
        and k_cur,x
        beq ks4
        ldy #0
ks3:    lsr
        bcs ks5
        iny
        cpy #6
        bcc ks3
        bcs ks4
ks5:    tya
        clc
        adc k_six,x
        tay
        lda k_tab,y
        beq ks4
        ldy k_ctrl
        beq ks6
        cmp #'Q'
        bne ks6
        lda #$1B
ks6:    ora #$80
        sta KB
ks4:    lda k_cur,x
        sta k_ant,x
        dex
        bpl ks2
        pla
        tay
        pla
        tax
        rts
k_esp:  nop                 ; tempo para a matriz assentar
        nop
        nop
        rts
