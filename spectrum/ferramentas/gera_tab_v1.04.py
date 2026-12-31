# gera_tab.py - tabelas, chefes, textos, capa e falas do ZX Spectrum
# uso: python3 -I gera_tab.py ../msx/ferramentas/gera_tab_v1.04.py ../msx/dados/capa_v1.04.json ../apple2/src/som_v1.52.s pasta_de_saida
# As tabelas do jogo (movimento, dificuldade, chefes, textos) vem do gerador do MSX, para os ports andarem
# juntos; aqui so se troca o que depende da tela (cores, desenho dos chefes) e alguns textos.
import sys, json, re, io, contextlib
fonte_msx, capa, som_apple, pasta = sys.argv[1:5]
ns = {'__name__': 'msx'}
argv = sys.argv; sys.argv = ['g', capa, pasta + '/_msx_tab.inc']
cod = open(fonte_msx, encoding='utf8').read()
with contextlib.redirect_stdout(io.StringIO()): exec(cod, ns)
sys.argv = argv
# out do MSX -> dicionario rotulo: linhas
blocos = []; 
for l in open(pasta + '/_msx_tab.inc', encoding='utf8').read().split('\n'):
    m = re.match(r'([A-Za-z_]\w*)\s*(:|=)', l)
    if m: blocos.append([m[1], [l]])
    elif l.strip().startswith(('IFDEF', 'ENDIF')): pass
    elif l.strip(): blocos[-1][1].append(l)
tab = {n: ls for n, ls in blocos}; ordem = [n for n, _ in blocos]
def poe(n, ls):
    if n not in tab: ordem.append(n)
    tab[n] = ls
def db(n, v): poe(n, [n + ':'] + ['        db ' + ','.join(str(x) for x in v[i:i+16]) for i in range(0, len(v), 16)])
def dw(n, v): poe(n, [n + ': dw ' + ','.join(str(x) for x in v)])
def s(n, t): poe(n, ['%s: db "%s",0' % (n, t)])
def comp(n, v):
    c = ns['lz'](v); assert ns['unlz'](c) == bytes(v); db(n, c); return len(c)

# ---- cores (tinta viva no preto, senao o Spectrum mistura as cores dos vizinhos) ----
AZ, VM, MG, VD, CI, AM, BR = 0x41, 0x42, 0x43, 0x44, 0x45, 0x46, 0x47
vd, ci, am = 0x04, 0x05, 0x06
db('cor_comp', [VM, AM, VD,  CI, AZ, MG,  AM, VM, BR,  VD, AM, CI,  MG, AM, CI,  BR, CI, AM,  VD, CI, MG,
                BR, CI, vd,  AM, VM, VD,  CI, VD, AM,  AM, VM, MG,  CI, AM, BR,  AZ, MG, CI,  7, 7, 7])
db('cor_led', [VD, VM, CI, MG])
db('cor_chip', [CI, VM, VD, CI,  VD, MG, VD, MG,  VM]+[VM]*3 + [AM]*4)

# ---- chefes: fundo colorido de verdade, em celulas inteiras ----
BRC, ROX, OURO, CINZ = 0x78, 0x5F, 0x70, 0x38      # ceramica branca, roxa, ouro, cinza (papel)
R_ = lambda cx, l, cw, h, c: [1, cx, l*8, cw, h*8, c]
T = lambda y, sx, sy, pas, t: [2, y, sx, sy, pas] + (list(t) if isinstance(t, bytes) else list(t.encode())) + [0]
def br(maker, name, tinta):                         # ceramica branca, nome colorido e chanfro do pino 1
    g = len(name) <= 6
    return R_(0, 2, 16, 3, BRC | tinta) + R_(0, 2, 1, 2, CINZ) + T(5,1,1,8,maker) + T(17, 2 if g else 1, 3 if g else 2, 14 if g else 8, name)
boss = {'Z80': (BRC, CI), 'NSC800': (BRC, VD), '8088': (BRC, AM), '68000': (ROX, VM), 'TMS9900': (BRC, CI), 'ALPHA': (CINZ, MG),
        'PENTIUM PRO': (ROX, CI), '1802': (BRC, VD), '4004': (BRC, AM), 'T800': (ROX, VM), '25120': (BRC, BR), '6502': (ROX, VM)}
fichas = ns['boss']; v = []
for b in fichas: v += list(b[1:9]) + list(boss[b[0]])
for b in fichas: assert b[2] % 8 == 0 and b[3] % 8 == 0
db('tb_boss', v)
arts = [br('ZILOG', 'Z80', 2), br('NATIONAL', 'NSC800', 1), br('INTEL', '8088', 1),
 R_(3,2,12,3,OURO|1) + T(3,1,1,9,'MOTOROLA') + T(20,2,2,13,'68000') + T(47,1,1,8,'MC68000L8') + R_(1,3,1,2,OURO) + R_(16,3,1,2,OURO),
 R_(3,2,12,4,OURO|2) + T(4,1,1,8,'TEXAS') + T(24,1,2,9,'TMS9900') + T(52,1,1,8,'TMS9900JL'),
 R_(2,2,8,5,OURO|1) + T(3,1,1,8,'DIGITAL') + T(24,1,2,9,'ALPHA') + T(44,1,1,24,'oo') + T(66,1,1,8,'21064'),
 R_(1,2,10,6,OURO|1) + T(4,1,1,8,'INTEL') + T(22,1,2,8,'PENTIUM') + T(42,2,2,13,'PRO') + T(68,1,1,8,'INSIDE'),
 br('RCA', '1802', 3),
 R_(0,2,12,3,BRC|2) + T(5,1,1,8,'INTEL') + T(17,2,3,14,'4004'),
 R_(2,2,8,5,OURO|2) + R_(0,3,1,3,OURO) + R_(11,3,1,3,OURO) + T(4,1,1,8,'INMOS') + T(28,2,2,13,'T800') + T(61,1,1,8,'INMOS T8'),
 br('SIGNETICS', '25120', 1),
 # o 6502 bravo: olhos, placa de ouro e boca
 R_(3,2,12,4,OURO) + R_(6,6,6,1,0x47) + T(1,2,2,64,bytes([128,129])) + T(21,2,3,14,'6502') + T(49,1,1,6,'^^^^^') + T(56,1,1,8,'MOS'),
]
nomes = []
for i, b in enumerate(fichas):
    alvo = list(b[0].encode()) + [0]; a = arts[i]
    k = next((k for k in range(len(a)) if a[k:k+len(alvo)] == alvo), None)
    if k is None: s('bn%d' % i, b[0]); nomes.append('bn%d' % i)
    else: nomes.append('art%d+%d' % (i, k))
dw('tb_bnome', nomes)
for i, a in enumerate(arts): db('art%d' % i, a + [0])

# ---- ferro grande: as cores mudam de 8 em 8 linhas, entao o colar e os olhos caem em celulas inteiras ----
db('fg_seg', [x for a in [(2,1),(2,2),(2,3),(6,3),(28,6),(8,18),(2,11),(47,14),(2,11),(6,6),(7,2)] for x in a] + [0])
db('fg_cor', [BR, 7, 7, 7, 7, AM] + [VM]*7 + [7, 7, 7])
Rr = 53; st = []
def par(r, x, n, a): st.extend([(r, x, n, a), (r, -x-n, n, a)])
st += [(18,-3,6,2), (30,-3,6,2)]
par(Rr+1,-6,4,4); par(Rr+3,-9,4,4); par(Rr+5,-11,4,4)
st += [(Rr+10,-11,22,1), (Rr+19,-11,22,2)]
par(Rr+11,-11,3,8); st += [(Rr+11,-1,2,8)]
par(Rr+14,-6,3,5)
st += [(Rr+26,-6,12,3)]; par(Rr+28,-9,4,4); par(Rr+31,-11,4,4)
st += [(Rr+38,-14,28,1), (Rr+41,-14,28,1)]
db('fg_tr', [x for r, x0, n, a in sorted(st) for x in (r, x0 & 255, n, a)] + [255])
poe('OLHO_1', ['OLHO_1 = %d' % (Rr+11)]); tab.pop('OLHO_N'); ordem.remove('OLHO_N')
assert (Rr+11+48) % 8 == 0

# ---- textos: os do MSX, com o que muda no Spectrum ----
def troca(v, pares):
    t = bytes(v)
    for a, b in pares:
        a, b = a.encode(), b.encode(); assert t.count(a) == 1, a; t = t.replace(a, b)
    return list(t)
cod_v = re.search(r'versao ([\d.]+) - MSX', cod)[1]
menu_pt = troca(ns['menu_pt'], [('versao %s - MSX' % cod_v, 'versao %s - ZX Spectrum' % cod_v)])
menu_en = troca(ns['menu_en'], [('version %s - MSX' % cod_v, 'version %s - ZX Spectrum' % cod_v)])
aj_pt = troca(ns['aj_pt'], [('Setas ou A / D      mover', 'Setas, A/D ou O/P   mover'), ('H ajuda          ESC sair', 'H ajuda     SYMBOL+Q sair')])
aj_en = troca(ns['aj_en'], [('Arrows or A / D      move', 'Arrows, A/D or O/P   move'), ('H help           ESC quit', 'H help      SYMBOL+Q quit')])
tam = {}
for n, v in (('lz_menu_pt', menu_pt), ('lz_menu_en', menu_en), ('lz_aj_pt', aj_pt), ('lz_aj_en', aj_en)): tam[n] = comp(n, v)

# falas escritas: sem comprimir (descomprimir levava 3 quadros no meio do jogo)
for n, v in (('fr_pt', ns['fpt']), ('fr_en', ns['fen'])):
    poe(n, [n + ':'] + ['        db "%s",0' % t if t else '        db 0' for t in v])
for n in ('lz_fr_pt', 'lz_fr_en'): tab.pop(n); ordem.remove(n)

# ---- capa: os mesmos pontos da do MSX, na ordem do Spectrum; cor de cada celula trocada pela mais proxima ----
pat, colm = json.load(open(capa))
COR = {15:0x47, 14:0x07, 13:0x43, 12:0x04, 11:0x46, 10:0x46, 9:0x42, 8:0x42, 7:0x45, 6:0x42, 5:0x41, 4:0x41, 3:0x44, 2:0x44, 1:0x00, 0:0x00}
scr = bytearray(6912)
for l in range(24):
    for c in range(32):
        for y in range(8):
            scr[(l >> 3) << 11 | y << 8 | (l & 7) << 5 | c] = pat[(l*32+c)*8+y]
        k = colm[l*32+c]; assert k & 15 in (0, 1), k
        scr[6144 + l*32 + c] = COR[k >> 4]
open(pasta + '/capa.scr', 'wb').write(scr)
tab.pop('lz_capacor', None); ordem = [n for n in ordem if n != 'lz_capacor']
tam['lz_capa'] = comp('lz_capa', scr)
open(pasta + '/tab.inc', 'w', newline='\n').write('\n'.join(l for n in ordem for l in tab[n]) + '\n')

# ---- falas: as do Apple II (fonemas do SSI263) nos alofones do SP0256 ----
P = {0x00:[2],0x01:[0x13],0x02:[0x0C],0x03:[0x31],0x04:[0x13],0x05:[6],0x06:[0x0C],0x07:[0x0C],0x08:[7],0x09:[0x14],0x0A:[7],0x0B:[7],
     0x0C:[0x1A],0x0D:[0x1A],0x0E:[0x18],0x0F:[0x0F],0x10:[0x17],0x11:[0x35],0x12:[0x35],0x13:[0x1E],0x14:[0x16],0x15:[0x16],0x16:[0x16],
     0x17:[0x16],0x18:[0x0F],0x19:[0x0F],0x1A:[0x0F],0x1B:[0x0F],0x1C:[0x33],0x1D:[0x0E],0x1E:[0x27],0x1F:[0x27],0x20:[0x2D],0x21:[0x2D],
     0x22:[0x3E],0x23:[0x2E],0x24:[1,0x1C],0x25:[1,0x15],0x26:[1,0x24],0x27:[2,9],0x28:[2,0x11],0x29:[2,0x2A],0x2C:[0x1B],0x2D:[0x1B],
     0x2E:[0x1B],0x2F:[0x2B],0x30:[0x37],0x31:[0x26],0x32:[0x25],0x33:[0x23],0x34:[0x28],0x35:[0x1D],0x36:[0x12],0x37:[0x10],0x38:[0x0B],
     0x39:[0x2C],0x3E:[7]}
LONGO = {0x0C:0x13, 7:0x14, 0x0F:0x18}
fr = {}
src = open(som_apple, encoding='utf8').read()
for m in re.finditer(r'^(fr\d+|b\d+|e\d+|c\d+):\s+\.byte ([^;\n]+)', src, re.M):
    x = [int(b.strip()[1:], 16) for b in m[2].split(',')]; assert x[-1] == 255
    v = [1 if x[0] >= 0x58 else 0]; ant = None
    for f in x[1:-1]:
        f &= 0x3F
        if f == ant:                                # repetido = vogal longa
            if v[-1] in LONGO: v[-1] = LONGO[v[-1]]
            continue
        v += P[f]; ant = f
    fr[m[1]] = v + [255]
tb = [m.group(1).split(',') for m in re.finditer(r'\.word ((?:fr0|b0|c0),[\w,]+)', src)]
assert [len(t) for t in tb] == [11, 12, 11, 12], [len(t) for t in tb]
nomes = [n for t in tb for n in t]
o = ['tb_voz: dw ' + ','.join('vz_' + n for n in nomes)]
for n in dict.fromkeys(nomes): o.append('vz_%s: db %s' % (n, ','.join(map(str, fr[n]))))
open(pasta + '/voz.inc', 'w', newline='\n').write('\n'.join(o) + '\n')
print('comprimidos:', tam)
