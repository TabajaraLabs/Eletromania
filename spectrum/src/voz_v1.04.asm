; ================= voz: SP0256 (Currah uSpeech, Cheetah Sweet Talker, Fuller Orator) =================
; voz_tipo: 0 nenhuma, 1 Currah (fala durante o jogo), 2 Sweet Talker, 3 Orator
; as duas ultimas seguram o Z80 ate cada som acabar: so falam onde o jogo ja esta parado
acha_voz:
        ; Currah: ler a porta $0038 troca a ROM por uma de 2K, que aparece repetida em $0800
        ld bc,$0038
        in a,(c)
        ld hl,$0000
        ld de,$0800
        ld b,0
.a:     ld a,(de)
        cp (hl)
        jr nz,.sem
        inc hl
        inc de
        djnz .a
        ld bc,$0038             ; achou: devolve a ROM
        in a,(c)
        ld a,1
        ld (voz_tipo),a
        ret
.sem:   ld c,$1F
        call .mede
        ld a,2
        jr c,.achou
        ld c,$9F
        call .mede
        ld a,3
        ret nc
.achou: ld (voz_tipo),a
        ret
.mede:  halt                    ; pausa de 10 ms: quem segura o Z80 perde meio quadro
        xor a
        out (c),a
        ld a,(frame)
        ld b,a
        ld hl,300               ; (folga)
.l:     inc hl
        ld a,(frame)
        cp b
        jr z,.l
        ld de,(maq_t)
        or a
        sbc hl,de               ; C = sobrou menos tempo que o normal
        ret

; A = frase (a mesma numeracao do Apple II)
voz:    push hl
        push de
        push bc
        ld c,a
        ld a,(voz_tipo)
        or a
        jr z,.r
        ld a,(modo)
        cp 2                    ; som desligado: calada tambem
        jr z,.r
        ld a,(lingua)
        or a
        ld a,c
        jr z,.pt
        add a,23
.pt:    add a,a
        ld e,a
        ld d,0
        ld hl,tb_voz
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,(voz_tipo)
        dec a
        jr nz,.para
        di
        ld (voz_p),hl
        ld a,1
        ld (voz_ton),a
        ei
.r:     pop bc
        pop de
        pop hl
        ret
.para:  dec a
        ld b,$1F
        jr z,.p1
        ld b,$9F
.p1:    ld a,(voz_rep)          ; repeticao no meio do jogo: nao
        or a
        jr nz,.r
        ld a,c                  ; frases do meio da acao: tambem nao
        cp 9
        jr z,.r
        dec a
        cp 5
        jr c,.r
        ld c,b
        inc hl                  ; pula a entonacao
.f:     ld a,(hl)
        inc hl
        cp 255
        jr z,.f1
        out (c),a
        jr .f
.f1:    xor a                   ; silencio
        out (c),a
        jr .r

; Currah: na interrupcao, entrega o proximo som se o anterior acabou
cur_quadro:
        ld hl,(voz_p)
        ld a,h
        or l
        ret z
        ld bc,$0038
        in a,(c)                ; liga a ROM dele
        ld a,(voz_ton)
        or a
        jr z,.s
        xor a
        ld (voz_ton),a
        ld a,(hl)               ; entonacao: grave ou aguda
        inc hl
        ld ($3000),a
        or a
        jr z,.s
        ld ($3001),a
.s:     ld a,($1000)
        rrca
        jr c,.f                 ; ocupado
        ld a,(hl)
        inc hl
        cp 255
        jr nz,.p
        ld hl,0
        xor a
.p:     ld ($1000),a
.f:     in a,(c)                ; desliga
        ld (voz_p),hl
        ret
