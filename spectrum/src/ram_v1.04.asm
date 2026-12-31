; ================= variaveis (RAM) =================
RAM_INI equ $DD00
        ORG RAM_INI
oam:        ds 80
perna:      ds 120
pinx:       ds 32
            ds 24
oam_ant:    ds 80             ; estas listas ficam todas numa pagina (ELEM conta com isso)
vivo:       ds 16
resx:       ds 16
resy:       ds 16
keyx:       ds 16
keyy:       ds 16
cor_idx:    ds 16             ; cor de cada componente da onda
sh_a:       ds 16             ; endereco de cada um dos 8 deslocamentos (LED: aceso e apagado)
sh_b:       ds 16
            ds 48
lz_ring:    ds 256
WBUF:       ds 3072
spr_buf:    ds SPR_RAM
chip_tmp:   ds 11*25
ctab:       ds 1
cdir:       ds 3
cyt:        ds 3
ny:         ds 3
falta:      ds 3
q_on:       ds NQ
q_x:        ds NQ
q_y:        ds NQ
q_t:        ds NQ
n_v:        ds 6
n_h:        ds 6
ra_on:      ds NRAIO
ra_x:       ds NRAIO
ra_y:       ds NRAIO
pino:       ds 64
linha_buf:  ds 34
txt_lin:    ds 34
pts:        ds 6
g_tmp:      ds 14
fu_y:       ds 8
z_y:        ds 8
z_xc:       ds 8
t_bat:      ds 2
t_sco:      ds 2
t_cal:      ds 2
t_des:      ds 2
t_fim:      ds 2
        ; bloco do retangulo/texto do chefe (ordem importa)
r_cx:       ds 1
r_y:        ds 1
r_cw:       ds 1
r_h:        ds 1
r_cor:      ds 1
ty:         ds 1
tsx:        ds 1
tsy:        ds 1
tpas:       ds 1
        ; ficha do chefe (ordem importa)
bf_wc:      ds 1
bf_h:       ds 1
bf_top:     ds 1
bf_npp:     ds 1
bf_sp:      ds 1
bf_vida:    ds 1
bf_niv:     ds 1
bf_pga:     ds 1
bf_cor:     ds 1
bf_palc:    ds 1
    MACRO B nome
nome:       ds 1
    ENDM
    MACRO W nome
nome:       ds 2
    ENDM
        B frame
        B quadro
        B inp
        B dir
        B nf
        B lf
        B passo_t
        B t_ext
        B mudo
        B modo
        B tem_ay
        B fuller
        B kemp
        W ay_pr
        W ay_pd
        B hz60
        B maq
        W maq_t
        B cinco
        B tocando
        W fase1
        W fase2
        W bip1
        W semente
        B sobra
        B tq
        B vq
        B lf2
        B passos
        B ep_esp
        B bk_cor
        B c_topo
        B c_hd
        B sujo
        B nspr
        B bk_lead
        B bk_ini
        B bk_fim
        B bk_mudou
        B blvis
        B blrows
        B sp_w
        B sp_c
        B sp_y
        B sp_h
        W sg_s
barra_ant:  ds 21
ay_reg:     ds 14
        B voz_tipo
        W voz_p
        B voz_ult
        B voz_ton
        B voz_rep
        B lingua
        B jogando
        B rnd
        B tcor
        B tmp
        B par
        B idx
        B vel
        B nv
        B ny_t
        B tipo
        B comp
        B comp_alt
        B turmas
        B mov
        B terco
        B desce
        B andou
        B lim_d
        B restam
        B onda
        B vidas
        B bat
        B calor
        B quente
        B t6
        B termo_ant
        B adapt
        B limpas
        B apanhou
        B forca
        B passo_d
        B passo_c8
        B bateu
        B piscas
        B ferro_x
        B tiro_on
        B tiro_x
        B tiro_y
        B msg_t
        B rep_id
        W rep_t
        ; desenho
        B bcol
        B by
        B bw
        B bh
        W bsrc
        W bct
        B bmode
        B brows
        B bskip
        B bcur
        B bcnt
        W shsize
        B cur_x
        B k_comp
        B k_cor
        B gwu
        B gw
        B gh
        W g_src
        W g_dst
        B g_marg
        B g_row
        B g_s
        ; integrados
        B ct
        B nchip
        B chh
        B cw
        B cn
        B pernas2
        B largp
        B xmax
        W chsh
        B tx
        B col
        B dist
        B lado
        B kk
        B lini
        B pix
        B ss
        W ptr_d
        B esx
        B edir
        B econt
        ; desafio, raios, passantes
        B desafio
        B espera
        B batidas
        B raias
        B q_ciclo                ; 4,3,2,1: a 2 e a peca que cai em cima do ferro
        B q_alvo                 ; x dessa peca
        W q_de                   ; faixa proibida: deste ciclo e do anterior
        W q_ate
        B q_d
        B q_novo
        B q_ant
        B q_passo
        B qc
        W resta
        B z_i
        B ra_i
        B ra_inv
        B ra_esp
        B ra_alvo
        B ra_t
        B ra_n
        B ep_on
        B ep_x
        B ep_tipo
        B ep_msg
        B ep_col
        ; chefes
        B chefe
        B boss
        B b_col
        B b_x0
        B b_x1
        B b_pt
        B b_fim
        B b_base
        B pinos_n
        B vida
        B vida_tot
        B acum
        B centro
        W qual
        B qual_x
        W pal_s
        W pal_o
        B p_larg
        B p_lim
        B p_off
        B t_x
        B t_y
        B t_t
        B alvo
        B passo_n
        B cont_p
        B r_x0
        B r_nb
        W r_str
        B r_lin
        B r_fl
        B r_cxp
        ; som
        B d0
        W ea_p
        W ea_d
        B ea_n
        B eb_p
        B eb_n
        B bz
        B mus_on
        B mus_id
        B mus_t
        W mus_p
        W bx_p
        B bx_v
        ; telas
        B lz_w
        B st_fase
        B st_lin
        W st_ptr
        W cor_end
        B mq_f
        B mq_t
        B mq_i
        B fg_est
        B fg_liso
        B fg_cor2
        B fg_row
        B fg_n
        B fg_hw
        B fg_cx
        B z_tipo
        B z_est
        B z_fase
RAM_FIM:
        ASSERT low oam == 0
        ASSERT high sh_b == high vivo
        ASSERT oam_ant == oam+256
        ASSERT low lz_ring == 0
