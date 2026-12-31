; ================= integrados, desafio, raios, passantes, chefoes =================
; ---- circuitos integrados ----
; tipo 3..6 -> t = tipo-3
prepara_chips:
        sub 3
        ld (ct),a
        ld hl,ch_q
        call tab
        ld (nchip),a
        ld (restam),a
        ld hl,ch_h
        add hl,de
        ld a,(hl)
        ld (chh),a
        ld (gh),a
        ld b,a
        ld a,155
        sub b
        ld (lim_d),a
        ld hl,ch_wu
        add hl,de
        ld a,(hl)
        ld (gwu),a
        inc a
        ld (cw),a
        ld hl,ch_n
        add hl,de
        ld a,(hl)
        ld (cn),a
        add a,a
        ld (pernas2),a
        add a,a
        ld (largp),a
        ld c,a
        ld a,253
        sub c
        ld (xmax),a
        ld hl,ch_sh
        add hl,de
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (chsh),hl
        call desenha_arte       ; chip_tmp
        ld a,(nchip)
        ld b,a
        xor a
        ld (idx),a
.l:     push bc
        ld hl,chip_tmp
        ld a,(idx)
        call buf_chip           ; DE
        ld c,2
        call gera
        ld a,(idx)
        call chip_pos
        call a_vivo
        ld (hl),1
        ld hl,falta
        call arr
        ld a,(pernas2)
        ld (hl),a
        call perna_base         ; HL = vetor de pernas
        ld b,40
.p:     ld (hl),1
        inc hl
        djnz .p
        call desenha_chip
        ld hl,idx
        inc (hl)
        pop bc
        djnz .l
        ret
; A = chip -> DE = buffer dos deslocamentos
buf_chip:
        push hl
        ld hl,WBUF
        or a
        jr z,.f
        ld de,(chsh)
        ex de,hl
        add hl,hl
        add hl,hl
        add hl,hl
        ex de,hl
.l:     add hl,de
        dec a
        jr nz,.l
.f:     ex de,hl
        pop hl
        ret
chip_pos:                       ; A = chip (= idx)
        ld hl,tab_cx
        call tab
        call a_resx
        ld (hl),a
        ld hl,tab_cd
        add hl,de
        ld a,(hl)
        ld hl,cdir
        call arr
        ld (hl),a
        ld a,(ct)
        ld b,a
        add a,a
        add a,b
        add a,e
        ld e,a
        ld hl,cyt_t
        add hl,de
        ld a,(hl)
        ld hl,cyt
        call arr
        ld (hl),a
        call a_resy
        ld (hl),a
        call a_ny
        ld (hl),0
        ret
perna_base:
        ld a,(idx)
        ld b,a
        add a,a
        add a,a
        add a,b
        add a,a
        add a,a
        add a,a                 ; *40
        ld e,a
        ld d,0
        ld hl,perna
        add hl,de
        ret

; desenha a arte do chip (sem deslocamento) em chip_tmp
desenha_arte:
        ld hl,chip_tmp
        ld de,chip_tmp+1
        ld bc,11*25-1
        ld (hl),0
        ldir
        ld a,(cn)
        ld b,a
        ld c,2                  ; x da 1a perna
.pn:    push bc
        ld b,2
        call .perna
        ld a,(chh)
        sub 4
        ld b,a
        call .perna
        pop bc
        ld a,c
        add a,4
        ld c,a
        djnz .pn
        ld a,(largp)
        ld e,a                  ; E = largura
        ld b,5
        call .barra
        ld a,(chh)
        sub 5
        ld b,a
        call .barra
        ld b,6
.lad:   ld c,1
        call ponto
        ld c,e
        call ponto
        ld a,(ct)
        cp 1
        jr z,.fino
        ld c,2
        call ponto
        ld c,e
        dec c
        call ponto
.fino:  inc b
        ld a,(chh)
        sub 5
        cp b
        jr nz,.lad
        ; ponto do pino 1
        ld a,(ct)
        cp 1
        jr nz,.gr
        ld b,17
        ld c,5
        call .dot
        jr .nome
.gr:    or a
        ret z                   ; o de 8 pinos nao tem marca
        ld a,(chh)
        srl a
        dec a
        ld b,a
        ld c,6
        call .dot
.nome:  ld a,(ct)
        cp 1
        jr z,.n4017
        ld hl,nome_sp
        cp 2
        jr z,.e
        ld hl,nome_65
.e:     ld a,(hl)               ; x inicial
        inc hl
        ld (tx),a
.c:     ld a,(hl)
        inc hl
        or a
        ret z
        push hl
        call glifo
        ld b,9
.lin:   ld a,(hl)
        inc hl
        push hl
        ld d,a
        srl a
        or d
        ld d,a
        ld a,(tx)
        ld c,a
.bit:   sla d
        call c,ponto
        inc c
        ld a,d
        or a
        jr nz,.bit
        pop hl
        inc b
        ld a,b
        cp 16
        jr nz,.lin
        pop hl
        ld a,(tx)
        add a,7
        ld (tx),a
        jr .c
.n4017: ld hl,mini4017
        ld b,9
.m1:    ld c,5
        ld d,(hl)
        inc hl
        call .b8
        ld d,(hl)
        inc hl
        call .b8
        ld d,(hl)
        inc hl
        call .b8
        inc b
        ld a,b
        cp 14
        jr nz,.m1
        ret
.b8:    ld a,8
.b9:    sla d
        call c,ponto
        inc c
        dec a
        jr nz,.b9
        ret
.dot:   call ponto
        inc c
        call ponto
        inc b
        call ponto
        dec c
        jp ponto
.perna: ld a,3
.pp:    call ponto
        inc c
        call ponto
        dec c
        inc b
        dec a
        jr nz,.pp
        ret
.barra: ld c,1
        ld d,e
.br:    call ponto
        inc c
        dec d
        jr nz,.br
        ret
; liga o ponto (C = x, B = linha) em chip_tmp
ponto:  push af
        push hl
        push de
        ld a,b
        ld e,a
        ld d,0
        ld a,(gwu)
        ld hl,0
.m:     add hl,de
        dec a
        jr nz,.m
        ld a,c
        rrca
        rrca
        rrca
        and $1F
        ld e,a
        add hl,de
        ld de,chip_tmp
        add hl,de
        ld a,c
        call mascara
        or (hl)
        ld (hl),a
        pop de
        pop hl
        pop af
        ret
; A = x -> A = mascara do ponto
mascara:
        push bc
        and 7
        inc a
        ld b,a
        ld a,1
.l:     rrca
        djnz .l
        pop bc
        ret

desenha_chip:                   ; chip idx
        ld a,(idx)
        call buf_chip
        ld hl,(chsh)
        ld (shsize),hl
        ex de,hl
        push hl
        call g_resx
        ld (cur_x),a
        pop hl
        call setx
        call chip_geo
        ; cores: pernas cinza, corpo colorido
        ld a,(ct)
        add a,a
        add a,a
        ld e,a
        ld a,(idx)
        add a,e
        ld hl,cor_chip
        call tab
        ld (bk_cor),a
        ld a,5
        ld (bk_ini),a
        ld a,(chh)
        sub 4
        ld (bk_fim),a
        jp obj
chip_geo:
        call g_resy
        ld (by),a
        ld a,(chh)
        ld (bh),a
        ld a,(cw)
        ld (bw),a
        ret
apaga_chip:
        call chip_geo
        jp apaga_obj

chips:  ld a,(par)
.cm1:   ld hl,nchip
        cp (hl)
        jp nc,.ca0
        ld (idx),a
        call g_vivo
        or a
        jp z,.cm4
        ld a,(nf)
        ld (passos),a
.cmp:   call g_resx
        and $20
        jr z,.n0
        ld a,12
.n0:    ld c,a
        call a_ny
        ld a,(hl)
        cp c
        jr z,.plano
        jr c,.sobe
        dec (hl)
        jr .cm2
.sobe:  inc (hl)
        jr .cm2
.plano: call ci_passo
        ld a,(forca)
        cp 2
        jr c,.cm2
        jr nz,.ex
        ld a,(tq)
        and 4
        jr z,.cm2
.ex:    call ci_passo
.cm2:   ld hl,passos
        dec (hl)
        jr nz,.cmp
.cm3:   ld hl,cyt
        call arr
        ld a,(desce)
        add a,(hl)
        call a_ny
        add a,(hl)
        call volta_y
        ld (ny_t),a
        call a_resy
        sub (hl)
        jr nc,.a1
        neg
.a1:    cp 20
        call nc,apaga_chip
        call a_resy
        ld a,(ny_t)
        ld (hl),a
        call desenha_chip
        call bate_ci
.cm4:   ld a,(idx)
        add a,2
        jp .cm1
.ca0:   xor a                   ; acerto: testa todos, todo quadro
.ca1:   ld hl,nchip
        cp (hl)
        jp nc,fim
        ld (idx),a
        ld a,(tiro_on)
        or a
        jp z,fim
        call g_vivo
        or a
        jp z,.ca9
        call a_resy
        ld b,(hl)
        ld a,(chh)
        sub 2
        add a,b
        ld hl,tiro_y
        cp (hl)
        jp c,.ca9
        ld a,(hl)
        add a,5
        cp b
        jp c,.ca9
        call a_resx
        ld b,(hl)
        ld a,(tiro_x)
        add a,9
        jr c,.ca9
        sub b
        jr c,.ca9
        ld hl,largp
        cp (hl)
        jr nc,.ca9
        rrca
        rrca
        and $3F
        ld (col),a
        call tira_perna
        call acertou
        ld hl,falta
        call arr
        dec (hl)
        jr nz,.v
        call a_vivo
        ld (hl),0
        ld hl,restam
        dec (hl)
        call apaga_chip
        ld a,4
        call fala
        call pontua
        jr .ca9
.v:     call a_keyx
        ld (hl),255
        call desenha_chip
.ca9:   ld a,(idx)
        inc a
        jp .ca1

; tira a perna mais proxima da coluna col (primeiro as de baixo)
tira_perna:
        xor a
        ld (lado),a
.t1:    xor a
        ld (dist),a
.t2:    ld a,(col)
        ld hl,dist
        sub (hl)
        jr c,.t3
        call .tem
        jr nz,.achou
.t3:    ld a,(col)
        ld hl,dist
        add a,(hl)
        ld hl,cn
        cp (hl)
        jr nc,.t4
        call .tem
        jr nz,.achou
.t4:    ld hl,dist
        inc (hl)
        ld a,(cn)
        ld c,a
        ld a,(hl)
        cp c
        jr c,.t2
        ld hl,lado
        inc (hl)
        ld a,(hl)
        cp 2
        jr c,.t1
        ret
.tem:   ld (kk),a
        ld c,a
        ld a,(lado)
        or a
        ld a,c
        jr z,.t5
        ld hl,cn
        add a,(hl)
.t5:    ld c,a
        call perna_base
        ld e,c
        ld d,0
        add hl,de
        ld a,(hl)
        or a
        ret
.achou: ld (hl),0
        ld a,(lado)
        or a
        ld a,2
        jr nz,.l1
        ld a,(chh)
        sub 4
.l1:    ld (lini),a
        ld a,(kk)
        add a,a
        add a,a
        add a,4
        call .coluna
        ld a,(kk)
        add a,a
        add a,a
        add a,5
; apaga o ponto x=A (linhas lini..lini+2) nos 8 deslocamentos
.coluna:
        ld (pix),a
        ld a,(idx)
        call buf_chip
        ld (ptr_d),de
        xor a
        ld (ss),a
.s:     ld a,(pix)
        ld hl,ss
        add a,(hl)
        ld c,a                  ; x no deslocamento
        ld hl,(ptr_d)
        ld a,(cw)
        ld e,a
        ld d,0
        ld a,(lini)
        ld b,a
.m:     add hl,de
        djnz .m
        ld a,c
        rrca
        rrca
        rrca
        and $1F
        add a,l
        ld l,a
        jr nc,.z
        inc h
.z:     ld a,c
        call mascara
        cpl
        ld c,a
        ld b,3
.r:     ld a,(hl)
        and c
        ld (hl),a
        add hl,de
        djnz .r
        ld hl,(ptr_d)
        ld de,(chsh)
        add hl,de
        ld (ptr_d),hl
        ld hl,ss
        inc (hl)
        ld a,(hl)
        cp 8
        jr c,.s
        ret

ci_passo:
        ld hl,cdir
        call arr
        ld a,(hl)
        or a
        ret z
        call a_resx
        jp m,.esq
        ld a,(xmax)
        ld c,a
        ld a,(hl)
        cp c
        jr nc,.vira
        inc (hl)
        ret
.vira:  ld hl,cdir
        call arr
        ld (hl),$FF
        ret
.esq:   ld a,(hl)
        or a
        jr z,.d
        dec (hl)
        ret
.d:     ld hl,cdir
        call arr
        ld (hl),1
        ret

; ---- esponja: limpa a ponta do ferro entre as fases ----
esponja:
        ld a,(ferro_x)
        cp 20
        jr nc,.a
        ld a,20
.a:     cp 232
        jr c,.b
        ld a,232
.b:     ld (ferro_x),a
        call limpa_campo
        call ferro_des
        ld a,(ferro_x)
        sub 12
        ld (esx),a
        ld a,2
        ld (edir),a
        ld a,72
        ld (econt),a
.l:     call vbl
        ld a,(edir)
        ld hl,esx
        add a,(hl)
        ld (hl),a
        ld b,a
        ld c,135
        ld de,PAT_ESP0*256+$46
        ld a,10
        call sprset
        ld a,(esx)
        add a,16
        ld b,a
        ld c,135
        ld de,PAT_ESP1*256+$46
        ld a,11
        call sprset
        call sorteia
        and 127
        add a,40
        ld bc,$0214
        call som                ; "tsss"
        ld hl,econt
        dec (hl)
        ld a,(hl)
        and 15
        cp 12
        jr nz,.e
        ld a,(edir)
        neg
        ld (edir),a
.e:     ld a,(econt)
        or a
        jr nz,.l
        ld a,20
        call espera_q
        ld a,10
        ld b,2
        jp sprof

; ---- depois de uma fase vencida ----
proxima:
        ld a,(onda)
        or a
        jp z,nova_onda
.r:     cp NONDAS
        jr c,.s
        sub NONDAS
        jr .r
.s:     or a
        jp z,chefe_ini
        ld a,(onda)
.t:     cp 3
        jr c,.u
        sub 3
        jr .t
.u:     or a
        jp nz,nova_onda
        ld a,7
        call fala
        ld a,2
        call musica
        ld a,1
        ld (desafio),a
        ld (espera),a
        xor a
        ld (tiro_on),a
        ld (ep_on),a
        ld (ep_msg),a
        ld (batidas),a
        ld a,28
        ld (bat),a
        call barra
        ld hl,q_on
        ld b,NQ
.q:     ld (hl),0
        inc hl
        djnz .q
        ld hl,1100
        ld (resta),hl
        ld a,1                  ; a primeira peca abre um ciclo
        ld (q_ciclo),a
        ld (q_ant),a
        xor a
        ld (q_ate),a
        call q_gera
        ld a,$46
        ld (tcor),a
        ld hl,(t_des)
        ld c,10
        call printc
        ld a,90
        call espera_q
        jp limpa_campo

; gera os 8 deslocamentos das 5 pecas do desafio
q_gera: xor a
        ld (z_i),a
.l:     ld hl,q_comp
        call tab
        ld (tmp),a
        ld a,(z_i)              ; o buffer e o da posicao na lista, nao o numero da peca
        call q_buf
        ld a,(tmp)
        call gera_comp
        ld hl,z_i
        inc (hl)
        ld a,(hl)
        cp 5
        jr c,.l
        ret
; A = peca -> DE = buffer (608 bytes cada)
q_buf:  ld hl,WBUF
        ld de,608
        or a
        jr z,.f
.l:     add hl,de
        dec a
        jr nz,.l
.f:     ex de,hl
        ret

; um quadro do desafio: pecas caindo, so desviar
chuva:  ld hl,(resta)
        ld a,h
        or l
        jp z,.ch0
        dec hl
        ld a,(nf)
        dec a
        jr z,.r1
        ld a,h
        or l
        jr z,.r1
        dec hl
.r1:    ld (resta),hl
        ld a,h
        or a
        jr nz,.n1
        ld a,l
        cp 170
        jp c,.ch0
.n1:    ld hl,espera
        ld a,(nf)
        ld c,a
        ld a,(hl)
        sub c
        ld (hl),a
        jr z,.nas
        jp nc,.ch0
.nas:   call sorteia
        and 1
        ld c,a
        ld a,(forca)
        ld hl,tb_q
        call tab
        add a,c
        ld (espera),a
        ld hl,q_on
        ld b,0
.f:     ld a,(hl)
        or a
        jr z,.nasce
        inc hl
        inc b
        ld a,b
        cp NQ
        jr c,.f
        jp .ch0
.nasce: ld a,b
        ld (idx),a
; Regra (a mesma do Apple II 1.54): as pecas nascem em ciclos de 4. A terceira cai na coluna em que
; o ferro estava no comeco do ciclo; as outras ficam a 40 pontos ou mais dela, e assim sobra uma
; passagem de cada lado (junto da borda, as duas do lado de dentro). Parado, passam 3 e a 4a pega.
        ld hl,q_ciclo
        dec (hl)
        jr nz,.na1
        ld (hl),4
        ld a,(q_de)             ; a faixa do ciclo anterior ainda vale para a 1a peca
        ld (q_de+1),a
        ld a,(q_ate)
        ld (q_ate+1),a
        ld a,(ferro_x)          ; centro da peca = centro do ferro
        sub 3
        jr nc,.a1
        xor a
.a1:    ld (q_alvo),a
        ld e,a
        ld b,40
        cp 212                  ; perto da borda direita: as duas passagens a esquerda
        jr c,.a2
        ld b,68
.a2:    sub b
        jr nc,.a3
        xor a
.a3:    ld (q_de),a
        ld a,e
        ld b,40
        cp 25                   ; perto da borda esquerda: as duas a direita
        jr nc,.a4
        ld b,68
.a4:    add a,b
        jr nc,.a5
        ld a,255
.a5:    ld (q_ate),a
.na1:   ld a,(q_alvo)
        ld c,a
        ld a,(q_ciclo)
        cp 2
        jr z,.na6
        ld a,20                 ; as outras: lugar sorteado, ate achar um que sirva
        ld (raias),a
        call sorteia
.na2:   ld c,a
        cp 237                  ; inteira na tela
        jr nc,.na5
        ld hl,(q_de)            ; L = de, H = de do ciclo anterior
        ld de,(q_ate)
        cp l
        jr c,.b1
        cp e
        jr c,.na5
.b1:    ld a,(q_ciclo)
        cp 4
        jr nz,.b2
        ld a,c
        cp h
        jr c,.b2
        cp d
        jr c,.na5
.b2:    ld b,NQ                 ; outra peca logo abaixo?
        ld de,0
.na3:   ld hl,q_on
        add hl,de
        ld a,(hl)
        or a
        jr z,.na4
        ld hl,q_y
        add hl,de
        ld a,(hl)
        cp 28
        jr nc,.na4
        ld hl,q_x
        add hl,de
        ld a,(hl)
        sub c
        jr nc,.b3
        neg
.b3:    cp 28                   ; encosta
        jr c,.na5
.na4:   inc e
        djnz .na3
        jr .na6
.na5:   ld a,c
        add a,37
        ld hl,raias
        dec (hl)
        jr nz,.na2
        jp .ch0
.na6:   ld a,c
        call a_q_x
        ld (hl),a
        call a_q_y
        ld (hl),0
        call sorteia
        and 3
        call a_q_t
        ld (hl),a
        call a_q_on
        ld (hl),1
        call a_keyx
        ld (hl),255
.ch0:   ld a,(nf)               ; cada peca anda volta sim, volta nao: desce pelo tempo das duas
        ld hl,q_ant
        ld b,(hl)
        ld (hl),a
        add a,b
        add a,a
        ld (q_passo),a
        ld a,(quadro)
        and 1
.ch1:   ld (idx),a
        call g_q_on
        or a
        jp z,.ch8
        xor a
        ld (q_d),a
        call g_q_y
        cp 1
        sbc a,a
        ld (q_novo),a           ; primeira vez na tela
        ld a,(hl)
        cp 141
        jp nc,.ch5
        ld b,a
        ld a,(q_passo)
        add a,b
        cp 142
        jr c,.q4
        ld a,141                ; nao pula a altura do ferro
.q4:    ld c,a                  ; na altura do ferro?
        sub (hl)
        ld (q_d),a              ; quanto desceu
        ld (hl),c
        call a_q_t
        ld e,(hl)
        ld d,0
        ld hl,qhit
        add hl,de
        ld a,c
        cp (hl)
        jr c,.ch3
        call a_q_x
        ld a,(ferro_x)
        ld c,a
        ld a,(hl)
        add a,3
        sub c
        jr nc,.p
        neg
.p:     cp 13
        jr nc,.ch3
        ld hl,batidas
        inc (hl)
        ld hl,apanhou
        inc (hl)
        ld a,120
        ld bc,$0C80
        call som
        ld a,(batidas)
        dec a
        cp 5
        jr c,.p2
        ld a,4
.p2:    ld e,a
        ld d,0
        ld hl,dano
        add hl,de
        ld a,(bat)
        sub (hl)
        jr nc,.p3
        xor a
.p3:    ld (bat),a
        call barra
        ld a,(bat)
        or a
        jr nz,.ch5
        jp morreu
.ch3:   call q_pinta
        jr .ch8
.ch5:   call a_q_on
        ld (hl),0
        call q_apaga
.ch8:   ld a,(idx)
        add a,2
        cp NQ
        jp c,.ch1
        call ferro_ja
        ld hl,(resta)
        ld a,h
        or l
        jp nz,laco
        ld hl,q_on
        ld b,NQ
.v:     ld a,(hl)
        or a
        jp nz,laco
        inc hl
        djnz .v
        call bonus
        call subir
        call limpa_campo
        call nova_onda
        jp laco

; desenho das pecas que caem (obj apaga so o que elas desceram)
q_geo:  call a_q_t
        ld a,(hl)
        ld (tmp),a
        ld hl,q_comp
        call tab
        ld hl,comp_hd
        call tab
        ld (bh),a
        ld a,4
        ld (bw),a
        ret
q_pinta:
        call q_geo
        ld a,(tmp)
        cp 2                    ; LED caindo tambem pisca
        jr nz,.n
        ld a,(tq)
        and $20
        ld a,2
        jr z,.n
        ld a,4
.n:     ld (tmp),a
        ld hl,q_comp
        call tab
        ld c,a
        ld a,(idx)
        and 2
        rrca
        ld e,a
        ld a,c
        call cores_comp
        ld a,(bh)
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        ld (shsize),hl
        ld a,(tmp)
        call q_buf
        push de
        ld a,(k_comp)
        ld hl,comp_topo
        call tab
        call a_q_y
        add a,(hl)
        ld (by),a
        call g_q_x
        pop hl
        call setx
        jp obj
q_apaga:
        call q_geo
        jp apaga_obj

; bateria esgotada no desafio
morreu: ld a,40
        call espera_q
        ld a,90
        ld bc,$1E05
        call som
        ld a,40
        call espera_q
        ld hl,vidas
        dec (hl)
        jp z,perdeu
        call descer_nivel
        ld a,28
        ld (bat),a
        call barra
        call vidas_des
        call limpa_campo
        call nova_onda
        jp laco

; ---- raios: os componentes atiram curto-circuito no ferro (sprites 3..6) ----
raio_zera:
        push hl
        push bc
        ld hl,ra_on
        ld b,NRAIO
.l:     ld (hl),0
        inc hl
        djnz .l
        xor a
        ld (ra_inv),a
        ld a,90
        ld (ra_esp),a
        ld a,3
        ld b,4
        call sprof
        pop bc
        pop hl
        ret
raios:  ld a,(ra_inv)
        ld hl,nf
        sub (hl)
        jr nc,.z0
        xor a
.z0:    ld (ra_inv),a
.z:     ld a,NRAIO-1
.l:     ld (ra_i),a
        ld hl,ra_on
        call tab
        or a
        jr z,.px
        ld hl,ra_y
        add hl,de
        ld a,(nf)
        ld c,a
        add a,a
        add a,c
        add a,(hl)
        ld (hl),a
        cp 150
        jr nc,.fimr
        cp 139
        jr c,.pinta
        ld a,(ra_inv)
        or a
        jr nz,.pinta
        ld hl,ra_x
        add hl,de
        ld a,(ferro_x)
        ld c,a
        ld a,(hl)
        sub c
        jr nc,.pos
        cp $FD
        jr nc,.dano
        jr .pinta
.pos:   cp 14
        jr nc,.pinta
.dano:  call .some
        ld a,30
        ld (ra_inv),a
        ld (apanhou),a
        ld a,120
        ld bc,$0C80
        call som
        ld a,(bat)
        sub 4
        jr nc,.d1
        xor a
.d1:    ld (bat),a
        call barra
        jr .px
.fimr:  call .some
        jr .px
.pinta: ld hl,ra_x
        add hl,de
        ld b,(hl)
        ld hl,ra_y
        add hl,de
        ld c,(hl)
        ld a,(quadro)           ; pisca amarelo/ciano
        and 4
        ld a,$46
        jr z,.cr
        ld a,$45
.cr:    ld e,a
        ld d,PAT_RAIO
        ld a,(ra_i)
        add a,3
        call sprset
.px:    ld a,(ra_i)
        dec a
        jp p,.l
        jr .nasce
.some:  ld a,(ra_i)
        ld e,a
        ld d,0
        ld hl,ra_on
        add hl,de
        ld (hl),0
        add a,3
        ld b,1
        jp sprof
.nasce: ld hl,nf
        ld a,(ra_esp)
        sub (hl)
        ld (ra_esp),a
        jr z,.nq
        ret nc
.nq:
        ld b,0                  ; quantos ao mesmo tempo: 1, depois 2 e 3
        ld a,(forca)
        or a
        jr z,.q
        ld a,(onda)
        cp 6
        jr c,.q
        inc b
        cp 18
        jr c,.q
        inc b
.q:     ld e,b
        ld d,0
        ld hl,ra_on
        add hl,de
.q1:    ld a,(hl)
        or a
        jr z,.quem
        dec hl
        dec b
        jp p,.q1
        ld a,1
        ld (ra_esp),a
        ret
.quem:  ld a,b
        ld (ra_i),a
        ld a,(ferro_x)
        add a,8
        jr nc,.al
        ld a,255
.al:    ld (ra_alvo),a
        ld a,(chefe)
        or a
        jr z,.q0
        ld a,(ra_alvo)          ; boss: sai de baixo dele
        ld hl,b_x0
        cp (hl)
        jr c,.q3
        ld hl,b_x1
        cp (hl)
        jr nc,.q3
        ld a,(b_base)
        cp 119
        jr c,.q4
        ld a,119
.q4:    ld c,a
        ld a,(ra_alvo)
        jp .cria
.q3:    ld a,4
        ld (ra_esp),a
        ret
.q0:    call sorteia
        and 15
        ld (ra_t),a
        ld a,16
        ld (ra_n),a
.q5:    ld a,(ra_t)
        inc a
        ld (ra_t),a
        and 15
        ld e,a
        ld d,0
        ld a,(tipo)
        cp 3
        ld a,(nchip)
        jr nc,.lim
        ld a,NRES
.lim:   ld c,a
        ld a,e
        cp c
        jr nc,.q2
        ld hl,vivo
        add hl,de
        ld a,(hl)
        or a
        jr z,.q2
        ld a,(tipo)
        cp 3
        jr nc,.ci
        ld hl,resy
        add hl,de
        ld a,(comp_alt)
        add a,(hl)
        ld c,a
        ld hl,resx
        add hl,de
        ld a,(hl)
        add a,7
        jr c,.q2
        ld b,a                  ; a ate 10 pontos do meio do ferro?
        ld hl,ra_alvo
        sub (hl)
        jr nc,.p1
        neg
.p1:    cp 11
        ld a,b
        jr nc,.q2
        jr .cria
.ci:    ld hl,resx
        add hl,de
        ld a,(largp)
        srl a
        add a,(hl)
        jr c,.q2
        ld hl,ra_alvo
        sub (hl)
        jr nc,.p2
        neg
.p2:    add a,a
        jr c,.q2
        ld hl,largp
        cp (hl)
        jr nc,.q2
        ld hl,resy
        add hl,de
        ld a,(chh)
        add a,(hl)
        ld c,a
        ld a,(ra_alvo)
        jr .cria
.q2:    ld hl,ra_n
        dec (hl)
        jp nz,.q5
        ld a,4
        ld (ra_esp),a
        ret
; A = x, C = y
.cria:  ld b,a
        ld a,c
        cp 120
        jr nc,.q2
        ld a,b
        sub 3
        jr nc,.c1
        xor a
.c1:    cp 250
        jr c,.c2
        ld a,249
.c2:    ld b,a
        ld a,(ra_i)
        ld e,a
        ld d,0
        ld hl,ra_x
        add hl,de
        ld (hl),b
        ld hl,ra_y
        add hl,de
        ld (hl),c
        ld hl,ra_on
        add hl,de
        ld (hl),1
        call sorteia
        and 15
        ld c,a
        ld a,(forca)
        ld hl,tb_ra
        call tab
        add a,c
        ld (ra_esp),a
        ld a,20
        ld bc,$0105
        jp som

; ---- passantes la de cima: EPROM (500), DALLAS (800), "6502" (900); sprites 7..9 ----
eprom:  ld a,(ep_msg)
        or a
        jr z,.e0
        ld hl,nf
        sub (hl)
        jr nc,.m
        xor a
.m:     ld (ep_msg),a
        ret nz
        ld a,$47                ; apaga o numero
        ld (tcor),a
        ld a,(ep_col)
        ld b,a
        ld c,0
        ld hl,s_3esp
        jp print
.e0:    ld a,(ep_on)
        or a
        jr nz,.e1
        ld a,(ep_esp)           ; um sorteio a cada 64 quadros
        ld hl,nf
        sub (hl)
        ld (ep_esp),a
        jr z,.es
        ret nc
.es:    add a,64
        ld (ep_esp),a
        call sorteia
        cp 44
        ret nc
        call sorteia
        and 7
        ld hl,quem
        call tab
        ld (ep_tipo),a
        ld a,1
        ld (ep_on),a
        xor a
        ld (ep_x),a
        ret
.e1:    ld hl,ep_x
        ld a,(nf)
        add a,(hl)
        ld (hl),a
        cp 208
        jr nc,ep_apaga
        call voa
        ld a,(tiro_on)
        or a
        ret z
        ld a,(tiro_y)
        cp 9
        ret nc
        ld a,(tiro_x)
        add a,9
        ret c
        ld hl,ep_x
        sub (hl)
        ret c
        ld c,a
        ld a,(ep_tipo)
        ld e,a
        ld d,0
        ld hl,voa_w
        add hl,de
        ld a,c
        cp (hl)
        ret nc
        call apaga_tiro
        ld a,100                ; sirene subindo
        ld bc,$18FD
        call som
        ld a,(ep_tipo)
        ld hl,voa_v
        call tab
        push af
        call soma_cent
        call ep_apaga
        call vbl                ; o desenho sai da tela antes de o numero entrar
        ld a,(ep_x)
        rrca
        rrca
        rrca
        and $1F
        ld (ep_col),a
        ld b,a
        ld c,0
        ld a,60
        ld (ep_msg),a
        ld a,$46
        ld (tcor),a
        pop af
        add a,'0'
        call putc
        inc b
        ld a,'0'
        call putc
        inc b
        ld a,'0'
        jp putc
ep_apaga:
        xor a
        ld (ep_on),a
        ld a,7
        ld b,3
        jp sprof
voa:    ld a,(ep_tipo)
        or a
        jr z,.ep
        cp 1
        ld d,PAT_DALLAS0
        ld e,$47
        jr z,.tres
        ld d,PAT_SETE0
        ld e,$42                ; displays vermelhos
.tres:  ld a,7
.t:     push af
        push de
        sub 7
        add a,a
        add a,a
        add a,a
        add a,a
        ld hl,ep_x
        add a,(hl)
        ld b,a
        ld c,0
        pop de
        pop af
        push af
        push de
        call sprset
        pop de
        ld a,d
        add a,4
        ld d,a
        pop af
        inc a
        cp 10
        jr c,.t
        ret
.ep:    ld a,(ep_x)
        ld b,a
        ld c,0
        ld de,PAT_EPROM0*256+$47
        ld a,7
        call sprset
        ld a,(ep_x)
        add a,16
        ld b,a
        ld c,0
        ld de,PAT_EPROM1*256+$47
        ld a,8
        jp sprset

; ================= chefoes =================
chefe_ini:
        xor a
        ld (desafio),a
        ld (ep_on),a
        ld (ep_msg),a
        ld (bateu),a
        ld (andou),a
        ld (desce),a
        ld (calor),a
        ld (quente),a
        call apaga_tiro
        call ep_apaga
        ld hl,q_on
        ld b,8
.q:     ld (hl),0
        inc hl
        djnz .q
        ld a,1
        ld (chefe),a
        ld a,28
        ld (bat),a
        call barra
        call limpa_campo
        ld a,1
        call musica
        ld a,(onda)             ; qual boss: (volta - 1) resto 12
        ld b,0
.n1:    cp NONDAS
        jr c,.n2
        sub NONDAS
        inc b
        jr .n1
.n2:    ld a,b
        or a
        jr z,.n3
        dec a
.n3:    cp NBOSS
        jr c,.n5
        sub NBOSS
        jr .n3
.n5:    ld (boss),a
        add a,11
        call fala
        ; ficha do chefe (10 bytes)
        ld a,(boss)
        ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,de
        add hl,hl               ; *10
        ld de,tb_boss
        add hl,de
        ld de,bf_wc
        ld bc,10
        ldir
        ld a,(bf_wc)
        srl a
        ld c,a
        ld a,16
        sub c
        ld (b_col),a
        add a,a
        add a,a
        add a,a
        ld (b_x0),a
        ld c,a
        ld a,(bf_wc)
        add a,a
        add a,a
        add a,a
        add a,c
        ld (b_x1),a
        ld a,(bf_top)
        sub 8
        ld (b_pt),a
        ld a,(bf_top)
        ld hl,bf_h
        add a,(hl)
        ld (b_fim),a
        add a,12
        ld (b_base),a
        ld a,(bf_npp)
        ld b,a
        add a,a
        ld (pinos_n),a
        ld a,(bf_vida)
        ld (vida),a
        ld (vida_tot),a
        xor a
        ld (acum),a
        ; posicao de cada perna: centradas no corpo
        ld a,(bf_npp)
        dec a
        ld b,a
        ld a,(bf_sp)
        ld e,a
        xor a
.m:     add a,e
        djnz .m
        add a,2
        ld c,a
        ld a,(bf_wc)
        add a,a
        add a,a
        add a,a
        sub c
        srl a
        ld hl,b_x0
        add a,(hl)
        ld hl,pinx
        ld c,a
        ld a,(bf_npp)
        ld b,a
        ld a,c
.p:     ld (hl),a
        inc hl
        add a,e
        djnz .p
        ; apresentacao: "BOSS nome"
        ld a,$46
        ld (tcor),a
        ld a,(boss)
        add a,a
        ld hl,tb_bnome
        call tab
        inc hl
        ld h,(hl)
        ld l,a
        push hl
        ld hl,s_boss
        ld bc,$0E09
        call print
        pop hl
        ld c,11
        call printc
        ld a,90
        call espera_q
        call limpa_campo
        ld a,$46
        ld (tcor),a
        call gera_pal
        ld a,24
        ld (espera),a
        ld hl,pino
        ld b,64
.l:     ld (hl),1
        inc hl
        djnz .l
        jp boss_des

; desenha o chefe inteiro (corpo pelos comandos + pernas)
boss_des:
        ld a,(boss)
        add a,a
        ld hl,tb_art
        call tab
        inc hl
        ld h,(hl)
        ld l,a
        ; corpo
        push hl
        ld a,(bf_cor)
        ld (r_cor),a
        xor a
        ld (r_cx),a
        ld (r_y),a
        ld a,(bf_wc)
        ld (r_cw),a
        ld a,(bf_h)
        ld (r_h),a
        call ret_cor
        pop hl
.cmd:   ld a,(hl)
        inc hl
        or a
        jr z,.pernas
        cp 1
        jr nz,.txt
        ld de,r_cx
        ld bc,5
        ldir
        push hl
        call ret_cor
        pop hl
        jr .cmd
.txt:        ld de,ty                ; y, sx, sy, passo
        ld bc,4
        ldir
        call texto_g
        jr .cmd
.pernas:
        ld a,(b_pt)             ; pernas amarelas
        call cor_faixa
        ld a,(b_fim)
        call cor_faixa
        jp pernas_des
cor_faixa:                      ; a linha inteira de celulas em y=A
        ld c,a
        ld b,0
        call vatr
        ld b,32
.r:     ld (hl),$46
        inc l
        djnz .r
        ret

; retangulo de cor (r_cx em celulas, r_y em pontos, relativos ao chefe; r_cw x r_h; tudo de 8 em 8)
ret_cor:
        ld a,(b_col)
        ld hl,r_cx
        add a,(hl)
        ld b,a
        ld a,(bf_top)
        ld hl,r_y
        add a,(hl)
        ld c,a
        ld a,(r_h)
        ld e,a
.l:     push bc
        call vaddr              ; pontos
        ld a,(r_cw)
        ld b,a
        xor a
.x:     ld (hl),a
        inc l
        djnz .x
        pop bc
        ld a,c
        and 7
        jr nz,.n
        push bc
        call vatr               ; cores
        ld a,(r_cw)
        ld b,a
        ld a,(r_cor)
.y:     ld (hl),a
        inc l
        djnz .y
        pop bc
.n:     inc c
        dec e
        jr nz,.l
        ret

; texto grande no chefe, centrado: ty, tsx, tsy, tpas ; HL = string (avanca)
texto_g:
        push hl
        ld b,0                  ; conta letras
.n:     ld a,(hl)
        or a
        jr z,.f
        inc hl
        inc b
        jr .n
.f:     ld a,(tpas)
        ld e,a
        xor a
        dec b
        jr z,.z
.m:     add a,e
        djnz .m
.z:     ld c,a                  ; (n-1)*passo + 6*sx
        ld a,(tsx)
        ld b,a
        add a,a
        add a,b
        add a,a
        add a,c
        ld c,a
        ld a,(bf_wc)
        add a,a
        add a,a
        add a,a
        sub c
        srl a
        ld hl,b_x0
        add a,(hl)
        ld (r_x0),a
        ld a,c
        rrca
        rrca
        rrca
        and $1F
        add a,2
        ld (r_nb),a             ; bytes a gravar
        pop hl
        ld (r_str),hl
        ld a,(bf_top)
        ld hl,ty
        add a,(hl)
        ld (r_lin),a
        xor a
        ld (r_fl),a
.fl:    ld hl,linha_buf
        ld b,33
.cz:    ld (hl),0
        inc hl
        djnz .cz
        ld hl,(r_str)
        ld a,(r_x0)
        ld (r_cxp),a
.ch:    ld a,(hl)
        inc hl
        or a
        jr z,.emite
        push hl
        call glifo
        ld a,(r_fl)
        ld e,a
        ld d,0
        add hl,de
        ld a,(hl)
        ld b,a
        ld a,(r_cxp)
        ld c,a
.bit:   sla b
        jr nc,.nb
        ld a,(tsx)
        ld e,a
        ld a,c
.sx:    call .pt
        inc a
        dec e
        jr nz,.sx
.nb:    ld a,(tsx)
        add a,c
        ld c,a
        ld a,b
        or a
        jr nz,.bit
        ld a,(tpas)
        ld hl,r_cxp
        add a,(hl)
        ld (hl),a
        pop hl
        jr .ch
.pt:    push af
        push hl
        push de
        ld d,a
        rrca
        rrca
        rrca
        and $1F
        ld e,a
        ld a,d
        ld d,0
        ld hl,linha_buf
        add hl,de
        call mascara
        or (hl)
        ld (hl),a
        pop de
        pop hl
        pop af
        ret
.emite: ld a,(tsy)
        ld e,a
.sy:    push de
        ld a,(r_x0)
        rrca
        rrca
        rrca
        and $1F
        ld b,a
        ld a,(r_lin)
        ld c,a
        call vaddr
        ld a,b
        ld c,a
        ld b,0
        push hl
        ld hl,linha_buf
        add hl,bc
        ex de,hl
        pop hl
        ld a,(r_nb)
        ld b,a
.w:     ld a,(de)
        ld (hl),a
        inc de
        inc l
        djnz .w
        pop de
        ld hl,r_lin
        inc (hl)
        dec e
        jr nz,.sy
        ld hl,r_fl
        inc (hl)
        ld a,(hl)
        cp 7
        jp c,.fl
        ld hl,(r_str)           ; avanca ate depois do 0
.fim:   ld a,(hl)
        inc hl
        or a
        jr nz,.fim
        ret

; pernas: monta uma linha de 32 bytes e repete nas 8 linhas
pernas_des:
        ld a,(bf_npp)
        ld c,a                  ; de cima
        ld a,(b_pt)
        call .fila
        ld c,0
        ld a,(b_fim)
.fila:  ld (r_lin),a
        push bc
        ld hl,linha_buf
        ld b,33
.z:     ld (hl),0
        inc hl
        djnz .z
        pop bc
        ld a,(bf_npp)
        ld b,a
        ld de,pinx
        ld hl,pino
        ld a,l
        add a,c
        ld l,a
        jr nc,.p
        inc h
.p:     ld a,(hl)
        inc hl
        or a
        jr z,.no
        ld a,(de)
        call .pt
        ld a,(de)
        inc a
        call .pt
.no:    inc de
        djnz .p
        xor a
        ld (r_fl),a
.ln:    ld a,(bf_pga)
        or a
        ld e,255
        jr z,.w0
        ld a,(r_fl)
        cp 3
        jr nz,.w0
        ld e,0                  ; grade de pinos: interrompe no meio
.w0:    ld a,e
        ld (tmp),a
        ld a,(r_fl)
        ld hl,r_lin
        add a,(hl)
        ld c,a
        ld b,0
        call vaddr
        ld de,linha_buf
        ld b,32
        ld a,(tmp)
        or a
        ld c,a
.w:     ld a,(de)
        and c
        ld (hl),a
        inc de
        inc l
        djnz .w
        ld hl,r_fl
        inc (hl)
        ld a,(hl)
        cp 8
        jr c,.ln
        ret
.pt:    push hl
        push de
        ld d,a
        rrca
        rrca
        rrca
        and $1F
        ld e,a
        ld a,d
        ld d,0
        ld hl,linha_buf
        add hl,de
        call mascara
        or (hl)
        ld (hl),a
        pop de
        pop hl
        ret

; arranca a perna mais proxima do pingo (primeiro as de baixo)
tira_pino:
        ld c,0                  ; base
.de:    ld d,255                ; melhor
        ld a,(bf_npp)
        ld b,a
        ld e,0
.l:     ld a,e
        add a,c
        ld l,a
        ld h,0
        push de
        ld de,pino
        add hl,de
        pop de
        ld a,(hl)
        or a
        jr z,.n
        push hl
        ld hl,pinx
        ld a,l
        add a,e
        ld l,a
        jr nc,.h
        inc h
.h:     ld a,(hl)
        inc a
        ld hl,centro
        sub (hl)
        pop hl
        jr nc,.p
        neg
.p:     cp d
        jr nc,.n
        ld d,a
        ld (qual),hl
        ld a,(tmp)
        ld (qual_x),a
.n:     inc e
        djnz .l
        ld a,d
        cp 255
        jr nz,.ok
        ld a,c
        or a
        ret nz
        ld a,(bf_npp)
        ld c,a
        jr .de
.ok:    ld hl,(qual)
        ld (hl),0
        ld a,c                  ; tira so ela da tela: 2 pontos, 8 linhas (base ou topo)
        or a
        ld a,(b_fim)
        jr z,.b
        ld a,(b_pt)
.b:     ld c,a
        ld a,(qual_x)
        call .co
        ld a,(qual_x)
        inc a
.co:    ld e,a
        rrca
        rrca
        rrca
        and $1F
        ld b,a
        push bc
        call vaddr
        ld a,e
        call mascara
        cpl
        ld c,a
        ld b,8
.li:    ld a,(hl)
        and c
        ld (hl),a
        inc h
        djnz .li
        pop bc
        ret

; monta os 8 deslocamentos dos 2 quadros da instrucao do chefe
gera_pal:
        ld a,(boss)
        add a,a
        add a,a
        add a,a                 ; palavra de ate 7 bytes
        ld e,a
        ld d,0
        ld hl,tb_pal
        add hl,de
        ld (pal_s),hl
        ld b,0                  ; letras
.n:     ld a,(hl)
        or a
        jr z,.f
        inc hl
        inc b
        jr .n
.f:     ld a,b
        add a,a
        add a,a
        add a,a
        sub b
        dec a                   ; larg = 7n-1
        ld (p_larg),a
        srl a
        ld c,a
        add a,5
        ld (p_lim),a
        ld a,c
        sub 7
        ld (p_off),a
        ld a,5
        ld (gwu),a
        ld a,19
        ld (gh),a
        ld de,WBUF
        ld hl,ofs0
        call .quadro
        ld de,WBUF+6*19*8
        ld hl,ofs1
.quadro:
        ld (pal_o),hl
        push de
        ld hl,chip_tmp
        ld de,chip_tmp+1
        ld bc,5*19-1
        ld (hl),0
        ldir
        ld hl,(pal_s)
        ld c,0                  ; x
        ld b,0                  ; letra
.lt:    ld a,(hl)
        inc hl
        or a
        jr z,.g
        push hl
        push bc
        call glifo
        push hl
        ld a,b
        and 3
        ld e,a
        ld d,0
        ld hl,(pal_o)
        add hl,de
        ld a,(hl)
        add a,2
        ld b,a                  ; linha inicial
        pop hl
        ld a,7
.ln:    push af
        ld a,(hl)
        inc hl
        ld d,a
        srl a
        or d
        ld d,a
        push bc
.bt:    sla d
        jr nc,.nx
        call ponto
        inc b
        call ponto
        dec b
.nx:    inc c
        ld a,d
        or a
        jr nz,.bt
        pop bc
        inc b
        inc b
        pop af
        dec a
        jr nz,.ln
        pop bc
        pop hl
        ld a,c
        add a,7
        ld c,a
        inc b
        jr .lt
.g:     ld hl,chip_tmp
        pop de
        ld c,2
        jp gera

nop_geo:
        call g_q_x
        ld (cur_x),a
        call g_q_y
        ld (by),a
        ld a,19
        ld (bh),a
        ld a,6
        ld (bw),a
        ld hl,6*19
        ld (shsize),hl
        ret
nop_apaga:
        call a_q_on
        ld (hl),0
        call nop_geo
        jp apaga_obj
nop_pinta:
        call nop_geo
        ld hl,WBUF
        ld a,(tq)
        and 8
        jr z,.a
        ld hl,WBUF+6*19*8
.a:     ld a,(cur_x)
        call setx
        ld a,(bf_palc)
        ld (bk_cor),a
        xor a
        ld (bk_ini),a
        ld a,19
        ld (bk_fim),a
        jp obj

; um quadro do chefe
chefe_q:
        ld a,(tiro_on)          ; o pingo chegou na altura do chip?
        or a
        jr z,.nasc
        ld a,(b_base)
        ld c,a
        ld a,(tiro_y)
        cp c
        jr nc,.nasc
        ld a,(tiro_x)
        add a,8
        jr c,.nasc
        ld (centro),a
        ld hl,b_x0
        cp (hl)
        jr c,.nasc
        ld hl,b_x1
        cp (hl)
        jr nc,.nasc
        call apaga_tiro
        ld a,(bf_npp)
        add a,a
        ld hl,acum
        add a,(hl)
        ld hl,vida_tot
        cp (hl)
        jr c,.so_t
        sub (hl)
        ld (acum),a
        call tira_pino
        ld hl,pinos_n
        dec (hl)
        jr .hit
.so_t:  ld (acum),a
.hit:   call acertou
        ld hl,vida
        dec (hl)
        jp z,chefe_morre
.nasc:  ld a,(boss)
        cp 11                   ; o 6502 bravo tambem solta raios
        call z,raios
        ld hl,nf
        ld a,(espera)
        sub (hl)
        ld (espera),a
        jr z,.sai
        jp nc,.mv
.sai:
        call sorteia
        and 15
        add a,24
        ld hl,bf_niv
        sub (hl)
        sub (hl)
        ld c,a
        ld a,(forca)
        ld hl,tb_b
        call tab
        add a,c
        ld (espera),a
        ld hl,q_on
        ld b,0
.lv:    ld a,(hl)
        or a
        jr z,.nn
        inc hl
        inc b
        ld a,b
        cp 6
        jr c,.lv
        jp .mv
.nn:    ld a,b
        ld (idx),a
        call sorteia
        and 3
        cp 2
        jr c,.ventre
        jr z,.canto
        call sorteia            ; das laterais
        ld b,a
        and 7
        ld hl,b_base
        add a,(hl)
        ld (t_y),a
        ld a,b
        and $10
        jr z,.lt
        ld a,216
.lt:    ld (t_x),a
        ld a,2
        ld (t_t),a
        jr .poe
.ventre:
        call sorteia
        and 127
        add a,48
        ld (t_x),a
        ld a,(b_base)
        sub 4
        ld (t_y),a
        xor a
        ld (t_t),a
        jr .poe
.canto: ld a,4
        ld (t_y),a
        ld a,1
        ld (t_t),a
        call sorteia
        ld c,a
        and 7
        bit 7,c
        jr z,.ct
        add a,212
.ct:    ld (t_x),a
.poe:   call sorteia            ; 1 em cada 3 cai reto, 2 em 3 vao no ferro
.m3:    cp 3
        jr c,.m4
        sub 3
        jr .m3
.m4:    ld hl,n_v
        call arr
        ld (hl),a
        ld a,(t_x)
        call a_q_x
        ld (hl),a
        ld a,(t_y)
        call a_q_y
        ld (hl),a
        ld a,(t_t)
        call a_q_t
        ld (hl),a
        ld a,(bf_niv)
        ld hl,n_h
        call arr
        ld (hl),a
        call a_q_on
        ld (hl),1
        call a_keyx
        ld (hl),255
.mv:    ld a,(quadro)
        and 1
.l:     ld (idx),a
        call g_q_on
        or a
        jp z,.px
        ld a,(nf)
        ld (passos),a
.pas:
        call a_q_t
        ld a,(hl)
        or a
        jr z,.cv
        cp 2
        jr z,.lado
        ld a,(b_base)
        ld c,a
        call g_q_y
        cp c
        jr nc,.lado
        add a,2
        ld (hl),a
        jr .ferro
.lado:  ld a,2
        jr .h
.cv:    ld a,1
.h:     ld (passo_n),a
        call a_q_y
        inc (hl)
        ld hl,n_v
        call arr
        ld a,(hl)
        or a
        jr z,.ferro
        ld a,(ferro_x)          ; persegue o ferro
        ld hl,p_off
        sub (hl)
        jr nc,.a1
        xor a
.a1:    cp 216
        jr c,.a2
        ld a,216
.a2:    ld (alvo),a
        call a_q_x
        sub (hl)
        jr z,.ferro
        jr c,.esq
        ld hl,passo_n
        cp (hl)
        jr c,.ig
        ld a,(passo_n)
        ld c,a
        call g_q_x
        add a,c
        ld (hl),a
        jr .ferro
.esq:   neg
        ld hl,passo_n
        cp (hl)
        jr c,.ig
        ld a,(passo_n)
        ld c,a
        call g_q_x
        sub c
        ld (hl),a
        jr .ferro
.ig:    ld a,(alvo)
        call a_q_x
        ld (hl),a
.ferro: ld hl,passos
        dec (hl)
        jp nz,.pas
        call g_q_y
        cp 142
        jr c,.nb
        call nop_apaga          ; passou por baixo
        jr .px
.nb:    cp 127
        jr c,.des
        call a_q_x
        ld a,(ferro_x)
        ld c,a
        ld a,(p_off)
        add a,(hl)
        sub c
        jr nc,.ab
        neg
.ab:    ld hl,p_lim
        cp (hl)
        jr z,.toca
        jr nc,.des
.toca:  call nop_apaga
        ld a,120
        ld bc,$0C80
        call som
        ld a,(bat)
        sub 6
        jr nc,.t1
        xor a
.t1:    ld (bat),a
        ld hl,apanhou
        inc (hl)
        call barra
        jr .px
.des:   call nop_pinta
.px:    ld a,(idx)
        add a,2
        cp 6
        jp c,.l
        ; o NOP engole o pingo
        ld a,(tiro_on)
        or a
        jp z,fim_b
        ld a,5
.ct1:   ld (idx),a
        call g_q_on
        or a
        jr z,.cn
        call a_q_y
        ld a,(tiro_y)
        sub (hl)
        add a,3
        cp 22
        jr nc,.cn
        call a_q_x
        ld a,(tiro_x)
        sub (hl)
        add a,6
        ld hl,p_larg
        cp (hl)
        jr nc,.cn
        call apaga_tiro
        ld hl,n_h
        call arr
        dec (hl)
        jr nz,.so
        call nop_apaga
        call pontua
.so:    ld a,60
        ld bc,$0409
        call som
        jp fim_b
.cn:    ld a,(idx)
        dec a
        jp p,.ct1
        jp fim_b

chefe_morre:
        xor a
        ld (rep_id),a
        ld a,4
        call fala
        ld a,5
.n:     ld (idx),a
        call g_q_on
        or a
        call nz,nop_apaga
        ld a,(idx)
        dec a
        jp p,.n
        ld a,9                  ; pisca e chia
        ld (cont_p),a
.p:     xor a
        ld (r_cx),a
        ld (r_y),a
        ld a,(bf_wc)
        ld (r_cw),a
        ld a,(bf_h)
        ld (r_h),a
        ld a,$78
        ld (r_cor),a
        ld a,(cont_p)
        rrca
        jr nc,.q
        call ret_cor
        jr .s
.q:     call boss_des
.s:     ld a,90
        ld bc,$0617
        call som
        ld a,9
        call espera_q
        ld hl,cont_p
        dec (hl)
        jr nz,.p
        ld a,9
        call soma_cent
        ld a,9
        call soma_cent
        call bonus
        call subir
        call limpa_campo
        call nova_onda
        jp laco
