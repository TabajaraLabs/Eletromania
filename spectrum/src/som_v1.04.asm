; ================= interrupcao, som (AY e alto-falante) =================
CORTE_60  equ 1840              ; voltas de conta: ~1680 a 60 Hz, ~1990 no 48K, ~2020 no 128K
CORTE_128 equ 2008
; voltas de 35 T entre duas interrupcoes -> HL
conta:  ld hl,0
        halt
        ld a,(frame)
        ld b,a
.l:     inc hl
        ld a,(frame)
        cp b
        jr z,.l
        ret

isr:    push af
        push hl
        push de
        push bc
        ld hl,frame
        inc (hl)
        ld a,(mudo)             ; medindo a maquina: nada de som
        or a
        jr nz,.fim
        call som_quadro
        ld a,(hz60)             ; a 50 Hz, 1 em cada 5 vale por 2: o jogo anda a 60 por segundo
        or a
        jr nz,.q
        ld hl,cinco
        dec (hl)
        jp p,.q
        ld (hl),4
        ld hl,frame
        inc (hl)
        call som_quadro
.q:     ld a,(modo)
        dec a
        call z,ay_manda
        ld a,(voz_tipo)
        dec a
        call z,cur_quadro
.fim:   pop bc
        pop de
        pop hl
        ld a,(tocando)
        or a
        jr nz,.sai
        pop af
        ei
        ret
.sai:   ld (fase1),hl           ; a onda continua de onde parou no proximo quadro
        exx
        ld (fase2),hl
        exx
        xor a                   ; estava no laco do alto-falante: volta para quem o chamou
        ld (tocando),a
        pop af
        inc sp
        inc sp
        ei
        ret

; registros 0 a 10 para o AY
ay_manda:
        ld hl,ay_reg
        ld d,0
.l:     ld bc,(ay_pr)
        out (c),d
        ld bc,(ay_pd)
        ld a,(hl)
        out (c),a
        inc hl
        inc d
        ld a,d
        cp 11
        jr nz,.l
        ret
; cala o AY (troca de saida, fim)
ay_cala:
        di
        ld hl,ay_reg+8
        xor a
        ld (hl),a
        inc hl
        ld (hl),a
        inc hl
        ld (hl),a
        call ay_manda
        ei
        ret

; ---- espera a interrupcao; no modo alto-falante, toca enquanto isso ----
; duas vozes alternadas (efeito ou baixo, e melodia) ou uma voz e ruido
espera_som:
        ld a,(modo)
        or a
        jr nz,.dorme
        ld a,(ay_reg+8)         ; voz 1
        ld hl,(ay_reg+0)
        call bip_inc
        ld (bip1),de
        ld a,(ay_reg+10)        ; voz 2
        ld hl,(ay_reg+4)
        call bip_inc
        ld a,(ay_reg+9)
        or a
        jr nz,.ruido
        ld hl,(bip1)
        ld a,h
        or l
        or d
        or e
        jr z,.dorme
        push de
        exx
        pop de
        ld hl,(fase2)
        ld c,$10
        exx
        ld de,(bip1)
        ld hl,(fase1)
        ld c,$10
        ld a,1
        ld (tocando),a
.l:     add hl,de               ; 11
        ld a,h                  ; 4
        rrca                    ; 12
        rrca
        rrca
        and c                   ; 4
        out ($FE),a             ; 11
        exx                     ; 4
        add hl,de
        ld a,h
        rrca
        rrca
        rrca
        and c
        out ($FE),a
        exx
        jp .l                   ; 10: ao todo 102 T
.dorme: halt
        ret
.ruido: ld a,(ay_reg+6)
        rrca
        rrca
        and 7
        inc a
        ld b,a                  ; quanto maior o periodo, mais grosso
        ld de,(bip1)
        ld hl,(fase1)
        exx
        ld hl,(semente)
        exx
        ld c,b
        ld a,1
        ld (tocando),a
.r:     add hl,de
        ld a,h
        rrca
        rrca
        rrca
        and $10
        out ($FE),a
        dec c
        jr nz,.r
        ld c,b
        exx
        add hl,hl
        jr nc,.x
        ld a,l
        xor $2D
        ld l,a
.x:     ld (semente),hl
        ld a,h
        and $10
        out ($FE),a
        exx
        jp .r
; A = volume, HL = periodo do AY -> DE = passo do acumulador (0 = calado)
;   passo = 65536 x 102 x (1789772/16) / 3500000 / periodo = 213640 / periodo
bip_inc:
        ld de,0
        or a
        ret z
        ld a,h
        and $0F
        ld h,a
        or l
        ret z
        ld a,h                  ; menos que 8 nao da para tocar
        or a
        jr nz,.ok
        ld a,l
        cp 8
        ret c
.ok:    ex de,hl                ; DE = periodo
        ld bc,219000&$FFFF      ; um pouco mais: o video atrasa os OUT e a onda para enquanto o jogo desenha
        ld a,219000>>16
        ld hl,0
        push bc
        ld b,8                  ; divisao de 24 por 16: primeiro os 8 bits de cima
.a:     rla
        adc hl,hl
        sbc hl,de
        jr nc,.a1
        add hl,de
.a1:    ccf
        djnz .a
        pop bc
        ld a,16
.b:     rl c
        rl b
        adc hl,hl
        sbc hl,de
        jr nc,.b1
        add hl,de
.b1:    ccf
        dec a
        jr nz,.b
        rl c
        rl b
        ld d,b
        ld e,c
        ret

; troca a saida de som: AY, alto-falante, desligado
troca_som:
        call ay_cala
        ld a,(modo)
        inc a
        cp 3
        jr c,.k
        xor a
.k:     ld (modo),a
        ret

; ---- som (PSG) ----
; A = registrador, E = valor  (chamar com interrupcao desligada)
; guarda na sombra ay_reg: no fim da interrupcao ela vai para o AY ou para o alto-falante
psg:    push hl
        ld hl,ay_reg
        add a,l
        ld l,a
        ld (hl),e
        pop hl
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
        ld a,(mus_on)           ; nada tocando e tudo ja calado: nada a fazer
        ld hl,ea_n
        or (hl)
        ld hl,eb_n
        or (hl)
        ld hl,ay_reg+8
        or (hl)
        inc hl
        or (hl)
        inc hl
        or (hl)
        ret z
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
