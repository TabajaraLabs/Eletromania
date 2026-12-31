# gera_dados.py - desenhos (de comum/) e fonte do Eletromania no formato do ZX Spectrum
# uso: python3 -I gera_dados.py ../comum/gera_desenhos_v1.50.py saida.inc
import sys, os
sys.dont_write_bytecode = True
import importlib.util
def modulo(nome):
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), nome)
    sp = importlib.util.spec_from_file_location(nome.split('_')[0], p); m = importlib.util.module_from_spec(sp); sp.loader.exec_module(m); return m
ger, saida = sys.argv[1], sys.argv[2]
ns = {}
argv = sys.argv; sys.argv = ['g', saida.replace('dados.inc', '_apple_sprites.inc')]
exec(open(ger, encoding='utf8').read(), ns); sys.argv = argv
out = []
def db(name, v):
    out.append(name + ':')
    for i in range(0, len(v), 16):
        out.append('        db ' + ','.join(str(b) for b in v[i:i+16]))
def msb(row, x0, nbytes):
    v = [0]*nbytes
    for i, c in enumerate(row):
        if c == '#' and i >= x0 and i-x0 < nbytes*8:
            v[(i-x0)//8] |= 0x80 >> ((i-x0) & 7)
    return v
# componentes: colunas 2..19 -> 3 bytes por linha, sem as linhas vazias de cima e de baixo
# (comp_h = altura para o jogo; comp_hd = linhas desenhadas, a partir de comp_topo)
topo, hd = [], []
for n, (nome, rows, tur, mov) in enumerate(ns['COMP']):
    cheias = [i for i, r in enumerate(rows) if '#' in r]; a, b = cheias[0], cheias[-1] + 1
    topo.append(a); hd.append(b - a)
    db('comp%d' % n, [b_ for r in rows[a:b] for b_ in msb(r, 2, 3)])
db('comp_topo', topo); db('comp_hd', hd)
out.append('comp_ptr: dw ' + ','.join('comp%d' % n for n in range(len(ns['COMP']))))
db('comp_h', [len(c[1]) for c in ns['COMP']])
db('comp_tur', [c[2] for c in ns['COMP']])
db('comp_mov', [c[3] for c in ns['COMP']])
# sprites de ate 16 pontos de largura: 2 bytes por linha, so as linhas usadas
S = ns['SPR']; iron = S['iron']; pats = []
def spr(nome, rows, x0=0, larg=16):
    v = [msb(r.replace('.', ' '), x0, 2) for r in rows]
    pats.append((nome, v, larg))
def limpa(rows):                    # tira linhas vazias das pontas
    while rows and '#' not in rows[0]: rows = rows[1:]
    while rows and '#' not in rows[-1]: rows = rows[:-1]
    return rows
spr('PAT_PONTA', iron[:8]); spr('PAT_CABO', iron[8:16])
spr('PAT_PINGO', limpa(S['drop'])); spr('PAT_RAIO', ns['RAIO'], 0, 7)
ep, dl, d7 = [limpa(v) for v in ns['VOA'][:3]]
dl = dl[:8]                         # os passantes cabem numa linha de celulas: tira 1 ponto das pernas
d7 = d7[:2] + d7[3:]                # e dos displays
for k in range(2): spr('PAT_EPROM%d' % k, ep, k*16)
for k in range(3): spr('PAT_DALLAS%d' % k, dl, k*16)
for k in range(3): spr('PAT_SETE%d' % k, d7, k*16)
esp = limpa(S['esp'])
spr('PAT_ESP0', esp, 0); spr('PAT_ESP1', esp, 16)
spr('PAT_FUMO', ['..###...', '.#####..', '#######.', '#######.', '.#####..', '..###...'], 0, 8)
data = []; tab = []; ram = 0
for i, (nm, v, larg) in enumerate(pats):
    out.append('%s = %d' % (nm, i*4))
    tab.append('        dw spr_buf+%d\n        db %d,%d' % (ram, len(v), larg))
    ram += len(v)*3*8
    data += [b for r in v for b in r]
out.append('NPAT = %d' % len(pats)); out.append('SPR_RAM = %d' % ram)
out.append('spr_tab:'); out += tab
db('spr_dados', data)
db('fonte', modulo('fonte_v1.04.py').fonte())
open(saida, 'w').write('\n'.join(out) + '\n')
print('sprites na RAM:', ram)
