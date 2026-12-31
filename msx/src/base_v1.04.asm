; ================= base: VDP, desenho, texto, teclado, som =================
; ---- VDP ----
VDPD    equ $98
VDPC    equ $99

; HL = endereco de escrita na VRAM
setwr:  ld a,l
        di
        out (VDPC),a
        ld a,h
        or $40
        ei
        out (VDPC),a
        ret

; preenche BC bytes em HL com A
filvrm: ld e,a
        call setwr
.l:     ld a,e
        out (VDPD),a
        dec bc
        ld a,b
        or c
        jr nz,.l
        ret

; copia BC bytes de HL (ROM/RAM) para DE (VRAM)
ldirvm: ex de,hl
        call setwr
        ex de,hl
.l:     ld a,(hl)
        out (VDPD),a
        inc hl
        dec bc
        ld a,b
        or c
        jr nz,.l
        ret

; B=coluna (0..31) C=y -> HL = endereco no gerador de padroes
vaddr:  ld a,c
        rrca
        rrca
        rrca
        and $1F
        ld h,a
        ld a,c
        and 7
        ld l,a
        ld a,b
        add a,a
        add a,a
        add a,a
        or l
        ld l,a
        ret

; escreve B linhas de uma coluna: DE = endereco VRAM, HL = origem
colout: ld a,e
        di
        out (VDPC),a
        ld a,d
        or $40
        ei
        out (VDPC),a
        ld a,e
        and 7
        neg
        add a,8
        cp b
        jr c,.p
        ld a,b
.p:     ld c,a
        ld a,b
        sub c
        ex af,af'
        ld b,c
        ld c,VDPD
.o:     outi
        jp nz,.o
        ex af,af'
        or a
        ret z
        ld b,a
        ld a,e
        and $F8
        ld e,a
        inc d
        jr colout
; o mesmo, gravando zeros
colzer: ld a,e
        di
        out (VDPC),a
        ld a,d
        or $40
        ei
        out (VDPC),a
        ld a,e
        and 7
        neg
        add a,8
        cp b
        jr c,.p
        ld a,b
.p:     ld c,a
        ld a,b
        sub c
        ld b,c
        ld c,a
        xor a
.o:     nop
        out (VDPD),a
        djnz .o
        ld a,c
        or a
        ret z
        ld b,a
        ld a,e
        and $F8
        ld e,a
        inc d
        jr colzer

; ---- desenha/apaga um objeto no campo (linhas 0..161) ----
; bcol,by,bw,bh; bsrc = dados em colunas; bct = cores (bh bytes)
; bmode: bit0 = padrao (0 apaga), bit1 = grava cor
blit:   ld a,(by)
        cp 162
        ret nc
        ld c,a
        ld a,(bh)
        ld e,a
        add a,c
        cp 163
        jr c,.ok
        ld a,162
        sub c
        jr .o2
.ok:    ld a,e
.o2:    ld (brows),a
        sub e
        neg
        ld (bskip),a
        ld a,(bcol)
        ld (bcur),a
        ld a,(bw)
        ld (bcnt),a
        ld hl,(bsrc)
.col:   ld a,(bcur)
        cp 32
        ret nc
        push hl
        ld b,a
        ld a,(by)
        ld c,a
        call vaddr
        ex de,hl
        pop hl
        ld a,(brows)
        ld b,a
        ld a,(bmode)
        rrca
        jr nc,.z
        push de
        call colout
        pop de
        ld a,(bskip)
        add a,l
        ld l,a
        jr nc,.c
        inc h
        jr .c
.z:     push de
        call colzer
        pop de
.c:     ld a,(bmode)
        bit 1,a
        jr z,.n
        push hl
        set 5,d
        ld a,(brows)
        ld b,a
        ld hl,(bct)
        call colout
        pop hl
.n:     ld a,(bcur)
        inc a
        ld (bcur),a
        ld a,(bcnt)
        dec a
        ld (bcnt),a
        jr nz,.col
        ret

; prepara bcol/bsrc a partir de A = x em pontos, HL = base dos 8 deslocamentos (shsize = tamanho de um)
setx:   ld c,a
        rrca
        rrca
        rrca
        and $1F
        ld (bcol),a
        ld a,c
        and 7
        jr z,.f
        ld b,a
        ld de,(shsize)
.a:     add hl,de
        djnz .a
.f:     ld (bsrc),hl
        ret

; ---- gera os 8 deslocamentos ----
; HL = arte em linhas (gwu bytes x gh), DE = destino (em colunas, gwu+1 x gh), C = margem em pontos
gera:   ld (g_src),hl
        ld (g_dst),de
        ld a,c
        ld (g_marg),a
        ld a,(gwu)
        inc a
        ld (gw),a
        ld b,a
        ld a,(gh)
        ld e,a
        ld d,0
        ld hl,0
.m:     add hl,de
        djnz .m
        ld (shsize),hl
        xor a
        ld (g_row),a
.row:   ld hl,g_tmp
        ld b,14
.z:     ld (hl),0
        inc hl
        djnz .z
        ld hl,(g_src)
        ld de,g_tmp
        ld a,(gwu)
        ld c,a
        ld b,0
        ldir
        ld (g_src),hl
        ld a,(g_marg)
        or a
        jr z,.s0
.mg:    push af
        call rot1
        pop af
        dec a
        jr nz,.mg
.s0:    ld hl,(g_dst)
        ld a,(g_row)
        ld e,a
        ld d,0
        add hl,de               ; destino desta linha no deslocamento 0
        ld a,8
        ld (g_s),a
.sh:    push hl
        ld de,g_tmp
        ld a,(gw)
        ld b,a
.cp:    ld a,(de)
        ld (hl),a
        inc de
        ld a,(gh)
        add a,l
        ld l,a
        jr nc,.nc
        inc h
.nc:    djnz .cp
        call rot1
        pop hl
        ld de,(shsize)
        add hl,de
        ld a,(g_s)
        dec a
        ld (g_s),a
        jr nz,.sh
        ld a,(g_row)
        inc a
        ld (g_row),a
        ld b,a
        ld a,(gh)
        cp b
        jr nz,.row
        ret
rot1:   push hl
        ld hl,g_tmp
        ld a,(gw)
        ld b,a
        or a
.r:     rr (hl)
        inc hl
        djnz .r
        pop hl
        ret

; ---- texto (fonte da BIOS, engrossada) ----
; A=caractere -> HL = 8 bytes da fonte
glifo:  ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,($0004)
        add hl,de
        ret
; A=char, B=coluna, C=linha de texto (0..23); cor em tcor
putc:   push bc
        push de
        push hl
        call glifo
        ex de,hl
        ld a,c
        add a,a
        add a,a
        add a,a
        ld c,a
        call vaddr
        push hl
        call setwr
        ld b,8
.l:     ld a,(de)
        ld c,a
        srl a
        or c
        out (VDPD),a
        inc de
        djnz .l
        pop hl
        set 5,h
        call setwr
        ld a,(tcor)
        ld b,8
.c:     out (VDPD),a
        nop
        djnz .c
        pop hl
        pop de
        pop bc
        ret
; HL = texto terminado em 0, B=col, C=lin
print:  ld a,(hl)
        inc hl
        or a
        ret z
        call putc
        inc b
        jr print
; centralizado na linha C
printc: push hl
        ld b,0
.n:     ld a,(hl)
        or a
        jr z,.f
        inc hl
        inc b
        jr .n
.f:     ld a,32
        sub b
        srl a
        ld b,a
        pop hl
        jr print
; bloco: db linha, texto,0 ... db 255
printb: ld a,(hl)
        cp 255
        ret z
        ld c,a
        inc hl
        call printc
        jr printb
; limpa a linha de texto C
limlin: push hl
        push bc
        ld b,0
        ld a,c
        add a,a
        add a,a
        add a,a
        ld c,a
        call vaddr
        ld bc,256
        xor a
        call filvrm
        pop bc
        pop hl
        ret
cls:    ld hl,0
        ld bc,$1800
        xor a
        call filvrm
        ld hl,$2000
        ld bc,$1800
        ld a,$F1
        jp filvrm

; ---- sprites (sombra em RAM, enviada no retraco) ----
; A = numero; B=x C=y D=padrao E=cor
sprset: add a,a
        add a,a
        ld l,a
        ld h,high oam
        ld a,c
        dec a
        ld (hl),a
        inc l
        ld (hl),b
        inc l
        ld (hl),d
        inc l
        ld (hl),e
        ret
; A = numero, B = quantos: esconde
sprof:  add a,a
        add a,a
        ld l,a
        ld h,high oam
.l:     ld (hl),209
        inc l
        inc l
        inc l
        inc l
        djnz .l
        ret
sprfim: xor a
        ld b,32
        jr sprof

; espera o retraco e manda os sprites
vbl:    push hl
        push de
        push bc
        ld hl,frame
        ld a,(hl)
.w:     ei
        halt
        cp (hl)
        jr z,.w
        ld hl,$1B00
        call setwr
        ld hl,oam
        ld bc,$8000+VDPD
.s:     outi
        jp nz,.s
        call msg_tick
        pop bc
        pop de
        pop hl
        ret
; espera A quadros
espera_q:
        ld b,a
.l:     call vbl
        djnz .l
        ret

; ---- teclado e joystick ----
; A = linha da matriz -> A = bits (0 = apertada)
linha:  ld c,a
        di
        in a,($AA)
        and $F0
        or c
        out ($AA),a
        in a,($A9)
        ei
        ret
; C = 0 porta 1, $40 porta 2 -> A = bits (0 = acionado)
joyin:  di
        ld a,15
        out ($A0),a
        ld a,$8F
        or c
        out ($A1),a
        ld a,14
        out ($A0),a
        in a,($A2)
        ei
        ret
; le tudo em inp: b0 esq, b1 dir, b2 tiro, b3 H, b4 ESC
entrada:
        ld e,0
        ld a,8
        call linha
        bit 4,a
        jr nz,.a
        set 0,e
.a:     bit 7,a
        jr nz,.b
        set 1,e
.b:     bit 0,a
        jr nz,.c
        set 2,e
.c:     ld a,2
        call linha
        bit 6,a                 ; A
        jr nz,.d
        set 0,e
.d:     ld a,3
        call linha
        bit 1,a                 ; D
        jr nz,.e
        set 1,e
.e:     bit 5,a                 ; H
        jr nz,.f
        set 3,e
.f:     ld a,7
        call linha
        bit 2,a
        jr nz,.g
        set 4,e
.g:     ld c,0
        call .joy
        ld c,$40
        call .joy
        ld a,e
        ld (inp),a
        ret
.joy:   call joyin
        bit 2,a
        jr nz,.j1
        set 0,e
.j1:    bit 3,a
        jr nz,.j2
        set 1,e
.j2:    and $30
        cp $30
        ret z
        set 2,e
        ret
; Z = nada apertado (teclado todo e botoes)
alguma: ld b,9
        ld d,$FF
.l:     ld a,b
        dec a
        push bc
        call linha
        pop bc
        and d
        ld d,a
        djnz .l
        ld c,0
        call joyin
        or $CF
        and d
        ld d,a
        ld c,$40
        call joyin
        or $CF
        and d
        inc a
        ret
solta:  call vbl
        call alguma
        jr nz,solta
        ret
tecla:  call vbl
        call alguma
        jr z,tecla
        ret

; ---- som (PSG) ----
; A = registrador, E = valor  (chamar com interrupcao desligada)
; com o som desligado os volumes (8 a 10) saem sempre zero: ligar e zerar a cada
; quadro fazia o alto-falante estalar
psg:    out ($A0),a
        cp 8
        jr c,.vai
        ld a,(mudo)
        or a
        jr z,.vai
        ld e,0
.vai:   ld a,e
        out ($A1),a
        ret
; periodo do "alto-falante" do Apple (A) -> HL = periodo do AY (x2,625)
perio:  ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        srl e
        add hl,de
        srl e
        srl e
        add hl,de
        ret
; efeito: A = periodo, B = quadros, C = variacao por quadro (igual ao Apple)
som:    push hl
        push de
        push af
        di
        ld (d0),a
        ld a,c
        cp $80                  ; bzzz de curto
        jr z,.zumbe
        cp 5
        jr z,.ruido
        cp 20
        jr c,.tom
        cp 128
        jr c,.ruido
.tom:   xor a
        ld (bz),a
        ld a,(d0)
        call perio
        ld (ea_p),hl
        ld a,c
        sra a
        add a,c
        add a,c
        ld l,a
        add a,a
        sbc a,a
        ld h,a
        ld (ea_d),hl
        ld a,b
        ld (ea_n),a
        jr .fim
.zumbe: ld a,b
        ld (ea_n),a
        ld (eb_n),a
        ld a,14
        ld (eb_p),a
        ld (bz),a
        ld hl,980
        ld (ea_p),hl
        ld hl,0
        ld (ea_d),hl
        jr .fim
.ruido: ld a,b
        ld (eb_n),a
        ld a,(d0)
        rrca
        rrca
        and 31
        or 6
        ld (eb_p),a
.fim:   ei
        pop af
        pop de
        pop hl
        ret
; A = musica (0 capa, 1 boss, 2 desafio)
musica: di
        ld (mus_id),a
        add a,a
        ld e,a
        ld d,0
        ld hl,tb_mus
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (mus_p),hl
        ld a,1
        ld (mus_on),a
        ld (mus_t),a
        ei
        ret
cala:   di
        xor a
        ld (mus_on),a
        ld (ea_n),a
        ld (eb_n),a
        ld e,a
        ld a,8
        call psg
        ld a,9
        call psg
        ld a,10
        call psg
        ei
        ret
; C = indice de nota -> HL = periodo (0 = pausa)
nota:   ld hl,0
        ld a,c
        or a
        ret z
        dec a
        ld b,0
.o:     cp 12
        jr c,.s
        sub 12
        inc b
        jr .o
.s:     add a,a
        ld e,a
        ld d,0
        ld hl,notas
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        inc b
.d:     dec b
        ret z
        srl h
        rr l
        jr .d
; um quadro de som (na interrupcao)
som_quadro:
        ld a,(mus_on)
        or a
        jr z,.efx
        ld hl,mus_t
        dec (hl)
        jr nz,.efx
        ld hl,(mus_p)
        ld a,(hl)
        inc hl
        or a
        jr nz,.toca
        ld (mus_on),a
        ld e,a
        ld a,10
        call psg
        ld a,(mus_id)           ; a da capa recomeca
        or a
        jr nz,.efx
        call musica
        di
        jr .efx
.toca:  ld (mus_t),a
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld (mus_p),hl
        push bc
        call nota
        ld e,l
        ld a,4
        call psg
        ld e,h
        ld a,5
        call psg
        ld a,h
        or l
        jr z,.v0
        ld a,11
.v0:    ld e,a
        ld a,10
        call psg
        pop bc
        ld c,b
        call nota
        ld (bx_p),hl
        ld a,h
        or l
        jr z,.v1
        ld a,9
.v1:    ld (bx_v),a
.efx:   ld a,(ea_n)
        or a
        jr z,.baixo
        dec a
        ld (ea_n),a
        ld hl,(ea_p)
        ld a,(bz)
        or a
        jr z,.n1
        ld a,l
        xor $A0
        ld l,a
.n1:    ld e,l
        xor a
        call psg
        ld a,h
        and $0F
        ld e,a
        ld a,1
        call psg
        ld de,(ea_d)
        add hl,de
        ld (ea_p),hl
        ld a,(ea_n)
        or a
        jr z,.va
        ld e,a
        ld a,(bz)
        or a
        ld a,15
        jr nz,.va
        ld a,e
        add a,7
        cp 15
        jr c,.va
        ld a,14
.va:    ld e,a
        ld a,8
        call psg
        jr .b
.baixo: ld a,(mus_on)
        or a
        jr z,.a0
        ld hl,(bx_p)
        ld e,l
        xor a
        call psg
        ld e,h
        ld a,1
        call psg
        ld a,(bx_v)
        jr .va
.a0:    ld e,0
        ld a,8
        call psg
.b:     ld a,(eb_n)
        or a
        jr z,.b0
        dec a
        ld (eb_n),a
        ld a,(eb_p)
        ld e,a
        ld a,6
        call psg
        ld a,(eb_n)
        and 1
        jr nz,.n2
        ld a,(eb_p)
        cp 31
        jr nc,.n2
        inc a
        ld (eb_p),a
.n2:    ld a,(eb_n)
        or a
        jr z,.b0
        add a,6
        cp 16
        jr c,.n3
        ld a,15
.n3:    ld e,a
        ld a,9
        call psg
        jr .mix
.b0:    ld e,0
        ld a,9
        call psg
.mix:   ld e,$AA                ; tom em A e C, ruido em B
        ld a,7
        jp psg

; interrupcao (H.TIMI)
isr:    push af
        call som_quadro
        ld a,(mudo)
        or a
        jr z,.s
        ld e,0
        ld a,8
        call psg
        ld a,9
        call psg
        ld a,10
        call psg
.s:
        ld hl,frame
        inc (hl)
        pop af
        ret

notas:  dw 1712,1615,1524,1439,1358,1281,1209,1141,1078,1017,961,907
tb_mus: dw m_tit,m_boss,m_des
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
; duracao, melodia, baixo ... 0 = fim
m_tit:  db 9,sol4,dob,9,do5,0,9,mi5,sol,18,sol5,dob,9,mi5,0,18,sol5,sol
        db 9,0,0,9,la4,fab,9,do5,0,9,mi5,dob,18,re5,sol,9,si4,0,18,re5,sol
        db 9,0,0,9,sol4,dob,9,do5,0,9,mi5,sol,18,sol5,dob,9,mi5,0,9,re5,fab,9,mi5,0
        db 9,re5,sol,9,si4,0,27,do5,dob,0
m_boss: db 12,13,1,12,14,0,12,13,1,12,14,0,12,13,1,12,14,0,36,19,7,0
m_des:  db 6,do4,dob,6,mi4,0,6,sol4,0,6,do5,sol,6,sol4,0,24,do5,dob,0
