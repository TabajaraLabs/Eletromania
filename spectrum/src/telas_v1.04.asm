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

; capa: recebe os bytes na ordem da tela (uma coluna de 6144 pontos + 768 cores)
sink_capa:
        ld hl,(cor_end)
        ld (hl),a
        inc hl
        ld (cor_end),hl
        ret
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
fala_txt:
        ld hl,fr_pt
        ld c,a
        ld a,(lingua)
        or a
        jr z,.p
        ld hl,fr_en
.p:     ld a,c
        or a
        ret z
        ld e,a
        xor a
        ld bc,2000
.l:     cpir
        dec e
        jr nz,.l
        ret

; ---- capa ----
titulo: call cala
        ld a,12*4
        ld (nspr),a
        call sprfim
        call cls
        ld hl,$4000
        ld (cor_end),hl
        ld hl,lz_capa           ; com as cores apagadas (cls deixa branco no preto) aparece ao final
        ld ix,sink_capa
        call descomp
        ld a,$47
        ld (tcor),a
        call solta
        xor a
        call voz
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
.t:     TECLA $BF,4             ; H
        jr nz,.n
        call ajuda
        jr titulo
.n:     call alguma
        jr z,.l
        jp solta

; ---- menu ----
menu:   call idioma
.r:     call cls
        ld a,$46
        ld (tcor),a
        ld hl,lz_menu_pt
        ld a,(lingua)
        or a
        jr z,.p
        ld hl,lz_menu_en
.p:     call tela_txt
.ctl:   ld a,$45
        ld (tcor),a
        ld c,20
        ld hl,s_lin
        call printc
        ld a,$44
        ld (tcor),a
        ld hl,s_jog_pt
        ld a,(lingua)
        or a
        jr z,.j
        ld hl,s_jog_en
.j:     ld c,22
        call printc
        call mostra_som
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
.k:     TECLA $FB,2             ; E
        jr nz,.n1
        ld a,1
        jr .lg
.n1:    TECLA $BF,4             ; H
        jr nz,.n3
        call ajuda
        jp .r
.n3:    TECLA $DF,0             ; P
        jr nz,.n4
        xor a
.lg:    ld (lingua),a
        call idioma
        jp .r
.n4:    TECLA $FD,1             ; S: som
        jr nz,.n5
        call troca_som
        call mostra_som
        call solta
        jr .l
.n5:    TECLA $BF,0             ; ENTER
        jr z,.joga
        call entrada
        ld a,(inp)
        bit 4,a                 ; SYMBOL + Q: volta para a capa
        jr z,.n6
        call solta
        call titulo
        jp .r
.n6:    bit 2,a
        jp z,.l
.joga:  call solta
        ld a,(frame)
        xor $A7
        or 1
        ld (rnd),a
        ret
; linha 21: maquina encontrada e saida de som
mostra_som:
        ld c,21
        call limlin
        call maq_nome
        ld de,txt_lin
        call .copia
        ld a,(modo)
        add a,a
        ld c,a
        ld b,0
        ld hl,tb_som
        ld a,(lingua)
        or a
        jr z,.p
        ld hl,tb_som_en
.p:     add hl,bc
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        call .copia
        xor a
        ld (de),a
        ld a,$45
        ld (tcor),a
        ld hl,txt_lin
        ld c,21
        jp printc
.copia: ld a,(hl)
        or a
        ret z
        ld (de),a
        inc hl
        inc de
        jr .copia
tb_som: dw so0,so1,so2
tb_som_en: dw so0,so1,so3
so0:    db ", beeper",0
so1:    db ", AY",0
so2:    db ", sem som",0
so3:    db ", silent",0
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
        ld a,$41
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
        ld a,$47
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
        ld a,$45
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
        ld hl,comp_hd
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
        push hl
        push bc                 ; cores: 3 colunas, todas as linhas de celulas que ele toca
        ld a,(fg_n)
        dec a
        add a,c
        and $F8
        ld e,a
.co:    push bc
        call vatr
        ld a,(tmp)
        ld (hl),a
        inc l
        ld (hl),a
        inc l
        ld (hl),a
        pop bc
        ld a,c
        and $F8
        cp e
        jr z,.cf
        ld a,c
        add a,8
        ld c,a
        jr .co
.cf:    pop bc
        call vaddr
        pop de                  ; DE = desenho, HL = tela
.l:     push hl
        ld a,(de)
        ld (hl),a
        inc de
        inc l
        ld a,(de)
        ld (hl),a
        inc de
        inc l
        ld a,(de)
        ld (hl),a
        inc de
        pop hl
        BAIXO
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
        add a,48
        ld c,a
        ld b,9                  ; colunas 9..22
        call vaddr
        ld de,linha_buf+9
        ld b,14
.w:     ld a,(de)
        ld (hl),a
        inc de
        inc l
        djnz .w
        ld a,c
        and 7
        ret nz
        ld a,(fg_row)           ; uma cor por linha de celulas
        rrca
        rrca
        rrca
        and $1F
        ld hl,fg_cor
        call tab
        ld d,a
        ld b,9
        call vatr
        ld b,14
.y:     ld (hl),d
        inc l
        djnz .y
        ld a,(fg_liso)
        or a
        ret nz
        ld a,(fg_row)           ; os olhos: miolo branco, nas colunas 15 e 16
        cp OLHO_1
        ret nz
        ld b,15
        call vatr
        ld (hl),$47
        inc l
        ld (hl),$47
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
        ld a,$47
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
        ld a,NSPR*4
        ld (nspr),a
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
        call entrada
        ld a,(inp)
        bit 4,a
        jp nz,sair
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
        cp 11                   ; antes do titulo, para nao apagar as letras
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
        ld de,PAT_FUMO*256+7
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
        call .z
        pop bc
        inc c
        dec e
        jr nz,.l
        ret
.z:     xor a
        ld (hl),a
        inc l
        ld (hl),a
        inc l
        ld (hl),a
        ret
cor_z:  db $42,$46,$45,$44,$43,$46,$45,$47
