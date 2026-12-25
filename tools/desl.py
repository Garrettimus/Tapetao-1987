# deslocamento lateral por fileira. As linhas so quebram no meio da troca de faixa; em cada faixa a vista e a propria.
XLA=[3,3,3,3,3,3,2,3,4,4];XRA=[2,2,2,2,2,2,3,4,5,5];XLB=[3,4,5,6];XRB=[2,3,4,4]
def bases(XL,XR):
    b=[];n=0
    for l,r in zip(XL,XR):b.append(n+l);n+=28+l+r
    return b,n
A,na=bases(XLA,XRA);B,nb=bases(XLB,XRB)
def chao(m):
    s=1 if m>0 else -1;q=abs(m)
    k=[0]*4 if q<.35 else [1]*4 if q<1.1 else [2,2,3,3] if q<1.9 else [3,3,4,5] if q<3 else [3,4,5,6]
    return [s*v for v in k]
def alto(m,rig):
    s=1 if m>0 else -1;q=abs(m)
    if q<.35:k=[0]*6
    elif q<1.1:k=[1]*6
    elif rig:k=[2 if q<2.2 else 3]*6
    elif q<2.2:k=[1,1,1,1,1,2]
    elif q<5:k=[2,2,1,1,1,2]
    else:k=[3,3,2,2,2,3]
    return [s*v for v in k]
lim=lambda k,l,r:max(-r,min(l,k))
T=[]
for i in range(47):
    m=-(i*64-2240+32)/256;row=[]
    for rig in(0,1):row+=[-lim(k,l,r) for k,l,r in zip(alto(m,rig),XLA,XRA)]
    row+=[-lim(k,l,r) for k,l,r in zip(chao(m),XLA[6:],XRA[6:])]+[-lim(k,l,r) for k,l,r in zip(chao(m-3.66),XLB,XRB)]
    T.append(' db '+','.join(str(v&255) for v in row))
open('gen/desl.inc','w').write('\n'.join(T)+'\n')
open('gen/base.inc','w').write('BASEA dw '+','.join(f'NAMEB+{x}' for x in A)+'\nBASEB dw '+','.join(f'NAMBB+{x}' for x in B)+'\n')
rd=[0]*9+[min(255,round(160/d*8)) for d in range(9,53)];open('gen/rd.inc','w').write(' db '+','.join(map(str,rd))+'\n')
print('celulas',na,nb)
