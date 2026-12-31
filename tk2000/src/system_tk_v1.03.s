; ELETRO.SYSTEM do TK2000 (TKProDOS)
; ELETRO.SYSTEM: abre o jogo direto do ProDOS (Bitsy Bye, lancador ou -ELETRO.SYSTEM)
; carregado em $2000; muda-se para $B800 porque a capa vai justamente para $2000
MLI  = $BF00
ORIG = $B800
        .org $2000
        cld
        ldx #0
:       lda corpo,x
        sta ORIG,x
        lda corpo+256,x
        sta ORIG+256,x
        inx
        bne :-
        jmp ORIG
corpo:
        .org ORIG
        sta $C05A           ; ROM em $C100-$FFFF
        bit $C050           ; cor
        bit $C054           ; pagina 1 (o TKProDOS deixa a pagina 2 na tela)
        ldy #0              ; limpa a pagina 1
        lda #$20
        sta lp+2
        ldx #$20
        tya
lp:     sta $2000,y
        iny
        bne lp
        inc lp+2
        dex
        bne lp
        ; prefixo = pasta deste programa (caminho em $280)
        ldy $280
        beq lib
:       lda $280,y
        and #$7F
        cmp #'/'
        beq barra
        dey
        bne :-
        beq lib             ; nome sem pasta: fica o prefixo atual
barra:  cpy #2
        bcc lib
        sty $280
        jsr MLI
        .byte $C6           ; SET_PREFIX
        .word q_pfx
lib:    lda #0              ; libera as paginas $08-$B7 no mapa do ProDOS
        ldx #22
:       sta $BF58,x
        dex
        bne :-
        lda #$20            ; no maximo $2000 bytes
        sta rd+5
        ldx #<f_tit
        ldy #>f_tit
        lda #$20
        jsr carrega
        lda #$17            ; no maximo $1700 bytes
        sta rd+5
        ldx #<f_dad
        ldy #>f_dad
        lda #$09
        jsr carrega
        lda #$56            ; no maximo $5600 bytes
        sta rd+5
        ldx #<f_jog
        ldy #>f_jog
        lda #$40
        jsr carrega
        jmp $4000

; X,Y = nome; A = pagina de destino
carrega:
        sta rd+3
        stx op+1
        sty op+2
        jsr MLI
        .byte $C8           ; OPEN
        .word op
        bcs erro
        lda op+5
        sta rd+1
        jsr MLI
        .byte $CA           ; READ
        .word rd
        bcs erro
        jsr MLI
        .byte $CC           ; CLOSE
        .word cl
        bcs erro
        rts
erro:   bit $C054
        jsr $FC58           ; HOME da ROM do TK2000
        ldy #0
:       lda m_err,y
        beq :+
        ora #$80
        jsr $FDED
        iny
        bne :-
:       jsr $FD0C           ; espera tecla
        jsr MLI
        .byte $65           ; QUIT
        .word q_quit
        jmp ($FFFC)

q_pfx:  .byte 1
        .word $280
q_quit: .byte 4,0,0,0,0,0,0
op:     .byte 3
        .word 0, $B300
        .byte 0
rd:     .byte 4,0
        .word 0, $0000, 0
cl:     .byte 1,0
f_tit:  .byte 6,"TITULO"
f_dad:  .byte 5,"DADOS"
f_jog:  .byte 6,"ELETRO"
m_err:  .byte "ERRO AO CARREGAR. COPIE TODOS OS",13,"ARQUIVOS DA ELETROMANIA NA MESMA PASTA.",0
