import numpy as np
for g in('gen','e2/gen'):
    raw=np.fromfile(g+'/framesb.raw',np.uint8).reshape(-1,88,352)[:,48:80,64:288];d=np.fromfile(g+'/decb.raw',np.uint8).reshape(-1,80,256)[:,48:80,16:240]
    N=len(raw);a=raw.reshape(N,4,8,28,8).transpose(0,1,3,2,4).reshape(N,-1,64);b=d.reshape(N,4,8,28,8).transpose(0,1,3,2,4).reshape(N,-1,64)
    l=(a==a[:,:,:1]).all(2);s=l&~(b==b[:,:,:1]).all(2);q=s.sum(1);print(g,'blocos lisos sujos por quadro: media %.1f max %d'%(q.mean(),q.max()),'quadros >12:',np.where(q>12)[0][:20])
