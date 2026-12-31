# gera_tab.py - tabelas, chefes, textos (PT/EN) e capa comprimidos
# uso: python3 -I gera_tab.py capa.json saida.inc
import sys, json
capa, saida = sys.argv[1], sys.argv[2]
out=[]
def db(n,v):
    if n: out.append(n+':')
    for i in range(0,len(v),16): out.append('        db '+','.join(str(x) for x in v[i:i+16]))
def dw(n,v): out.append(n+': dw '+','.join(str(x) for x in v))
def s(n,t): out.append('%s: db "%s",0'%(n,t))
def lz(d):
    d=bytes(d); o=bytearray(); i=0; lit=bytearray()
    def flush():
        while lit:
            n=min(127,len(lit)); o.append(n-1); o.extend(lit[:n]); del lit[:n]
    head={}
    while i<len(d):
        best=0; bd=0
        for j in head.get(d[i:i+3],[])[::-1]:
            if i-j>256: break
            k=0
            while k<129 and i+k<len(d) and d[j+k]==d[i+k]: k+=1
            if k>best: best,bd=k,i-j
        if best>=3:
            flush(); o.append(128+best-3 if best<129 else 254); o.append(bd-1); step=min(best,129)
            if step==129: step=129; o[-2]=254; step=129
        else:
            lit.append(d[i]); step=1
        for k in range(step): head.setdefault(d[i+k:i+k+3],[]).append(i+k)
        i+=step
    flush(); o.append(255)
    return list(o)
def unlz(c):
    r=bytearray(); i=0
    while c[i]!=255:
        x=c[i]; i+=1
        if x<128: r+=bytes(c[i:i+x+1]); i+=x+1
        else:
            d=c[i]+1; i+=1
            for k in range(x-128+3): r.append(r[-d])
    return r
def comp(n,v):
    c=lz(v); assert unlz(c)==bytes(v); db(n,c); return len(c)

# ---- movimento e dificuldade ----
db('tab_x',[0,50,100,150,200,25,75,125,175,225,0,50,100,150,200])
db('tab_y',[8]*5+[30]*5+[52]*5)
db('tab_tri',[0,1,2,2,3,4,5,5,6,7,8,8,9,10,11,11,12,11,11,10,9,8,8,7,6,5,5,4,3,2,2,1])
db('tab_sen',[6,7,8,9,10,11,12,12,12,12,12,11,10,9,8,7,6,5,4,3,2,1,0,0,0,0,0,1,2,3,4,5])
db('ondula',[0,1,2,3,3,2,1,0]); db('ondula2',[0,1,2,3,4,5,6,7,8,8,7,6,5,4,3,2])
db('ondas',[0,1,2,128,3,4,5,129,6,7,8,130,9,10,11,12,131])
db('tb_pd',[13,10,8,7,5,4]); db('tb_pc',[9,7,6,5,4,3]); db('tb_ra',[80,42,36,32,28,24])
db('tb_q',[8,5,5,4,4,4]); db('tb_b',[12,0,253,251,249,247]); db('dano',[6,5,6,5,6])
# ---- cores: res cap dio led rf fus to92 xtal ind t220 disc valv pot ledoff ----
C=lambda *a:[x*16+1 for x in a]
cc=[(9,11,8),(5,7,4),(8,9,6),(3,11,7),(13,9,5),(15,7,11),(3,2,12),(15,14,7),(10,11,9),(2,7,3),(11,9,10),(7,5,15),(5,13,7),(14,14,14)]
db('cor_comp',[x for t in cc for x in C(*t)])
db('cor_led',C(3,9,7,13))
db('cor_ini',[2,2,3,2,6,0,2,0,2,6,2,6,6,2]); db('cor_fim',[8,14,9,12,14,19,11,19,8,12,14,12,14,12])
db('ch_q',[3,2,1,1]); db('ch_h',[17,25,25,25]); db('ch_wu',[3,5,8,11]); db('ch_n',[4,8,14,20])
dw('ch_sh',[4*17,6*25,9*25,12*25])
db('cor_chip',C(7,9,3,7, 3,13,3,13, 9,9,9,9, 11,11,11,11))
db('tab_cx',[20,150,80]); db('tab_cd',[1,255,1]); db('cyt_t',[8,38,68,8,46,0,8,0,0,8,0,0])
out.append('nome_sp: db 8,"SP0256",0'); out.append('nome_65: db 23,"65C02",0')
F3={'C':'111100100100111','D':'110101101101110','4':'101101111001001','0':'111101101101111','1':'010110010010111','7':'111001010010010'}
v=[]
for r in range(5):
    bits=''.join(F3[c][r*3:r*3+3]+'0' for c in 'CD4017'); v+=[int(bits[i:i+8],2) for i in (0,8,16)]
db('mini4017',v)
db('q_comp',[0,1,3,10,13]); db('qh',[10,19,19,19,19]); db('qhit',[138,128,128,128]); db('raia_x',[2,37,72,107,142,177,212,247])
db('quem',[0,0,0,0,0,1,1,1]); db('voa_v',[5,8,9]); db('voa_w',[22,30,30])
db('ofs0',[0,3,1,3]); db('ofs1',[1,2,0,2])

# ---- chefes: wc, h, topo, pinos, passo, vida, nivel, grade, cor, cor da instrucao ----
def cor(f,b): return f*16+b
BR=cor(1,15); RX=cor(15,13); gold=cor(1,10)
boss=[('Z80',16,48,40,20,6,40,1,0,BR,cor(7,1)),('NSC800',16,48,40,20,6,40,1,0,BR,cor(3,1)),
('8088',16,48,40,20,6,40,2,0,BR,cor(11,1)),('68000',18,56,40,32,4,64,2,0,RX,cor(9,1)),
('TMS9900',18,64,32,32,4,64,2,0,BR,cor(5,1)),('ALPHA',12,80,16,22,4,44,3,1,cor(1,14),cor(13,1)),
('PENTIUM PRO',12,80,16,24,4,100,3,1,RX,cor(7,1)),('1802',16,48,40,20,6,48,2,0,BR,cor(3,1)),
('4004',12,48,40,8,12,30,3,0,BR,cor(11,1)),('T800',12,72,24,20,4,80,3,1,RX,cor(8,1)),
('25120',16,48,40,8,16,60,3,0,BR,cor(14,1)),('6502',18,64,32,20,6,120,3,0,RX,cor(8,1))]
db('tb_boss',[x for b in boss for x in b[1:]])
s('s_boss','BOSS'); s('s_3esp','   ')
def R_(cx,y,cw,h,c): return [1,cx,y,cw,h,c]
def T(y,sx,sy,pas,t): return [2,y,sx,sy,pas]+list(t.encode())+[0]
def br(maker,name):
    g=len(name)<=6
    return T(5,1,1,8,maker)+T(17,2 if g else 1,3 if g else 2,14 if g else 8,name)+R_(0,20,1,8,cor(1,14))
arts=[br('ZILOG','Z80'), br('NATIONAL','NSC800'), br('INTEL','8088'),
 T(3,1,1,9,'MOTOROLA')+R_(3,14,12,28,gold)+T(17,2,2,13,'68000')+T(46,1,1,8,'MC68000L8')+R_(1,26,2,3,gold)+R_(15,26,2,3,gold),
 T(4,1,1,8,'TEXAS')+R_(3,14,12,34,gold)+T(24,1,2,9,'TMS9900')+T(52,1,1,8,'TMS9900JL'),
 T(3,1,1,8,'DIGITAL')+R_(2,16,8,40,gold)+T(28,1,2,9,'ALPHA')+T(44,1,1,24,'oo')+T(66,1,1,8,'21064'),
 T(4,1,1,8,'INTEL')+R_(1,16,10,48,gold)+T(22,1,2,8,'PENTIUM')+T(42,2,2,13,'PRO')+T(68,1,1,8,'INSIDE'),
 br('RCA','1802'),
 T(5,1,1,8,'INTEL')+T(17,2,3,14,'4004'),
 T(4,1,1,8,'INMOS')+R_(2,16,8,38,gold)+T(27,2,2,13,'T800')+R_(0,20,1,28,gold)+R_(11,20,1,28,gold)+T(61,1,1,8,'INMOS T8'),
 br('SIGNETICS','25120'),
 R_(4,5,1,3,cor(1,1))+R_(5,8,1,3,cor(1,1))+R_(13,5,1,3,cor(1,1))+R_(12,8,1,3,cor(1,1))+R_(4,11,2,4,cor(1,15))+R_(12,11,2,4,cor(1,15))
   +R_(3,20,12,28,gold)+T(23,2,3,14,'6502')+R_(6,50,6,2,cor(1,1))+T(54,1,1,8,'MOS'),
]
nomes=[]
for i,b in enumerate(boss):
    alvo=list(b[0].encode())+[0]; a=arts[i]
    k=next((k for k in range(len(a)) if a[k:k+len(alvo)]==alvo),None)
    if k is None: s('bn%d'%i,b[0]); nomes.append('bn%d'%i)
    else: nomes.append('art%d+%d'%(i,k))
dw('tb_bnome',nomes)
dw('tb_art',['art%d'%i for i in range(12)])
for i,a in enumerate(arts): db('art%d'%i,a+[0])
pal=['Nop','DJNZ','HLT','TRAP','BLWP','UNOP','HCF','IDL','JUN','STOPP','???','JAM']
out.append('tb_pal:')
for p in pal: out.append('        db "%s"'%p + ',0'*(8-len(p)))

# ---- ferro grande (fim de jogo) ----
db('fg_seg',[x for a in [(2,1),(2,2),(2,3),(6,3),(34,6),(5,18),(2,11),(44,14),(2,11),(6,6),(9,2)] for x in a]+[0])
# rosto do ferro: o mesmo do Apple II (comum/gera_desenhos), com os olhos ajustados para a cor
# valer de 8 em 8 pontos: o branco fica so nas colunas 120-135 (x de -8 a 7)
Rr=53; st=[]                              # (linha, x, largura, altura)
def par(r,x,n,a): st.extend([(r,x,n,a),(r,-x-n,n,a)])   # e o espelho
st+=[(21,-3,6,2),(32,-3,6,2)]             # fendas do tubo
par(Rr+1,-6,4,4); par(Rr+3,-9,4,4); par(Rr+5,-11,4,4)   # sobrancelhas
st+=[(Rr+10,-11,22,1),(Rr+20,-11,22,2)]   # contorno dos olhos
par(Rr+11,-11,3,9); st+=[(Rr+11,-1,2,9)]
par(Rr+14,-6,3,5)                         # pupilas olhando para baixo
st+=[(Rr+26,-6,12,3)]; par(Rr+28,-9,4,4); par(Rr+31,-11,4,4)   # boca
st+=[(Rr+38,-14,28,1),(Rr+41,-14,28,1)]   # pegada do cabo
db('fg_tr',[x for r,x0,n,a in sorted(st) for x in (r,x0&255,n,a)]+[255])
out.append('OLHO_1 = %d' % (Rr+11)); out.append('OLHO_N = 9')
db('fg_c',[40,33,27,21,16,11,8,5,3,1,0,0])
db('z_n',[0,1,3,4,10,12,7,6]); db('z_col',[2,2,2,2,27,27,27,27]); db('z_y0',[20,55,90,125,20,55,90,125])

# ---- textos: blocos (linha, texto, 0)... 254 ----
def bloco(l):
    v=[]
    for y,t in l:
        assert len(t)<=30 or (y not in (0,23) and len(t)<=30),(t,len(t)); v+=[y]+list(t.encode())+[0]
    return v+[254]
menu_pt=bloco([(2,"E L E T R O M A N I A"),(3,"versao 1.02 - MSX"),(5,"Terca-feira na bancada do"),(6,"Tabajara Labs. Alguem encosta"),
(7,"um fio solto na gaveta de"),(8,"sucata... ESTALO! Um resistor"),(9,"de 4k7 abre os olhos. Logo a"),(10,"gaveta inteira esta de pe,"),
(11,"querendo vinganca! E atras"),(12,"dela vem os chefoes: os"),(13,"processadores, ofendidos por"),(14,"terem sido trocados. So"),
(15,"sobrou uma ferramenta: VOCE,"),(16,"o ferro de soldar. Boa sorte."),(18,"Conte o que achou do jogo:"),
(19,"alexandre.tabajara@gmail.com")])
menu_en=bloco([(2,"E L E T R O M A N I A"),(3,"version 1.02 - MSX"),(5,"A Tuesday at the Tabajara"),(6,"Labs workbench. A loose wire"),
(7,"touches the junk drawer..."),(8,"ZAP! A 4k7 resistor opens its"),(9,"eyes. Soon the whole drawer"),(10,"is up, looking for revenge!"),
(11,"Behind them come the bosses:"),(12,"the processors, upset about"),(13,"being replaced. Only one tool"),
(14,"is left: YOU, the soldering"),(15,"iron. Good luck."),(16,"Don't burn your finger!"),(18,"Tell me what you think of it:"),
(19,"alexandre.tabajara@gmail.com")])
aj_pt=bloco([(2,"E L E T R O M A N I A"),(3,"- AJUDA -"),(5,"Voce e o ferro de soldar."),(6,"Acerte os componentes antes"),(7,"que cheguem em voce."),
(9,"Setas ou A / D      mover"),(10,"Joystick            mover"),(11,"Espaco ou botao    atirar"),(12,"H ajuda          ESC sair"),
(14,"Desvie dos raios e das pecas!"),(15,"Cada tiro gasta bateria;"),(16,"acerto repoe. Atirar demais"),(17,"superaquece o ferro."),
(18,"Acerte o que passa no alto!"),(19,"A cada 3 ondas, DESAFIO."),(20,"Depois de 17, um CHEFE (CPU)."),(22,"Aperte uma tecla para voltar")])
aj_en=bloco([(2,"E L E T R O M A N I A"),(3,"- HELP -"),(5,"You are the soldering iron."),(6,"Shoot the components before"),(7,"they get to you."),
(9,"Arrows or A / D      move"),(10,"Joystick             move"),(11,"Space or button     shoot"),(12,"H help           ESC quit"),
(14,"Dodge the sparks and parts!"),(15,"Each shot drains battery;"),(16,"hits refill it. Too much"),(17,"shooting overheats you."),
(18,"Hit what flies on top!"),(19,"Every 3 waves: SURVIVE."),(20,"After 17, a BOSS (a CPU)."),(22,"Press a key to go back")])
def frases(l):
    v=[]
    for t in l: assert len(t)<=32,t; v+=list(t.encode())+[0]
    return v+[254]
fpt=["Eletromania!","Ai!","Ugh","Uuui","E morreu...","Cuidado!","Fim de jogo","Desafio","Bonus!","Ta quente!","",
"O mundo cabe em 64K","Eu sou mais economico","640K da e sobra","Eu sou Mac, Amiga e Atari","Cade meus registradores?",
"Sessenta e quatro bits, bebe","Pentium inside, cannot divide","Eu ja fui pro espaco","Respeita o vovo","Hasta la vista, baby",
"So escrevo, nunca leio","Nesta casa mando eu"]
fen=["Eletromania!","Ouch!","Ugh","Oh no","And it is dead","Watch out!","Game over","Challenge","Bonus!","Too hot!","",
"The world fits in 64K","I am more economical","640K ought to be enough","I am a Mac, an Amiga and Atari","Where are my registers?",
"Sixty four bits, baby","Pentium inside, cannot divide","I have been to space","Respect your grandpa","Hasta la vista, baby",
"I only write, never read","In this house, I rule"]
tam={}
for n,v in (('lz_menu_pt',menu_pt),('lz_menu_en',menu_en),('lz_aj_pt',aj_pt),('lz_aj_en',aj_en),('lz_fr_pt',frases(fpt)),('lz_fr_en',frases(fen))):
    tam[n]=comp(n,v)
for l,a in (('pt',('BATERIA','SCORE:','CALOR:','DESAFIO','FIM DE JOGO')),('en',('BATTERY','SCORE:','HEAT: ','SURVIVE',' GAME OVER '))):
    for n,t in zip(('bat','sco','cal','des','fim'),a): s('s_%s_%s'%(n,l),t)
    dw('tab_'+l,['s_%s_%s'%(n,l) for n in ('bat','sco','cal','des','fim')])
s('s_lin',"(E)nglish (P)ortugues (S)om")
s('s_jog_pt',"ESPACO ou botao: JOGAR"); s('s_jog_en',"SPACE or button: PLAY ")
s('s_letr',"(C) 2026 Tabajara Labs - www.tabalabs.com.br *** ")
out.append("s_moldura = s_letr+25")
# ---- capa ----
pat,colm=json.load(open(capa))
out.append('    IFDEF CAPA32'); a=comp('lz_capa',pat); b=comp('lz_capacor',colm); out.append('    ENDIF')
open(saida,'w').write('\n'.join(out)+'\n')
print('capa',a,b,tam)
