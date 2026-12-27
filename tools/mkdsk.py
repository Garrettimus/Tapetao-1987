# grava arquivos num disquete MSX de 720 KB, mantendo o setor de boot da imagem base
import sys,struct,re,os
def grava(base,files,out):
    d=bytearray(open(base,'rb').read());assert len(d)==737280
    bps,spc,res,nf,root,_,_,spf=struct.unpack_from('<HBHBHHBH',d,11);fat=res*bps;rd=fat+nf*spf*bps;data=rd+root*32
    F=bytearray(d[fat:fat+spf*bps]);g=lambda n:(F[n*3//2]|F[n*3//2+1]<<8)>>(4 if n&1 else 0)&0xFFF
    def st(n,v):
        o=n*3//2;w=F[o]|F[o+1]<<8;w=(w&0xF|v<<4) if n&1 else (w&0xF000|v);F[o]=w&255;F[o+1]=w>>8
    livre=[n for n in range(2,2+(len(d)-data)//(bps*spc)) if g(n)==0]
    for nome,c in files:
        nc=-(-len(c)//(bps*spc));cl=livre[:nc];del livre[:nc];assert len(cl)==nc,'disco cheio'
        for i,n in enumerate(cl):
            st(n,cl[i+1] if i+1<nc else 0xFFF);o=data+(n-2)*bps*spc;t=c[i*bps*spc:(i+1)*bps*spc];d[o:o+len(t)]=t
        e=next(i for i in range(root) if d[rd+i*32] in(0,0xE5));n,x=(nome.split('.')+[''])[:2]
        d[rd+e*32:rd+e*32+32]=n.ljust(8).encode()+x.ljust(3).encode()+bytes([0]*11)+struct.pack('<HHHI',12<<11,(2026-1980)<<9|12<<5|25,cl[0],len(c))
    for k in range(nf):d[fat+k*spf*bps:fat+(k+1)*spf*bps]=F
    open(out,'wb').write(d);print(out,sum(len(c) for _,c in files)//1024,'KB, livres',len(livre),'KB')
if __name__=='__main__':
    base=sys.argv[1];R=lambda f:open('gen/'+f,'rb').read()
    prog=bytearray(R('prog.bin'));prog[0x3800]=0   # nenhuma estrada carregada ainda
    grava(base,[('AUTOEXEC.BAS',b'10 SCREEN 0:KEY OFF:BLOAD"TAPETAO.BIN",R\r\n\x1a'),('TAPETAO.BIN',R('TAPETAO.BIN')),('ABERTURA.DAT',R('abertura.bin')),('PROGRAMA.DAT',R('roda.bin')+R('pag2.bin')+bytes(prog))],'out/TAPETAO_DISCO1_JOGO.dsk')
    assert len({open(f'{g}/prog.bin','rb').read()[:0x3800] for g in('gen','e2/gen','e3/gen')})==1,'programas diferentes'
    for n,g,nome in((1,'gen','DISCO2_IMIGRANTES'),(2,'e2/gen','DISCO3_TRANSAMAZONICA'),(3,'e3/gen','DISCO4_RIO_SANTOS')):
        r=lambda f:open(f'{g}/{f}','rb').read();p=r('prog.bin');assert p[0x3800]==n
        f=p[0x3800:].ljust(4096,b'\xff')+r('pag2.bin')[:12288]+r('road.bin')+r('VISTAB.DAT');assert len(f)==320*1024
        grava(base,[('ESTRADA.DAT',f)],f'out/TAPETAO_{nome}.dsk')
