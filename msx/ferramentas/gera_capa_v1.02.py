# gera_capa.py - usa o desenho da capa do Apple II (comum/capa_v1.35.py) e converte para 256x192 do MSX
# uso: python3 -I gera_capa.py ../comum/capa_v1.35.py saida.json previa.png
import sys, os, json, tempfile
from PIL import Image
src=open(sys.argv[1]).read()
out=os.path.abspath(sys.argv[2]); prev=os.path.abspath(sys.argv[3])
src=src.replace("('©2026',165),('Tabajara',174),('Labs',183)): miudo(t,255,y)","('©2026',165),('Tabajara',174),('Labs',183)): miudo(t,246,y)")
d=tempfile.mkdtemp(); sys.argv=['capa',d+'/titulo.bin',d+'/previa.png','branca']
ns={}; exec(src,ns)
im,lar,cor,verde=ns['base_im'],ns['laranja'],ns['cor'],ns['verde']
from PIL import ImageDraw
mk=Image.new('1',(280,192),0); ImageDraw.Draw(mk).polygon(verde,fill=1)
# solido (sem o xadrez de cor do Apple II)
W=Image.new('L',(280,192),0); P=W.load()
cl=Image.new('L',(280,192),15); C=cl.load()
for y in range(192):
    for x in range(280):
        c=15; on=im.getpixel((x,y))>0
        if mk.getpixel((x,y)): c=3; on=True
        if lar.getpixel((x,y)): c=9; on=True
        if cor.getpixel((x,y)): c=3; on=True
        P[x,y]=255 if on else 0; C[x,y]=c
# componentes salpicados em cores variadas
comps=[((0,0,36,26),7),((44,0,66,26),3),((66,0,100,22),11),((100,0,130,24),9),((0,30,34,48),13),((36,22,52,48),5),((84,20,116,34),10),
 ((258,30,280,58),7),((226,58,275,80),11),((258,86,280,108),3),((236,104,270,116),9),((258,116,280,136),13),((256,136,280,160),10),((136,58,166,72),5),((52,124,84,146),7)]
for (x0,y0,x1,y1),c in comps:
    for y in range(y0,min(192,y1)):
        for x in range(x0,x1):
            if C[x,y]==15: C[x,y]=c
W=W.crop((12,0,268,192)); cl=cl.crop((12,0,268,192)); P=W.load(); C=cl.load()
pat=[]; col=[]
view=Image.new('RGB',(256,192))
pal={1:(0,0,0),15:(255,255,255),3:(94,220,120),9:(255,121,120),11:(230,206,128),10:(212,193,84),7:(66,235,245),5:(125,118,252),13:(201,91,186)}
for cy in range(24):
    for cx in range(32):
        cnt={}
        for y in range(cy*8,cy*8+8):
            v=0
            for x in range(cx*8,cx*8+8):
                if P[x,y]: v=v|(0x80>>(x&7)); cnt[C[x,y]]=cnt.get(C[x,y],0)+1
            pat.append(v)
        c=max(cnt,key=cnt.get) if cnt else 15
        col.append(c*16+1)
        for k in range(8):
            for x in range(8):
                view.putpixel((cx*8+x,cy*8+k),pal[c] if pat[-8+k]&(0x80>>x) else (0,0,0))
json.dump([pat,col],open(out,'w'))
view.resize((768,576),Image.NEAREST).save(prev)
