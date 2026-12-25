import re,sys
BINI=2;BWH=4;BVP=5;BST=6
EST=int(sys.argv[1]) if len(sys.argv)>1 else 1
BK=8192;R=lambda f:open('gen/'+f,'rb').read()
st=R('stream.bin');po=R('pool.bin');tb=R('tab.raw')
pad=lambda b:b+b'\xff'*(-len(b)%BK)
ini=[('D_COLS','cols.bin'),('D_VCOL','vcol.bin'),('D_NAMES','names.bin'),('D_FONT','font.bin'),('D_FIX','fixspr.bin'),('D_ESP','espelho.bin'),('D_ST0P','st0p.bin'),('D_ST0C','st0c.bin'),('D_ST1P','st1p.bin'),('D_ST1C','st1c.bin'),('D_ST2P','st2p.bin'),('D_ST2C','st2c.bin')]
b=b'';eq=''
for n,f in ini:eq+=f'{n} equ 8000h+{len(b)}\n';b+=R(f)
assert len(b)<=2*BK,len(b);b2=b+b'\xff'*(2*BK-len(b))
w=R('wheel.bin')+R('needle.bin');vp=R('vpat.bin')
eq+='D_WHEEL equ 8000h\nD_NEED equ 8000h+%d\nVPAT equ 8000h\n'%len(R('wheel.bin'))
data=b2+pad(w)+pad(vp)
NS=21;assert len(pad(st))<=NS*BK and len(pad(po))<=9*BK,(len(st),len(po));BTAB=BST+NS;BPOOL=BTAB+1
assert len(tb)<=BK
PB=len(pad(po))//BK;assert PB<=9
sb=R('streamb.bin');ib=[int(l.split()[0]) for l in open('gen/idxb.txt')]
def empacota(segs):   # segs: (codigo, endereco, tamanho) ; blocos inteiros, com FF no fim de cada pedaco
    out=[bytearray() for _ in segs];ini=[];k=0;p=0
    while p<len(sb):
        L=2+(sb[p]<<8|sb[p+1])
        while len(out[k])+L+1>segs[k][2]:out[k].append(255);k+=1;assert k<len(segs),('vista B nao coube',p,len(sb))
        if p in ib:ini.append((k,segs[k][1]+len(out[k])))
        out[k]+=sb[p:p+L];p+=L
    print('vista B',len(sb),'bytes em',k+1,'de',len(segs),'pedacos; sobra',segs[k][2]-len(out[k]),segs[k+1:])
    return out,''.join(f' db {c}\n dw {a}\n' for c,a,t in segs[:k+1]),''.join(f' db {a}\n dw {b}\n' for a,b in ini)
MG=[(23+q,0x8000,BK) for q in range(PB,9)]
VR=[(0x82,0x1C00,9216),(0x83,0,10752),(0x86,0x1C00,9216),(0x87,0,10752),(0x85,0x2A00,5632),(0x83,0x3880,1920),(0x87,0x3880,1920)]
bo,bs,bi=empacota(MG+VR);open('gen/segd.inc','w').write(bs);open('gen/inid.inc','w').write(bi)
vram=bytearray(b'\xff'*0x20000)
for (c,a,t),o in zip(MG+VR,bo):
    if c>=0x80:e=(c&7)*0x4000+a;vram[e:e+len(o)]=o
lin=[(1,l) for l in range(56,212)]+[(1,l) for l in range(241,256)]+[(0,l) for l in range(212,256)]
vb=b''.join(bytes(x for q in range(128) for x in(vram[pg*0x8000+l*128+q],vram[0x10000+pg*0x8000+l*128+q])) for pg,l in lin);open('gen/VISTAB.DAT','wb').write(vb.ljust(14*4096,b'\xff'))
ro,rs,ri=empacota([(BST+31+q,0x8000,BK) for q in range(9)]);open('gen/segr.inc','w').write(rs);open('gen/inir.inc','w').write(ri)
bmg=b''.join(bytes(bo[q]).ljust(BK,b'\xff') for q in range(len(MG)))
road=(st.ljust(NS*BK,b'\xff')+pad(tb)+pad(po)+bmg).ljust(31*BK,b'\xff')
open('gen/road.bin','wb').write(road)
open('src/banks.inc','w').write(f'BINI equ {BINI}\nBWH equ {BWH}\nBVP equ {BVP}\nBTAB equ {BTAB}\nBPOOL equ {BPOOL}\n')
open('gen/dataaddr.inc','w').write(eq)
idx=[tuple(map(int,l.split())) for l in open('gen/idx.txt')]
open('gen/modt.inc','w').write(''.join(f' db BST+{o//BK}\n dw {0x8000+o%BK}\n db {n},{i}\n' for i,(o,n,t) in enumerate(idx)))
open('gen/tabt.inc','w').write(''.join(f' dw {0x8000+17*t}\n' for o,n,t in idx))
rt=re.search(r'\nROUTE(.*)',open(f'src/estr{EST}.asm').read(),re.S).group(1);bt=[int(x) for l in rt.splitlines() for x in l.split(';')[0].replace('db','').replace(' ','').split(',') if x];mods=[];q=0
while bt[q]!=255:
    if bt[q]>=128:mods+=[1]*(bt[q]-128);q+=1
    else:mods.append(bt[q]);q+=3
tot=sum(idx[m][1] for m in mods);open('gen/route.inc','w').write(f'RTOT equ {tot}\n');print('fluxo',len(st),'desenhos',len(po),'rota',tot)
ab=R('abpack.bin');BAB=BST+31+9
open('src/banks.inc','a').write(f'BAB equ {BAB}\n')
open('gen/data.bin','wb').write(data+road+b''.join(bytes(o).ljust(BK,b'\xff') for o in ro)+ab)

# ---- versao em disquete: MegaRAM com volante no banco 0 e estrada nos bancos 1 a 31
assert len(road)//BK<=31
open('src/banksd.inc','w').write(f'BWH equ 0\nBST equ 1\nBTAB equ {1+NS}\nBPOOL equ {2+NS}\n')
open('src/banks.inc','a').write(f'BST equ {BST}\n')
p2=b+vp;assert len(p2)<=12288
open('gen/disco.inc','w').write(f'D_VPAT equ 8000h+{len(b)}\n')
open('gen/pag2.bin','wb').write((p2.ljust(14336,b'\0')+R('abtxt.bin')).ljust(16384,b'\0'));open('gen/roda.bin','wb').write(pad(w))
