# gera_dados.py - desenhos do Eletromania (tirados do gerador de comum/) no formato do MSX
# uso: python3 -I gera_dados.py ../comum/gera_desenhos_v1.49.py saida.inc
import sys, io
ger, saida = sys.argv[1], sys.argv[2]
ns = {}
argv = sys.argv; sys.argv = ['g', saida.replace('dados.inc','_apple_sprites.inc')]
exec(open(ger).read(), ns); sys.argv = argv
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
# componentes: colunas 2..19 -> 3 bytes por linha
for n, (nome, rows, tur, mov) in enumerate(ns['COMP']):
    db('comp%d' % n, [b for r in rows for b in msb(r, 2, 3)])
out.append('comp_ptr: dw ' + ','.join('comp%d' % n for n in range(len(ns['COMP']))))
db('comp_h', [len(c[1]) for c in ns['COMP']])
db('comp_tur', [c[2] for c in ns['COMP']])
db('comp_mov', [c[3] for c in ns['COMP']])
# sprites 16x16 (formato do VDP: 16 bytes da esquerda, 16 da direita)
def spr(rows, x0=0, y0=0, h=16):
    rows = [rows[y0+i] if y0+i < len(rows) else '' for i in range(h)] + ['']*(16-h)
    L, R = [], []
    for r in rows:
        a, b = msb(r, x0, 2); L.append(a); R.append(b)
    return L + R
S = ns['SPR']
iron = S['iron']
pats = [('PAT_PONTA', spr(iron, 0, 0, 8)),                 # ponta (metal)
        ('PAT_CABO',  spr(['']*8 + iron[8:16], 0, 0, 16)),  # cabo
        ('PAT_PINGO', spr(S['drop'])),
        ('PAT_RAIO',  spr([l.replace('.', ' ') for l in ns['RAIO']]))]
ep = ns['VOA'][0]; dl = ns['VOA'][1]; d7 = ns['VOA'][2]
for k in range(2): pats.append(('PAT_EPROM%d' % k, spr(ep, k*16)))
for k in range(3): pats.append(('PAT_DALLAS%d' % k, spr(dl, k*16)))
for k in range(3): pats.append(('PAT_SETE%d' % k, spr(d7, k*16)))
pats.append(('PAT_ESP0', spr(S['esp'], 0))); pats.append(('PAT_ESP1', spr(S['esp'], 16)))
pats.append(('PAT_FUMO', spr(['..###...','.#####..','#######.','#######.','.#####..','..###...'])))
data = []
for i, (nm, v) in enumerate(pats):
    out.append('%s = %d' % (nm, i*4)); data += v
db('spr_dados', data)
out.append('SPR_BYTES = %d' % len(data))
open(saida, 'w').write('\n'.join(out) + '\n')
