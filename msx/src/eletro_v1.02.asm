; ELETROMANIA para MSX1 - ROM, SCREEN 2.  (C) 2026 Tabajara Labs
; Porte do Eletromania 1.51 (Apple II) para Z80.
        DEVICE NOSLOT64K
        ORG $4000
        db "AB"
        dw inicio
        dw 0,0,0,0,0,0

NONDAS  equ 17
NBOSS   equ 12
NRES    equ 15
NRAIO   equ 4
NQ      equ 16
FERRO_Y equ 144

        include "../build/dados.inc"
        DISPLAY "dados ",/D,$-$4000

; =================================================================
inicio: di
        ld sp,$F380
        ld hl,$E000             ; zera a RAM do jogo
        ld de,$E001
        ld bc,RAM_FIM-$E000-1
        ld (hl),0
        ldir
    IFDEF CAPA32
        call $0138              ; ROM de 32K: liga a pagina 2 no mesmo slot
        rrca
        rrca
        and 3
        ld c,a
        ld b,0
        ld hl,$FCC1
        add hl,bc
        or (hl)
        ld c,a
        inc hl
        inc hl
        inc hl
        inc hl
        ld a,(hl)
        and $0C
        or c
        ld h,$80
        call $0024
        di
    ENDIF
        ld a,15
        ld ($F3E9),a
        ld a,1
        ld ($F3EA),a
        ld ($F3EB),a
        xor a
        ld ($F3DB),a            ; sem clique das teclas
        call $0072              ; INIGRP (SCREEN 2)
        ld bc,$E201             ; 16K, tela ligada, sprites 16x16
        call $0047
        call cls
        call sprfim
        ld hl,spr_dados
        ld de,$3800
        ld bc,SPR_BYTES
        call ldirvm
        ld a,$C3
        ld ($FD9F),a
        ld hl,isr
        ld ($FDA0),hl
        ld a,$A7
        ld (rnd),a
        ei
        call titulo
        call menu
        jp novo_jogo
sair:   call cala               ; ESC: volta para a capa
        xor a
        ld (jogando),a
        ld (msg_t),a
        ld (rep_id),a
        call sprfim
        ld sp,$F380
        call solta
        call titulo
        call menu

novo_jogo:
        ld sp,$F380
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
        ld a,(quadro)
        and $C0
        jr nz,.v1
        ld (vel),a
.v1:    cp $40
        jr nz,.v
        ld a,2
        ld (vel),a
.v:     ld a,(par)
prox:   ld (idx),a
        ld hl,vivo
        call tab
        or a
        jp z,seg
        ld a,(vel)
        ld (nv),a
.mv:    ld a,(nv)
        or a
        jr z,.desr
        dec a
        ld (nv),a
        call sentido            ; C = esquerda
        call a_resx
        jr nc,.dir
        ld a,(hl)
        or a
        jr nz,.e1
        call apaga_res
        call a_resx
        ld (hl),251
        jr .mv
.e1:    dec (hl)
        jr .mv
.dir:   ld a,(hl)
        cp 251
        jr c,.d1
        call apaga_res          ; saiu pela direita: volta pela esquerda
        call a_resx
        ld (hl),0
        jr .mv
.d1:    inc (hl)
        jr .mv
.desr:  ld hl,tab_y
        ld a,(idx)
        ld e,a
        ld d,0
        add hl,de
        ld a,(desce)
        add a,(hl)
        call onda_y
        call volta_y
        ld (ny_t),a
        call a_resy
        sub (hl)
        jr nc,.a1
        neg
.a1:    cp 20
        call nc,apaga_res       ; pulou: apaga no lugar antigo
        call a_resy
        ld a,(ny_t)
        ld (hl),a
        call pinta_res
        call bate_peca
        ; ---- acerto ----
        ld a,(tiro_on)
        or a
        jr z,seg
        call a_resy
        ld b,(hl)               ; y
        ld a,(comp_alt)
        dec a
        add a,b
        ld hl,tiro_y
        cp (hl)
        jr c,seg                ; pingo abaixo
        ld a,(t_ext)
        add a,(hl)
        cp b
        jr c,seg                ; pingo acima
        call a_resx
        ld b,(hl)
        ld a,(tiro_x)
        add a,5
        sub b
        cp 14
        jr nc,seg
        call a_vivo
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
fim_b:  ld a,(bateu)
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
        cp 2
        ld a,2
        jr nc,.n
        ld a,1
.n:     ld (nf),a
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
        jr nc,.n
        inc h
.n:     pop af
        ret

ferro_des:
        ld a,(ferro_x)
        ld b,a
        ld c,FERRO_Y
        ld de,PAT_PONTA*256+15
        xor a
        call sprset
        ld de,PAT_CABO*256+8
        ld a,1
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
        ld de,PAT_PINGO*256+14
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
        ld hl,t6
        dec (hl)
        jr nz,termo
        ld (hl),6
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
        ld a,$B1                ; amarelo; quente = vermelho
        jr nc,.c1
        ld a,$81
.c1:    ld (tcor),a
        ld a,d
        ld c,a
        ld a,b
        add a,24
        ld b,a
        call bloco
        pop bc
        inc b
        ld a,b
        cp 8
        jr c,.bl
        ret
; celula (B=col, linha 22) preenchida com o byte C nas linhas 1..6
bloco:  push bc
        ld a,c
        ld (tmp),a
        ld c,176
        call vaddr
        push hl
        call setwr
        xor a
        out (VDPD),a
        ld b,6
.l:     ld a,(tmp)
        out (VDPD),a
        nop
        djnz .l
        xor a
        nop
        out (VDPD),a
        pop hl
        set 5,h
        call setwr
        ld a,(tcor)
        ld b,8
.c:     out (VDPD),a
        nop
        djnz .c
        pop bc
        ret

; ---- painel ----
painel: ld b,0                  ; traco azul nas linhas 162 e 163
.t:     push bc
        ld c,162
        call vaddr
        ld e,2
.u:     call setwr
        ld a,$FF
        out (VDPD),a
        set 5,h
        call setwr
        ld a,$51
        out (VDPD),a
        res 5,h
        inc hl
        dec e
        jr nz,.u
        pop bc
        inc b
        ld a,b
        cp 32
        jr c,.t
        ld a,$F1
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
        ld a,1
        ld (t6),a
        call termo
        call placar
        call vidas_des
        jp barra

placar: ld a,$F1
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
        ld a,$91
        ld (tcor),a
        ld bc,$0016
        ld a,(vidas)
        ld e,a
        ld d,1
.l:     ld a,d
        cp e
        ld a,'*'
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
barra:  ld a,(bat)
        cp 6
        ld a,$31                ; verde
        jr nc,.c
        ld a,$91                ; pouca: vermelho claro
.c:     ld (tcor),a
        ld hl,linha_buf
        ld b,21
.z:     ld (hl),0
        inc hl
        djnz .z
        ld a,(bat)
        or a
        jr z,.d
        ld b,a
        ld hl,linha_buf
        ld e,0                  ; bit dentro do byte
        ld d,$80
.u:     ld c,5
.px:    ld a,(hl)
        or d
        ld (hl),a
        rrc d
        jr nc,.n1
        inc hl
.n1:    dec c
        jr nz,.px
        rrc d
        jr nc,.n2
        inc hl
.n2:    djnz .u
.d:     ld b,0
.col:   push bc
        ld a,b
        add a,9
        ld b,a
        ld c,168
        call vaddr
        push hl
        call setwr
        pop hl
        ex (sp),hl
        ld a,h                  ; h = coluna 0..20
        ex (sp),hl
        push hl
        ld e,a
        ld d,0
        ld hl,linha_buf
        add hl,de
        ld e,(hl)
        pop hl
        xor a
        out (VDPD),a
        ld b,6
        nop
.l:     ld a,e
        out (VDPD),a
        nop
        djnz .l
        xor a
        nop
        out (VDPD),a
        set 5,h
        call setwr
        ld a,(tcor)
        ld b,8
.k:     out (VDPD),a
        nop
        djnz .k
        pop bc
        inc b
        ld a,b
        cp 21
        jr c,.col
        ret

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
        call fala_txt           ; HL = texto
        ld a,$B1
        ld (tcor),a
        ld c,23
        call limlin
        call printc
        ld a,120
        ld (msg_t),a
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
        ld a,(rep_id)
        jp fala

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
        xor a
        ld b,3
        ld a,3
        call sprof_ext
        ld hl,0
        ld bc,$1400             ; 20 linhas de texto = 160 pontos
        xor a
        call filvrm
        ld hl,$2000
        ld bc,$1400
        ld a,$F1
        call filvrm
        ld b,0
.l:     push bc
        ld c,160
        call vaddr
        ld bc,2
        xor a
        call filvrm
        pop bc
        inc b
        ld a,b
        cp 32
        jr c,.l
invalida:                       ; forca a regravacao das cores
        ld hl,keyx
        ld b,32
.k:     ld (hl),255
        inc hl
        djnz .k
        ret
sprof_ext:                      ; esconde do sprite 2 em diante
        ld a,2
        ld b,14
        jp sprof

; ---- componentes: desenho ----
; monta a tabela de cores: A = componente, E = linha da formacao (0..2) ou indice (LED)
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
.c:     ld (k_cor),a
        ld a,(k_comp)
        ld e,a
        ld d,0
        ld hl,cor_ini
        add hl,de
        ld b,(hl)
        ld hl,cor_fim
        add hl,de
        ld c,(hl)
        ld hl,ctab
        ld e,0
.l:     ld a,e
        cp b
        jr c,.br
        cp c
        jr nc,.br
        ld a,(k_cor)
        jr .p
.br:    ld a,$E1                ; terminais: cinza
.p:     ld (hl),a
        inc hl
        inc e
        ld a,e
        cp 20
        jr c,.l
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

; desenha o componente idx
pinta_res:
        ld a,(comp)
        ld hl,WBUF
        cp 3
        jr nz,.a
        ld a,(idx)              ; LED pisca: vizinhos alternados
        rrca
        ld a,(quadro)
        jr nc,.p
        xor $20
.p:     and $20
        jr z,.a
        ld hl,WBUF+608
.a:     push hl
        ld hl,608/8             ; tamanho de um deslocamento
        ld a,(comp_alt)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld (shsize),hl
        call g_resx
        ld (cur_x),a
        pop hl
        call setx
        call g_resy
        ld (by),a
        ld a,(comp_alt)
        ld (bh),a
        ld a,4
        ld (bw),a
        ld a,(comp)
        cp 3
        jr z,.led
        call fileira
        ld a,(comp)
        jr .cc
.led:   ld a,(idx)
        ld e,a
        ld a,3
.cc:    call cores_comp
        ld hl,ctab
        ld (bct),hl
        call chave              ; A = modo
        ld (bmode),a
        jp blit
; so regrava as cores se o objeto mudou de coluna ou de linha
chave:  ld a,(bcol)
        ld c,a
        call a_keyx
        ld a,(hl)
        cp c
        ld (hl),c
        ld b,1
        jr z,.a
        ld b,3
.a:     ld a,(by)
        ld c,a
        ld hl,keyy
        call arr
        ld a,(hl)
        cp c
        ld (hl),c
        ld a,b
        ret z
        ld a,3
        ret
apaga_res:
        ld hl,(comp_alt)
        ld h,0
        add hl,hl
        add hl,hl
        ld (shsize),hl
        call g_resx
        ld hl,WBUF
        call setx
        call g_resy
        ld (by),a
        ld a,(comp_alt)
        ld (bh),a
        ld a,4
        ld (bw),a
        xor a
        ld (bmode),a
        call a_keyx
        ld (hl),255
        jp blit

sentido:                        ; C = este anda para a esquerda
        ld a,(mov)
        cp 1
        jr nz,.a
        ld a,(quadro)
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

onda_y: ; A = altura; devolve ondulada conforme mov
        ld (tmp),a
        call a_resx
        ld b,(hl)
        ld a,(mov)
        or a
        jr z,.tri
        cp 1
        jr z,.sen
        cp 2
        jr z,.ond
        cp 4
        jr z,.ond2
        ld a,(tmp)
        ret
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
        jr .som
.ond2:  ld hl,ondula2
        ld a,b
        rrca
        rrca
        and 15
.som:   ld e,a
        ld d,0
        add hl,de
        ld a,(tmp)
        add a,(hl)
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

bate_peca:
        call a_resy
        ld a,(comp_alt)
        add a,(hl)
        cp FERRO_Y+4
        ret c
        call a_resx
        ld a,(ferro_x)
        ld b,a
        ld a,(hl)
        sub b
        jr c,.n
        cp 10
        ret nc
        jr .s
.n:     cp $F5
        ret c
.s:     ld a,1
        ld (bateu),a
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
        ret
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
        ld hl,comp_h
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
        ld a,(quadro)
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

        DISPLAY "antes chefe ",/D,$-$4000
        include "chefe_v1.02.asm"
        DISPLAY "antes telas ",/D,$-$4000
        include "telas_v1.02.asm"
        DISPLAY "antes base ",/D,$-$4000
        include "base_v1.02.asm"
        DISPLAY "antes tabelas ",/D,$-$4000
        include "tabelas_v1.02.asm"
ROM_FIM:
        DISPLAY "ROM usada: ",/D,ROM_FIM-$4000," bytes"
        include "ram_v1.02.asm"
    IFDEF CAPA32
        SAVEBIN "../eletromania_msx32_v1.02.rom",$4000,$8000
    ELSE
        ASSERT ROM_FIM <= $8000
        SAVEBIN "../build/eletro16.rom",$4000,$4000
    ENDIF
