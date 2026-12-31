; ELETROMANIA para ZX Spectrum 48K/128K/+2/+3 e TK90X/TK95.  (C) 2026 Tabajara Labs
; Porte do Eletromania do Apple II, feito a partir da versao de MSX1 (msx/src): a logica e a mesma,
; e quem muda a regra do jogo la deve mudar aqui.
        DEVICE ZXSPECTRUM48
NONDAS  equ 17
NBOSS   equ 12
NRES    equ 15
NRAIO   equ 4
NQ      equ 16
NSPR    equ 20
FERRO_Y equ 144
PILHA   equ $FDF0               ; pilha; a tabela da interrupcao (IM 2) fica em $FE00

; HL = elemento idx de uma das listas da pagina de vivo (estraga A)
    MACRO ELEM lista
        ld a,(idx)
        add a,low lista
        ld l,a
        ld h,high lista
    ENDM
; HL = uma linha de pontos para baixo
    MACRO BAIXO
        inc h
        ld a,h
        and 7
        jr nz,.fb
        ld a,l
        add a,32
        ld l,a
        jr c,.fb
        ld a,h
        sub 8
        ld h,a
.fb:
    ENDM
; tecla: Z = apertada
    MACRO TECLA porta,bit_
        ld a,porta
        in a,($FE)
        bit bit_,a
    ENDM

        ORG $6000               ; ate $7FFF a memoria e lenta: aqui so o que nao tem pressa
INICIO: jp inicio
        include "../build/tab.inc"
        include "../build/dados.inc"
        include "../build/voz.inc"
        include "telas_v1.04.asm"
        include "maquina_v1.04.asm"
        ASSERT $ >= $8000       ; o resto tem de ficar na memoria rapida
; =================================================================
inicio: di
        ld bc,$7FFD             ; 128K: ROM do 48K, banco 0, e tranca a troca de bancos. Sem isso, ler a
        ld a,$30                ; porta $0038 (procura do Currah) gravaria lixo no registro dos bancos
        out (c),a
        ld sp,PILHA
        ld hl,RAM_INI           ; zera a RAM do jogo
        ld de,RAM_INI+1
        ld bc,RAM_FIM-RAM_INI-1
        ld (hl),0
        ldir
        xor a
        out ($FE),a             ; borda preta
        ld a,7
        ld (bk_lead),a
        call liga_int
        call maquina
        call acha_som
        call acha_voz
        call acha_joy
        call spr_gera
        call sprfim
        call spr_esq
        ld a,$A7
        ld (rnd),a
        call titulo
        call menu
        jp novo_jogo
sair:   call cala               ; SYMBOL+Q: volta para a capa
        xor a
        ld (jogando),a
        ld (msg_t),a
        ld (rep_id),a
        call sprfim
        ld sp,PILHA
        call solta
        call titulo
        call menu

novo_jogo:
        ld sp,PILHA
        ld a,12*4
        ld (nspr),a
        call cala
        call sprfim
        call cls
        ld a,1
        ld (adapt),a
        ld (jogando),a
        xor a
        ld (limpas),a
        ld (apanhou),a
        ld (dir),a
        ld (tiro_on),a
        ld (calor),a
        ld (quente),a
        ld (desafio),a
        ld (quadro),a
        ld (onda),a
        ld (chefe),a
        ld (msg_t),a
        ld hl,pts
        ld b,6
.z:     ld (hl),a
        inc hl
        djnz .z
        ld a,126
        ld (ferro_x),a
        ld a,3
        ld (vidas),a
        ld a,28
        ld (bat),a
        call painel
        call nova_onda

; =================================================================
laco:   call vbl
        ld hl,quadro
        inc (hl)
        call relogio
        ld hl,tq                ; tempo do jogo, em sessenta avos de segundo
        ld a,(nf)
        add a,(hl)
        ld (hl),a
        call entrada
        ld a,(inp)
        bit 4,a
        jp nz,sair
        bit 3,a
        jr z,.nh
        call ajuda
        jr laco
.nh:    bit 2,a
        call nz,atira
        call resfria
        ; mover
        ld a,(inp)
        rrca
        jr nc,.nl
        ld a,(ferro_x)
        or a
        jr z,.mv
        ld hl,nf
        sub (hl)
        sub (hl)
        jr nc,.s
        xor a
.s:     ld (ferro_x),a
        jr .mv
.nl:    rrca
        jr nc,.mv
        ld a,(ferro_x)
        cp 240
        jr nc,.mv
        ld hl,nf
        add a,(hl)
        add a,(hl)
        ld (ferro_x),a
.mv:    call ferro_des
        ld a,(tiro_on)
        or a
        jr z,inimigos
        ld a,(tiro_y)
        cp 8
        jr nc,.sobe
        call apaga_tiro
        jr inimigos
.sobe:  ld hl,passo_t
        sub (hl)
        jr nc,.s1
        xor a
.s1:    ld (tiro_y),a
        call tiro_des
inimigos:
        ld a,(chefe)
        or a
        jp nz,chefe_q
        ld a,(desafio)
        or a
        jp nz,chuva
        call raios
        call eprom
        ld a,(quadro)
        and 1
        ld (par),a
        jr nz,.nd
        ld a,(nf)
        ld hl,andou
        add a,(hl)
        ld (hl),a
        ld a,(tipo)
        cp 3
        ld a,(passo_d)
        jr nz,.vd
        ld a,(passo_c8)
.vd:    ld c,a
        ld a,(andou)
        cp c
        call nc,descer
.nd:    ld a,(tipo)
        cp 3
        jp nc,chips
        ; ---- componentes ----
        ld hl,terco
        inc (hl)
        ld a,(hl)
        cp 3
        jr c,.t
        ld (hl),0
.t:     ld a,(turmas)
        cp 3
        jr nz,.t2
        ld a,(terco)
        ld (par),a
.t2:    call vel_base
        ld b,a
        ld a,(nf)
        dec a
        ld a,b
        jr z,.t3
        add a,a
        cp 4
        jr c,.t3
        ld a,3
.t3:    ld (vel),a
        ld a,(onda)             ; da segunda volta em diante: para, arranca
        cp 8
        jr c,.v
        ld a,(tq)
        and $C0
        jr nz,.v1
        ld (vel),a
.v1:    cp $40
        jr nz,.v
        ld a,2
        ld (vel),a
.v:     ld a,(c_hd)         ; medidas iguais para todos os da onda
        ld (bh),a
        ld a,4
        ld (bw),a
        ld a,(par)
prox:   ld (idx),a
        add a,low vivo
        ld l,a
        ld h,high vivo
        ld a,(hl)
        or a
        jp z,seg
        ld a,(vel)
        ld b,a
        ld a,l
        add a,resx-vivo
        ld l,a                  ; HL = resx
        ld a,b
        or a
        jr z,.desr
        call sentido            ; C = esquerda
        ld a,(hl)
        jr nc,.dir
        sub b
        jr nc,.x
        sub 4                   ; saiu pela esquerda: volta pela direita (0..251)
        jr .x
.dir:   add a,b
        jr c,.d1
        cp 252
        jr c,.x
.d1:    add a,4
.x:     ld (hl),a
.desr:  ld b,(hl)               ; B = x
        ld a,(idx)
        ld e,a
        ld d,0
        ld hl,tab_y
        add hl,de
        ld a,(desce)
        add a,(hl)
        call onda_y
        call volta_y
        ld c,a                  ; C = y
        ld a,e
        add a,low resy
        ld l,a
        ld h,high resy
        ld (hl),c
        push bc
        call pinta_res
        pop bc
        ; ---- bateu no ferro? ----
        ld a,(comp_alt)
        add a,c
        cp FERRO_Y+4
        jr c,.nb
        ld a,(ferro_x)
        ld d,a
        ld a,b
        sub d
        jr c,.n
        cp 10
        jr nc,.nb
        jr .s
.n:     cp $F5
        jr c,.nb
.s:     ld a,1
        ld (bateu),a
.nb:    ; ---- acerto ----
        ld a,(tiro_on)
        or a
        jr z,seg
        ld a,(comp_alt)
        dec a
        add a,c
        ld hl,tiro_y
        cp (hl)
        jr c,seg                ; pingo abaixo
        ld a,(t_ext)
        add a,(hl)
        cp c
        jr c,seg                ; pingo acima
        ld a,(tiro_x)
        add a,5
        sub b
        cp 14
        jr nc,seg
        ELEM vivo
        ld (hl),0
        ld hl,restam
        dec (hl)
        call apaga_res
        call acertou
seg:    ld a,(turmas)
        cp 3
        ld a,(idx)
        jr nz,.s2
        inc a
.s2:    add a,2
        cp NRES
        jp c,prox
fim:    ld a,(restam)
        or a
        jr nz,fim_b
        call bonus
        call subir
        call esponja
        call limpa_campo
        call proxima
        xor a
        ld (bateu),a
fim_b:  call ferro_ja
        ld a,(bateu)
        or a
        jp nz,colisao
        ld a,(bat)
        or a
        jp nz,laco
        ld a,(tiro_on)
        or a
        jp nz,laco
        ld hl,vidas
        dec (hl)                ; bateria acabou: gasta um ferro de reserva
        jp z,perdeu
        call descer_nivel
        ld a,28
        ld (bat),a
        xor a
        ld (calor),a
        ld (quente),a
        call barra
        call vidas_des
        ld a,160
        ld bc,$1E3C
        call som
        ld a,60
        ld bc,$1E05
        call som
        jp laco

; quantos quadros durou a ultima volta (1 ou 2): o jogo anda pelo relogio do video
relogio:
        ld a,(frame)
        ld hl,lf
        ld b,(hl)
        ld (hl),a
        sub b
        ld hl,sobra             ; o que passou de 2 fica para a volta seguinte
        add a,(hl)
        ld (hl),0
        cp 3
        jr c,.n
        sub 2
        cp 3
        jr c,.g
        ld a,2
.g:     ld (hl),a
        ld a,2
.n:     or a
        jr nz,.n1
        inc a
.n1:    ld (nf),a
        ld b,a                  ; passo do pingo: 5 pontos por quadro
        add a,a
        add a,a
        add a,b
        ld (passo_t),a
        add a,a
        add a,4
        ld (t_ext),a
        ret

tab:    ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        ret
a_keyx: ld hl,keyx
        jp arr
a_ny: ld hl,ny
        jp arr
a_q_on: ld hl,q_on
        jp arr
a_q_t: ld hl,q_t
        jp arr
a_q_x: ld hl,q_x
        jp arr
a_q_y: ld hl,q_y
        jp arr
a_resx: ld hl,resx
        jp arr
a_resy: ld hl,resy
        jp arr
a_vivo: ld hl,vivo
        jp arr
g_q_on: call a_q_on
        ld a,(hl)
        ret
g_q_x: call a_q_x
        ld a,(hl)
        ret
g_q_y: call a_q_y
        ld a,(hl)
        ret
g_resx: call a_resx
        ld a,(hl)
        ret
g_resy: call a_resy
        ld a,(hl)
        ret
g_vivo: call a_vivo
        ld a,(hl)
        ret
; HL = vetor, idx -> HL = elemento, A = valor de A preservado
arr:    push af
        ld a,(idx)
        add a,l
        ld l,a
        jr c,.v
        pop af
        ret
.v:     inc h
        pop af
        ret

ferro_des:
        ld a,(ferro_x)
        ld b,a
        ld c,FERRO_Y
        ld de,PAT_PONTA*256+$47
        xor a
        call sprset
        ld de,PAT_CABO*256+$42
        ld a,1
        ld c,FERRO_Y+8
        jp sprset
ferro_some:
        xor a
        ld b,2
        jp sprof
tiro_des:
        ld a,(tiro_x)
        ld b,a
        ld a,(tiro_y)
        ld c,a
        ld de,PAT_PINGO*256+$47
        ld a,2
        jp sprset
apaga_tiro:
        xor a
        ld (tiro_on),a
        ld a,2
        ld b,1
        jp sprof

atira:  ld a,(tiro_on)
        ld hl,quente
        or (hl)
        ld hl,desafio
        or (hl)
        ret nz
        ld a,(bat)
        or a
        ret z
        dec a
        ld (bat),a
        ld a,1
        ld (tiro_on),a
        ld a,(ferro_x)
        ld (tiro_x),a
        ld a,FERRO_Y-6
        ld (tiro_y),a
        call barra
        ld a,30
        ld bc,$0606
        call som
        ld a,(calor)
        add a,8
        ld (calor),a
        cp 40
        ret c
        ld a,40
        ld (calor),a
        ld a,1
        ld (quente),a
        ld a,9
        call fala
        ld a,150
        ld bc,$1E03
        jp som

; esfria 1 ponto a cada 6 quadros; volta a atirar com calor <= 10
resfria:
        ld hl,nf
        ld a,(t6)
        sub (hl)
        ld (t6),a
        jr z,.e
        jr nc,termo
.e:     add a,6
        ld (t6),a
        ld a,(calor)
        or a
        jr z,termo
        dec a
        ld (calor),a
        cp 11
        jr nc,termo
        xor a
        ld (quente),a
termo:  ld a,(calor)
        ld b,0
.d:     cp 5
        jr c,.f
        sub 5
        inc b
        jr .d
.f:     ld a,(quente)
        or a
        ld a,b
        jr z,.q
        or $80
.q:     ld hl,termo_ant
        cp (hl)
        ret z
        ld (hl),a
        ld c,a
        ; 8 blocos, colunas 24..31, linha de texto 22
        ld b,0
.bl:    ld a,c
        and $7F
        ld e,a
        ld a,b
        cp e
        ld d,0                  ; apagado
        jr nc,.p
        ld d,$7E
.p:     push bc
        ld a,c
        rla
        ld a,$C2                ; quente demais: vermelho piscando
        jr c,.c1
        ld a,b                  ; ciano, amarelo, vermelho
        ld hl,cor_termo
        push de
        call tab
        pop de
.c1:    ld (tcor),a
        ld a,b
        add a,24
        ld b,a
        ld c,176
        ld e,d
        call bloco
        pop bc
        inc b
        ld a,b
        cp 8
        jr c,.bl
        ret
cor_termo: db $45,$45,$45,$46,$46,$46,$42,$42
; celula (B=col, C=y) com o byte E nas linhas 1..6, na cor tcor
bloco:  push bc
        call vatr
        ld a,(tcor)
        ld (hl),a
        call vaddr
        xor a
        ld (hl),a
        ld b,6
.l:     inc h
        ld (hl),e
        djnz .l
        inc h
        ld (hl),a
        pop bc
        ret

; ---- painel ----
painel: ld hl,barra_ant         ; desenha a barra inteira
        ld b,21
.b:     ld (hl),1
        inc hl
        djnz .b
        ld bc,162               ; traco azul nas linhas 162 e 163
        call vaddr
        ld b,32
        ld a,$FF
.t:     ld (hl),a
        inc h
        ld (hl),a
        dec h
        inc l
        djnz .t
        ld hl,$5800+20*32
        ld b,32
.u:     ld (hl),$41
        inc l
        djnz .u
        ld a,$47
        ld (tcor),a
        ld hl,(t_bat)
        ld bc,$0015
        call print
        ld hl,(t_sco)
        ld bc,$0416
        call print
        ld hl,(t_cal)
        ld a,(lingua)
        or a
        ld bc,$1216
        call print
        ld a,$FF
        ld (termo_ant),a
        ld a,6
        ld (t6),a
        call termo
        call placar
        call vidas_des
        call onda_des
        jp barra

; numero da fase, 2 digitos, depois da barra (a palavra WAVE: do Apple nao cabe nas 32 colunas)
onda_des:
        ld a,$45
        ld (tcor),a
        ld a,(onda)
.c:     sub 100
        jr nc,.c
        add a,100
        ld d,'0'-1
.d:     inc d
        sub 10
        jr nc,.d
        add a,'0'+10
        ld e,a
        ld bc,$1E15
        ld a,d
        call putc
        inc b
        ld a,e
        jp putc

placar: ld a,$47
        ld (tcor),a
        ld hl,pts
        ld bc,$0A16
        ld e,6
.l:     ld a,(hl)
        add a,'0'
        call putc
        inc hl
        inc b
        dec e
        jr nz,.l
        ret
vidas_des:                      ; ferros de reserva (vidas - 1)
        ld a,$42
        ld (tcor),a
        ld bc,$0016
        ld a,(vidas)
        ld e,a
        ld d,1
.l:     ld a,d
        cp e
        ld a,127
        jr c,.p
        ld a,' '
.p:     call putc
        inc b
        inc d
        ld a,d
        cp 4
        jr c,.l
        ret

; barra da bateria: 28 unidades de 6 pontos, colunas 9..29, linhas 168..175
; so mexe nas celulas que mudaram (barra_ant)
barra:  ld a,(bat)
        ld d,a                  ; D = pontos acesos que faltam, em pares de 2 (cada celula tem 4)
        add a,a
        add a,d                 ; bat x 6 / 2
        ld d,a
        ld bc,0                 ; B = celula, C = B resto 3
        ld hl,barra_ant
.col:   push hl
        ld a,d
        or a
        ld e,0
        jr z,.t
        ld hl,barra_pat
        ld a,c
        add a,l
        ld l,a
        jr nc,.h
        inc h
.h:     ld e,(hl)
        ld a,d                  ; ultima celula: so uma parte
        cp 4
        jr nc,.t
        ld a,$C0
        dec d
        jr z,.m
        ld a,$F0
        dec d
        jr z,.m
        ld a,$FC
.m:     and e
        ld e,a
        ld d,0
        jr .t2
.t:     ld a,d
        sub 4
        jr nc,.t1
        xor a
.t1:    ld d,a
.t2:    ld a,(bat)
        cp 6
        ld a,$C2                ; pouca: vermelho piscando
        jr c,.c
        ld a,b
        cp 5
        ld a,$42                ; vermelho, amarelo, verde
        jr c,.c
        ld a,b
        cp 12
        ld a,$46
        jr c,.c
        ld a,$44
.c:     pop hl
        ld (tcor),a
        push de
        rrca                    ; assinatura: desenho e cor
        xor e
        cp (hl)
        jr z,.ig
        ld (hl),a
        push hl
        push bc
        ld a,b
        add a,9
        ld b,a
        ld c,168
        call bloco
        pop bc
        pop hl
.ig:    pop de
        inc hl
        inc c
        ld a,c
        cp 3
        jr c,.k
        ld c,0
.k:     inc b
        ld a,b
        cp 21
        jr c,.col
        ret
barra_pat: db %11111011,%11101111,%10111110

; ---- mensagens (as "falas") na linha 23 ----
fala:   push hl
        push de
        push bc
        ld c,a
        cp 11                   ; falas de boss voltam de tempos em tempos
        jr c,.n
        ld (rep_id),a
        ld hl,768
        ld (rep_t),hl
.n:     cp 4
        jr nz,.m
        xor a
        ld (rep_id),a
.m:     ld a,c
        push af                 ; primeiro o texto, depois a voz (que pode parar o jogo)
        call fala_txt           ; HL = texto
        ld a,$46
        ld (tcor),a
        ld c,23
        call limlin
        call printc
        ld a,120
        ld (msg_t),a
        pop af
        call voz
        pop bc
        pop de
        pop hl
        ret
msg_tick:
        ld a,(msg_t)
        or a
        jr z,.r
        dec a
        ld (msg_t),a
        jr nz,.r
        ld c,23
        call limlin
.r:     ld a,(rep_id)
        or a
        ret z
        ld hl,(rep_t)
        dec hl
        ld (rep_t),hl
        ld a,h
        or l
        ret nz
        ld a,1
        ld (voz_rep),a
        ld a,(rep_id)
        call fala
        xor a
        ld (voz_rep),a
        ret

; ---- pontos ----
pontua: ld e,4                  ; +10
.l:     ld hl,pts
        ld d,0
        add hl,de
        inc (hl)
        ld a,(hl)
        cp 10
        jp c,placar
        ld (hl),0
        dec e
        jp p,.l
        jp placar
soma_cent:                      ; soma A x 100
        ld hl,pts+3
        ld b,4
.l:     add a,(hl)
        cp 10
        jr c,.f
        sub 10
        ld (hl),a
        ld a,1
        dec hl
        djnz .l
        jp placar
.f:     ld (hl),a
        jp placar
acertou:
        call apaga_tiro
        ld a,90
        ld bc,$05F2
        call som
        ld a,(bat)
        add a,2
        cp 29
        jr c,.n
        ld a,28
.n:     ld (bat),a
        call barra
        jp pontua

limpa_campo:                    ; apaga as linhas 0..161
        call raio_zera
        call sprof_ext
        call spr_esq
        ld b,0
.l:     ld c,b                  ; linhas 0..161, de cima para baixo
        push bc
        ld b,0
        call vaddr
        ld d,h
        ld e,l
        inc e
        ld (hl),0
        ld bc,31
        ldir
        pop bc
        inc b
        ld a,b
        cp 162
        jr c,.l
        ld hl,$5800
        ld de,$5801
        ld bc,20*32-1
        ld (hl),$47
        ldir
invalida:                       ; forca a regravacao das cores
        ld hl,keyx
        ld b,32
.k:     ld (hl),255
        inc hl
        djnz .k
        ret
sprof_ext:                      ; esconde do sprite 2 em diante
        ld a,2
        ld b,NSPR-2
        jp sprof

; ---- componentes: desenho ----
; escolhe as cores: A = componente, E = linha da formacao (0..2) ou indice (LED)
cores_comp:
        ld (k_comp),a
        cp 3
        jr z,.led
        cp 13
        jr z,.led
        ld c,a
        add a,a
        add a,c
        add a,e
        ld hl,cor_comp
        call tab
        jr .c
.led:   ld a,e
        and 3
        ld hl,cor_led
        call tab
.c:     ld (bk_cor),a
        ld a,(k_comp)
        ld e,a
        ld d,0
        ld hl,comp_topo         ; as linhas contam a partir da primeira desenhada
        add hl,de
        ld b,(hl)
        ld hl,cor_ini
        add hl,de
        ld a,(hl)
        sub b
        jr nc,.i
        xor a
.i:     ld (bk_ini),a
        ld hl,comp_hd
        add hl,de
        ld c,(hl)
        ld hl,cor_fim
        add hl,de
        ld a,(hl)
        sub b
        cp c
        jr c,.f
        ld a,c
.f:     ld (bk_fim),a
        ret

; fileira do idx atual (0..2) em E
fileira:
        ld a,(idx)
        ld e,0
        cp 5
        ret c
        inc e
        cp 10
        ret c
        inc e
        ret

; desenha o componente idx: B = x, C = y (bh, bw e as cores ja estao prontas)
pinta_res:
        ld a,(c_topo)
        add a,c
        ld (by),a
        ld a,b
        rrca
        rrca
        rrca
        and $1F
        ld (bcol),a
        ld d,low sh_a
        ld a,(comp)
        cp 3
        jr nz,.a
        ld a,(idx)              ; LED pisca: vizinhos alternados
        rrca
        ld a,(tq)
        jr nc,.p
        xor $20
.p:     and $20
        jr z,.a
        ld d,low sh_b
.a:     ld a,b
        and 7
        add a,a
        add a,d
        ld l,a
        ld h,high sh_a
        ld e,(hl)
        inc l
        ld d,(hl)
        ld (bsrc),de
        ELEM cor_idx
        ld a,(hl)
        ld (bk_cor),a
        jp obj
apaga_res:
        ld a,(c_hd)
        ld (bh),a
        ld a,4
        ld (bw),a
        jp apaga_obj
; prepara a onda de componentes: medidas, cor de cada um e enderecos dos deslocamentos
prepara_res:
        ld a,(comp)
        ld hl,comp_hd
        call tab
        ld (c_hd),a
        ld hl,comp_topo
        add hl,de
        ld a,(hl)
        ld (c_topo),a
        xor a
.l:     ld (idx),a
        ld e,a
        ld a,(comp)
        cp 3
        call nz,fileira
        ld a,(comp)
        call cores_comp
        ELEM cor_idx
        ld a,(bk_cor)
        ld (hl),a
        ld a,(idx)
        inc a
        cp NRES
        jr c,.l
        ld a,(c_hd)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ex de,hl                ; DE = tamanho de um deslocamento
        ld ix,sh_a
        ld hl,WBUF
        call .t
        ld ix,sh_b
        ld hl,WBUF+608
.t:     ld b,8
.u:     ld (ix+0),l
        ld (ix+1),h
        inc ix
        inc ix
        add hl,de
        djnz .u
        ret

sentido:                        ; C = este anda para a esquerda
        ld a,(mov)
        cp 1
        jr nz,.a
        ld a,(tq)
        rla
        ret
.a:     cp 3
        jr nz,.b
        ld a,(idx)
        cp 5
        ccf
        ret nc
        cp 10
        ret
.b:     cp 5
        jr nz,.z
        scf
        ret
.z:     or a
        ret

onda_y: ; A = altura, B = x; devolve ondulada conforme mov (preserva B, E)
        ld c,a
        ld a,(mov)
        or a
        jr z,.tri
        cp 2
        jr z,.ond
        jr c,.sen
        cp 4
        ld a,c
        ret nz
        ld hl,ondula2
        ld a,b
        rrca
        rrca
        and 15
        jr .som
.tri:   ld hl,tab_tri
        jr .m32
.sen:   ld hl,tab_sen
.m32:   ld a,b
        rrca
        and 31
        jr .som
.ond:   ld hl,ondula
        ld a,b
        rrca
        rrca
        and 7
.som:   add a,l
        ld l,a
        jr nc,.n
        inc h
.n:     ld a,(hl)
        add a,c
        ret

volta_y:                        ; 8 + ((A - 8) resto lim_d)
        sub 8
        ld hl,lim_d
        cp (hl)
        jr c,.n
        sub (hl)
.n:     add a,8
        ret
descer: xor a
        ld (andou),a
        ld hl,desce
        inc (hl)
        ld a,(lim_d)
        ld c,a
        ld a,(hl)
        cp c
        ret c
        ld (hl),0
        ret

bate_ci:
        call a_resy
        ld a,(chh)
        add a,(hl)
        cp FERRO_Y+4
        ret c
        call a_resx
        ld b,(hl)
        ld a,(ferro_x)
        sub b
        jr c,.n
        add a,4
        ret c
        ld hl,largp
        cp (hl)
        ret nc
        jr .s
.n:     cp $F5
        ret c
.s:     ld a,1
        ld (bateu),a
        ret

; bateu: o ferro pisca, gasta um ferro de reserva e a onda volta para o alto
colisao:
        xor a
        ld (bateu),a
        call apaga_tiro
        ld a,160
        ld bc,$1E3C
        call som
        ld a,60
        ld bc,$3203
        call som
        ld a,6
        ld (piscas),a
.p:     ld a,(piscas)
        and 1
        jr nz,.on
        call ferro_some
        jr .e
.on:    call ferro_des
.e:     ld a,9
        call espera_q
        ld hl,piscas
        dec (hl)
        jr nz,.p
        ld hl,vidas
        dec (hl)
        jp z,perdeu
        call descer_nivel
        ld a,28
        ld (bat),a
        xor a
        ld (calor),a
        ld (quente),a
        ld (desce),a
        ld (andou),a
        call limpa_campo
        call barra
        call vidas_des
        ld a,(tipo)
        cp 3
        jr nc,.ci
        ld hl,tab_x
        ld de,resx
        ld bc,NRES
        ldir
        ld hl,tab_y
        ld de,resy
        ld bc,NRES
        ldir
        jr .f
.ci:    ld a,(nchip)
        ld b,a
        xor a
.c1:    ld (idx),a
        push bc
        call chip_pos
        pop bc
        ld a,(idx)
        inc a
        djnz .c1
.f:     ld a,30
        call espera_q
        jp laco

; ---- ondas ----
nova_onda:
        ld hl,onda
        inc (hl)
        call onda_des
        call velocidade
        xor a
        ld (chefe),a
        ld (desafio),a
        ld (ep_on),a
        ld (ep_msg),a
        ld (andou),a
        ld (desce),a
        ld (bateu),a
        call invalida
        ld a,(onda)
        dec a
.m:     cp NONDAS
        jr c,.ok
        sub NONDAS
        jr .m
.ok:    ld hl,ondas
        call tab
        bit 7,a
        jr z,.pq
        and $7F
        add a,3
        ld (tipo),a
        xor a
        ld (mov),a
        ld a,(tipo)
        jp prepara_chips
.pq:    ld (comp),a
        ld e,a
        xor a
        ld (tipo),a
        ld d,0
        ld hl,comp_tur
        add hl,de
        ld a,(hl)
        ld (turmas),a
        ld hl,comp_mov
        add hl,de
        ld a,(hl)
        ld (mov),a
        ld hl,comp_h
        add hl,de
        ld a,(hl)
        ld (comp_alt),a
        ld b,a
        ld a,155
        sub b
        ld (lim_d),a
        ld a,(comp)
        ld de,WBUF
        call gera_comp
        ld a,(comp)
        cp 3
        jr nz,.n3
        ld a,13
        ld de,WBUF+608
        call gera_comp
.n3:    ld hl,tab_x
        ld de,resx
        ld bc,NRES
        ldir
        ld hl,tab_y
        ld de,resy
        ld bc,NRES
        ldir
        ld hl,vivo
        ld b,NRES
.v:     ld (hl),1
        inc hl
        djnz .v
        ld a,NRES
        ld (restam),a
        jp prepara_res
; A = componente, DE = destino
gera_comp:
        ld c,a
        add a,a
        ld l,a
        ld h,0
        push de
        ld de,comp_ptr
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        push de
        ld b,0
        ld hl,comp_hd
        add hl,bc
        ld a,(hl)
        ld (gh),a
        ld a,3
        ld (gwu),a
        pop hl
        pop de
        ld c,3                  ; margem: cobre o maior passo (3 pontos)
        jp gera

; ---- velocidade e dificuldade ----
vel_base:
        ld a,(forca)
        cp 2
        ld a,1
        ret c
        ld a,(forca)
        cp 2
        ld a,2
        ret nz
        ld a,(tq)
        and 4
        ld a,1
        ret z
        ld a,2
        ret
velocidade:                     ; forca = (onda-1)/17 + adapt (0..5)
        ld b,0
        ld a,(onda)
        sub 1
        jr c,.f
.l:     cp NONDAS
        jr c,.f
        sub NONDAS
        inc b
        jr .l
.f:     ld a,(adapt)
        add a,b
        cp 6
        jr c,.n
        ld a,5
.n:     ld (forca),a
        ld hl,tb_pd
        call tab
        ld (passo_d),a
        ld hl,tb_pc
        add hl,de
        ld a,(hl)
        ld (passo_c8),a
        ret
subir:  ld a,(apanhou)
        or a
        jr nz,.z
        ld hl,limpas
        inc (hl)
        ld a,(hl)
        cp 2
        jr c,.a
        ld a,(adapt)
        cp 4
        jr nc,.z
        inc a
        ld (adapt),a
.z:     xor a
        ld (limpas),a
.a:     xor a
        ld (apanhou),a
        jr velocidade
descer_nivel:
        ld a,(adapt)
        or a
        jr z,.z
        dec a
        ld (adapt),a
.z:     xor a
        ld (limpas),a
        ld (apanhou),a
        jr velocidade

sorteia:
        ld a,(rnd)
        add a,a
        jr nc,.n
        xor $1D
.n:     ld (rnd),a
        ret

; ---- fase vencida: a carga vira pontos e a bateria recarrega ----
bonus:  ld a,8
        call fala
        call apaga_tiro
        xor a
        ld (calor),a
        ld (quente),a
        call termo
        ld a,30
        call espera_q
.b1:    ld a,(bat)
        or a
        jr z,.b2
        dec a
        ld (bat),a
        call barra
        call pontua
        ld a,(bat)
        add a,a
        add a,a
        neg
        add a,140
        ld bc,$0300
        call som
        ld a,3
        call espera_q
        jr .b1
.b2:    ld a,25
        call espera_q
.b3:    ld a,(bat)
        cp 28
        jr nc,.b4
        inc a
        ld (bat),a
        call barra
        ld a,(bat)
        add a,a
        add a,a
        neg
        add a,150
        ld bc,$0200
        call som
        ld a,2
        call espera_q
        jr .b3
.b4:    ld a,25
        jp espera_q

        include "chefe_v1.04.asm"
        include "base_v1.04.asm"
        include "som_v1.04.asm"
        include "voz_v1.04.asm"
FIM:
        include "ram_v1.04.asm"
        DISPLAY "codigo: ",/D,FIM-INICIO," bytes, ate ",FIM,"; RAM ate ",RAM_FIM
        ASSERT FIM <= RAM_INI
        ASSERT RAM_FIM <= $FD80
        SAVEBIN "../build/eletro.bin",INICIO,FIM-INICIO
