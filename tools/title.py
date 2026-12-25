import numpy as np,math
from PIL import Image,ImageDraw,ImageFilter,ImageFont
import glob
W,H=1024,848
rng=np.random.default_rng(7)
y=np.linspace(0,1,H)[:,None];x=np.linspace(0,1,W)[None,:]
def ramp(t,st):
    t=np.clip(t,0,1);o=np.zeros(t.shape+(3,))
    for k in range(3):o[...,k]=np.interp(t,[s[0] for s in st],[s[1][k] for s in st])
    return o
sky=ramp(np.broadcast_to(y/.60,(H,W)),[(0,(.10,.08,.36)),(.30,(.34,.12,.50)),(.55,(.80,.24,.36)),(.78,(1,.50,.20)),(1,(1,.80,.38))])
im=sky.copy()
# sol
sx,sy=170,392;yy,xx=np.mgrid[0:H,0:W];r=np.hypot(xx-sx,yy-sy);im+=np.exp(-(r/190)**2)[...,None]*np.array([.35,.22,.05]);im[r<62]=(1,.93,.60)
for k in range(5):
    a=sy+8+k*13;m=(r<62)&(yy>a)&(yy<a+3+k);im[m]=sky[m]*1.05
def poly(c,pts):
    m=Image.new('L',(W,H),0);ImageDraw.Draw(m).polygon(pts,fill=255);a=np.array(m)[...,None]/255.;im[:]=im*(1-a)+np.array(c)*a
def ridge(base,amp,seed,c):
    p=[(0,H)];
    for i in range(0,W+8,8):
        h=sum(math.sin(i*.004*(k+1)*1.7+seed*(k+2.1))*amp/(k+1) for k in range(5));p.append((i,base-h))
    poly(c,p+[(W,H)])
ridge(412,34,1.3,(.62,.26,.42));ridge(446,30,2.9,(.38,.15,.36));ridge(486,24,5.1,(.17,.10,.26))
# chao e pista
poly((.20,.17,.24),[(0,520),(W,508),(W,H),(0,H)])
poly((.23,.21,.28),[(300,512),(W,500),(W,H),(0,H),(0,640)])
g=(yy-510)/(H-510);m=yy>510;im[m]*=(1.12-.45*np.clip(g,0,1))[m][:,None]
# faixas da pista
for a,b in((0,.12),(.24,.40),(.56,.80)):
    P=lambda t,w:(330-420*t*1.0+w,520+330*t**1.0)
    p0,p1=(355-330*a,520+330*a),(355-330*b,520+330*b);w0,w1=3+16*a,3+16*b
    poly((.95,.86,.62),[(p0[0]-w0,p0[1]),(p0[0]+w0,p0[1]),(p1[0]+w1,p1[1]),(p1[0]-w1,p1[1])])
poly((.95,.62,.18),[(0,628),(300,513),(303,513),(0,640)])
# viaduto cruzando atras
def dk(c,k):return tuple(v*k for v in c)
con=(.56,.44,.48)
poly(dk(con,.42),[(430,300),(W,250),(W,560),(560,560),(520,520),(430,500)])       # sombra debaixo
poly((.10,.07,.14),[(520,322),(W,296),(W,540),(600,540)])
poly(dk(con,.95),[(392,232),(W,168),(W,262),(392,306)])
poly(dk(con,1.25),[(392,222),(W,156),(W,170),(392,234)])
poly(dk(con,.60),[(392,296),(W,248),(W,264),(392,308)])
for i in range(12):
    X=400+i*56;t=(X-392)/(W-392);Y=222-66*t;poly(dk(con,1.05),[(X,Y-20),(X+6,Y-20.5),(X+6,Y+2),(X,Y+3)])
poly(dk(con,1.15),[(392,202),(W,136),(W,142),(392,207)])
poly(dk(con,.80),[(398,300),(452,296),(452,540),(398,540)]);poly(dk(con,.52),[(452,296),(480,296),(480,532),(452,540)])
# mato
for i in range(420):
    X=rng.uniform(-10,392);Y=516+rng.uniform(-22,8)-(18 if X<120 else 0);s=rng.uniform(8,26);c=dk((.10,.13,.12),rng.uniform(.6,1.4))
    poly(c,[(X-s,Y),(X-s*.4,Y-s*1.1),(X+s*.3,Y-s*.8),(X+s,Y)])
# coqueiro
for px,h in((60,190),(112,140)):
    poly((.06,.05,.10),[(px-4,520),(px+4,520),(px+9,520-h),(px+4,520-h)])
    for a in range(9):
        t=math.radians(a*40+10);L=62;ex,ey=px+6+math.cos(t)*L,520-h-math.sin(t)*L*.55+18;mx,my=px+6+math.cos(t)*L*.55,520-h-math.sin(t)*L*.6-8
        poly((.06,.06,.10),[(px+6,520-h),(mx,my-5),(ex,ey),(mx,my+7)])
# sombra do caminhao e brilho dos farois na pista
sh=Image.new('L',(W,H),0);d=ImageDraw.Draw(sh);d.polygon([(230,650),(400,690),(720,720),(1000,610),(960,560),(500,560)],fill=235);sh=np.array(sh.filter(ImageFilter.GaussianBlur(14)))[...,None]/255.;im=im*(1-sh*.78)
t=np.fromfile('gen/truck.f32',np.float32).reshape(H,W,4);al=t[...,3:];tr=np.clip(t[...,:3],0,1.3);tr=tr/(1+.12*tr);im=im*(1-al)+np.clip(tr,0,1)*al
for hx,hy in((283,503),(516,513)):
    r=np.hypot(xx-hx,yy-hy);im+=(np.exp(-(r/62)**2)*.55+np.exp(-(r/160)**2)*.16)[...,None]*np.array([1,.88,.5])
    fy=np.abs(yy-hy);im+=(np.exp(-(fy/3.5)**2)*np.exp(-np.abs(xx-hx)/90)*.6)[...,None]*np.array([1,.9,.6])
lf=np.exp(-(((xx-250)/330.)**2+((yy-770)/70.)**2))*(yy>650);im+=lf[...,None]*np.array([.42,.36,.16])
im=np.clip(im,0,1)
A=Image.fromarray((im*255).astype(np.uint8))
# ---- logotipo
fonts=[f for f in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True) if 'Bold' in f and ('Condensed' in f or 'Narrow' in f) and ('Oblique' in f or 'Italic' in f)] or [f for f in glob.glob('/usr/share/fonts/**/*Bold*.ttf',recursive=True)]
print(fonts[:4]);FN=fonts[0]
def txt(s,size,cx,cy,top,bot,ol,ow,shx=8,skew=0.0):
    f=ImageFont.truetype(FN,size);b=f.getbbox(s,stroke_width=ow);w,h=b[2]-b[0],b[3]-b[1];m=Image.new('L',(w+80,h+20),0);ImageDraw.Draw(m).text((40-b[0],10-b[1]),s,font=f,fill=255);o=Image.new('L',m.size,0);ImageDraw.Draw(o).text((40-b[0],10-b[1]),s,font=f,fill=255,stroke_width=ow,stroke_fill=255)
    if skew:
        T=(1,skew,-skew*m.size[1]/2,0,1,0);m=m.transform(m.size,Image.AFFINE,T,Image.BICUBIC);o=o.transform(o.size,Image.AFFINE,T,Image.BICUBIC)
    X,Y=int(cx-m.size[0]/2),int(cy-m.size[1]/2);A.paste((20,8,30),(X+shx,Y+shx),o);A.paste(ol,(X,Y),o)
    h2=m.size[1];gr=np.zeros((h2,m.size[0],3),np.uint8)
    for r in range(h2):
        q=r/h2;c=np.array(top)*(1-q)+np.array(bot)*q
        if .46<q<.52:c=np.array((255,255,240))
        gr[r]=np.clip(c,0,255)
    A.paste(Image.fromarray(gr),(X,Y),m)
txt('TAPETÃO',172,430,98,(255,240,120),(255,110,0),(150,16,10),11,10,.18)
txt('1987',118,880,92,(255,120,90),(200,10,20),(255,240,200),7,8,.18)
S=A.resize((256,212),Image.LANCZOS)
g=ImageDraw.Draw(S)
import json
F=json.load(open('gen/font.json'))
def small(s,x0,y0,c,img=S,ac=True):
    X=x0
    for ch in s:
        base={'Ç':'C','Ã':'A'}.get(ch,ch);G=F[ord(base)-32]
        for r in range(7):
            for q in range(5):
                if G[r]>>(4-q)&1:
                    img.putpixel((X+q+1,y0+r+1),(0,0,0));
        X+=6
    X=x0
    for ch in s:
        base={'Ç':'C','Ã':'A'}.get(ch,ch);G=F[ord(base)-32]
        for r in range(7):
            for q in range(5):
                if G[r]>>(4-q)&1:img.putpixel((X+q,y0+r),c)
        if ch=='Ç':
            for p in((2,7),(3,8)):img.putpixel((X+p[0],y0+p[1]),c)
        X+=6
small('GARRETTIMUS',6,199,(255,220,120));small('MSX2',226,199,(255,220,120))
base=np.array(S).astype(float)
S2=S.copy();TX=(256-13*6)//2;small('APERTE ESPAÇO',TX,185,(255,255,255),S2);withtx=np.array(S2).astype(float)
LV=[np.array([0,36,73,109,146,182,219,255.]),np.array([0,36,73,109,146,182,219,255.]),np.array([0,73,146,255.])]
def conv(a):
    a=a.copy();o=np.zeros(a.shape[:2],np.uint8);rgb=np.zeros_like(a)
    for yy in range(a.shape[0]):
        rngx=range(a.shape[1]) if yy%2==0 else range(a.shape[1]-1,-1,-1);s=1 if yy%2==0 else -1
        for xx in rngx:
            v=np.clip(a[yy,xx],0,255);i=[int(np.abs(LV[k]-v[k]).argmin()) for k in range(3)];q=np.array([LV[k][i[k]] for k in range(3)]);rgb[yy,xx]=q;o[yy,xx]=i[1]<<5|i[0]<<2|i[2];e=(v-q)*.86
            if 0<=xx+s<a.shape[1]:a[yy,xx+s]+=e*7/16
            if yy+1<a.shape[0]:
                a[yy+1,xx]+=e*5/16
                if 0<=xx-s<a.shape[1]:a[yy+1,xx-s]+=e*3/16
                if 0<=xx+s<a.shape[1]:a[yy+1,xx+s]+=e/16
    return o,rgb
o,rgb=conv(base);o2,_=conv(withtx)
bx=(TX-2,184,TX+13*6+2,196);a,b=o[184:196,TX-2:TX+80].copy(),o[184:196,TX-2:TX+80].copy()
m=np.any(np.array(S2)!=np.array(S),2)[184:196,TX-2:TX+80];b[m]=o2[184:196,TX-2:TX+80][m]
white=np.all(np.array(S2)==255,2)[184:196,TX-2:TX+80]&m;b[white]=0xFF
open('gen/abertura.bin','wb').write(o.tobytes());open('gen/abtxt.bin','wb').write(b.tobytes()+a.tobytes());open('gen/abtxt.inc','w').write(f'ABX equ {TX-2}\nABY equ 184\nABW equ 82\nABH equ 12\n')
fx=o[185:194,48:208].tobytes()
for t in('COLOQUE O DISCO DA ESTRADA','CARREGANDO A ESTRADA...'):
    S3=S.copy();small(t,48+(160-len(t)*6)//2,185,(255,255,255),S3);m3=np.any(np.array(S3)!=np.array(S),2)[185:194,48:208];q=o[185:194,48:208].copy();q[m3]=0;q[np.all(np.array(S3)==255,2)[185:194,48:208]&m3]=0xFF;fx+=q.tobytes()
open('gen/faixas.bin','wb').write(fx)
v=rgb.copy();v[184:196,TX-2:TX+80][white]=255
Image.fromarray(v.astype(np.uint8)).resize((1024,848),0).save('out/abertura.png');print(b.shape,len(o.tobytes()))
