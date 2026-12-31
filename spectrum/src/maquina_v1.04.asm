; ================= descobre em que maquina esta =================
; liga a interrupcao propria (IM 2): nada da ROM e usado, entao a troca de ROM do TK90X nao importa
liga_int:
        ld hl,$FE00
        ld de,$FE01
        ld bc,256
        ld (hl),$FD
        ldir
        ld a,$C3
        ld ($FDFD),a
        ld hl,isr
        ld ($FDFE),hl
        ld a,$FE
        ld i,a
        im 2
        ei
        ret

; mede quantas voltas cabem entre duas interrupcoes e le a assinatura da ROM
;   60 Hz (TK90X de verdade): 59136 T por quadro;  50 Hz: 69888 (48K) ou 70908 (128K)
maquina:
        ld a,1
        ld (mudo),a
        halt
        halt
        call conta
        ld (maq_t),hl
        ld de,CORTE_60
        or a
        sbc hl,de
        ld a,0
        rla                     ; 1 = 60 Hz
        ld (hz60),a
        ; TK90X/TK95: todas as ROMs conhecidas trazem E1 F1 FE 60 em $1544
        ; (as da Sinclair tem ai o seu aviso de direitos)
        ld hl,$1544
        ld de,assin
        ld b,4
.a:     ld a,(de)
        cp (hl)
        jr nz,.nao
        inc hl
        inc de
        djnz .a
        ld a,1
        jr .f
.nao:   ld hl,(maq_t)
        ld de,CORTE_128
        or a
        sbc hl,de
        ld a,2
        jr nc,.f
        xor a
.f:     ld (maq),a              ; 0 = Spectrum 48K, 1 = TK90X/TK95, 2 = 128K
        xor a
        ld (mudo),a
        ld (frame),a
        ld (lf2),a
        ret
assin:  db $E1,$F1,$FE,$60

; procura o AY: nas portas do 128K/Melodik/interfaces nacionais e nas da Fuller Box
acha_som:
        ld hl,$FFFD             ; porta de registro, dados em $BFFD
        ld (ay_pr),hl
        ld hl,$BFFD
        ld (ay_pd),hl
        call .testa
        jr z,.tem
        ld hl,$003F
        ld (ay_pr),hl
        ld hl,$005F
        ld (ay_pd),hl
        call .testa
        jr nz,.nada
        ld a,1
        ld (fuller),a
.tem:   ld a,1
        ld (tem_ay),a
        ld (modo),a
        ret
.nada:  ld hl,$FFFD             ; pode haver um AY que nao deixa ler: a tecla S liga
        ld (ay_pr),hl
        ld hl,$BFFD
        ld (ay_pd),hl
        xor a
        ld (modo),a             ; alto-falante
        ret
.testa: ld d,2
        ld e,$55
        call .par
        ret nz
        ld d,2
        ld e,$AA
        call .par
        ret nz
        ld d,4
        ld e,$33
.par:   ld bc,(ay_pr)
        out (c),d
        ld bc,(ay_pd)
        out (c),e
        ld bc,(ay_pr)
        in a,(c)
        cp e
        ret

; joystick Kempston: sem ele a porta $1F devolve lixo do video, com bits 5 a 7 ligados
acha_joy:
        ld bc,2500
.l:     in a,($1F)
        and $E0
        jr nz,.nao
        dec bc
        ld a,b
        or c
        jr nz,.l
        ld a,1
        ld (kemp),a
        ret
.nao:   xor a
        ld (kemp),a
        ret
; nome da maquina -> HL
maq_nome:
        ld a,(hz60)
        ld c,a
        ld a,(maq)
        add a,a
        add a,c
        add a,a
        ld e,a
        ld d,0
        ld hl,tb_maq
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ret
tb_maq: dw mq0,mq1,mq2,mq3,mq4,mq5
mq0:    db "Spectrum 48K 50 Hz",0
mq1:    db "Spectrum 48K 60 Hz",0
mq2:    db "TK90X 50 Hz",0
mq3:    db "TK90X 60 Hz",0
mq4:    db "Spectrum 128K 50 Hz",0
mq5:    db "Spectrum 128K 60 Hz",0
