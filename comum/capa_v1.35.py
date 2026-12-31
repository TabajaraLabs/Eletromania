# Desenho da capa, usado por todas as versoes. Gera a tela HGR de 8 KB e uma previa em PNG.
# Uso: python3 capa_v1.35.py saida.bin previa.png [branca]
#   branca: componentes espalhados sem cor (TK2000, e base da capa do MSX)
# Precisa de Pillow e da fonte Poppins Bold (caminho em FT).
from PIL import Image, ImageDraw, ImageFont
import math, random, sys
random.seed(7)
BRANCA='branca' in sys.argv[3:]
S=6; W,H=280,192
im=Image.new('L',(W*S,H*S),0); d=ImageDraw.Draw(im)
def P(pts): return [(x*S,y*S) for x,y in pts]
def spline(p,fech=False,n=16):
    q=([p[-1]]+p+[p[0],p[1]]) if fech else ([p[0]]+p+[p[-1]])
    out=[]
    for i in range(1,len(q)-2):
        a,b,c,e=q[i-1],q[i],q[i+1],q[i+2]
        for k in range(n):
            t=k/n; t2=t*t; t3=t2*t
            out.append(tuple(0.5*((2*b[j])+(-a[j]+c[j])*t+(2*a[j]-5*b[j]+4*c[j]-e[j])*t2+(-a[j]+3*b[j]-3*c[j]+e[j])*t3) for j in (0,1)))
    if not fech: out.append(p[-1])
    return out
def linha(p,cor=255,w=2.0,liso=True):
    q=spline(p) if liso else p
    d.line(P(q),fill=cor,width=int(w*S),joint='curve')
    for x,y in (q[0],q[-1]): d.ellipse(P([(x-w/2,y-w/2),(x+w/2,y+w/2)]),fill=cor)
def forma(p,cor=255,liso=True): d.polygon(P(spline(p,True) if liso else p),fill=cor)
def elipse(cx,cy,rx,ry,cor): d.ellipse(P([(cx-rx,cy-ry),(cx+rx,cy+ry)]),fill=cor)
# --- rosto: coordenadas tiradas da foto ---
def F(px,py): return (137+(px-355)*0.127, 57+(py-480)*0.093)
def Fs(l): return [F(*p) for p in l]

# cabelo: silhueta limpa (preta, contorno branco) com mechas lisas
cabelo=Fs([(455,930),(415,800),(440,680),(520,590),(640,545),(700,455),(830,420),(905,445),(870,500),(990,500),(1110,590),
           (1185,720),(1175,830),(1215,940),(1190,1050),(1225,1180),(1185,1290),(1130,1240),(1110,1340),(1060,1270),(1030,1090),(960,940),(850,850),(700,830),(560,870)])
forma(cabelo,0)
q=spline(cabelo[:21],False)
d.line(P(q),fill=255,width=int(1.8*S),joint='curve')
for m in [[(470,830),(500,760),(530,720)],[(540,790),(580,660),(650,615)],[(630,775),(660,620),(690,500)],[(710,765),(760,630),(880,520)],
          [(790,770),(890,630),(1060,580)],[(870,800),(1000,700),(1150,760)],[(940,850),(1070,810),(1170,950)],[(1000,940),(1110,940),(1160,1080)],
          [(1050,1040),(1130,1080),(1150,1200)],[(1070,1150),(1110,1190),(1110,1280)]]:
    linha(Fs(m),255,1.3)
# pele
rosto=Fs([(560,850),(720,800),(880,850),(990,960),(1045,1120),(1070,1300),(1130,1290),(1175,1360),(1150,1480),(1085,1500),(1070,1650),(990,1790),
          (850,1890),(690,1900),(560,1840),(450,1730),(385,1590),(350,1430),(360,1300),(415,1200),(410,1120),(425,1010),(470,915)])
forma(rosto,255)
# orelha
linha(Fs([(1100,1350),(1150,1370),(1135,1450),(1095,1460)]),0,1.4)
linha(Fs([(1070,1300),(1062,1420),(1080,1500)]),0,1.2)
# sobrancelhas grossas (bem exageradas)
forma(Fs([(605,1075),(640,985),(730,935),(830,930),(920,1000),(975,1095),(900,1055),(820,1010),(730,1005),(660,1040),(620,1110)]),0)
forma(Fs([(385,1040),(420,975),(500,965),(560,1010),(590,1085),(530,1055),(470,1030),(405,1065)]),0)
# olhos arregalados, olhando para o ferro
for cx,cy,rx,ry in ((741,1180,100,78),(478,1155,66,68)):
    x,y=F(cx,cy); Rx,Ry=rx*0.127,ry*0.093
    elipse(x,y,Rx+1.6,Ry+1.4,0); elipse(x,y,Rx,Ry,255)
    ix=x-Rx*0.40; elipse(ix,y+0.3,Rx*0.50,Ry*0.74,0); elipse(ix+1.3,y-1.6,1.1,1.1,255)
# rugas e bolsas
linha(Fs([(650,1275),(750,1295),(850,1250)]),0,1.0)
linha(Fs([(850,1190),(920,1205),(960,1240)]),0,0.9)
# nariz grande e redondo
linha(Fs([(590,1125),(545,1230),(455,1300),(425,1375),(455,1430),(520,1440)]),0,1.8)
linha(Fs([(520,1440),(575,1425),(625,1445),(665,1400),(650,1325),(600,1285)]),0,1.8)
elipse(*F(540,1420),3.0,1.6,0)
# bigode
forma(Fs([(400,1470),(450,1440),(540,1465),(620,1455),(700,1475),(785,1500),(770,1540),(690,1510),(600,1515),(530,1505),(470,1520),(420,1510)]),0)
# sorriso maroto
linha(Fs([(445,1550),(520,1580),(610,1575),(700,1545),(760,1505)]),0,1.9)
linha(Fs([(735,1480),(775,1510),(780,1555)]),0,1.3)
linha(Fs([(500,1615),(570,1635),(650,1615)]),0,1.1)
linha(Fs([(740,1400),(820,1500),(815,1600)]),0,1.0)      # bochecha
# papada
linha(Fs([(520,1760),(640,1830),(800,1830),(920,1760)]),0,1.2)
# cabelo caindo sobre a testa
mecha_t=Fs([(440,930),(520,820),(660,790),(590,845),(520,900),(465,990)])
forma(mecha_t,0); linha(Fs([(480,900),(550,830),(640,808)]),255,1.0)

# --- ferro de soldar (vertical, um pouco inclinado) ---
base=(88,218); ponta=(113,108); K=0.85   # ferro 15% menor
ux,uy=ponta[0]-base[0],ponta[1]-base[1]; L=math.hypot(ux,uy); ux/=L; uy/=L; L/=K
def I(t,o): return (base[0]+(ux*t-uy*o)*K, base[1]+(uy*t+ux*o)*K)
def trecho(t0,t1,w0,w1,cor): d.polygon(P([I(t0,-w0),I(t1,-w1),I(t1,w1),I(t0,w0)]),fill=cor)
trecho(0,46,7.5,7.5,255); trecho(0,44,5.5,5.5,0); linha([I(2,-2.5),I(42,-2.5)],255,1.3,False)   # cabo preto
trecho(44,86,9.5,9.5,255)                                                                        # pegada (verde)
trecho(86,93,8.5,8.5,255); trecho(87.5,91.5,6,6,0); trecho(93,97,6,6,255)                        # colar
trecho(97,119,3.2,3.2,255); linha([I(99,0.8),I(117,0.8)],0,0.9,False)                            # tubo de metal
trecho(119,122,4.2,4.2,255); trecho(122,L,3.0,0.6,255)                                           # ponta
verde=[I(45.5,-8),I(84.5,-8),I(84.5,8),I(45.5,8)]
# fumacinha
tx,ty=I(L+2,0)
linha([(tx,ty),(tx+3.5,ty-5),(tx,ty-11),(tx+5,ty-17),(tx+2,ty-23),(tx+7,ty-28)],255,1.9)
linha([(tx+8,ty-6),(tx+11,ty-11),(tx+9,ty-16),(tx+12,ty-20)],255,1.6)

# --- titulo em arco: grande a esquerda, pequeno a direita ---
def bez(t,a,b,c): return tuple((1-t)**2*a[i]+2*(1-t)*t*b[i]+t*t*c[i] for i in (0,1))
# letreiro "de borracha": uma palavra so, entortada em arco, com volume
from PIL import ImageFilter, ImageChops
def curva(x,tab):
    xs=[p[0] for p in tab]; ys=[p[1] for p in tab]; n=len(xs)
    if x<=xs[0]: return ys[0]
    if x>=xs[-1]: return ys[-1]
    i=max(j for j in range(n-1) if xs[j]<=x); t=(x-xs[i])/(xs[i+1]-xs[i])
    m=lambda j:(ys[min(n-1,j+1)]-ys[max(0,j-1)])/(xs[min(n-1,j+1)]-xs[max(0,j-1)])
    d=xs[i+1]-xs[i]; t2=t*t; t3=t2*t
    return (2*t3-3*t2+1)*ys[i]+(t3-2*t2+t)*d*m(i)+(-2*t3+3*t2)*ys[i+1]+(t3-t2)*d*m(i+1)
# curva logaritmica: ingreme no E e deitando aos poucos; a altura das letras diminui junto
def altura(x):
    t=min(1,max(0,(x-4)/272)); return 19+65*(1-t)**1.8
CURVA=[(x,y-4) for x,y in [(4,170),(36,139),(70,113),(105,89),(140,69),(175,52),(215,38),(276,24)]]   # opcao C
def base_de(x): return curva(x,CURVA)-(10-8*min(1,max(0,(x-4)/272)))
X0,X1=5,271
FT='/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf'
f=ImageFont.truetype(FT,400)
# cada letra com um balanco, para dar movimento
incl=[-7,5,-5,6,-6,5,-5,6,-4,4,-3]; pula=[0,-18,10,-14,8,-12,8,-10,6,-8,4]
lets=[]
for ch,a,p in zip("ELETROMANIA",incl,pula):
    bb=f.getbbox(ch,stroke_width=10); g=Image.new('L',(bb[2]-bb[0],bb[3]-bb[1]),0)
    ImageDraw.Draw(g).text((-bb[0],-bb[1]),ch,font=f,fill=255,stroke_width=10,stroke_fill=255)
    g=g.resize((int(g.width*0.92),300),Image.LANCZOS)
    lets.append((g.rotate(a,expand=True,resample=Image.BICUBIC),p))
ESP=26
tot=sum(g.width for g,p in lets)+ESP*(len(lets)-1)
plana=Image.new('L',(tot,400),0); x=0
for g,p in lets:
    cam=Image.new('L',plana.size,0); cam.paste(g,(x,200-g.height//2+p)); plana=ImageChops.lighter(plana,cam); x+=g.width+ESP
VT,VB=200-150,200+150
# largura de cada trecho proporcional a altura
us=[0.0]; N=2000
for i in range(1,N+1):
    xx=X0+(X1-X0)*i/N; us.append(us[-1]+(X1-X0)/N/altura(xx))
esc=(tot-1)/us[-1]
face=Image.new('L',(W*S,H*S),0); px=plana.load(); fp=face.load()
for ix in range(X0*S,X1*S):
    xx=ix/S; k=(xx-X0)/(X1-X0)*N; i=int(k); u=(us[i]+(us[min(N,i+1)]-us[i])*(k-i))*esc
    yb=base_de(xx); h=altura(xx)
    for iy in range(max(0,int((yb-h*1.2)*S)),min(H*S,int((yb+h*0.2)*S))):
        v=VT+(iy/S-(yb-h))/h*(VB-VT)
        if 0<=v<399 and px[min(tot-1,int(u)),int(v)]>128: fp[ix,iy]=255
def grossa(m,r): return m.filter(ImageFilter.MaxFilter(int(r*S)*2+1))
def desloca(m,dx,dy):
    o=Image.new('L',m.size,0); o.paste(m,(int(dx*S),int(dy*S))); return o
vol=Image.new('L',face.size,0)
for k in range(1,13):
    p=k/12
    # volume maior nas letras grandes
    esq=desloca(face,5.0*p,5.0*p).crop((0,0,90*S,H*S)); dirc=desloca(face,3.6*p,3.6*p).crop((90*S,0,W*S,H*S))
    c=Image.new('L',face.size,0); c.paste(esq,(0,0)); c.paste(dirc,(90*S,0)); vol=ImageChops.lighter(vol,c)
f1=grossa(face,1.6); f2=grossa(face,0.9)
folga=Image.new('L',face.size,0); folga.paste(f1.crop((0,0,90*S,H*S)),(0,0)); folga.paste(f2.crop((90*S,0,W*S,H*S)),(90*S,0))
branco=ImageChops.subtract(vol,folga)
im.paste(255,(0,0),branco)
im.paste(0,(0,0),folga)
laranja=face.resize((W,H),Image.BOX).point(lambda v:255 if v>=120 else 0)
d=ImageDraw.Draw(im)

# --- texto pequeno ---
F35={'A':'010101111101101','P':'110101110100100','E':'111100110100111','R':'110101110101101','T':'111010010010010',
     'U':'101101101101111','M':'101111111101101','C':'011100100100011','L':'100100100100111',' ':'000000000000000'}
base_im=im.resize((W,H),Image.BOX).point(lambda v:255 if v>=120 else 0)
# letra comum (Arial) desenhada ponto a ponto: hastes de 2 pontos, 9 linhas + 3 de descida
G={
'A':["...##...","...##...","..####..","..#..#..",".##..##.",".##..##.",".######.","##....##","##....##"],
'p':["......","......","......","#####.","##..##","##..##","##..##","##..##","#####.","##....","##....","##...."],
'e':["......","......","......",".####.","##..##","######","##....","##..##",".####."],
'r':["....","....","....","##.#","####","##..","##..","##..","##.."],
't':["....",".##.",".##.","####",".##.",".##.",".##.",".##.","..##"],
'u':["......","......","......","##..##","##..##","##..##","##..##","##..##",".#####"],
'm':["..........","..........","..........","#########.","##..##..##","##..##..##","##..##..##","##..##..##","##..##..##"],
'a':["......","......","......",".####.","....##",".#####","##..##","##..##",".#####"],
'c':["......","......","......",".####.","##..##","##....","##....","##..##",".####."],
'©':["..#####..",".#.....#.","#..###..#","#.##....#","#.##....#","#.##....#","#..###..#",".#.....#.","..#####.."],
'2':[".####.","##..##","....##","....##","...##.","..##..",".##...","##....","######"],
'0':[".####.","##..##","##..##","##..##","##..##","##..##","##..##","##..##",".####."],
'6':["..###.",".##...","##....","#####.","##..##","##..##","##..##","##..##",".####."],
'T':["######","..##..","..##..","..##..","..##..","..##..","..##..","..##..","..##.."],
'L':["##....","##....","##....","##....","##....","##....","##....","##....","######"],
'b':["##....","##....","##....","#####.","##..##","##..##","##..##","##..##","#####."],
'j':[".##","...","...",".##",".##",".##",".##",".##",".##",".##",".##","##."],
's':["......","......","......",".#####","##....",".####.","....##","....##","#####."],
'l':["##","##","##","##","##","##","##","##","##"],
}
def letreiro(t,cx,y):
    larg=sum(5 if ch==' ' else len(G[ch][0])+1 for ch in t)-1
    x=int(cx)
    for ch in t:
        if ch==' ': x+=5; continue
        for r,lin in enumerate(G[ch]):
            for c,p in enumerate(lin):
                if p=='#': base_im.putpixel((x+c,y+r),255)
        x+=len(G[ch][0])+1
    print(t,'largura',larg)
def centrado(t,cx,y):
    larg=sum(5 if ch==' ' else len(G[ch][0])+1 for ch in t)-1
    letreiro(t,cx-larg//2,y)
for t,y in (('Aperte',166),('uma tecla',178)): centrado(t,39,y)
# assinatura em letra miuda (7 linhas, hastes de 2 pontos)
M={
'©':["..#####..","##.....##","##.###.##","##.#...##","##.###.##","##.....##","..#####.."],
'2':["####.","...##","...##",".###.","##...","##...","#####"],
'0':[".###.","##.##","##.##","##.##","##.##","##.##",".###."],
'6':[".###.","##...","##...","####.","##.##","##.##",".###."],
'T':["######","..##..","..##..","..##..","..##..","..##..","..##.."],
'L':["##...","##...","##...","##...","##...","##...","#####"],
'a':[".....",".....","####.","...##",".####","##.##",".####"],
'b':["##...","##...","####.","##.##","##.##","##.##","####."],
'j':[".##","...",".##",".##",".##",".##",".##",".##","##."],
'r':["....","....","##.#","####","##..","##..","##.."],
's':[".....",".....",".####","##...",".###.","...##","####."],
}
def miudo(t,cx,y):
    larg=sum(len(M[c][0])+1 for c in t)-1; x=cx-larg//2
    for ch in t:
        for r,lin in enumerate(M[ch]):
            for c,p in enumerate(lin):
                if p=='#' and y+r<H: base_im.putpixel((x+c,y+r),255)
        x+=len(M[ch][0])+1
    print(t,'largura',larg,'x',cx-larg//2)
for t,y in (('©2026',165),('Tabajara',174),('Labs',183)): miudo(t,255,y)

# --- componentes salpicados (passam por tras da cabeca) ---
comp=Image.new('L',(W,H),0); cor=Image.new('L',(W,H),0); g=ImageDraw.Draw(comp); gc=ImageDraw.Draw(cor)
def R(x0,y0,x1,y1,v=255): g.rectangle((x0,y0,x1,y1),fill=v)
def perna_v(x,y0,y1): R(x,y0,x+1,y1)
def resistor(x,y):
    R(x,y+3,x+6,y+3); R(x+21,y+3,x+27,y+3); R(x+6,y,x+21,y+6); 
    for k in (9,13,17): R(x+k,y,x+k+1,y+6,0)
def diodo(x,y):
    R(x,y+3,x+5,y+3); R(x+19,y+3,x+24,y+3); R(x+5,y,x+19,y+6); R(x+14,y,x+16,y+6,0)
def eletrolitico(x,y):
    R(x+1,y,x+10,y); R(x,y+1,x+11,y+15); R(x+7,y+2,x+8,y+14,0)
    for k in (4,8,12): R(x+7,y+k,x+8,y+k+1,255)
    perna_v(x+2,y+16,y+21); perna_v(x+8,y+16,y+21)
def disco(x,y):
    g.ellipse((x,y,x+14,y+11),fill=255); R(x+5,y+5,x+9,y+6,0)
    perna_v(x+3,y+11,y+17); perna_v(x+10,y+11,y+17)
def to92(x,y):
    g.pieslice((x,y,x+12,y+12),180,360,fill=255); R(x,y+6,x+12,y+9)
    for k in (1,5,10): perna_v(x+k,y+10,y+15)
def ci(x,y,n=4):
    w=n*6+1; R(x,y+3,x+w,y+12)
    for k in range(n):
        perna_v(x+3+k*6,y,y+2); perna_v(x+3+k*6,y+13,y+15)
    R(x+2,y+9,x+3,y+10,0)
def led(x,y):
    gc.pieslice((x,y,x+9,y+9),180,360,fill=255); gc.rectangle((x,y+4,x+9,y+9),fill=255)
    R(x-1,y+10,x+10,y+11); perna_v(x+1,y+12,y+17); perna_v(x+7,y+12,y+17)
# cada peca com a sua cor; so o corpo e pintado, terminais ficam brancos
# (funcao, x, y, extra, cor, caixa do corpo relativa a x,y)
PECAS=[(ci,6,6,(5,),None,None),(led,48,5,(),'G',(-1,0,10,11)),(resistor,68,6,(),'O',(6,0,21,6)),(disco,108,3,(),'O',(0,0,14,11)),
 (resistor,2,36,(),'O',(6,0,21,6)),(eletrolitico,37,25,(),'B',(0,0,11,15)),(diodo,88,23,(),'O',(5,0,19,6)),
 # atras da cabeca
 (eletrolitico,262,35,(),'B',(0,0,11,15)),(ci,232,62,(6,),None,None),(led,262,88,(),'V',(-1,0,10,11)),(resistor,240,106,(),'O',(6,0,21,6)),
 (to92,262,118,(),'G',(0,0,12,9)),(disco,258,139,(),'O',(0,0,14,11)),(diodo,140,62,(),'O',(5,0,19,6)),
 # a esquerda do ferro
 (ci,56,128,(4,),None,None)]
tinta={}
for fn,x,y,ex,c,cx in PECAS:
    fn(x,y,*ex)
    if c and not BRANCA:
        for j in range(max(0,y+cx[1]),min(H,y+cx[3]+1)):
            for i in range(max(0,x+cx[0]),min(W,x+cx[2]+1)): tinta[(i,j)]=c
if not BRANCA:                             # na capa branca o LED fica so na camada de cor (verde)
    comp=ImageChops.lighter(comp,cor); cor=Image.new('L',(W,H),0)

# mascara do que fica na frente: cabeca, letreiro e ferro
frente=Image.new('L',(W*S,H*S),0); m=ImageDraw.Draw(frente)
for p in (cabelo,rosto): m.polygon(P(spline(p,True)),fill=255)
m.line(P(spline(Fs([(1100,1350),(1150,1370),(1135,1450),(1095,1460)]))),fill=255,width=4*S)
m.polygon(P([I(-2,-11),I(L+10,-7),I(L+10,7),I(-2,11)]),fill=255)
frente=ImageChops.lighter(frente,ImageChops.lighter(folga,branco)).resize((W,H),Image.BOX).point(lambda v:255 if v>40 else 0).filter(ImageFilter.MaxFilter(5))
comp=ImageChops.subtract(comp,frente); cor=ImageChops.subtract(cor,frente)
base_im=ImageChops.lighter(base_im,comp)

# verde HGR: colunas impares acesas, bit 7 = 0
mk=Image.new('1',(W,H),0); ImageDraw.Draw(mk).polygon(verde,fill=1)
prev=base_im.convert('RGB')
for y in range(H):
    for x in range(W):
        if mk.getpixel((x,y)):
            on=(x&1)==1
            base_im.putpixel((x,y),255 if on else 0)
        if mk.getpixel((x,y)): prev.putpixel((x,y),(40,200,60))
        elif prev.getpixel((x,y))!=base_im.getpixel((x,y)): pass
for y in range(H):
    for x in range(W):
        if laranja.getpixel((x,y)):
            base_im.putpixel((x,y),255 if x&1 else 0); prev.putpixel((x,y),(255,106,40))
for y in range(H):
    for x in range(W):
        if base_im.getpixel((x,y)) and prev.getpixel((x,y))==(0,0,0): prev.putpixel((x,y),(255,255,255))
        if cor.getpixel((x,y)):
            base_im.putpixel((x,y),255 if x&1 else 0); prev.putpixel((x,y),(40,200,60))
def hgr(y): return (y&7)*1024+((y>>3)&7)*128+(y>>6)*40
tela=bytearray(8192)
for y in range(H):
    for x in range(W):
        if base_im.getpixel((x,y)): tela[hgr(y)+x//7]|=1<<(x%7)
        if laranja.getpixel((x,y)): tela[hgr(y)+x//7]|=0x80
# pinta: violeta/azul nas colunas pares, verde/laranja nas impares; azul/laranja usam o bit 7
BIT={'V':(0,0),'G':(1,0),'B':(0,128),'O':(1,128)}
for (x,y),c in tinta.items():
    if frente.getpixel((x,y)) or not base_im.getpixel((x,y)): continue
    par,hi=BIT[c]; e=hgr(y)+x//7
    if (x&1)!=par: tela[e]&=~(1<<(x%7))&255; base_im.putpixel((x,y),0)
    tela[e]|=hi
open(sys.argv[1],'wb').write(bytes(tela))
prev.resize((W*4,H*4),Image.NEAREST).save(sys.argv[2])
print(sum(1 for b in tela if b))
