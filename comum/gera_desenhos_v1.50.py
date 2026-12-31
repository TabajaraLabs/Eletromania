# gera_desenhos_v1.50.py - desenhos do Eletromania, usados por todas as versoes.
# Uso: python3 gera_desenhos_v1.50.py saida.inc
#   O MSX nao usa as tabelas em assembly: msx/ferramentas le daqui COMP, SPR, VOA e RAIO.
# fonte miuda 3x5 (traco de 1 pixel) para o que vai escrito dentro das pecas
F3={'0':'111 101 101 101 111','1':'010 110 010 010 111','3':'111 001 011 001 111','4':'101 101 111 001 001',
    '7':'111 001 010 010 010','8':'111 101 111 101 111','L':'100 100 100 100 111','S':'011 100 010 001 110',
    'D':'110 101 101 101 110','A':'010 101 111 101 101',
    'C':'011 100 100 100 011'}
def miudo(t):
    p=set()
    for i,c in enumerate(t):
        for y,l in enumerate(F3[c].split()):
            for j,v in enumerate(l):
                if v=='1': p.add((i*4+j,y))
    return p
def vazado(rows,t,x0,y0):          # letras escuras num corpo claro
    rows=[list(r) for r in rows]
    for x,y in miudo(t): rows[y0+y][x0+x]='.'
    return [''.join(r) for r in rows]
import sys
def art(rows, h):
    rows = rows + [''] * (h - len(rows))
    return rows
SPR = {
 # ferro de soldar (2 colunas vazias de cada lado: apaga o proprio rastro)
 'iron': art(["........##", "........##", ".......####", ".......####", "......######", "......######",
              "........##", "........##", "....##########", "....##########", "......######", "......######",
              "......##..##", "......######", "......######", "........##"], 16),
 # pingo: 4 linhas vazias embaixo apagam o rastro na subida de 4 px
 'drop': art(["........##", ".......####", "......######", "......######", ".......####", "........##"], 10),
 'nada': art([], 20),
}
# ---- ondas pequenas: 10 linhas, 2 vazias em cima e embaixo (ondulacao + descida) ----
# esponja: 2 colunas vazias de cada lado
SPR['esp'] = art(["....##############", "..##################", "..####..######..####", "..##################", "..########..########",
                  "..##..##########..##", "..##################", "....##############", "", ""],10)
# "Nop" de desenho animado: letras gordas, cada uma numa altura; 2 quadros para balancar
out = []
def bytes_(name, v):
    out.append(name + ':')
    for i in range(0, len(v), 16):
        out.append('  .byte ' + ','.join('$%02X' % b for b in v[i:i+16]))
for n, rows in SPR.items():
    # o sprite vazio e todo zero: os 7 deslocamentos apontam para o mesmo bloco
    out.append('spr_%s: .word %s' % (n, ','.join('s_%s%d' % (n, 0 if n=='nada' else s) for s in range(7))))
    for s in range(1 if n=='nada' else 7):
        v = []
        for r in rows:
            bits = 0
            for i, c in enumerate(r):
                if c == '#': bits |= 1 << (i + s)
            assert bits < 1 << 28, n
            b4 = [(bits >> (7 * k)) & 0x7F for k in range(4)]
            if n=='esp':
                # Apple II e TK2000: laranja (o HGR nao tem amarelo). A esponja so anda em x par, entao
                # o deslocamento diz a paridade da coluna e a cor ja vai pronta no desenho
                b4 = [(b & (0x55 if (s+k)&1 else 0x2A)) | 0x80 for k,b in enumerate(b4)]
            v += b4
        bytes_('s_%s%d' % (n, s), v)
ad = [0x2000 + (y & 7) * 1024 + ((y >> 3) & 7) * 128 + (y >> 6) * 40 for y in range(192)]
bytes_('ylo', [a & 255 for a in ad]); bytes_('yhi', [a >> 8 for a in ad])
bytes_('div7', [x // 7 for x in range(256)]); bytes_('mod7', [x % 7 for x in range(256)])

F={'0':"01110 10001 10011 10101 11001 10001 01110",'1':"00100 01100 00100 00100 00100 00100 01110",'2':"01110 10001 00001 00110 01000 10000 11111",
'3':"11110 00001 00001 01110 00001 00001 11110",'4':"00010 00110 01010 10010 11111 00010 00010",'5':"11111 10000 11110 00001 00001 10001 01110",
'6':"00110 01000 10000 11110 10001 10001 01110",'7':"11111 00001 00010 00100 01000 01000 01000",'8':"01110 10001 10001 01110 10001 10001 01110",
'9':"01110 10001 10001 01111 00001 00010 01100",'B':"11110 10001 10001 11110 10001 10001 11110",'A':"01110 10001 10001 11111 10001 10001 10001",
'T':"11111 00100 00100 00100 00100 00100 00100",'E':"11111 10000 10000 11110 10000 10000 11111",'R':"11110 10001 10001 11110 10100 10010 10001",
'I':"01110 00100 00100 00100 00100 00100 01110",'F':"11111 10000 10000 11110 10000 10000 10000",'M':"10001 11011 10101 10101 10001 10001 10001",
'D':"11110 10001 10001 10001 10001 10001 11110",'S':"01111 10000 10000 01110 00001 00001 11110",'C':"01110 10001 10000 10000 10000 10001 01110",'L':"10000 10000 10000 10000 10000 10000 11111",'O':"01110 10001 10001 10001 10001 10001 01110",
'Y':"10001 10001 01010 00100 00100 00100 00100",'H':"10001 10001 10001 11111 10001 10001 10001",
'U':"10001 10001 10001 10001 10001 10001 01110",'V':"10001 10001 10001 10001 10001 01010 00100",'N':"10001 11001 10101 10101 10011 10001 10001",
' ':"00000 00000 00000 00000 00000 00000 00000",'*':"00100 00100 01110 01110 00100 01110 01010"}
def glifo(c):
    v=[]
    for r in F[c].split():
        b=0
        for i,p in enumerate(r):
            if p=='1': b|=3<<i          # traco de 2 pixels = branco
        v.append(b&0x7F)
    return v+[0]
bytes_('digitos',[b for c in '0123456789' for b in glifo(c)])
bytes_('txt_bat',[b for c in 'BATERIA' for b in glifo(c)])
F[':']="00000 00100 00100 00000 00100 00100 00000"
F['.']="00000 00000 00000 00000 00000 01100 01100"
bytes_('txt_cal',[b for c in 'CALOR:' for b in glifo(c)])
bytes_('txt_sco',[b for c in 'SCORE:' for b in glifo(c)])
bytes_('txt_pto',glifo('.'))
F['W']="10001 10001 10001 10101 10101 11011 10001"
bytes_('txt_wav',[b for c in 'WAVE:' for b in glifo(c)])
bytes_('txt_des',[b for c in 'DESAFIO' for b in glifo(c)])
F['J']="00111 00010 00010 00010 00010 10010 01100"
F['G']="01110 10001 10000 10111 10001 10001 01110"
bytes_('txt_fim',[b for c in 'FIM DE JOGO' for b in glifo(c)])
bytes_('icone',glifo('*'))
en=[]
for nome,t in (('en_bat','BATTERY'),('en_cal','HEAT: '),('en_des','SURVIVE'),('en_fim',' GAME OVER ')):
    v=[b for c in t for b in glifo(c)]
    en.append(nome+': .byte '+','.join(str(b) for b in v))
    en.append(nome+'_n = * - '+nome)
open(sys.argv[1].replace('sprites.inc','en.inc'),'w').write('\n'.join(en)+'\n')
VELHOS='SPR[\'res\'] = art([\'\',".....##########", ".....#..##..#.#", "..####..##..#.####", "..####..##..#.####", ".....#..##..#.#", ".....##########",\'\'],10)\nSPR[\'cap\'] = art([\'\', \'.....############\', \'....##############\', \'....########....##\', \'....########....##\', \'....##############\', \'....########....##\', \'....########....##\', \'....##############\', \'....########....##\', \'....########....##\', \'....##############\', \'.....############\', \'.......##....##\', \'.......##....##\', \'.......##....##\', \'.......##\', \'\'],18)\nSPR[\'dio\'] = art([\'\',\'\',".....########..#", ".....########..#", "..###########..###", "..###########..###", ".....########..#", ".....########..#"],10)\n'
# ---- componentes: arte sem deslocamento, 4 bytes por linha (o jogo gera os 7 em RAM) ----
def linha_bytes(r, W):
    bits=0
    for i,c in enumerate(r):
        if c=='#': bits|=1<<i
    assert bits < 1<<(7*W)
    return [(bits>>(7*k))&0x7F for k in range(W)]
def D(*rows):                      # desenho de 18 colunas, comecando na coluna 2
    assert all(len(r)<=18 for r in rows), rows
    return ['..'+r for r in rows]
OLD={}
exec(VELHOS, {'art':art,'SPR':OLD})
COMP=[]                            # (nome, linhas, turmas, movimento)
def alto(nome, mov, rows):
    assert len(rows)<=16, (nome,len(rows))
    rows=[r for r in rows]+['']*(16-len(rows))
    COMP.append((nome, ['','']+rows+[''], 3, mov))   # 2 linhas vazias em cima: desce + onda no mesmo passo
def baixo(nome, mov, rows):
    rows=['']+list(rows)
    rows=(rows+['']*10)[:10]
    COMP.append((nome, rows, 2, mov))
baixo('res',0,OLD['res'])
alto('cap',1,OLD['cap'][1:17])
baixo('dio',2,OLD['dio'])
alto('led',5,D("......######......","....##########....","....###..#####....","....##..######....",
 "....##..######....","....##..######....","....##########....","....##########....","..##############..",
 "..##############..","......##..##......","......##..##......","......##..##......","......##..##......",
 "..........##......","..........##......"))
alto('rf',3,D(".........##.......","........###.......",".......####.......",".......####.......",
 "......######......",".....########.....","##################","##################",
 "##################","##################",".....########.....","......######......",
 ".......####.......",".......####.......",".......####.......",".......####......."))
baixo('fus',4,['']+D("####..........####","##################","####...##.....####",
 "####.....##...####","##################","####..........####"))
alto('to92',2,D("....##########....","..##############..","..##############..","..####......####..",
 "..##############..","..######....####..","..##############..","..##############..","..##############..",
 "....##..##..##....","....##..##..##....","..##....##....##..","..##....##....##..","..##....##....##..",
 "..##....##....##.."))
alto('xtal',3,D("....##########....","..####......####..","..##..........##..","..##..........##..",
 "..##..######..##..","..##..........##..","..##..######..##..","..##..........##..","..##..........##..",
 "..##..........##..","##################","##################","......##..##......","......##..##......",
 "......##..##......","......##..##......"))
baixo('ind',4,['']+D("....##..##..##....","..##..##..##..##..","..##..##..##..##..","..##..##..##..##..",
 "####..##..##..####","....##..##..##...."))
alto('t220',1,D("....##########....","....####..####....","....####..####....","....##########....",
 "..##############..","..##############..","..##..........##..","..##############..","..##############..",
 "..##############..","....##..##..##....","....##..##..##....","....##..##..##....","....##..##..##....",
 "....##..##..##....","....##..##..##...."))
alto('disc',5,D(*vazado(["......######......","...############...",".################.",
 "##################","##################","##################","##################","##################",
 "##################","##################",".################.","...############...",
 "....##......##....","....##......##....","....##......##....","....##......##...."],'104',4,3)))
alto('valv',2,D("........##........","......######......","....##......##....","..##..........##..",
 "..##..######..##..","..##..##..##..##..","..##..##..##..##..","..##..##..##..##..","..##..######..##..",
 "..##....##....##..","..##....##....##..","..##..........##..","##################","##################",
 "....##..##..##....","....##..##..##...."))
alto('pot',3,D("......##..##......","......##..##......","......######......","....##########....",
 "..####......####..",".###..........###.",".##....####....##.",".##...######...##.",
 ".##....####....##.",".###..........###.","..####......####..","....##########....",
 "..##....##....##..","..##....##....##..","..##....##....##..","..##....##....##.."))
# LED apagado (peca 13): so o contorno, sem nada dentro
_l=[c for c in COMP if c[0]=='led'][0][1]
_p={(x,y) for y,r in enumerate(_l) for x,ch in enumerate(r) if ch=='#'}
for y in range(2,12):                        # corpo: preenche antes (tira o reflexo de dentro)
    xs=[x for x,yy in _p if yy==y]
    _p|={(x,y) for x in range(min(xs),max(xs)+1)}
def _dentro(x,y): return y<12 and all(q in _p for q in ((x-2,y),(x-1,y),(x+1,y),(x+2,y),(x,y-1),(x,y+1)))
COMP.append(('led_off',[''.join('#' if (x,y) in _p and not _dentro(x,y) else '.' for x in range(28)) for y in range(len(_l))],3,5))
for n,(nome,rows,turmas,mov) in enumerate(COMP):
    bytes_('c%d'%n, [b for r in rows for b in linha_bytes(r,4)])
out.append('NCOMP = %d' % len(COMP))
out.append('c_artl:  .byte '+','.join('<c%d'%n for n in range(len(COMP))))
out.append('c_arth:  .byte '+','.join('>c%d'%n for n in range(len(COMP))))
bytes_('c_h',[len(c[1]) for c in COMP])
bytes_('c_alvo',[len(c[1])-1 for c in COMP])
bytes_('c_tur',[c[2] for c in COMP])
bytes_('c_mov',[c[3] for c in COMP])
# ---- circuitos integrados (tambem sem deslocamento); os de 28 e 40 sao altos e tem nome ----
F['P']="11110 10001 10001 11110 10000 10000 10000"
for t,(n,W,H,nome) in enumerate(((4,4,17,''),(8,6,25,'CD4017'),(14,10,25,'SP0256'),(20,13,25,'65C02'))):
    larg=n*4
    rows=[set() for _ in range(H)]
    for k in range(n):
        for y in (2,3,4,H-4,H-3,H-2): rows[y] |= {2+k*4, 3+k*4}
    rows[5] |= set(range(1,larg+1)); rows[H-5] |= set(range(1,larg+1))
    fino = nome=='CD4017'
    for y in range(6,H-5): rows[y] |= {1,larg} if fino else {1,2,larg-1,larg}
    for y in ((17,18) if fino else (H//2-1,H//2)): rows[y] |= {4,5} if fino else {5,6}   # ponto do pino 1
    if fino:
        for x,y in miudo(nome): rows[y+9].add(x+5)
    elif nome:
        x0 = (larg - (len(nome)*7-1))//2 + 2
        for i,c in enumerate(nome):
            for y,l in enumerate(F[c].split()):
                for j,p in enumerate(l):
                    if p=='1': rows[y+9] |= {x0+i*7+j, x0+i*7+j+1}
    v=[]
    for r in rows:
        bits=0
        for i in r: bits|=1<<i
        assert bits < 1<<(7*W)
        v += [(bits>>(7*k))&0x7F for k in range(W)]
    bytes_('chip%d'%t, v)
# ---- passantes la de cima: 7 deslocamentos x 8 bytes x 9 linhas ----
EP=["..##..##..##..##..##","..##################","..########....########","..#######..##..#######",
    "..########....########","..##################","..##..##..##..##..##","",""]
EP=["","...##..##..##..##..##","..####################","..########....########","..#######..##..#######",
    "..########....########","..####################","...##..##..##..##..##",""]
def texto_neg(t):                   # modulo pequeno, letras escuras, pinos embaixo
    larg=len(t)*4+3
    rows=['..'+'#'*larg]*7
    rows=vazado(rows,t,4,1)
    pinos='..'+''.join('#' if i%4 in (1,2) else '.' for i in range(larg))
    return [r.ljust(56,'.') for r in rows+[pinos,pinos]]
def sete(t):                        # displays de 7 segmentos acesos
    SEG={'6':'afgedc','5':'afgcd','0':'abcdef','2':'abged'}
    rows=[set() for _ in range(9)]
    for i,c in enumerate(t):
        x=2+i*10
        h=set(range(x+1,x+6)); 
        for k in SEG[c]:
            if k=='a': rows[0]|=h
            if k=='g': rows[4]|=h
            if k=='d': rows[8]|=h
            if k in 'fb':
                for y in (1,2,3): rows[y]|={x,x+1} if k=='f' else {x+5,x+6}
            if k in 'ec':
                for y in (5,6,7): rows[y]|={x,x+1} if k=='e' else {x+5,x+6}
    return [''.join('#' if x in r else '.' for x in range(56)) for r in rows]
F['D']="11110 10001 10001 10001 10001 10001 11110"
VOA=[EP, texto_neg('DALLAS'), sete('6502')]
larg=[]
for t,rows in enumerate(VOA):
    larg.append(max(i for r in rows for i,c in enumerate(r) if c=='#')-1)
    out.append('spr_voa%d: .word %s' % (t, ','.join('v%d_%d'%(t,k) for k in range(7))))
    for k in range(7):
        v=[]
        for r in rows:
            bits=0
            for i,c in enumerate(r):
                if c=='#': bits|=1<<(i+k)
            assert bits < 1<<56
            v+=[(bits>>(7*n))&0x7F for n in range(8)]
        bytes_('v%d_%d'%(t,k), v)
out.append('voa_l:  .byte <spr_voa0,<spr_voa1,<spr_voa2')
out.append('voa_h:  .byte >spr_voa0,>spr_voa1,>spr_voa2')
out.append('voa_w:  .byte %d,%d,%d' % tuple(larg))
out.append('voa_v:  .byte 5,8,9          ; x 100 pontos')
# ---- ferro grande (fim de jogo): 114 linhas em pixels, centro no pixel 63 da janela ----
SEG=[(2,1),(2,2),(2,3), (6,3), (34,6), (5,18), (2,11),(44,14),(2,11), (6,6), (9,2)]   # (linhas, meia largura)
assert sum(n for n,h in SEG)==114
out.append('.segment "DADOS"')
bytes_('fs_n',[n for n,h in SEG]+[0]); bytes_('fs_hw',[h for n,h in SEG])
RUNS=[]                                  # tracos pretos: (linha, x relativo ao centro, comprimento)
def risco(lin,x,n): RUNS.append((lin,63+x,n))
# rosto reforcado: tracos com altura e olhos brancos
ALT=[]
def caixa(lin,x,larg,alt): risco(lin,x,larg); ALT.append(alt)
def par(lin,x,larg,alt): caixa(lin,x,larg,alt); caixa(lin,-x-larg,larg,alt)   # e o espelho
R=53                                 # primeira linha do cabo (28 pontos: -14..13)
caixa(21,-3,6,2); caixa(32,-3,6,2)   # fendas do tubo
par(R+1,-6,4,4); par(R+3,-9,4,4); par(R+5,-11,4,4)   # sobrancelhas grossas e tristes
caixa(R+10,-12,24,1)                 # contorno dos olhos (o branco vem de fr_olho)
par(R+11,-12,2,9); par(R+11,-2,2,9)
par(R+14,-8,4,5)                     # pupilas olhando para baixo
caixa(R+20,-12,24,2)
caixa(R+26,-6,12,3); par(R+28,-9,4,4); par(R+31,-11,4,4)   # boca bem caida
caixa(R+38,-14,28,1); caixa(R+41,-14,28,1)   # pegada do cabo
bytes_('fr_l',[r[0] for r in RUNS]); bytes_('fr_x',[r[1] for r in RUNS]); bytes_('fr_n',[r[2] for r in RUNS])
bytes_('fr_a',ALT)
# nas linhas dos olhos, estes pontos ficam brancos (4 bytes do cabo, pontos -14..13)
branco=set(range(-10,-2))|set(range(2,10))
bytes_('fr_olho',[sum(1<<b for b in range(7) if n*7+b-14 in branco) for n in range(4)])
out.append('OLHO_1 = %d' % (R+11)); out.append('OLHO_N = 9')
out.append('NRISCO = %d' % len(RUNS))
C=[40,33,27,21,16,11,8,5,3,1,0,0]        # quanto a ponta entorta, de 4 em 4 linhas
bytes_('fr_curva',[c*e//3 for e in range(4) for c in C])
out.append('.code')
open(sys.argv[1], 'w').write('\n'.join(out) + '\n')

# ---- bosses: corpos brancos com letras escuras; linhas iguais sao guardadas uma vez so ----
L5={'Z':"11111 00001 00010 00100 01000 10000 11111",'I':"11111 00100 00100 00100 00100 00100 11111",
'L':"10000 10000 10000 10000 10000 10000 11111",'O':"01110 10001 10001 10001 10001 10001 01110",
'G':"01110 10001 10000 10111 10001 10001 01111",'N':"10001 11001 11001 10101 10011 10011 10001",
'A':"01110 10001 10001 11111 10001 10001 10001",'T':"11111 00100 00100 00100 00100 00100 00100",
'S':"01111 10000 10000 01110 00001 00001 11110",'C':"01110 10001 10000 10000 10000 10001 01110",
'E':"11111 10000 10000 11110 10000 10000 11111",'M':"10001 11011 10101 10101 10001 10001 10001",
'R':"11110 10001 10001 11110 10100 10010 10001",'X':"10001 10001 01010 00100 01010 10001 10001",
'D':"11110 10001 10001 10001 10001 10001 11110",'H':"10001 10001 10001 11111 10001 10001 10001",
'P':"11110 10001 10001 11110 10000 10000 10000",'U':"10001 10001 10001 10001 10001 10001 01110",
'B':"11110 10001 10001 11110 10001 10001 11110",'8':"01110 10001 10001 01110 10001 10001 01110",
'0':"01110 10001 10001 10001 10001 10001 01110",'6':"00110 01000 10000 11110 10001 10001 01110",
'9':"01110 10001 10001 01111 00001 00010 01100",' ':"00000 00000 00000 00000 00000 00000 00000"}
# nome, col, bytes, altura, pinos por fila, 1o pino, passo, pga, tiros por NOP, marca, estilo, topo
BOSS=[('Z80',11,18,48,20,80,6,0,1,'ZILOG','br',40),
 ('NSC800',11,18,48,20,80,6,0,1,'NATIONAL','br',40),
 ('8088',11,18,48,20,80,6,0,2,'INTEL','br',40),
 ('68000',10,20,56,32,77,4,0,2,'MOTOROLA','m68k',40),
 ('TMS9900',10,20,64,32,77,4,0,2,'TEXAS','tms',32),
 ('ALPHA',14,13,80,22,100,4,1,3,'DIGITAL','alpha',16),
 ('PENTIUM PRO',13,14,80,24,93,4,1,3,'INTEL','ppro',16),
 ('1802',11,18,48,20,80,6,0,2,'RCA','br',40),
 ('4004',13,14,48,8,96,12,0,3,'INTEL','br',40),
 ('T800',14,13,72,20,100,4,1,3,'INMOS','tran',24),
 ('25120',11,18,48,8,84,16,0,3,'SIGNETICS','br',40),
 ('6502',10,20,64,20,82,6,0,3,'MOS','rebel',32)]
L5.update({'1':"00100 01100 00100 00100 00100 00100 01110",'2':"01110 10001 00001 00110 01000 10000 11111",
'4':"00010 00110 01010 10010 11111 00010 00010",'5':"11111 10000 11110 00001 00001 10001 01110"})
L5['J']="00111 00010 00010 00010 00010 10010 01100"
pool=[]; o2=[]
def emite(name,v):
    o2.append(name+':')
    for i in range(0,len(v),16): o2.append('  .byte '+','.join(str(b) for b in v[i:i+16]))
# cores: 0 preto, 1 branco, 2 roxo (ceramica), 3 laranja (tampa dourada)
for n,(nome,col,wb,h,npp,px0,sp,pga,niv,fab,est,topo_) in enumerate(BOSS):
    w=wb*7; im=[[1]*w for _ in range(h)]
    def marca(x,y,dx,dy,c=0):
        for j in range(y,y+dy):
            for i in range(x,x+dx): im[j][i]=c
    def escreve(t,y,ex,ey,pas,c=0,x0=None):
        if x0 is None: x0=(w-(pas*(len(t)-1)+5*ex))//2
        for k,ch in enumerate(t):
            for r,l in enumerate(L5[ch].split()):
                for cc,p in enumerate(l):
                    if p=='1': marca(x0+k*pas+cc*ex,y+r*ey,ex,ey,c)
    def ponto1(): 
        for dy,dw in enumerate((4,6,6,4)): marca(7-dw//2,h-5+dy,dw,1)
    def rotulo(t,y):                       # etiqueta preta com letras brancas
        tw=12*len(t)-2; x0=(w-tw)//2
        marca(x0-4,y-1,tw+8,9,0); escreve(t,y,2,1,12,1)
    if est=='br':
        escreve(fab,4,2,1,12)
        nomes={'Z80':(4,26),'NSC800':(3,18),'8088':(4,26),'1802':(4,26),'4004':(3,20),'25120':(3,18)}
        ex,pas=nomes[nome]; escreve(nome,15,ex,4,pas); ponto1()
    elif est=='tran':   # Transputer: ceramica roxa quadrada, tampa dourada
        marca(0,0,w,h,2)
        marca(8,8,w-16,h-16,0); marca(9,9,w-18,h-18,3)
        escreve('INMOS',14,2,2,12)
        escreve(nome,38,3,3,18)
        for y in range(4,h-3,5): marca(2,y,3,2,1); marca(w-5,y,3,2,1)
    elif est=='rebel':  # o 6502 revoltado: ceramica, olhos bravos
        marca(0,0,w,h,2)
        rotulo(fab,3)
        for ex0 in (38,82):                 # olhos
            marca(ex0,18,20,12,0); marca(ex0+2,19,16,10,1); marca(ex0+(10 if ex0<70 else 4),22,6,6,0)
        for k in range(24):                 # sobrancelhas em V
            marca(36+k,11+k//4,1,3,0); marca(103-k,11+k//4,1,3,0)
        marca(28,35,84,26,0); marca(30,36,80,24,3)
        escreve(nome,38,3,3,18)
        marca(0,26,5,12,0)
    elif est=='m68k':   # ceramica roxa comprida, tampinha dourada quadrada no meio
        marca(0,0,w,h,2)
        rotulo(fab,4)
        marca(47,15,46,27,0); marca(49,16,42,25,3)
        marca(56,20,28,17,0); marca(58,21,24,15,3)
        rotulo('MC68000L8',46)
        for x in (14,119):                  # trilhas douradas saindo da tampa
            for y in (20,28,36): marca(x-7 if x<70 else x-14,y,28,2,1)
        marca(0,22,5,12,0)                  # chanfro do pino 1
    elif est=='tms':    # ceramica branca larga, tampa dourada no centro
        escreve(fab,4,2,1,12)
        marca(33,15,74,35,0); marca(35,16,70,33,3)
        marca(47,23,46,19,0); marca(49,24,42,17,3)
        escreve('TMS9900JL',53,2,1,12)
        marca(0,26,5,12,0); marca(7,h-9,4,4,0)
    elif est in ('alpha','ppro'):
        marca(0,0,w,h,2 if est=='ppro' else 1)
        def porca(cx,cy):
            for j in range(-9,10):
                meia=10 if abs(j)<=2 else 10-(abs(j)-2)*3//4
                marca(cx-meia,cy+j,meia*2,1,0)
            for j,m2 in zip(range(-4,5),(3,5,6,6,6,6,6,5,3)): marca(cx-m2,cy+j,m2*2,1,1)
            for j,m2 in zip(range(-2,3),(2,3,3,3,2)): marca(cx-m2,cy+j,m2*2,1,0)
            marca(cx-1,cy-1,2,3,1)
        if est=='alpha':
            for y in range(16,57,5):        # grade de pinos aparecendo nas bordas
                for x in (2,w-5): marca(x,y,3,2,0)
            escreve(fab,4,2,1,12)
            cx=w//2                      # disco metalico redondo com os dois parafusos dentro
            for y in range(13,62):
                for x in range(9,w-9):
                    d=((x+0.5-cx)/34.0)**2+((y+0.5-37)/24.0)**2
                    if d<=1: im[y][x]=3 if d<=0.86 else 0
            porca(cx-13,37); porca(cx+13,37)
            escreve(nome,63,3,2,17)
        else:
            for y in range(3,h-3,4):
                marca(2,y,3,2,1); marca(w-5,y,3,2,1)
            marca(6,3,w-12,h-6,0); marca(7,4,w-14,h-8,3)
            escreve(fab,10,2,1,12)
            escreve('PENTIUM',24,2,3,11)
            escreve('PRO',50,3,3,21)
    refs=[]
    for r in im:
        t=[]
        for bb in range(wb):
            v=0
            alto=any(r[bb*7+i]==3 for i in range(7))
            for i in range(7):
                c=r[bb*7+i]; x=(col+bb)*7+i
                if c==1 or (c==2 and x%2==0) or (c==3 and x%2==1): v|=1<<i
            t.append(v|(0x80 if alto else 0))
        t=tuple(t)
        if t not in pool: pool.append(t)
        refs.append(pool.index(t))
    o2.append('chl%d_l: .byte '%n+','.join('<chr%d'%i for i in refs))
    o2.append('chl%d_h: .byte '%n+','.join('>chr%d'%i for i in refs))
    txt=[]
    for c in 'BOSS '+nome:
        for l in L5[c].split():
            txt.append(sum(3<<i for i,p in enumerate(l) if p=='1')&0x7F)
        txt.append(0)
    o2.append('.code'); emite('chtx%d'%n,txt); o2.append('.segment "DADOS"')
for i,t in enumerate(pool): emite('chr%d'%i,list(t))
for nome,v in (('tb_col',[b[1] for b in BOSS]),('tb_wb',[b[2] for b in BOSS]),('tb_h',[b[3] for b in BOSS]),
    ('tb_npp',[b[4] for b in BOSS]),('tb_px0',[b[5] for b in BOSS]),('tb_sp',[b[6] for b in BOSS]),
    ('tb_pga',[b[7] for b in BOSS]),('tb_niv',[b[8] for b in BOSS]),('tb_top',[b[11] for b in BOSS]),('tb_txn',[5+len(b[0]) for b in BOSS])):
    emite(nome,v)
for nome,fmt in (('tb_ll','<chl%d_l'),('tb_lh','>chl%d_l'),('tb_hl','<chl%d_h'),('tb_hh','>chl%d_h'),('tb_tl','<chtx%d'),('tb_th','>chtx%d')):
    o2.append(nome+': .byte '+','.join(fmt%n for n in range(len(BOSS))))
k=next(i for i,l in enumerate(o2) if l.startswith('tb_col'))
open(sys.argv[1],'a').write('.segment "DADOS"\n'+'\n'.join(o2[:k])+'\n.code\n'+'\n'.join(o2[k:])+'\n')

# ---- instrucoes que cada boss faz chover: letras de desenho animado (6 bytes x 15 linhas, sem deslocamento) ----
def G_(t): return t.split()
W6={'O':G_(".####. ###### ##..## ##..## ##..## ##..## ##..## ##..## ###### .####."),
'N':G_("##..## ##..## ###.## ###.## ###### ##.### ##.### ##..## ##..## ##..##"),
'o':G_(".###. ##### ##.## ##.## ##### .###."),
'p':G_("####. ##.## ##.## ####. ##... ##... ##..."),
'D':G_("####.. #####. ##.### ##..## ##..## ##..## ##..## ##.### #####. ####.."),
'J':G_("...### ....## ....## ....## ....## ....## ##..## ##..## ###### .####."),
'Z':G_("###### ###### ....## ...### ..###. .###.. ###... ##.... ###### ######"),
'H':G_("##..## ##..## ##..## ##..## ###### ###### ##..## ##..## ##..## ##..##"),
'L':G_("##.... ##.... ##.... ##.... ##.... ##.... ##.... ##.... ###### ######"),
'T':G_("###### ###### ..##.. ..##.. ..##.. ..##.. ..##.. ..##.. ..##.. ..##.."),
'R':G_("#####. ###### ##..## ##..## #####. ####.. ##.##. ##..## ##..## ##..##"),
'A':G_("..##.. .####. ###### ##..## ##..## ###### ###### ##..## ##..## ##..##"),
'P':G_("#####. ###### ##..## ##..## ###### #####. ##.... ##.... ##.... ##...."),
'B':G_("#####. ##..## ##..## ##..## #####. ##..## ##..## ##..## ##..## #####."),
'W':G_("##....## ##....## ##....## ##....## ##.##.## ##.##.## ##.##.## ######## ###..### ##....##"),
'U':G_("##..## ##..## ##..## ##..## ##..## ##..## ##..## ##..## ###### .####."),
'F':G_("###### ###### ##.... ##.... #####. #####. ##.... ##.... ##.... ##...."),
'C':G_(".####. ###### ##..## ##.... ##.... ##.... ##.... ##..## ###### .####.")}
W6['I']=G_("###### ###### ..##.. ..##.. ..##.. ..##.. ..##.. ..##.. ###### ######")
W6['M']=G_("##..## ###### ###### ###### ##..## ##..## ##..## ##..## ##..## ##..##")
W6['?']=G_(".####. ###### ##..## ....## ...##. ..##.. ..##.. ...... ..##.. ..##..")
W6['1']=G_(".#### ##### ##... ##... ##### .#### ...## ...## ##### ####.")   # S estreito
W6['2']=G_("##### ##### .##.. .##.. .##.. .##.. .##.. .##.. .##.. .##..")   # T estreito
W6['3']=G_(".###. ##### ##.## ##.## ##.## ##.## ##.## ##.## ##### .###.")   # O estreito
W6['4']=G_("####. ##### ##.## ##.## ##### ####. ##... ##... ##... ##...")   # P estreito
PAL=['Nop','DJNZ','HLT','TRAP','BLWP','UNOP','HCF','IDL','JUN','12344','???','JAM']
BAIXA={'o':4,'p':3}
o3=[]; larg=[]
for n,t in enumerate(PAL):
    for q,offs in enumerate(([0,3,1,3],[1,2,0,2])):
        im=[[0]*42 for _ in range(15)]; x=2
        for k,ch in enumerate(t):
            gl=W6[ch]
            dy=offs[k%4] if ch not in BAIXA else (offs[k%4]%2)+(0 if ch=='o' else 2)+q*0
            for r,l in enumerate(gl):
                for i,p in enumerate(l):
                    if p=='#': im[2+dy+r][x+i]=1
            x+=len(gl[0])+1
        assert x-1<=34,(t,x)
        if q==0: larg.append(x-3)
        v=[sum(r[b*7+i]<<i for i in range(7)) for r in im for b in range(6)]
        o3.append('pal%d_%d:'%(n,q))
        for i in range(0,len(v),18): o3.append('  .byte '+','.join(str(b) for b in v[i:i+18]))
def lista(nome,v): o3.append(nome+': .byte '+','.join(str(a) for a in v))
lista('tb_off',[2+w//2-9 for w in larg]); lista('tb_lim',[w//2+5 for w in larg]); lista('tb_larg',larg)
lista('tb_vida',[40,40,40,64,64,44,100,48,30,80,60,120])
for q in (0,1):
    lista('tb_p%dl'%q,['<pal%d_%d'%(n,q) for n in range(len(PAL))]); lista('tb_p%dh'%q,['>pal%d_%d'%(n,q) for n in range(len(PAL))])
open(sys.argv[1],'a').write('\n'.join(o3)+'\n')

RAIO="....##. ...##.. ..##... .##.... ######. ...##.. ..##... .##.... ##..... #......".split()
o4=['ra_spr:']
for s in range(7):
    v=[]
    for l in RAIO:
        b=sum(1<<(i+s) for i,p in enumerate(l) if p=='#'); v+=[b&127,(b>>7)&127]
    o4.append('  .byte '+','.join(map(str,v)))
open(sys.argv[1],'a').write('\n'.join(o4)+'\n')
