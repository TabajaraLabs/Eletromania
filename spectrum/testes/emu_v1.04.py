# emu_v1.04.py - controla o Fuse sem tela (com o remendo de Ferramentas/spectrum) para testar o jogo
# roda no WSL. Uso como modulo: from emu import Emu
import subprocess, os, re, struct, sys, zlib
AQUI = os.path.dirname(os.path.abspath(__file__))
FUSE = os.environ.get('FUSE_TESTE', os.path.expanduser('~/spec/src/fuse-1.6.0/fuse'))
ROMS = os.environ.get('ROMS_TESTE', os.path.expanduser('~/spec/roms/'))   # as ROMs nao vem no projeto
SIM = {}
def simbolos(p=AQUI + '/../build/eletro.sym'):
    for l in open(p):
        m = re.match(r'(\S+?):? *(?:EQU|equ) *0x([0-9A-Fa-f]+)', l)
        if m: SIM[m[1]] = int(m[2], 16)
    return SIM
simbolos()
def sna(bin_=AQUI + '/../build/eletro.bin', ini=0x6000):
    ram = bytearray(49152); d = open(bin_, 'rb').read(); ram[ini-0x4000:ini-0x4000+len(d)] = d
    sp = 0x5F00; ram[sp-0x4000:sp-0x4000+2] = struct.pack('<H', ini)
    h = bytearray(27); h[0] = 0x3F; h[23:25] = struct.pack('<H', sp); h[25] = 1; h[26] = 0
    f = '/tmp/eletro.sna'; open(f, 'wb').write(bytes(h) + ram); return f
class Emu:
    def __init__(s, maq='48', rom=None, extra=(), arq=None, voz=0, pcm=None):
        a = [FUSE, '--machine', maq, '--speed', '100' if pcm else '100000',   # o Fuse so gera som ate 500%
             '--no-confirm-actions', '--no-autosave-settings', '--no-issue2']
        if rom: a += ['--rom-48', rom if rom.startswith('/') else ROMS + rom]
        a += list(extra)
        if arq is None: a += ['--snapshot', sna()]
        elif arq: a += [arq]
        env = dict(os.environ); 
        if pcm: env['FUSE_PCM'] = pcm
        s.log = open('/tmp/fuse_err.txt', 'w')
        s.p = subprocess.Popen(a, stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=s.log, text=True, env=env)
        if voz: s.c('voz %d' % voz)
        if pcm: s.c('pcm 1')
    def c(s, t): s.p.stdin.write(t + '\n'); s.p.stdin.flush()
    def le(s):
        while True:
            l = s.p.stdout.readline()
            if not l: raise EOFError(open('/tmp/fuse_err.txt').read()[-500:])
            if re.match(r'^(ok|[0-9a-f]+( [-0-9a-f]+)*)$', l.strip()): return l.strip()
    def run(s, n): s.c('run %d' % n); assert s.le() == 'ok'
    def mem(s, a, n=1):
        if isinstance(a, str): a = SIM[a]
        s.c('mem %d %d' % (a, n)); return bytes.fromhex(s.le())
    def w(s, a): v = s.mem(a, 2); return v[0] | v[1] << 8
    def poke(s, a, v): s.c('poke %d %d' % (SIM[a] if isinstance(a, str) else a, v))
    def kd(s, k): s.c('kd %d' % (ord(k) if isinstance(k, str) else k))
    def ku(s, k): s.c('ku %d' % (ord(k) if isinstance(k, str) else k))
    def tecla(s, k, n=6, d=6): s.kd(k); s.run(n); s.ku(k); s.run(d)
    def reg(s): s.c('reg'); return s.le()
    def scr(s): return s.mem(0x4000, 6912)
    def tela(s, f, z=2): png(s.scr(), f, z)
    def fim(s):
        try: s.c('quit')
        except Exception: pass
        s.p.wait(timeout=5)
PAL = [((c >> 1 & 1) * b, (c >> 2 & 1) * b, (c & 1) * b) for b in (0xD7, 0xFF) for c in range(8)]
def linhas(scr):                        # 192 linhas de 768 bytes RGB
    r = []
    for y in range(192):
        l = bytearray()
        for x in range(32):
            d = scr[(y & 0xC0) << 5 | (y & 7) << 8 | (y & 0x38) << 2 | x]; a = scr[6144 + (y >> 3) * 32 + x]
            br = (a >> 6 & 1) * 8
            for i in range(8): l += bytes(PAL[br + (a & 7 if d >> (7 - i) & 1 else a >> 3 & 7)])
        r.append(bytes(l))
    return r
def png(scrs, f, z=2, colunas=4):       # uma tela, ou varias lado a lado
    if isinstance(scrs, (bytes, bytearray)): scrs = [scrs]
    n = min(colunas, len(scrs)); linhas_ = []; cinza = bytes([90] * 12)
    for k in range(0, len(scrs), n):
        g = [linhas(s) for s in scrs[k:k+n]]; g += [[bytes(768)] * 192] * (n - len(g))
        linhas_ += [cinza.join(v[y] for v in g) for y in range(192)]
        if len(scrs) > n: linhas_ += [bytes([90]) * len(linhas_[0])] * 4
    larg = len(linhas_[0]) // 3; raw = bytearray()
    for l in linhas_:
        if z > 1: l = b''.join(l[i:i+3] * z for i in range(0, len(l), 3))
        raw += (b'\0' + l) * z
    ch = lambda t, d: struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d))
    open(f, 'wb').write(b'\x89PNG\r\n\x1a\n' + ch(b'IHDR', struct.pack('>IIBBBBB', larg*z, len(linhas_)*z, 8, 2, 0, 0, 0)) + ch(b'IDAT', zlib.compress(bytes(raw))) + ch(b'IEND', b''))
def digita_load(e, tk=False):           # LOAD "" ENTER no teclado do 48K / TK90X
    if tk: e.run(150); e.tecla(256); e.run(20)
    e.tecla('j')
    for _ in range(2): e.kd(258); e.run(4); e.tecla('p'); e.ku(258); e.run(4)
    e.tecla(256)
def fita(maq, rom=None, arq=None, extra=(), **k):
    e = Emu(maq, rom, ['--traps', '--fastload', '--no-auto-load'] + list(extra), arq, **k); e.run(110)
    if maq == '128': e.tecla(256)
    elif maq != 'plus3': digita_load(e, bool(rom) and rom.startswith('tk'))
    return espera_jogo(e)
def espera_jogo(e, n=300):
    for k in range(n):
        e.run(20)
        if e.w('maq_t') > 1000 and e.mem(0xFE00)[0] == 0xFD and e.mem(0x6000)[0] == 0xC3: e.run(60); return e
    return e
