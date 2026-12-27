# cabine, relogios, volante, fonte e sprites
import math,json,sys,os
E2=os.environ.get('EST')=='2';E3=os.environ.get('EST')=='3'
import numpy as np
from PIL import Image,ImageDraw
WP=[(0,0,0),(0,2,1),(1,3,1),(3,5,1),(2,2,2),(4,4,4),(6,6,5),(7,7,7),(2,4,3),(3,5,5),(5,6,6),(3,5,7),(6,7,7),(4,2,1),(7,5,1),(6,1,1)]
if E2:WP=[(0,0,0),(0,2,0),(1,3,1),(3,5,1),(2,2,2),(5,3,1),(6,4,2),(7,7,7),(1,3,2),(2,4,3),(5,6,6),(3,5,7),(6,7,7),(3,1,0),(7,5,1),(6,1,1)]
if E3:WP=[(0,0,0),(0,2,0),(1,3,1),(3,5,1),(2,2,2),(4,4,4),(7,6,4),(7,7,7),(1,3,5),(1,5,5),(5,6,6),(3,5,7),(6,7,7),(4,2,1),(7,5,1),(6,1,1)]
DP=[(0,0,0),(1,1,1),(2,2,2),(3,3,3),(4,4,4),(5,5,5),(7,7,7),(6,1,0),(3,0,0),(7,6,1),(1,6,1),(6,6,4),(2,2,3),(7,4,0),(3,3,4),(7,2,0)]
def D(P,a,b):return 2*(P[a][0]-P[b][0])**2+4*(P[a][1]-P[b][1])**2+(P[a][2]-P[b][2])**2
im=Image.new('P',(256,192),0);d=ImageDraw.Draw(im)
R=lambda *a,**k:d.rectangle(a[:4],fill=a[4]);L=lambda p,c,w=1:d.line(p,fill=c,width=w)
# ---- teto (paleta do mundo)
R(0,0,255,15,4);R(0,0,255,2,0);R(0,13,255,14,5);R(0,15,255,15,0)
for x in range(4,256,16):L((x,5,x,10),0)
R(24,3,88,12,13);R(25,4,87,11,0);R(26,5,86,10,13)               # quebra-sol de madeira/couro
R(152,1,224,13,0);R(154,2,222,12,5);R(155,3,221,11,4)             # radio PX no teto
R(158,4,175,10,0)
def dig(x,y,n,c):
    s={'1':'bc','9':'abcdfg'}[n]
    if 'a' in s:L((x,y,x+4,y),c)
    if 'b' in s:L((x+5,y,x+5,y+2),c)
    if 'c' in s:L((x+5,y+3,x+5,y+5),c)
    if 'd' in s:L((x,y+5,x+4,y+5),c)
    if 'f' in s:L((x,y,x,y+2),c)
    if 'g' in s:L((x,y+2,x+5,y+2),c)
dig(160,4,'1',15);dig(168,4,'9',15)
for x in(182,192,202):R(x,4,x+6,10,0);R(x+1,5,x+5,9,6);L((x+3,5,x+3,7),0)
R(212,5,218,6,15);R(212,8,218,9,14)
# ---- colunas
for x0 in(0,240):R(x0,16,x0+15,95,4)
R(0,16,3,103,0);R(12,16,15,103,0);R(9,16,11,103,5);R(252,16,255,103,0);R(240,16,243,103,0);R(244,16,246,103,5)
# ---- retrovisores de caminhao, altos e estreitos (o fundo e fixo; os veiculos sao sprites)
for lado in(0,240):
    e=lado==0
    R(lado,16,lado+15,95,0);R(lado+(11 if e else 0),16,lado+(15 if e else 4),95,4);L((lado+(12 if e else 3),16,lado+(12 if e else 3),95),5)
    R(lado,24,lado+15,83,0);R(lado+1,25,lado+14,82,5);R(lado+2,26,lado+13,81,12)       # moldura e ceu
    R(lado+2,44,lado+13,49,8);R(lado+2,50,lado+13,81,4)                                  # morros e pista
    ix=lado+10 if e else lado+2;R(ix,26,ix+3,64,14);R(ix,65,ix+3,72,15);R(ix,73,ix+3,81,4)  # a nossa lona, vista de lado
    for y in range(52,81,8):R(lado+(4 if e else 10),y,lado+(4 if e else 10),y+3,7)
    R(lado+(6 if e else 7),17,lado+(8 if e else 9),23,5);R(lado+(6 if e else 7),84,lado+(8 if e else 9),92,5)  # hastes
# ---- capo (linha 12)
if E3: # a cor 6 virou areia
    q=np.array(im);t=q[:96];t[t==6]=10;im=Image.fromarray(q);im=im.convert('P') if im.mode!='P' else im;d=ImageDraw.Draw(im)
if E2: # cinzas da cabine: a cor 5 virou terra e a 6, poeira
    q=np.array(im);t=q[:96];t[t==5]=10;t[t==6]=7
    for lado in(0,240):
        z=t[50:82,lado+2:lado+14];m=z==4;m[:,8 if lado==0 else 0:(None if lado==0 else 4)]=False;z[m]=5
    im=Image.fromarray(q);im=im.convert('P') if im.mode!='P' else im;d=ImageDraw.Draw(im)
R(16,96,239,103,0);R(16,96,239,101,15);R(0,96,15,103,0);R(240,96,255,103,0)
L((16,96,239,96),13);L((40,98,112,98),7);L((144,98,214,98),7);R(120,96,135,103,13);R(122,97,133,101,15);R(16,102,239,103,0)
L((30,97,92,101),0);L((30,98,92,102),0);L((164,97,226,101),0);L((164,98,226,102),0)          # limpadores
# ---- painel (paleta do painel, a partir da linha 104)
R(0,104,255,107,0);R(0,108,255,191,12);R(0,108,255,109,14);R(0,110,255,113,2);R(0,114,255,115,1)
for x in range(8,250,12):L((x,111,x+6,111),0)
for x0 in(128,176,218):pass
def gauge(cx,cy,r,ticks,red,lab):
    d.ellipse((cx-r-2,cy-r-2,cx+r+2,cy+r+2),fill=0,outline=4);d.ellipse((cx-r-1,cy-r-1,cx+r+1,cy+r+1),fill=0,outline=4);d.ellipse((cx-r,cy-r,cx+r,cy+r),fill=0)
    for i in range(ticks+1):
        a=math.radians(225-270*i/ticks);c=7 if i/ticks>=red else 6
        L((round(cx+math.cos(a)*(r-1)),round(cy-math.sin(a)*(r-1)),round(cx+math.cos(a)*(r-4)),round(cy-math.sin(a)*(r-4))),c)
    F=json.load(open('gen/font.json'));w=len(lab)*4
    small={'K':"101110100110101",'M':"101111111101101",'/':"001001010100100",'H':"101101111101101",'R':"110101110101101",'P':"110101110100100",'F':"111100110100100",'E':"111100110100111",'I':"010010010010010",'O':"111101101101111"}
    for i,ch in enumerate(lab):
        for k,b in enumerate(small[ch]):
            if b=='1':im.putpixel((cx-w//2+i*4+k%3,cy+r-7+k//3),5)
R(112,116,253,166,0)
GA=[(140,142,21),(186,142,21),(228,144,17)]
gauge(*GA[0],10,.72,'KM/H');gauge(*GA[1],8,.80,'RPM');gauge(*GA[2],6,.62,'FREIO')
# saida de ar
R(4,116,38,131,0);R(5,117,37,130,2)
for y in(118,121,124,127):L((7,y,35,y),4);L((7,y+1,35,y+1),0)
L((21,117,21,130),1)
# radio AM
R(44,115,108,132,0);R(45,116,107,131,3);L((45,116,107,116),5)
R(56,118,96,125,0);R(57,119,95,124,13)
for x in range(60,95,5):L((x,122,x,124),0)
L((80,119,80,124),7);L((81,119,81,124),7)
for kx in(50,102):d.ellipse((kx-4,119,kx+4,127),fill=0,outline=5);L((kx,120,kx,122),6)
for x in(58,66,74,82,90):R(x,127,x+5,130,6);L((x,130,x+5,130),4)
# reloginhos vistos por tras do volante: combustivel e agua
for cx,c2 in((36,10),(80,7)):
    d.ellipse((cx-13,143,cx+13,169),fill=0,outline=5)
    for i in range(5):
        t=math.radians(210-60*i);L((round(cx+math.cos(t)*11),round(156-math.sin(t)*11),round(cx+math.cos(t)*8),round(156-math.sin(t)*8)),c2 if i==(0 if cx==36 else 4) else 6)
    t=math.radians(70);L((cx,156,round(cx+math.cos(t)*8),round(156-math.sin(t)*8)),15);R(cx-1,155,cx+1,157,15);R(cx-3,162,cx+3,163,c2)
# chaves e lampadas no pe do painel, a esquerda
R(0,136,6,160,0)
for y,c in((138,10),(146,9),(154,7)):R(1,y,5,y+4,c)
# caderneta de texto
R(108,167,255,191,0);L((112,115,253,115),14);R(110,168,253,191,1)
base=im.copy()
# ---- volante
def wheel(img,ang):
    g=ImageDraw.Draw(img);cx,cy,r=58,184,50
    g.ellipse((cx-r,cy-r,cx+r,cy+r),outline=0,width=9);g.ellipse((cx-r+1,cy-r+1,cx+r-1,cy+r-1),outline=2,width=6);g.arc((cx-r+3,cy-r+3,cx+r-3,cy+r-3),200,340,fill=4,width=1)
    for s in(180,0,90):
        a=math.radians(s+ang);x,y=cx+math.cos(a)*(r-7),cy+math.sin(a)*(r-7);px,py=-math.sin(a),math.cos(a)
        g.polygon([(cx+px*7,cy+py*7),(cx-px*7,cy-py*7),(x-px*4,y-py*4),(x+px*4,y+py*4)],fill=0);g.polygon([(cx+px*5,cy+py*5),(cx-px*5,cy-py*5),(x-px*2,y-py*2),(x+px*2,y+py*2)],fill=3)
        g.line((cx-px*4,cy-py*4,x-px*2,y-py*2),fill=5)
    # fita no aro, para se ver o giro
    a=math.radians(-90+ang);g.pieslice((cx-r+1,cy-r+1,cx+r-1,cy+r-1),-90+ang-7,-90+ang+7,fill=None)
    for q in range(-6,7):
        b=a+math.radians(q);g.line((cx+math.cos(b)*(r-7),cy+math.sin(b)*(r-7),cx+math.cos(b)*(r-1),cy+math.sin(b)*(r-1)),fill=9)
    g.ellipse((cx-15,cy-15,cx+15,cy+15),fill=0);g.ellipse((cx-13,cy-13,cx+13,cy+13),fill=2,outline=4);g.ellipse((cx-7,cy-7,cx+7,cy+7),fill=7,outline=8)
    return img
poses=[wheel(base.copy(),a) for a in(-64,-32,0,32,64)]
def tile(a,tx,ty):
    P=WP if ty<13 else DP;t=a[ty*8:ty*8+8,tx*8:tx*8+8];pat=[];col=[]
    for r in t:
        cs=sorted(set(map(int,r)))
        if len(cs)>2:
            be=1e9
            for i in cs:
                for j in cs:
                    if i<j:
                        e=sum(min(D(P,int(v),i),D(P,int(v),j)) for v in r)
                        if e<be:be=e;bp=(i,j)
            cs=list(bp)
        if len(cs)==1:pat.append(0);col.append(cs[0]);continue
        b=0
        for v in r:b=b*2+(D(P,int(v),cs[1])<D(P,int(v),cs[0]))
        pat.append(b);col.append(cs[1]<<4|cs[0])
    return bytes(pat+col)
A=np.array(poses[2]);names=bytearray(768);sets=[{}, {}, {}]
F=json.load(open('gen/font.json'))
AC={'#':('A',"13 22"),'_':('A',"8 4"),'&':('C',None),'*':('E',"4 10"),';':('A',"2 4"),'@':('O',"2 4"),'[':('E',"2 4"),'\\':('I',"2 4"),']':('U',"2 4"),'^':('O',"4 10")}
def glyph(ch):
    if ch=='\\':return [2,4,0,14,4,4,4,14]
    if ch in AC:
        b,ac=AC[ch];g=list(F[ord(b)-32])
        if ac is None:return g+[4]
        ac=list(map(int,ac.split()));return [ac[0]]+[g[0],g[1],g[3],g[4],g[5],g[6],0][:7] if ch in'_*;@\\]' else [ac[0],ac[1]&31]+[g[0],g[1],g[3],g[4],g[5] if ch!='[' else g[5],g[6]][:6]
    return list(F[ord(ch)-32])+[0]
font=b''
for c in range(32,96):
    g=(glyph(chr(c))+[0]*8)[:8];font+=bytes(v<<2&255 for v in g)
# terco 2: fonte nos primeiros 64
SL=[0,0,64];WHX,WHY,WHW,WHH=1,16,13,8
dyn=set()
P=[np.array(p) for p in poses]
ptiles=[]
for ty in range(16,24):
    for tx in range(32):
        v=[tile(p,tx,ty) for p in P]
        if len(set(v))>1:dyn.add((tx,ty));ptiles.append(v)
dl=sorted(dyn,key=lambda q:(q[1],q[0]));DN=len(dl);k=SL[2]
for i,(tx,ty) in enumerate(dl):names[ty*32+tx]=k+i
SL2=k+DN;out=[bytearray(),bytearray(),bytearray()];cnt=[0,0,SL2]
for ty in range(24):
    th=ty//8
    for tx in range(32):
        if (tx,ty) in dyn:continue
        if 2<=ty<12 and 2<=tx<30:continue
        t=tile(A,tx,ty)
        if t not in sets[th]:sets[th][t]=cnt[th];cnt[th]+=1;out[th]+=t
        names[ty*32+tx]=sets[th][t]
assert DN<=81,DN
for th,q in((0,54),(1,84)):   # mesmo tamanho nas duas estradas
    while cnt[th]<q:out[th]+=bytes(16);cnt[th]+=1
print('tiles fixos',cnt,'volante',DN,'aro dinamico no terco 1:',sum(1 for ty in range(12,16) for tx in range(32) if len({tile(p,tx,ty) for p in P})>1))
assert cnt[0]<=64 and cnt[1]<=92 and cnt[2]<=256
def split(b):return b''.join(b[i:i+8] for i in range(0,len(b),16)),b''.join(b[i+8:i+16] for i in range(0,len(b),16))
W=lambda n,b:open('gen/'+n,'wb').write(b)
for i in range(3):p,c=split(bytes(out[i]));W(f'st{i}p.bin',p);W(f'st{i}c.bin',c)
W('names.bin',bytes(names));W('font.bin',font)
dl_i={q:i for i,q in enumerate(dl)}
wp=b'';order=sorted(dyn,key=lambda q:(q[1],q[0]))
for p in range(5):
    b=b''.join(tile(P[p],tx,ty) for tx,ty in order);x,y=split(b);wp+=x+y
W('wheel.bin',wp)
# ---- sprites
def spr(m):  # 16x16 mascara -> 32 bytes
    o=bytearray()
    for x in(0,8):
        for y in range(16):o.append(int(''.join('1' if m[y][x+i] else '0' for i in range(8)),2))
    return bytes(o)
# agulhas: 48 angulos, ancora no canto do quadrante
nd=b'';nofs=b''
def needle(r,a):
    a=math.radians(225-270*a/47);ex,ey=math.cos(a)*r,-math.sin(a)*r;ox=0 if ex>=0 else -15;oy=0 if ey>=0 else -15
    m=np.zeros((16,16),bool);N=40
    for i in range(N+1):
        x=ex*i/N;y=ey*i/N;m[min(15,max(0,round(y)-oy)),min(15,max(0,round(x)-ox))]=1
        if i<N*.55:
            if abs(ex)>abs(ey):m[min(15,max(0,round(y)-oy+1)),min(15,max(0,round(x)-ox))]=1
            else:m[min(15,max(0,round(y)-oy)),min(15,max(0,round(x)-ox+1))]=1
    return spr(m),ox,oy
for i in range(48):
    s,ox,oy=needle(15,i);nd+=s;nofs+=bytes((ox&255,oy&255))
W('needle.bin',nd);W('needofs.bin',nofs)
# veiculos: desenhados em indices da paleta do mundo; 0 = transparente
def car(w,h):
    S=4;i=Image.new('P',(w*S,h*S),0);g=ImageDraw.Draw(i);X=lambda x:x*w*S;Y=lambda y:y*h*S
    B,K,Rr,Wt=11,4,15,11
    g.polygon([(X(.2),Y(0)),(X(.8),Y(0)),(X(.92),Y(.45)),(X(.08),Y(.45))],fill=B);g.polygon([(X(.25),Y(.08)),(X(.75),Y(.08)),(X(.85),Y(.42)),(X(.15),Y(.42))],fill=K)
    g.rectangle((X(.02),Y(.43),X(.98),Y(.80)),fill=B);g.rectangle((X(.05),Y(.52),X(.25),Y(.64)),fill=Rr);g.rectangle((X(.75),Y(.52),X(.95),Y(.64)),fill=Rr)
    g.rectangle((X(0),Y(.74),X(1),Y(.84)),fill=K);g.rectangle((X(.06),Y(.8),X(.24),Y(1)),fill=K);g.rectangle((X(.76),Y(.8),X(.94),Y(1)),fill=K);return i,S
def truck(w,h):
    S=4;i=Image.new('P',(w*S,h*S),0);g=ImageDraw.Draw(i);X=lambda x:x*w*S;Y=lambda y:y*h*S
    g.polygon([(X(.02),Y(.10)),(X(.12),Y(0)),(X(.88),Y(0)),(X(.98),Y(.10)),(X(.98),Y(.62)),(X(.02),Y(.62))],fill=14)
    for x in(.27,.5,.73):g.rectangle((X(x)-S*.5,Y(.05),X(x)+S*.4,Y(.6)),fill=10)
    g.rectangle((X(0),Y(.55),X(1),Y(.74)),fill=10);g.rectangle((X(0),Y(.63),X(1),Y(.655)),fill=4)
    g.rectangle((X(.05),Y(.74),X(.95),Y(.82)),fill=4);g.rectangle((X(.02),Y(.76),X(.16),Y(.81)),fill=15);g.rectangle((X(.84),Y(.76),X(.98),Y(.81)),fill=15)
    g.rectangle((X(.08),Y(.8),X(.34),Y(1)),fill=4);g.rectangle((X(.66),Y(.8),X(.92),Y(1)),fill=4);g.rectangle((X(.34),Y(.82),X(.66),Y(.88)),fill=4);return i,S
def bus(w,h):
    S=4;i=Image.new('P',(w*S,h*S),0);g=ImageDraw.Draw(i);X=lambda x:x*w*S;Y=lambda y:y*h*S
    g.rounded_rectangle((X(.03),Y(0),X(.97),Y(.86)),radius=int(X(.10)),fill=7)
    g.rounded_rectangle((X(.13),Y(.13),X(.48),Y(.36)),radius=int(X(.04)),fill=4);g.rounded_rectangle((X(.52),Y(.13),X(.87),Y(.36)),radius=int(X(.04)),fill=4)
    g.rectangle((X(.03),Y(.44),X(.97),Y(.52)),fill=15);g.rectangle((X(.03),Y(.56),X(.97),Y(.59)),fill=15)
    g.rectangle((X(.06),Y(.67),X(.18),Y(.74)),fill=15);g.rectangle((X(.82),Y(.67),X(.94),Y(.74)),fill=15)
    g.rectangle((X(.36),Y(.66),X(.64),Y(.75)),fill=8)
    g.rectangle((X(.02),Y(.80),X(.98),Y(.88)),fill=4);g.rectangle((X(.08),Y(.86),X(.28),Y(1)),fill=4);g.rectangle((X(.72),Y(.86),X(.92),Y(1)),fill=4);return i,S
def tora(w,h):   # caminhao de toras, visto de tras
    S=4;i=Image.new('P',(w*S,h*S),0);g=ImageDraw.Draw(i);X=lambda x:x*w*S;Y=lambda y:y*h*S
    r=.155
    for y,n in((.52,3),(.30,3),(.11,2)):
        for k in range(n):
            x=.5+(k-(n-1)/2)*.32;g.ellipse((X(x-r),Y(y)-X(r),X(x+r),Y(y)+X(r)),fill=14,outline=4,width=S if w>12 else 2);
            if w>16:g.ellipse((X(x-.05),Y(y)-X(.05),X(x+.05),Y(y)+X(.05)),fill=10)
    for x in(.02,.93):g.rectangle((X(x),Y(.12),X(x+.05),Y(.7)),fill=4)
    g.rectangle((X(0),Y(.68),X(1),Y(.76)),fill=4);g.rectangle((X(.02),Y(.76),X(.16),Y(.82)),fill=15);g.rectangle((X(.84),Y(.76),X(.98),Y(.82)),fill=15)
    g.rectangle((X(.08),Y(.8),X(.34),Y(1)),fill=4);g.rectangle((X(.66),Y(.8),X(.92),Y(1)),fill=4);return i,S
def vindo(w,h):  # caminhao de frente
    S=4;i=Image.new('P',(w*S,h*S),0);g=ImageDraw.Draw(i);X=lambda x:x*w*S;Y=lambda y:y*h*S
    g.rounded_rectangle((X(.08),Y(0),X(.92),Y(.72)),radius=int(X(.12)),fill=15)
    g.rounded_rectangle((X(.16),Y(.10),X(.84),Y(.36)),radius=int(X(.05)),fill=8);g.rectangle((X(.485),Y(.10),X(.515),Y(.36)),fill=15)
    g.rectangle((X(.08),Y(.41),X(.92),Y(.45)),fill=7);g.rectangle((X(.32),Y(.49),X(.68),Y(.66)),fill=8)
    for y in(.52,.57,.62):g.rectangle((X(.34),Y(y),X(.66),Y(y+.02)),fill=7)
    g.ellipse((X(.11),Y(.52),X(.27),Y(.52)+X(.16)),fill=7);g.ellipse((X(.73),Y(.52),X(.89),Y(.52)+X(.16)),fill=7)
    g.rectangle((X(0),Y(.16),X(.06),Y(.32)),fill=8);g.rectangle((X(.94),Y(.16),X(1),Y(.32)),fill=8)
    g.rectangle((X(.02),Y(.72),X(.98),Y(.80)),fill=7);g.rectangle((X(.06),Y(.80),X(.28),Y(1)),fill=4);g.rectangle((X(.72),Y(.80),X(.94),Y(1)),fill=4);return i,S
def down(i,S,w,h):
    a=np.array(i);o=np.zeros((h,w),int)
    for y in range(h):
        for x in range(w):
            c=np.bincount(a[y*S:y*S+S,x*S:x*S+S].ravel(),minlength=16);o[y,x]=c.argmax()
    return o
SIZES=[('t',42,48),('t',30,38),('t',20,26),('t',14,18),('t',9,12),('c',30,24),('c',21,16),('c',14,11),('c',9,7),('c',6,5),('b',38,46),('b',27,33),('b',18,22),('b',13,16),('b',8,10)]
DR=dict(t=truck,c=car,b=bus) if not(E2 or E3) else dict(t=truck if E3 else tora,c=car,b=vindo)
pats=b'';meta=[];cols=b'';np_=0
for kind,w,h in SIZES:
    o=down(*DR[kind](w,h),w,h);cw=-(-w//16);ch=-(-h//16);m=np.zeros((ch*16,cw*16),int);oy=ch*16-h;ox=(cw*16-w)//2;m[oy:,ox:ox+w]=o
    la=np.zeros_like(m);lb=np.zeros_like(m);ca=[];cb=[]
    for y in range(ch*16):
        has=set(m[y])-{0}
        if kind=='c':a,b=4,11            # 4|11 = 15 vermelho
        elif kind=='b':a,b=(7,8) if 15 in has or 8 in has else (4,7)   # 7|8 = 15
        elif 15 in has:a,b=4,11
        else:a,b=4,10                    # 4|10 = 14 amarelo
        ca.append(a);cb.append(b)
        for x in range(cw*16):
            v=m[y,x]
            if v==0:continue
            if v==a:la[y,x]=1
            elif v==b or v==10 and b==11:lb[y,x]=1
            else:la[y,x]=lb[y,x]=1
    meta.append((w,h,cw,ch,np_,len(cols)))
    for cy in range(ch):
        for cx in range(cw):pats+=spr(la[cy*16:cy*16+16,cx*16:cx*16+16])+spr(lb[cy*16:cy*16+16,cx*16:cx*16+16]);np_+=2
    cols+=bytes(ca)+bytes(c|0x40 for c in cb)
print('padroes de veiculos',np_);
mi=Image.new('L',(32,32),0);g=ImageDraw.Draw(mi)
for k in range(5):g.ellipse((13+(k&1)*2,k*2-1,19+(k&1)*2,k*2+3),outline=1)   # fio espiral
g.rounded_rectangle((7,10,25,31),radius=4,fill=1);g.rectangle((25,16,27,24),fill=1)
mic=np.array(mi).astype(int)
hi=Image.new('L',(32,32),0);g=ImageDraw.Draw(hi)
for y in(14,17,20,23):g.line((11,y,21,y),fill=1)
g.rectangle((13,26,19,28),fill=1);g.line((26,17,26,23),fill=1);g.line((9,12,9,28),fill=1)
hi=np.array(hi).astype(int)
MICB=b''.join(spr(m) for m in(mic[:16,:16],mic[:16,16:],mic[16:,:16],mic[16:,16:],hi[8:24,:16],hi[8:24,16:]))
lamp=np.zeros((16,16),int)
for y in range(8):
    for x in range(8):
        if (x-3.5)**2+(y-3.5)**2<13:lamp[y,x]=1
wip=b'';wof=b'';PX,PY,NW=112,97,11
for i in range(NW):
    a=math.radians(150-120*i/(NW-1));m=np.zeros((16,16),int)
    for t in np.arange(-8.5,8.6,.2):
        x=7.5+math.cos(a)*t;y=7.5-math.sin(a)*t
        for q in(0,1):
            xx,yy=int(round(x)),int(round(y))
            if abs(math.cos(a))>.7:yy+=q
            else:xx+=q
            if 0<=xx<16 and 0<=yy<16:m[yy,xx]=1
    wip+=spr(m)
    for k in range(5):
        r=10+15*k;wof+=bytes((int(PX+math.cos(a)*r-8)&255,int(PY-math.sin(a)*r-8)&255))
rain=np.zeros((16,16),int)
for x,y,l in((3,0,5),(10,4,6),(6,10,5),(14,11,4)):
    for q in range(l):rain[min(15,y+q),max(0,x-q//2)]=1
W('wipof.bin',wof)
def frente(w,h,o):
    m=np.zeros((16,16),int);x0=(16-w)//2;y0=16-h
    m[y0:15,x0:x0+w]=1
    if not o:m[y0:y0+h//2,x0]=0;m[y0:y0+h//2,x0+w-1]=0
    g0=y0+max(1,h//7);g1=y0+max(2,h//2 if not o else h*2//5);m[g0:g1,x0+max(1,w//6):x0+w-max(1,w//6)]=0
    m[15,x0:x0+max(1,w//4)]=1;m[15,x0+w-max(1,w//4):x0+w]=1;return m
def far(w,h):
    m=np.zeros((16,16),int);x0=(16-w)//2;q=max(1,w//5);y=16-max(2,h//3);m[y:y+q,x0:x0+q]=1;m[y:y+q,x0+w-q:x0+w]=1;return m
TAM=[(4,4),(7,7),(11,10)];TAO=[(4,6),(7,10),(11,15)]
ESP=b''.join(spr(frente(w,h,0)) for w,h in TAM)+b''.join(spr(frente(w,h,1)) for w,h in TAO)
FAR=b''.join(spr(far(w,h)) for w,h in TAM)
W('espelho.bin',ESP+FAR)
W('fixspr.bin',MICB+spr(lamp)+wip+spr(rain));W('vpat.bin',pats);W('vcol.bin',cols)
open('gen/vmeta.inc','w').write('\n'.join(f' db {w},{h},{cw},{ch},{cw*ch*2}\n dw VPATR+{p*32},VCOL+{c}' for w,h,cw,ch,p,c in meta)+'\n')
pal=lambda P:b''.join(bytes((r<<4|b,g)) for r,g,b in P)
DUSK=[(0,0,0),(1,1,1),(1,2,1),(3,3,1),(2,1,2),(3,3,4),(5,4,4),(7,6,5),(2,2,3),(4,3,4),(6,4,3),(4,2,4),(7,5,3),(3,1,1),(7,5,1),(6,1,1)]
NIGHT=[(0,0,0),(0,0,0),(0,1,1),(0,2,1),(1,1,1),(2,2,2),(3,3,3),(6,6,7),(0,1,2),(1,1,2),(1,2,3),(0,0,2),(1,1,3),(1,1,0),(7,5,1),(6,0,0)]
RAINP=[(0,0,0),(0,1,1),(1,2,1),(2,3,1),(2,2,2),(3,3,3),(4,4,4),(6,6,6),(2,3,3),(3,3,3),(3,4,4),(3,3,4),(4,4,5),(2,1,1),(6,5,1),(5,1,1)]
FOG=[(0,0,0),(4,5,5),(4,5,4),(4,5,3),(3,3,3),(4,4,4),(5,5,5),(7,7,7),(5,5,5),(5,5,5),(5,5,5),(5,5,5),(5,5,5),(4,3,3),(7,5,2),(6,2,2)]
NRAIN=[(0,0,0),(0,0,0),(0,1,1),(0,1,1),(1,1,1),(1,1,2),(2,2,3),(5,5,6),(0,1,1),(1,1,1),(1,1,2),(0,0,1),(1,1,2),(1,1,0),(6,4,1),(5,0,0)]
def tr(P,**k):
    for a,b in k.items():P[int(a[1:])]=b
if E3:
    tr(DUSK,_1=(0,1,1),_6=(7,4,3),_8=(2,1,4),_9=(4,3,5),_10=(6,4,4),_11=(5,2,4))
    tr(NIGHT,_6=(2,2,3),_8=(0,0,2),_9=(0,1,3),_10=(1,2,3),_11=(0,0,1))
    tr(RAINP,_6=(4,4,3),_8=(2,3,4),_9=(2,4,4))
    tr(FOG,_6=(5,5,4),_8=(4,5,5),_9=(4,5,5),_13=(4,3,3))
    tr(NRAIN,_6=(2,2,2),_8=(0,0,1),_9=(0,1,2))
if E2:
    tr(DUSK,_1=(0,1,1),_2=(1,2,1),_3=(3,3,1),_5=(5,2,1),_6=(6,3,1),_8=(2,2,2),_9=(3,3,3),_10=(6,5,4),_13=(3,1,1))
    tr(NIGHT,_5=(1,1,1),_6=(2,1,1),_8=(0,1,1),_9=(0,1,1),_10=(2,2,3))
    tr(RAINP,_1=(0,1,0),_2=(1,2,1),_5=(4,2,1),_6=(4,3,2),_8=(1,2,2),_9=(2,3,3),_13=(2,1,0))
    tr(FOG,_1=(3,4,4),_2=(3,4,3),_5=(5,4,3),_6=(5,4,4),_9=(5,5,5),_13=(4,3,2))
    tr(NRAIN,_5=(1,1,0),_6=(2,1,1),_8=(0,1,1),_9=(1,1,1))
wet=lambda P,c,f:[P[0]]+[tuple(int(round(a*(1-f)+b*f)) for a,b in zip(q,c)) for q in P[1:]]
W('pal.bin',b''.join(pal(q) for q in(WP,DUSK,NIGHT,RAINP,FOG,NRAIN,wet(RAINP,(4,4,4),.55),wet(NRAIN,(2,2,2),.6),DP)))
open('gen/cab.inc','w').write(f'WHN equ {DN}\nWHS equ {SL[2]}\nST0N equ {cnt[0]}\nST1N equ {cnt[1]}\nST2S equ {SL2}\nST2N equ {cnt[2]-SL2}\n')
# previa
rgb=lambda P:(np.array(P)*255/7).astype(np.uint8)
fr=np.fromfile('gen/dec.raw',np.uint8).reshape(-1,80,256)
def comp(n,p,ty=None):
    a=P[p].copy();o=np.zeros((192,256,3),np.uint8)
    a[16:96,16:240]=fr[n][:,16:240];o[:104]=rgb(WP)[a[:104]];o[104:]=rgb(DP)[a[104:]];return o
if len(sys.argv)>1:
    Image.fromarray(np.concatenate([comp(10,2),comp(125,4)],1)).resize((1024,384),0).save('out/cab.png')
    s=np.zeros((60,420),int);x=2
    for kind,w,h in SIZES:
        s[2:2+h,x:x+w]=down(*DR[kind](w,h),w,h);x+=w+4
    q=rgb([(5,2,5)]+WP[1:])[s];Image.fromarray(q).resize((1680,240),0).save('out/veh.png')
