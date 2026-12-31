; ================= base: tela, desenho, texto, teclado =================
; B=coluna (0..31) C=y (0..191) -> HL = endereco na tela
vaddr:  ld a,c
        and 7
        ld h,a
        ld a,c
        rra
        rra
        rra
        and $18
        or h
        or $40
        ld h,a
        ld a,c
        rla
        rla
        and $E0
        or b
        ld l,a
        ret
; B=coluna C=y -> HL = endereco do atributo
vatr:   ld a,c
        rlca
        rlca
        ld h,a
        and $E0
        or b
        ld l,a
        ld a,h
        and 3
        or $58
        ld h,a
        ret

; ---- limpa a caixa B=coluna C=y D=colunas E=linhas (so no campo, linhas 0..161) ----
limpa_cx:
        ld a,b
        cp 32
        ret nc
        add a,d
        sub 33
        jr c,.w
        cpl
        add a,d                 ; passou da borda direita: corta
        ld d,a
.w:     ld a,c
        cp 162
        ret nc
        add a,e
        cp 163
        jr c,.h
        ld a,162
        sub c
        ld e,a
.h:     ld a,e
        or a
        ret z
        ld a,d
        or a
        ret z
        call vaddr
        ld c,l
.l:     ld b,d
        xor a
.x:     ld (hl),a
        inc l
        djnz .x
        ld l,c
        inc h
        ld a,h
        and 7
        jr nz,.n
        ld a,l
        add a,32
        ld l,a
        ld c,a
        jr c,.n
        ld a,h
        sub 8
        ld h,a
.n:     dec e
        jr nz,.l
        ret

; ---- desenha um objeto do campo por cima do lugar antigo, sem piscar ----
; idx = objeto; bcol,by,bw,bh = caixa; bsrc = desenho ja deslocado, em linhas
; bk_cor = cor do corpo, que ocupa as linhas bk_ini..bk_fim-1; o resto usa bk_lead
; keyx/keyy guardam onde ele estava (255 = em lugar nenhum): apaga so o que sobrou de la
obj:    ELEM keyx
        ld b,(hl)               ; B = coluna antiga
        ld a,(bcol)
        ld (hl),a
        ld a,l
        add a,keyy-keyx
        ld l,a
        ld c,(hl)               ; C = y antigo
        ld a,(by)
        ld (hl),a
        ld hl,bk_mudou
        ld (hl),1
        ld a,b
        inc a
        jp z,.poe
        ld a,(bcol)
        cp b
        jr nz,.mexeu
        ld a,(by)
        cp c
        jr nz,.mexeu
        ld (hl),0
        jp .poe
.mexeu: ld a,(bw)
        ld d,a
        ld a,(bh)
        ld e,a
        ld a,(bcol)             ; longe demais: apaga tudo
        sub b
        jr nc,.c1
        neg
.c1:    cp d
        jr nc,.tudo
        ld a,(by)
        sub c
        jr nc,.c2
        neg
.c2:    cp e
        jr nc,.tudo
        ld a,(bcol)             ; colunas que sobraram
        sub b
        jr z,.lin
        push bc
        push de
        jr c,.esq
        ld d,a                  ; foi para a direita: sobra a esquerda
        jr .col
.esq:   neg                     ; foi para a esquerda: sobra a direita
        ld e,a
        ld a,(bcol)
        add a,d
        ld b,a
        ld d,e
        ld a,(bh)
        ld e,a
.col:   call limpa_cx
        pop de
        pop bc
.lin:   ld a,(by)               ; linhas que sobraram
        sub c
        jr z,.poe
        jr c,.sobe
        ld e,a
        jr .tudo
.sobe:  neg
        ld c,a
        ld a,(by)
        add a,e
        ld e,c
        ld c,a
.tudo:  call limpa_cx
.poe:   call blit
; atributos: o corpo sempre, os terminais so quando mudou de lugar
cores:  ld a,(by)
        ld c,a
        ld hl,bk_ini
        add a,(hl)
        rrca
        rrca
        rrca
        and $1F
        ld d,a                  ; D = primeira linha de celulas do corpo
        ld a,(bk_fim)
        dec a
        add a,c
        rrca
        rrca
        rrca
        and $1F
        ld e,a                  ; E = ultima
        ld a,(bh)
        dec a
        add a,c
        rrca
        rrca
        rrca
        and $1F
        cp 20
        jr c,.f
        ld a,19
.f:     ld (.fim+1),a
        ld a,(bcol)
        ld b,a
        call vatr
        ld a,c
        rrca
        rrca
        rrca
        and $1F
        ld c,a                  ; C = linha de celulas
        ld a,(blvis)            ; so escreve nas colunas visiveis
        neg
        add a,12
        add a,a
        ld (.lar+1),a
        ld a,l
        ld (.col+1),a
.l:     ld a,c
        cp 20
        ret nc
        cp d
        jr c,.lead
        cp e
        jr z,.corpo
        jr c,.corpo
.lead:  ld a,(bk_mudou)
        or a
        jr z,.prox
        ld a,(bk_lead)
        jr .pinta
.corpo: ld a,(bk_cor)
.pinta:
.lar:   jr $+2
    DUP 12
        ld (hl),a
        inc l
    EDUP
.prox:
.col:   ld a,0                  ; volta para a coluna, uma linha de celulas abaixo
        add a,32
        ld l,a
        ld (.col+1),a
        jr nc,.nc
        inc h
.nc:    ld a,c
.fim:   cp 0
        ret z
        inc c
        jr .l

; copia o desenho para a tela (cortado na linha 162 e na coluna 32)
blit:   ld a,(bcol)
        ld b,a
        ld a,32
        sub b
        ret z
        ret c
        ld d,a
        ld a,(bw)
        cp d
        jr c,.v
        ld a,d
.v:     ld (blvis),a
        ld e,a
        ld a,(bw)
        sub e
        ld (.pula+1),a          ; bytes da fonte fora da tela
        ld d,a
        ld a,12
        sub e
        add a,a
        ld (.j1+1),a
        ld (.j2+1),a
        ld a,(by)
        cp 162
        ret nc
        ld c,a
        ld a,(bh)
        ld e,a
        add a,c
        cp 163
        ld a,e
        jr c,.h
        ld a,162
        sub c
.h:     ld (blrows),a
        add a,c
        cp FERRO_Y+1
        jr c,.nf
        ld (sujo),a             ; passou por cima do ferro
.nf:
        push de
        call vaddr
        ex de,hl
        pop af                  ; A = bytes a pular
        ld hl,.r2
        or a
        jr nz,.t
        ld a,(blvis)            ; encostado na borda direita: o LDI estraga D
        add a,b
        cp 32
        jr z,.t
        ld hl,.r1
.t:     ld (.vai+1),hl
        ld hl,(bsrc)
        ld a,c
        and 7
        neg
        add a,8                 ; linhas ate o fim da celula
        ld b,a
.seg:   ld a,(blrows)
        cp b
        jr nc,.s1
        ld b,a
.s1:    sub b
        ld (blrows),a
        ld c,255
.vai:   jp 0
.r1:    ld a,e
.j1:    jr $+2
    DUP 12
        ldi
    EDUP
        ld e,a
        inc d
        djnz .r1
        jr .fs
.r2:    ld a,e
        ld ixl,d
.j2:    jr $+2
    DUP 12
        ldi
    EDUP
        ld e,a
        ld d,ixl
        inc d
        ld a,l
.pula:  add a,0
        ld l,a
        jr nc,.k
        inc h
.k:     djnz .r2
.fs:    ld a,(blrows)
        or a
        ret z
        ld a,d
        sub 8
        ld d,a
        ld a,e
        add a,32
        ld e,a
        jr nc,.nc
        ld a,d
        add a,8
        ld d,a
.nc:    ld b,8
        jr .seg

; apaga o objeto idx de onde ele estava (bw, bh = caixa)
apaga_obj:
        call a_keyx
        ld b,(hl)
        ld (hl),255
        ld a,b
        inc a
        ret z
        ld hl,keyy
        call arr
        ld c,(hl)
        ld a,(bw)
        ld d,a
        ld a,(bh)
        ld e,a
        jp limpa_cx

; prepara bcol/bsrc: A = x em pontos, HL = base dos 8 deslocamentos (shsize = tamanho de um)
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
; HL = arte em linhas (gwu bytes x gh), DE = destino (linhas de gwu+1 bytes), C = margem em pontos
gera:   ld (g_src),hl
        ld (g_dst),de
        ld a,c
        ld (g_marg),a
        ld a,(gwu)
        inc a
        ld (gw),a
        ld b,a
        ld a,(gh)
        ld (g_row),a
        ld e,a
        ld d,0
        ld hl,0
.m:     add hl,de
        djnz .m
        ld (shsize),hl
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
        push hl
        ld a,8
        ld (g_s),a
.sh:    push hl
        ex de,hl
        ld hl,g_tmp
        ld a,(gw)
        ld c,a
        ld b,0
        ldir
        call rot1
        pop hl
        ld de,(shsize)
        add hl,de
        ld a,(g_s)
        dec a
        ld (g_s),a
        jr nz,.sh
        pop hl
        ld a,(gw)
        ld e,a
        ld d,0
        add hl,de
        ld (g_dst),hl
        ld hl,g_row
        dec (hl)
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

; ---- texto (fonte propria, engrossada; nao usa a da ROM, que o usuario pode ter trocado) ----
; A=caractere -> HL = 8 bytes da fonte
glifo:  sub 32
        ld l,a
        ld h,0
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,fonte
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
        ld b,8
.l:     ld a,(de)
        ld c,a
        srl a
        or c
        ld (hl),a
        inc de
        inc h
        djnz .l
        pop hl
        ld a,h
        rrca
        rrca
        rrca
        and 3
        or $58
        ld h,a
        ld a,(tcor)
        ld (hl),a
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
; limpa a linha de texto C
limlin: push hl
        push bc
        ld a,c
        add a,a
        add a,a
        add a,a
        ld c,a
        ld b,0
        call vaddr
        ld e,8
.l:     ld b,32
        xor a
        push hl
.x:     ld (hl),a
        inc l
        djnz .x
        pop hl
        inc h
        dec e
        jr nz,.l
        pop bc
        pop hl
        ret
; apaga a tela toda (tudo preto; os sprites somem)
cls:    call spr_esq
        ld hl,$5800             ; primeiro as cores, para nao aparecer lixo
        ld de,$5801
        ld bc,767
        ld (hl),0
        ldir
        ld hl,$4000
        ld de,$4001
        ld bc,6143
        ld (hl),0
        ldir
        ld hl,$5800
        ld de,$5801
        ld bc,767
        ld (hl),$47
        ldir
        ret

; ---- sprites: 20 lugares na sombra (oam), desenhados logo depois da interrupcao ----
; A = numero; B=x C=y D=padrao E=cor
sprset: add a,a
        add a,a
        ld l,a
        ld h,high oam
        ld (hl),c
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
.l:     ld (hl),255
        inc l
        inc l
        inc l
        inc l
        djnz .l
        ret
sprfim: xor a
        ld b,NSPR
        jr sprof
; o que estava desenhado ja foi apagado junto com a tela
spr_esq:
        ld hl,oam_ant
        ld b,NSPR
.l:     ld (hl),255
        inc l
        inc l
        inc l
        inc l
        djnz .l
        ret

; tira os que sairam do lugar e desenha todos
spr_des:
        ld l,0
.a:     ld h,high oam_ant
        ld a,(hl)
        inc a
        jr z,.pa
        push hl
        ld d,high oam           ; mudou (y, x ou desenho)?
        ld e,l
        ld a,(de)
        cp (hl)
        jr nz,.ap
        inc l
        inc e
        ld a,(de)
        cp (hl)
        jr nz,.ap
        inc l
        inc e
        ld a,(de)
        cp (hl)
        jr z,.fa
.ap:    pop hl
        push hl
        call spr_pos
        call spr_tira
.fa:    pop hl
.pa:    ld a,l
        add a,4
        ld hl,nspr
        cp (hl)
        ld l,a
        jr c,.a
        ld l,0
.b:     ld h,high oam
        ld a,(hl)
        inc a
        jr z,.nb
        push hl
        call spr_pos
        call spr_poe
        pop hl
        ld d,high oam_ant
        ld e,l
        ld a,(hl)
        ld (de),a
        inc l
        inc e
        ld a,(hl)
        ld (de),a
        inc l
        inc e
        ld a,(hl)
        ld (de),a
        inc l
        inc l
        jr .c
.nb:    ld h,high oam_ant
        ld (hl),a               ; (A = 0; vira 255)
        dec (hl)
        ld a,l
        add a,4
        ld l,a
.c:     ld a,(nspr)
        ld c,a
        ld a,l
        cp c
        jr c,.b
        ret
; se algum objeto passou na altura do ferro, desenha o ferro de novo sem esperar o proximo quadro
ferro_ja:
        ld hl,sujo
        ld a,(hl)
        or a
        ret z
        ld (hl),0
        ld hl,oam_ant
        call .um
        ld hl,oam_ant+4
.um:    ld a,(hl)
        inc a
        ret z
        call spr_pos
        ld a,(sp_y)
        cp FERRO_Y+8
        ld a,$47
        jr c,.c
        ld a,$42
.c:     ld (sp_c),a
        jp spr_poe

; HL = sprite (y, x, padrao, cor) -> DE = desenho, HL = tela, B = linhas, sp_c = cor, sp_w = celulas
spr_pos:
        ld c,(hl)               ; y
        inc l
        ld b,(hl)               ; x
        inc l
        ld e,(hl)               ; padrao (x4)
        inc l
        ld a,(hl)
        ld (sp_c),a
        ld a,c
        ld (sp_y),a
        ld d,0
        ld hl,spr_tab
        add hl,de
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(hl)               ; altura
        ld (sp_h),a
        inc hl
        push bc
        ld c,(hl)               ; largura
        ld a,b
        and 7
        ld b,a
        add a,c
        add a,7
        rrca
        rrca
        rrca
        and 3
        ld (sp_w),a
        ld a,b
        or a
        jr z,.s0
        ld a,(sp_h)             ; + deslocamento x altura x 3
        ld l,a
        add a,a
        add a,l
        ld l,a
        ld h,0
        ex de,hl
.m:     add hl,de
        djnz .m
        ex de,hl
.s0:    pop bc
        ld a,b
        rrca
        rrca
        rrca
        and $1F
        ld b,a
        call vaddr
        ld a,(sp_h)
        ld b,a
        ret
; desenha por cima (OU)
spr_poe:
        push hl
        ld c,l
.l:     ld a,(de)
        or (hl)
        ld (hl),a
        inc de
        inc l
        ld a,(de)
        or (hl)
        ld (hl),a
        inc de
        inc l
        ld a,(de)
        or (hl)
        ld (hl),a
        inc de
        ld l,c
        inc h
        ld a,h
        and 7
        jr nz,.n
        ld a,l
        add a,32
        ld l,a
        ld c,a
        jr c,.n
        ld a,h
        sub 8
        ld h,a
.n:     djnz .l
        pop hl
        ld a,h                  ; cores
        rrca
        rrca
        rrca
        and 3
        or $58
        ld h,a
        ld a,(sp_y)
        and 7
        ld c,a
        ld a,(sp_h)
        dec a
        add a,c
        rrca
        rrca
        rrca
        and 3
        ld c,a
        inc c
        ld de,(sp_w)            ; E = largura, D = cor
.r:     push hl
        ld b,e
.x:     ld (hl),d
        inc l
        djnz .x
        pop hl
        ld a,l
        add a,32
        ld l,a
        jr nc,.nc
        inc h
.nc:    dec c
        jr nz,.r
        ret
; tira (E NAO)
spr_tira:
        ld c,l
.l:     ld a,(de)
        cpl
        and (hl)
        ld (hl),a
        inc de
        inc l
        ld a,(de)
        cpl
        and (hl)
        ld (hl),a
        inc de
        inc l
        ld a,(de)
        cpl
        and (hl)
        ld (hl),a
        inc de
        ld l,c
        inc h
        ld a,h
        and 7
        jr nz,.n
        ld a,l
        add a,32
        ld l,a
        ld c,a
        jr c,.n
        ld a,h
        sub 8
        ld h,a
.n:     djnz .l
        ret
; gera os deslocamentos de todos os sprites (uma vez, no comeco)
spr_gera:
        ld a,2
        ld (gwu),a
        ld hl,spr_dados
        ld (sg_s),hl
        ld ix,spr_tab
        ld b,NPAT
.l:     push bc
        ld a,(ix+2)
        ld (gh),a
        ld e,(ix+0)
        ld d,(ix+1)
        ld hl,(sg_s)
        ld c,0
        call gera
        ld hl,(g_src)
        ld (sg_s),hl
        ld de,4
        add ix,de
        pop bc
        djnz .l
        ret

; ---- espera a interrupcao e desenha os sprites ----
vbl:    push hl
        push de
        push bc
        ld a,(frame)
        ld (vq),a
.w:     call espera_som         ; toca o alto-falante ou dorme ate a interrupcao
        ld a,(frame)
        ld hl,vq
        cp (hl)
        jr z,.w
        call spr_des
        ld a,(frame)
        ld hl,lf2
        ld b,(hl)
        ld (hl),a
        sub b
        cp 5
        jr c,.m
        ld a,4
.m:     or a
        jr z,.f
        ld b,a
.t:     push bc
        call msg_tick
        pop bc
        djnz .t
.f:     pop bc
        pop de
        pop hl
        ret
; espera A sessenta avos de segundo
espera_q:
        ld b,a
        ld a,(frame)
        ld c,a
.l:     call vbl
        ld a,(frame)
        sub c
        cp b
        jr c,.l
        ret

; ---- teclado e joysticks ----
; le tudo em inp: b0 esq, b1 dir, b2 tiro, b3 H, b4 sair (SYMBOL SHIFT + Q)
entrada:
        ld e,0
        ld a,$FD                ; A S D F G
        in a,($FE)
        bit 0,a
        jr nz,.a
        set 0,e
.a:     bit 2,a
        jr nz,.b
        set 1,e
.b:     ld a,$DF                ; P O I U Y
        in a,($FE)
        bit 1,a
        jr nz,.c
        set 0,e
.c:     bit 0,a
        jr nz,.d
        set 1,e
.d:     ld a,$FE                ; CAPS SHIFT: as setas sao CAPS+5 e CAPS+8
        in a,($FE)
        ld d,a
        ld a,$F7                ; 1 2 3 4 5 (joystick 2 da Sinclair; seta esquerda)
        in a,($FE)
        bit 0,a
        jr nz,.e
        set 0,e
.e:     bit 1,a
        jr nz,.f
        set 1,e
.f:     bit 4,a
        jr nz,.g
        bit 0,d
        jr z,.f1
        set 2,e
        jr .g
.f1:    set 0,e
.g:     ld a,$EF                ; 0 9 8 7 6 (joystick 1 da Sinclair; seta direita)
        in a,($FE)
        bit 4,a
        jr nz,.h
        set 0,e
.h:     bit 3,a
        jr nz,.i
        set 1,e
.i:     bit 0,a
        jr nz,.j
        set 2,e
.j:     bit 2,a
        jr nz,.k
        bit 0,d
        jr nz,.k
        set 1,e
.k:     ld a,$7F                ; espaco, SYMBOL
        in a,($FE)
        ld d,a
        bit 0,a
        jr nz,.l
        set 2,e
.l:     TECLA $BF,4             ; H
        jr nz,.m
        set 3,e
.m:     bit 1,d
        jr nz,.n
        TECLA $FB,0             ; Q
        jr nz,.n
        set 4,e
.n:     ld a,(kemp)
        or a
        jr z,.o
        in a,($1F)
        rrca
        jr nc,.n1
        set 1,e
.n1:    rrca
        jr nc,.n2
        set 0,e
.n2:    and %00000100           ; bit 4 do Kempston
        jr z,.o
        set 2,e
.o:     ld a,(fuller)
        or a
        jr z,.p
        in a,($7F)
        bit 2,a
        jr nz,.o1
        set 0,e
.o1:    bit 3,a
        jr nz,.o2
        set 1,e
.o2:    rla
        jr c,.p
        set 2,e
.p:     ld a,e
        ld (inp),a
        ret
; Z = tiro de algum joystick apertado
fogo:   call entrada
        ld a,(inp)
        cpl
        and 4
        ret
; Z = nada apertado (teclado todo e botoes)
alguma: xor a
        in a,($FE)
        cpl
        and $1F
        ret nz
        ld a,(kemp)
        or a
        jr z,.f
        in a,($1F)
        and $1F
        ret nz
.f:     ld a,(fuller)
        or a
        ret z
        in a,($7F)
        cpl
        and $80
        ret
solta:  call vbl
        call alguma
        jr nz,solta
        ret
