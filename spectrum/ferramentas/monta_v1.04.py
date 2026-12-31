# monta_v1.04.py - fita (.tap, .tzx) e discos (.trd, .scl: Beta/TR-DOS; .dsk: Spectrum +3)
# uso: python3 -I monta_v1.04.py eletro.bin capa.scr pasta_de_saida
import sys, struct
codigo = open(sys.argv[1], 'rb').read(); tela = open(sys.argv[2], 'rb').read(); pasta = sys.argv[3]
INI = 0x6000; NOME = 'ELETRO'; ARQ = pasta + '/ELETROMANIA_Spectrum_v1.04'
# ---- BASIC ----
TK = {'CLEAR': 0xFD, 'LOAD': 0xEF, 'CODE': 0xAF, 'SCREEN$': 0xAA, 'RANDOMIZE': 0xF9, 'USR': 0xC0, 'BORDER': 0xE7, 'PAPER': 0xDA,
      'INK': 0xD9, 'CLS': 0xFB, 'POKE': 0xF4, 'REM': 0xEA, 'VAL': 0xB0, 'LET': 0xF1, 'PRINT': 0xF5, 'AT': 0xAC}
def num(n): return str(n).encode() + bytes([0x0E, 0, 0, n & 255, n >> 8, 0])
def linha(n, *p):
    b = b''.join(bytes([TK[x]]) if isinstance(x, str) and x in TK else num(x) if isinstance(x, int) else x.encode('latin1') if isinstance(x, str) else x for x in p) + b'\r'
    return struct.pack('>H', n) + struct.pack('<H', len(b)) + b
cores = ['BORDER', 0, ':', 'PAPER', 0, ':', 'INK', 0, ':', 'CLEAR', INI - 1]
# a capa carrega com tudo ja preto; 23739 = saida das mensagens "Bytes:" desligada para nao sujar a tela
prog = linha(10, *cores) + linha(20, 'LOAD', '""', 'SCREEN$', ':', 'POKE', 23739, ',', 111, ':', 'LOAD', '""', 'CODE', ':', 'RANDOMIZE', 'USR', INI)
# ---- fita ----
def bloco(flag, d):
    d = bytes([flag]) + d; x = 0
    for b in d: x ^= b
    return d + bytes([x])
def cab(tipo, nome, tam, p1, p2): return bloco(0, bytes([tipo]) + nome.ljust(10).encode() + struct.pack('<HHH', tam, p1, p2))
blocos = [cab(0, 'ELETROMAN.', len(prog), 10, len(prog)), bloco(255, prog),
          cab(3, 'capa', 6912, 16384, 32768), bloco(255, tela),
          cab(3, 'jogo', len(codigo), INI, 32768), bloco(255, codigo)]
open(ARQ + '.tap', 'wb').write(b''.join(struct.pack('<H', len(b)) + b for b in blocos))
t = b'ZXTape!\x1a\x01\x14'
info = [(0, b'Eletromania'), (1, b'Tabajara Labs'), (3, b'2026'), (4, b'Portugues/English'), (5, b'Arcade')]
corpo = bytes([len(info)]) + b''.join(bytes([i, len(x)]) + x for i, x in info)
t += b'\x32' + struct.pack('<H', len(corpo)) + corpo
for i, b in enumerate(blocos): t += b'\x10' + struct.pack('<H', 1000 if i < len(blocos) - 1 else 2000) + struct.pack('<H', len(b)) + b
open(ARQ + '.tzx', 'wb').write(t)
# ---- TR-DOS ----
CH = bytes([TK['RANDOMIZE'], TK['USR']]) + num(15619) + b':' + bytes([TK['REM']]) + b':'
def tr(*p): return b''.join(x if isinstance(x, bytes) else x.encode('latin1') if x not in TK else bytes([TK[x]]) for x in p)
progd = linha(10, *cores) + linha(20, CH, 'LOAD', '"capa"', 'CODE') + linha(30, CH, 'LOAD', '"jogo"', 'CODE') + linha(40, 'RANDOMIZE', 'USR', INI)
def setores(d): return (len(d) + 255) // 256
arqs = []                                       # (nome, tipo, p1, p2, dados)
bas = progd + b'\x80\xAA' + struct.pack('<H', 10)
arqs.append(('boot', 'B', len(progd), len(progd), bas))
arqs.append(('capa', 'C', 16384, 6912, tela)); arqs.append(('jogo', 'C', INI, len(codigo), codigo))
def entrada(n, t, p1, p2, d): return n.ljust(8).encode() + t.encode() + struct.pack('<HHB', p1, p2, setores(d))
def pad(d): return d + bytes(-len(d) % 256)
scl = b'SINCLAIR' + bytes([len(arqs)]) + b''.join(entrada(*a) for a in arqs) + b''.join(pad(a[4]) for a in arqs)
open(ARQ + '.scl', 'wb').write(scl + struct.pack('<I', sum(scl)))
cat = b''; dados = b''; pos = 16
for a in arqs:
    cat += entrada(*a) + bytes([pos % 16, pos // 16]); dados += pad(a[4]); pos += setores(a[4])
livre = 2560 - pos
s9 = bytearray(256); s9[0xE1] = pos % 16; s9[0xE2] = pos // 16; s9[0xE3] = 0x16; s9[0xE4] = len(arqs)
s9[0xE5:0xE7] = struct.pack('<H', livre); s9[0xE7] = 0x10; s9[0xEA:0xF3] = b' ' * 9; s9[0xF5:0xFD] = NOME.ljust(8).encode()
trd = cat.ljust(2048, b'\0') + bytes(s9) + bytes(256 * 7) + dados
open(ARQ + '.trd', 'wb').write(trd.ljust(655360, b'\0'))
# ---- +3 (CP/M 40 trilhas x 9 setores de 512, 1 trilha reservada, blocos de 1K, 64 entradas) ----
def mais3(tipo, p1, p2, d):
    h = b'PLUS3DOS\x1a\x01\x00' + struct.pack('<I', len(d) + 128) + bytes([tipo]) + struct.pack('<HHH', len(d), p1, p2)
    h = h.ljust(127, b'\0'); return h + bytes([sum(h) & 255]) + d
prog3 = linha(10, *cores) + linha(20, 'LOAD', '"capa"', 'CODE', ':', 'LOAD', '"jogo"', 'CODE', ':', 'RANDOMIZE', 'USR', INI)
arq3 = [('DISK', mais3(0, 10, len(prog3), prog3)), ('CAPA', mais3(3, 16384, 32768, tela)), ('JOGO', mais3(3, INI, 32768, codigo))]
disco = bytearray(b'\xE5' * (40 * 9 * 512)); base = 9 * 512; bl = 2; dire = b''
esp = bytes([0, 0, 40, 9, 2, 1, 3, 2, 0x2A, 0x52]).ljust(512, b'\0')     # descricao do disco (a do proprio +3)
disco[0:512] = esp
for n, d in arq3:
    nb = -(-len(d) // 1024); bs = list(range(bl, bl + nb)); bl += nb
    for i in range(0, nb, 16):
        parte = bs[i:i+16]; regs = -(-min(len(d) - i * 1024, 16384) // 128)
        dire += b'\0' + n.ljust(8).encode() + b'   ' + bytes([i // 16, 0, 0, regs]) + bytes(parte).ljust(16, b'\0')
    disco[base + bs[0] * 1024: base + bs[0] * 1024 + len(d)] = d
disco[base:base + len(dire)] = dire
dsk = b'EXTENDED CPC DSK File\r\nDisk-Info\r\n' + b'Eletromania'.ljust(14, b'\0') + bytes([40, 1, 0, 0]) + bytes([19] * 40)
dsk = dsk.ljust(256, b'\0')
for t in range(40):
    ti = b'Track-Info\r\n' + bytes(4) + bytes([t, 0, 0, 0, 2, 9, 0x2A, 0xE5])
    for s_ in range(9): ti += bytes([t, 0, s_ + 1, 2, 0, 0, 0, 2])
    dsk += ti.ljust(256, b'\0') + bytes(disco[t * 4608:(t + 1) * 4608])
open(ARQ + '.dsk', 'wb').write(dsk)
print('jogo: %d bytes; fita: %.0f s' % (len(codigo), sum(len(b) for b in blocos) * 8 * 1.5 * 1710 / 3500000 * 1.0 + 25))
