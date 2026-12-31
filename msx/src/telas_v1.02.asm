; ================= capa, menu, ajuda, fim de jogo, textos comprimidos =================
; descompactador: HL = dados, IX = rotina que recebe cada byte (A)
; formato: n<128: n+1 literais; 128..254: copia (n-128)+3 de dist+1 atras; 255: fim
descomp:
        xor a
        ld (lz_w),a
.l:     ld a,(hl)
        inc hl
        cp 255
        ret z
        cp 128
        jr nc,.m
        inc a
        ld b,a
.lit:   ld a,(hl)
        inc hl
        call lz_poe
        djnz .lit
        jr .l
.m:     sub 125
        ld b,a
        ld a,(hl)
        inc hl
        inc a
        ld c,a
.cp:    ld a,(lz_w)
        sub c
        ld e,a
        ld d,high lz_ring
        ld a,(de)
        call lz_poe
        djnz .cp
        jr .l
lz_poe: push hl
        push de
        push bc
        ld e,a
        ld a,(lz_w)
        ld l,a
        ld h,high lz_ring
        ld (hl),e
        inc a
        ld (lz_w),a
        ld a,e
        call .vai
        pop bc
        pop de
        pop hl
        ret
.vai:   jp (ix)

    IFDEF CAPA32
sink_vram:
        out (VDPD),a
        ret
    ENDIF
; blocos de texto: linha, caracteres, 0 ... 254
sink_tela:
        ld c,a
        ld a,(st_fase)
        or a
        ld a,c
        jr nz,.ch
        cp 254
        ret z
        ld (st_lin),a
        ld a,1
        ld (st_fase),a
        ld hl,txt_lin
        ld (st_ptr),hl
        ret
.ch:    ld hl,(st_ptr)
        ld (hl),a
        inc hl
        ld (st_ptr),hl
        or a
        ret nz
        ld (st_fase),a
        ld a,(st_lin)
        ld c,a
        ld hl,txt_lin
        jp printc
; HL = bloco comprimido
tela_txt:
        xor a
        ld (st_fase),a
        ld ix,sink_tela
        jp descomp

; fala A -> HL = texto
sink_fr:
        ld c,a
        ld a,(fr_n)
        or a
        jr z,.pega
        ld a,c
        or a
        ret nz
        ld hl,fr_n
        dec (hl)
        ret
.pega:  ld a,(fr_fim)
        or a
        ret nz
        ld hl,(st_ptr)
        ld (hl),c
        inc hl
        ld (st_ptr),hl
        ld a,c
        or a
        ret nz
        inc a
        ld (fr_fim),a
        ret
fala_txt:
        push ix
        ld (fr_n),a
        xor a
        ld (fr_fim),a
        ld hl,txt_lin
        ld (st_ptr),hl
        ld hl,lz_fr_pt
        ld a,(lingua)
        or a
        jr z,.p
        ld hl,lz_fr_en
.p:     ld ix,sink_fr
        call descomp
        pop ix
        ld hl,txt_lin
        ret

; ---- capa ----
titulo: call cala
        call sprfim
    IFDEF CAPA32
        ld bc,$A201             ; tela apagada enquanto desenha
        call $0047
        ld hl,0
        call setwr
        ld hl,lz_capa
        ld ix,sink_vram
        call descomp
        ld hl,lz_capacor        ; 1 cor por celula
        ld ix,sink_cor
        ld de,$2000
        ld (cor_end),de
        call descomp
        ld bc,$E201
        call $0047
    ELSE
        call capa16
    ENDIF
        ld a,$F1
        ld (tcor),a
        call solta
        ld a,1
        ld (cont_p),a
.l:     call vbl
        ld hl,cont_p
        ld a,(hl)
        or a
        jr z,.t
        dec (hl)
        jr nz,.t
        xor a
        call musica
.t:     ld a,3
        call linha
        bit 5,a                 ; H
        jr nz,.n
        call ajuda
        jr titulo
.n:     call alguma
        jr z,.l
        jp solta
    IFDEF CAPA32
sink_cor:
        ld e,a
        ld hl,(cor_end)
        call setwr
        ld b,8
.l:     ld a,e
        out (VDPD),a
        nop
        djnz .l
        ld a,l
        add a,8
        ld l,a
        jr nc,.n
        inc h
.n:     ld (cor_end),hl
        ret

    ELSE
; capa da versao de 16K: letreiro grande, o ferro e os componentes
capa16: call cls
        ld hl,$2000
        ld bc,$0600             ; 6 linhas de texto do letreiro em laranja
        ld a,$91
        call filvrm
        xor a
        ld (b_x0),a
        ld (bf_top),a
        ld a,32                 ; largura do letreiro = tela toda
        ld (bf_wc),a
        ld hl,$0308             ; y=8, 3 pontos de largura
        ld (ty),hl
        ld hl,$1604             ; 4 de altura, passo 22
        ld (tsy),hl
        ld hl,s_nome
        call texto_g
        ld a,1
        ld (fg_liso),a
        xor a
        call ferro_g
        xor a
        ld (fg_liso),a
        ld a,7
.c:     ld (z_i),a
        ld e,a
        ld d,0
        ld hl,z_col
        add hl,de
        ld b,(hl)
        ld hl,z_y0
        call tab
        add a,28
        ld c,a
        ld hl,cor_z
        add hl,de
        ld a,(hl)
        push af
        ld hl,z_n
        add hl,de
        ld a,(hl)
        pop de
        call comp_dir
        ld a,(z_i)
        dec a
        jp p,.c
        ld a,$F1
        ld (tcor),a
        ld hl,s_aperte
        ld c,21
        call printc
        ld hl,s_copy
        ld c,23
        jp printc
s_nome:   db "ELETROMANIA",0
s_aperte: db "Aperte uma tecla",0
s_copy:   db "Tabajara Labs",0
    ENDIF

; ---- menu ----
menu:   call idioma
.r:     call cls
        ld a,$B1
        ld (tcor),a
        ld hl,lz_menu_pt
        ld a,(lingua)
        or a
        jr z,.p
        ld hl,lz_menu_en
.p:     call tela_txt
.ctl:   ld a,$71
        ld (tcor),a
        ld c,21
        ld hl,s_lin
        call printc
        ld a,$31
        ld (tcor),a
        ld hl,s_jog_pt
        ld a,(lingua)
        or a
        jr z,.j
        ld hl,s_jog_en
.j:     ld c,22
        call printc
        xor a
        ld (mq_f),a
        ld (mq_t),a
        call moldura
        call solta
.l:     call vbl
        ld hl,mq_t
        inc (hl)
        ld a,(hl)
        cp 7
        jr c,.k
        ld (hl),0
        ld hl,mq_f
        inc (hl)
        call moldura
.k:     ld a,3
        call linha
        bit 2,a                 ; E
        jr nz,.n1
        ld a,1
        jr .lg
.n1:    bit 5,a                 ; H
        jr nz,.n3
        call ajuda
        jp .r
.n3:    ld a,4
        call linha
        bit 5,a                 ; P
        jr nz,.n4
        xor a
.lg:    ld (lingua),a
        call idioma
        jp .r
.n4:    ld a,5
        call linha
        bit 0,a                 ; S: som
        jr nz,.n5
        ld hl,mudo
        ld a,(hl)
        xor 1
        ld (hl),a
        call solta
        jr .l
.n5:    ld a,7
        call linha
        bit 2,a                 ; ESC: volta para a capa
        jr nz,.n6
        call solta
        call titulo
        jp .r
.n6:    bit 7,a                 ; RETURN
        jr z,.joga
        ld a,8
        call linha
        bit 0,a
        jr z,.joga
        ld c,0
        call joyin
        and $30
        cp $30
        jr nz,.joga
        ld c,$40
        call joyin
        and $30
        cp $30
        jp z,.l
.joga:  call solta
        ld a,(frame)
        xor $A7
        or 1
        ld (rnd),a
        ret
idioma: ld hl,tab_pt
        ld a,(lingua)
        or a
        jr z,.a
        ld hl,tab_en
.a:     ld de,t_bat
        ld bc,10
        ldir
        ret

; moldura girando em volta da tela (108 celulas)
moldura:
        ld a,$51
        ld (tcor),a
        ld a,(mq_f)
.m:     cp 24
        jr c,.ok
        sub 24
        jr .m
.ok:    ld (mq_i),a
        ld bc,$0000
        ld e,31
.t:     call .um
        inc b
        dec e
        jr nz,.t
        ld e,23
.d:     call .um
        inc c
        dec e
        jr nz,.d
        ld e,31
.u:     call .um
        dec b
        dec e
        jr nz,.u
        ld e,23
.s:     call .um
        dec c
        dec e
        jr nz,.s
        ret
.um:    push de
        ld a,(mq_i)
        ld e,a
        ld d,0
        inc a
        cp 24
        jr c,.n
        xor a
.n:     ld (mq_i),a
        ld hl,s_moldura
        add hl,de
        ld a,(hl)
        ld d,a
        ld a,b                  ; nas laterais, so estrelinhas
        or a
        jr z,.lado
        cp 31
        jr nz,.pt
.lado:  ld a,c
        or a
        jr z,.pt
        cp 23
        jr z,.pt
        ld a,e
        and 3
        ld d,'*'
        jr z,.pt
        ld d,' '
.pt:    ld a,d
        call putc
        pop de
        ret

; ---- ajuda (H) ----
ajuda:  call sprfim
        call cala
        call cls
        ld a,$F1
        ld (tcor),a
        ld hl,lz_aj_pt
        ld a,(lingua)
        or a
        jr z,.p
        ld hl,lz_aj_en
.p:     call tela_txt
        xor a
        ld (mq_f),a
        ld (mq_t),a
        call letreiro
        call solta
.l:     call vbl
        ld hl,mq_t
        inc (hl)
        ld a,(hl)
        cp 8
        jr c,.k
        ld (hl),0
        ld hl,mq_f
        inc (hl)
        ld a,(hl)
        cp 50
        jr c,.q
        ld (hl),0
.q:     call letreiro
.k:     call alguma
        jr z,.l
        call solta
        ld a,(jogando)
        or a
        ret z
        call cls                ; volta ao jogo
        call invalida
        call painel
        xor a
        ld (dir),a
        ret
; faixa de cima anda para a esquerda; a de baixo, para a direita
letreiro:
        ld a,$71
        ld (tcor),a
        ld a,(mq_f)
        ld c,0
        call .faixa
        ld a,50
        ld hl,mq_f
        sub (hl)
        cp 50
        jr c,.a
        xor a
.a:     ld c,23
.faixa: ld e,a
        ld b,0
.l:     ld a,e
        cp 50
        jr c,.n
        xor a
.n:     ld e,a
        ld hl,s_letr
        push de
        ld d,0
        add hl,de
        pop de
        ld a,(hl)
        call putc
        inc e
        inc b
        ld a,b
        cp 32
        jr c,.l
        ret

; ---- componentes sem deslocamento (fim de jogo): A = comp, B = col, C = y; D = cor ----
comp_dir:
        ld e,a
        ld a,d
        ld (tmp),a
        ld d,0
        ld hl,comp_h
        add hl,de
        ld a,(hl)
        ld (fg_n),a
        ld hl,comp_ptr
        add hl,de
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
.l:     push hl
        call vaddr
        ex de,hl
        pop hl
        push bc
        ld b,3
.c:     ex de,hl
        call setwr
        ex de,hl
        ld a,(hl)
        out (VDPD),a
        set 5,d
        ex de,hl
        call setwr
        ex de,hl
        ld a,(tmp)
        out (VDPD),a
        res 5,d
        inc hl
        ld a,e
        add a,8
        ld e,a
        djnz .c
        pop bc
        inc c
        push hl
        ld hl,fg_n
        dec (hl)
        pop hl
        jr nz,.l
        ret

; ---- ferro grande (114 linhas a partir de y=48); A = estagio 0..3 (murcha) ----
ferro_g:
        ld (fg_est),a
        xor a
        ld (fg_row),a
        ld hl,fg_seg
.sg:    ld a,(hl)
        or a
        ret z
        ld (fg_n),a
        inc hl
        ld a,(hl)
        ld (fg_hw),a
        inc hl
        push hl
.ln:    call fg_linha
        ld hl,fg_row
        inc (hl)
        ld hl,fg_n
        dec (hl)
        jr nz,.ln
        pop hl
        jr .sg
fg_linha:
        ld hl,linha_buf
        ld b,33
.z:     ld (hl),0
        inc hl
        djnz .z
        ; deslocamento da curva
        ld c,0
        ld a,(fg_row)
        cp 105
        jr c,.cur
        sub 105
        add a,a
        ld c,a
        jr .des
.cur:   cp 46
        jr nc,.des
        ld a,(fg_est)
        or a
        jr z,.des
        ld a,(fg_row)
        rrca
        rrca
        and 31
        ld e,a
        ld d,0
        ld hl,fg_c
        add hl,de
        ld a,(hl)               ; x estagio/3
        ld b,a
        ld a,(fg_est)
        ld e,a
        xor a
.mu:    add a,b
        dec e
        jr nz,.mu
.dv:    cp 3
        jr c,.des
        sub 3
        inc c
        jr .dv
.des:   ld a,128
        add a,c
        ld (fg_cx),a
        ; preenche [cx-hw, cx+hw)
        ld hl,fg_hw
        sub (hl)
        ld c,a
        ld a,(fg_hw)
        add a,a
        ld b,a
.f:     ld a,c
        call pt_lin
        inc c
        djnz .f
        ; riscos pretos: linha, x, largura, altura
        ld a,(fg_liso)          ; na capa o ferro nao faz careta
        or a
        jr nz,.pinta
        ld hl,fg_tr
.t:     ld a,(hl)
        cp 255
        jr z,.pinta
        ld e,a
        inc hl
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(fg_row)
        sub e
        jr c,.t
        cp d
        jr nc,.t
        ld a,(fg_cx)
        add a,c
        ld c,a
.a:     ld a,c
        call pt_apaga
        inc c
        djnz .a
        jr .t
.pinta: ld a,(fg_row)
        ld b,$F1                ; ponta branca
        cp 12
        jr c,.cor
        ld b,$E1                ; metal
        cp 46
        jr c,.cor
        ld b,$A1                ; colar
        cp 51
        jr c,.cor
        ld b,$81                ; cabo da cor do ferro do jogo
        cp 105
        jr c,.cor
        ld b,$E1
.cor:   ld a,b
        ld (tmp),a
        ld (fg_cor2),a
        ld a,(fg_liso)
        or a
        jr nz,.sb
        ld a,(fg_row)           ; nas linhas dos olhos, o miolo do cabo e branco
        sub OLHO_1
        cp OLHO_N
        jr nc,.sb
        ld a,$F1
        ld (fg_cor2),a
.sb:    ld a,(fg_row)
        add a,48
        ld c,a
        ld b,9                  ; colunas 9..22
        call vaddr
        ld de,linha_buf+9
        ld b,14
.w:     call setwr
        ld a,(de)
        out (VDPD),a
        inc de
        set 5,h
        call setwr
        ld a,b                  ; colunas 15 e 16 (pontos 120 a 135): olhos
        cp 8
        jr z,.o
        cp 7
.o:     ld a,(fg_cor2)
        jr z,.pc
        ld a,(tmp)
.pc:    out (VDPD),a
        res 5,h
        ld a,l
        add a,8
        ld l,a
        djnz .w
        ret
pt_lin: push hl
        push de
        ld e,a
        rrca
        rrca
        rrca
        and $1F
        ld l,a
        ld h,0
        ld a,e
        ld de,linha_buf
        add hl,de
        call mascara
        or (hl)
        ld (hl),a
        pop de
        pop hl
        ret
pt_apaga:
        push hl
        push de
        ld e,a
        rrca
        rrca
        rrca
        and $1F
        ld l,a
        ld h,0
        ld a,e
        ld de,linha_buf
        add hl,de
        call mascara
        cpl
        and (hl)
        ld (hl),a
        pop de
        pop hl
        ret

; ---- fim de jogo ----
perdeu: xor a
        ld (jogando),a
        ld (rep_id),a
        ld (msg_t),a
        call sprfim
        call vidas_des
        call limpa_campo
        call cala
        ld a,6
        call fala
        ld a,110
        call espera_q
        ld a,$F1
        ld (tcor),a
        ld hl,(t_fim)
        ld c,0
        call printc
        ; sorteia a animacao: nunca a mesma da vez anterior
        call sorteia
        and 1
        inc a
        ld hl,z_tipo
        add a,(hl)
.m:     cp 3
        jr c,.ok
        sub 3
        jr .m
.ok:    ld (hl),a
        xor a
        ld (z_est),a
        ld (z_fase),a
        ld hl,z_y0
        ld de,z_y
        ld bc,8
        ldir
        ld hl,z_col
        ld de,z_xc
        ld c,8
        ldir
        call ferro_g
        ld a,45
        call espera_q
        ; tres "fue" tristes
        ld a,112
        call fue_curta
        ld a,128
        call fue_curta
        ; o ultimo com vibrato
        ld a,(z_tipo)
        or a
        ld a,3
        call z,murcha
        ld a,30
        ld (cont_p),a
.v:     ld a,(cont_p)
        and 7
        ld e,a
        ld d,0
        ld hl,vibra
        add hl,de
        ld a,148
        add a,(hl)
        ld bc,$0500
        call som
        ld a,5
        call espera_q
        ld hl,cont_p
        dec (hl)
        jr nz,.v
        call solta
        ; fumaca (sprites 16..23) e componentes
        ld hl,fu_y
        ld b,8
        ld a,14
.i:     ld (hl),a
        add a,4
        inc hl
        djnz .i
.anim:  call vbl
        ld hl,quadro
        inc (hl)
        ld a,(hl)
        and 7
        jr nz,.k
        ld hl,z_fase
        inc (hl)
        ld a,(z_tipo)
        or a
        call nz,z_comps
.k:     call fumaca
        ld a,(quadro)
        and 1
        jr nz,.anim
        ld a,7
        call linha
        bit 2,a
        jp z,sair
        call alguma
        jr z,.anim
        call solta
        jp novo_jogo
vibra:  db 0,3,5,3,0,253,251,253
fue_curta:
        push af
        ld a,(z_tipo)
        or a
        jr nz,.n
        ld hl,z_est
        inc (hl)
        ld a,(hl)
        call ferro_g
.n:     pop af
        ld bc,$1600
        push af
        add a,34
        ld b,3
        call som
        pop af
        push af
        add a,12
        ld b,3
        ld a,3
        call espera_q
        pop af
        ld bc,$1300
        call som
        ld a,37
        jp espera_q
murcha: ld a,3
        jp ferro_g
fumaca: ld a,(z_tipo)           ; 0: so depois de murchar
        ld a,8
        ld (z_i),a
.l:     dec a
        ld (z_i),a
        ld e,a
        ld d,0
        ld hl,fu_y
        add hl,de
        ld a,(hl)
        sub 2
        jr c,.novo
        cp 6
        jr nc,.ok
.novo:  ld a,44
.ok:    ld (hl),a
        ld c,a
        call sorteia
        and 7
        add a,112
        ld b,a
        ld a,(z_est)
        cp 3
        jr c,.s
        ld a,b
        add a,40                ; ponta caida
        ld b,a
.s:     ld a,(z_i)
        and 3
        add a,a
        add a,a
        add a,b
        ld b,a
        ld de,PAT_FUMO*256+14
        ld a,(z_i)
        add a,12
        call sprset
        ld a,(z_i)
        or a
        jr nz,.l
        ret
z_comps:
        ld a,7
.l:     ld (z_i),a
        ld e,a
        ld d,0
        ld hl,z_col
        add hl,de
        ld b,(hl)
        ld hl,z_y
        add hl,de
        ld a,(z_tipo)
        cp 2
        jr z,.danca
        ; caindo
        push bc
        push de
        ld c,(hl)
        ld a,c
        or a
        jr z,.pi
        push hl
        call z_apaga
        pop hl
        ld a,(hl)
        add a,6
        cp 136
        jr c,.p2
.pi:    ld a,14
.p2:    ld (hl),a
        pop de
        pop bc
        jr .des
.danca: push bc
        push de
        ld c,(hl)
        ld a,c
        or a
        call nz,z_apaga
        pop de
        pop bc
        ld hl,z_y0
        add hl,de
        ld a,(z_fase)
        add a,e
        rrca
        ld a,(hl)
        jr nc,.sem
        sub 6
.sem:   ld hl,z_y
        add hl,de
        ld (hl),a
        ld a,(z_fase)
        add a,e
        and 2
        jr z,.des
        inc b
.des:   ld hl,z_y
        add hl,de
        ld c,(hl)
        ld hl,z_xc
        add hl,de
        ld (hl),b
        ld hl,cor_z
        add hl,de
        ld a,(hl)
        push af
        ld hl,z_n
        add hl,de
        ld a,(hl)
        cp 3                    ; o LED pisca
        jr nz,.nl
        ld a,(z_fase)
        and 4
        ld a,3
        jr z,.nl
        ld a,13
.nl:    pop de
        call comp_dir
        ld a,(z_i)
        dec a
        jp p,.l
        ret
; apaga o componente E (C = y antigo)
z_apaga:
        ld hl,z_xc
        add hl,de
        ld b,(hl)
        ld e,19
.l:     call vaddr
        push bc
        ld bc,3*8
        call .z
        pop bc
        inc c
        dec e
        jr nz,.l
        ret
.z:     ld b,3
.w:     call setwr
        xor a
        out (VDPD),a
        ld a,l
        add a,8
        ld l,a
        djnz .w
        ret
cor_z:  db $91,$B1,$71,$31,$D1,$A1,$51,$F1
