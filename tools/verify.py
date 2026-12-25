import numpy as np
R=lambda f:np.frombuffer(open('gen/'+f,'rb').read(),np.uint8)
cols=R('cols.bin').reshape(-1,8);po=R('pool.bin').reshape(-1,8);bad=0
for vw,(sf,ix,df,XL,XR,r0) in enumerate((('stream.bin','idx.txt','dec.raw',[3,3,3,3,3,3,2,3,4,4],[2,2,2,2,2,2,3,4,5,5],0),('streamb.bin','idxb.txt','decb.raw',[3,4,5,6],[2,3,4,4],6))):
    d=open('gen/'+sf,'rb').read();dec=np.fromfile('gen/'+df,np.uint8).reshape(-1,80,256)
    C=[(r+r0,c) for r in range(len(XL)) for c in range(-XL[r],28+XR[r])];T0=sum(1 for r,c in C if r<6);mx=0
    for l in open('gen/'+ix):
        p,n,t0=map(int,l.split());t0-=len(dec)*vw;sl=np.zeros((512,8,8),np.uint8);cell=np.zeros(400,int)
        for q in range(n):
            if vw:L=d[p]<<8|d[p+1];p+=2;p1=p+L;mx=max(mx,L)
            elif d[p]==255:p=(p//8192+1)*8192
            for th in((1,) if vw else (0,1)):
                c=d[p];p+=1
                for i in range(c):
                    s,pt,k=d[p],d[p+1]|d[p+2]<<8,d[p+3];p+=4;bits=np.unpackbits(po[pt]).reshape(8,8);sl[th*256+s]=np.where(bits,cols[k][:,None]>>4,cols[k][:,None]&15)
            i=0
            while True:
                t=d[p];p+=1
                if t==0:break
                m=(t&63)+(t>63)
                if t<64:i+=m
                elif t<128:cell[i:i+m]=list(d[p:p+m]);p+=m;i+=m
                elif t<192:cell[i:i+m]=[(d[p]+z)&255 for z in range(m)];p+=1;i+=m
                else:cell[i:i+m]=d[p];p+=1;i+=m
            if vw:assert p==p1
            im=dec[t0+q][:,16:240].copy()
            for c,(y,x) in enumerate(C):
                if 0<=x<28:im[y*8:y*8+8,x*8:x*8+8]=sl[cell[c]+(256 if c>=T0 else 0)]
            if (im!=dec[t0+q][:,16:240]).any():bad+=1
    if vw:print('maior bloco B',mx)
print('quadros divergentes',bad)
