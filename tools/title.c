// caminhao bicudo generico em 3D para a abertura; saida RGBA 1024x848 (4x 256x212)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#define W 1024
#define H 848
typedef struct{float x,y,z;}V;static float zb[H][W];static float im[H][W][4];
static V v(float x,float y,float z){return (V){x,y,z};}static V sub(V a,V b){return v(a.x-b.x,a.y-b.y,a.z-b.z);}static V cr(V a,V b){return v(a.y*b.z-a.z*b.y,a.z*b.x-a.x*b.z,a.x*b.y-a.y*b.x);}static float dt(V a,V b){return a.x*b.x+a.y*b.y+a.z*b.z;}static V nm(V a){float l=sqrtf(dt(a,a))+1e-9;return v(a.x/l,a.y/l,a.z/l);}
static V E,R,U,D;static float F=1500,CX=505,CY=392;
static void cam(V e,V t){E=e;D=nm(sub(t,e));R=nm(cr(D,v(0,1,0)));U=cr(R,D);}
static V sunD;static float spec=0,emis=0;
static void tri(V a,V b,V c,V n,V col){V p[3]={a,b,c},s[3];for(int i=0;i<3;i++){V d=sub(p[i],E);float z=dt(d,D);if(z<.2f)return;s[i]=v(CX+F*dt(d,R)/z,CY-F*dt(d,U)/z,1/z);}
  V m=v((a.x+b.x+c.x)/3,(a.y+b.y+c.y)/3,(a.z+b.z+c.z)/3);V vw=nm(sub(E,m));if(dt(n,vw)<0)n=v(-n.x,-n.y,-n.z);
  float df=fmaxf(0,dt(n,sunD)),sk=.5f+.5f*n.y;V h=nm(v(sunD.x+vw.x,sunD.y+vw.y,sunD.z+vw.z));float sp=spec*powf(fmaxf(0,dt(n,h)),24);
  V k=v(col.x*(.30f+.95f*df+.18f*sk)+sp,col.y*(.27f+.80f*df+.20f*sk)+sp*.85f,col.z*(.34f+.58f*df+.30f*sk)+sp*.6f);if(emis>0)k=col;
  float x0=fminf(s[0].x,fminf(s[1].x,s[2].x)),x1=fmaxf(s[0].x,fmaxf(s[1].x,s[2].x)),y0=fminf(s[0].y,fminf(s[1].y,s[2].y)),y1=fmaxf(s[0].y,fmaxf(s[1].y,s[2].y));int a0=x0<0?0:x0,a1=x1>W-1?W-1:x1,b0=y0<0?0:y0,b1=y1>H-1?H-1:y1;
  float ar=(s[1].x-s[0].x)*(s[2].y-s[0].y)-(s[1].y-s[0].y)*(s[2].x-s[0].x);if(fabsf(ar)<1e-7)return;
  for(int y=b0;y<=b1;y++)for(int x=a0;x<=a1;x++){float px=x+.5f,py=y+.5f,w1=((px-s[0].x)*(s[2].y-s[0].y)-(py-s[0].y)*(s[2].x-s[0].x))/ar,w2=((s[1].x-s[0].x)*(py-s[0].y)-(s[1].y-s[0].y)*(px-s[0].x))/ar,w0=1-w1-w2;if(w0<-1e-4||w1<-1e-4||w2<-1e-4)continue;float z=s[0].z*w0+s[1].z*w1+s[2].z*w2;if(z<=zb[y][x])continue;zb[y][x]=z;im[y][x][0]=k.x;im[y][x][1]=k.y;im[y][x][2]=k.z;im[y][x][3]=1;}}
static void quad(V a,V b,V c,V d,V k){V n=nm(cr(sub(c,a),sub(d,b)));tri(a,b,c,n,k);tri(a,c,d,n,k);}
static void box(float x0,float x1,float y0,float y1,float z0,float z1,V k){V p[8];for(int i=0;i<8;i++)p[i]=v(i&1?x1:x0,i&2?y1:y0,i&4?z1:z0);quad(p[0],p[1],p[3],p[2],k);quad(p[4],p[5],p[7],p[6],k);quad(p[0],p[2],p[6],p[4],k);quad(p[1],p[3],p[7],p[5],k);quad(p[2],p[3],p[7],p[6],k);quad(p[0],p[1],p[5],p[4],k);}
#define N 28
typedef struct{float z,w,y0,y1,p;}S; // secao superelipse: meia largura, base, topo, expoente
static V sec(S s,int i){float a=i*3.14159f/N,c=cosf(a),n=sinf(a),e=2/s.p;return v(s.w*(c<0?-1:1)*powf(fabsf(c),e),s.y0+(s.y1-s.y0)*powf(n,e),s.z);}
static void loft(S*s,int n,V k,int cap){for(int j=0;j<n-1;j++)for(int i=0;i<N;i++)quad(sec(s[j],i),sec(s[j],i+1),sec(s[j+1],i+1),sec(s[j+1],i),k);
  if(cap)for(int i=0;i<N;i++){V c=v(0,s[0].y0,s[0].z);tri(c,sec(s[0],i),sec(s[0],i+1),v(0,0,-1),k);}}
static void disc(V c,float r,V nrm,V k,int seg){V a=nm(cr(nrm,v(0,1,.01f))),b=cr(a,nrm);for(int i=0;i<seg;i++){float t=i*6.28318f/seg,u=(i+1)*6.28318f/seg;tri(c,v(c.x+r*(a.x*cosf(t)+b.x*sinf(t)),c.y+r*(a.y*cosf(t)+b.y*sinf(t)),c.z+r*(a.z*cosf(t)+b.z*sinf(t))),v(c.x+r*(a.x*cosf(u)+b.x*sinf(u)),c.y+r*(a.y*cosf(u)+b.y*sinf(u)),c.z+r*(a.z*cosf(u)+b.z*sinf(u))),nrm,k);}}
static void wheel(float x,float z,float r,float w){float s=x<0?-1:1;V tire=v(.075f,.075f,.08f);for(int i=0;i<36;i++){float t=i*6.28318f/36,u=(i+1)*6.28318f/36;quad(v(x,r+r*sinf(t),z+r*cosf(t)),v(x,r+r*sinf(u),z+r*cosf(u)),v(x-s*w,r+r*sinf(u),z+r*cosf(u)),v(x-s*w,r+r*sinf(t),z+r*cosf(t)),tire);}
  disc(v(x,r,z),r,v(s,0,0),tire,36);disc(v(x+s*.01f,r,z),r*.62f,v(s,0,0),v(.78f,.70f,.55f),30);disc(v(x+s*.02f,r,z),r*.50f,v(s,0,0),v(.62f,.10f,.06f),30);disc(v(x+s*.05f,r,z),r*.2f,v(s,0,0),v(.85f,.82f,.75f),20);for(int i=0;i<8;i++){float t=i*.7854f;disc(v(x+s*.03f,r+r*.36f*sinf(t),z+r*.36f*cosf(t)),r*.05f,v(s,0,0),v(.1f,.05f,.05f),8);}}
static void fender(float x0,float x1,float z,float yc,float r,V k,float a0,float a1){for(int i=0;i<20;i++){float t=a0+(a1-a0)*i/20,u=a0+(a1-a0)*(i+1)/20;V a=v(x0,yc+r*sinf(t),z-r*cosf(t)),b=v(x0,yc+r*sinf(u),z-r*cosf(u)),c=v(x1,b.y-.05f,b.z),d=v(x1,a.y-.05f,a.z);quad(a,b,c,d,k);V a2=v(x1,yc+(r-.16f)*sinf(t),z-(r-.16f)*cosf(t)),b2=v(x1,yc+(r-.16f)*sinf(u),z-(r-.16f)*cosf(u));quad(d,c,b2,a2,k);}}
int main(){sunD=nm(v(-.75f,.55f,-.55f));cam(v(-4.3f,1.55f,-6.2f),v(.62f,1.62f,2.1f));V red=v(.86f,.11f,.05f),dk=v(.10f,.10f,.11f),chr=v(.85f,.84f,.80f),yel=v(.98f,.66f,.06f),glass=v(.16f,.24f,.32f);
  spec=.55f;
  // nariz e capo arredondados
  S hood[]={{0,.70f,.72f,1.36f,3.2f},{.06f,.80f,.66f,1.47f,3.2f},{.22f,.87f,.62f,1.56f,3.0f},{.6f,.93f,.60f,1.66f,3.0f},{1.05f,.99f,.60f,1.74f,3.2f},{1.35f,1.03f,.60f,1.78f,3.6f}};loft(hood,6,red,1);
  // cabine
  S cab[]={{1.28f,1.05f,.60f,1.80f,4.5f},{1.40f,1.08f,.60f,1.98f,5},{1.62f,1.09f,.60f,2.36f,5.5f},{1.80f,1.09f,.60f,2.52f,5.5f},{2.1f,1.09f,.60f,2.60f,5.5f},{2.75f,1.08f,.60f,2.58f,5.5f},{2.86f,1.05f,.60f,2.50f,5.5f}};loft(cab,7,red,0);
  // quebra-sol e luzes do teto
  spec=.2f;quad(v(-1.0f,2.52f,1.52f),v(1.0f,2.52f,1.52f),v(1.0f,2.62f,1.86f),v(-1.0f,2.62f,1.86f),v(.62f,.07f,.03f));emis=1;for(int i=-1;i<2;i++)box(i*.34f-.06f,i*.34f+.06f,2.63f,2.70f,1.8f,1.9f,v(1,.72f,.2f));emis=0;
  // para-brisa em duas folhas
  spec=1.2f;for(int s=-1;s<2;s+=2){quad(v(s*.05f,1.90f,1.29f),v(s*.94f,1.90f,1.345f),v(s*.90f,2.41f,1.60f),v(s*.05f,2.43f,1.565f),glass);quad(v(s*.05f,2.20f,1.44f),v(s*.5f,2.20f,1.46f),v(s*.42f,2.43f,1.555f),v(s*.05f,2.43f,1.55f),v(.55f,.62f,.68f));}
  // porta: janela, vinco, macaneta
  for(int s=-1;s<2;s+=2){float x=s*1.115f;quad(v(x,1.74f,1.78f),v(x,1.74f,2.56f),v(x*.985f,2.34f,2.52f),v(x*.985f,2.34f,1.95f),glass);spec=.3f;box(x-.01f,x+.01f,.66f,2.40f,2.64f,2.665f,v(.35f,.03f,.02f));box(x-.01f,x+.01f,.70f,1.72f,1.66f,1.685f,v(.35f,.03f,.02f));box(x-.02f,x+.02f,1.42f,1.47f,2.42f,2.58f,chr);box(x-.012f,x+.012f,1.28f,1.33f,1.4f,2.84f,v(.98f,.78f,.25f));spec=1.2f;}
  spec=.8f;
  // grade: moldura e barras
  for(int i=0;i<24;i++){}S gr[]={{-.012f,.56f,.80f,1.20f,3.5f},{.01f,.56f,.80f,1.20f,3.5f}};loft(gr,2,chr,1);S g2[]={{-.02f,.52f,.835f,1.165f,3.5f},{.0f,.52f,.835f,1.165f,3.5f}};loft(g2,2,dk,1);for(int i=0;i<5;i++)box(-.50f,.50f,.865f+i*.058f,.885f+i*.058f,-.035f,-.02f,chr);box(-.012f,.012f,.84f,1.16f,-.04f,-.02f,chr);
  for(int i=0;i<3;i++)for(int s=-1;s<2;s+=2)box(s*.30f-.16f,s*.30f+.16f,1.245f+i*.035f,1.258f+i*.035f,-.0f+i*.012f,.05f,v(.30f,.03f,.02f));
  // farois
  for(int s=-1;s<2;s+=2){V c=v(s*.70f,1.02f,-.02f);disc(c,.165f,v(0,0,-1),chr,28);emis=1;disc(v(c.x,c.y,-.05f),.135f,v(0,0,-1),v(1.25f,1.2f,.85f),28);emis=0;box(s*.70f-.05f,s*.70f+.05f,.74f,.80f,-.03f,.0f,v(1.0f,.5f,.05f));}
  // para-choque
  box(-1.12f,1.12f,.42f,.64f,-.24f,-.10f,v(.92f,.90f,.86f));box(-1.12f,1.12f,.50f,.56f,-.25f,-.235f,v(.75f,.08f,.05f));box(-.27f,.27f,.44f,.60f,-.27f,-.25f,v(.98f,.72f,.1f));box(-.23f,.23f,.485f,.555f,-.28f,-.265f,v(.12f,.1f,.08f));
  for(int s=-1;s<2;s+=2){fender(s*.72f,s*1.20f,.98f,.60f,.66f,v(.80f,.09f,.045f),.02f,2.9f);wheel(s*1.16f,.98f,.50f,.30f);
    // retrovisor
    box(s*1.16f,s*1.40f,2.02f,2.04f,1.52f,1.54f,chr);box(s*1.34f,s*1.50f,1.72f,2.06f,1.50f,1.55f,dk);box(s*1.16f,s*1.40f,1.76f,1.78f,1.52f,1.54f,chr);
    // estribo, tanque
    box(s*.85f,s*1.14f,.42f,.50f,1.55f,2.8f,dk);wheel(s*1.22f,5.9f,.52f,.55f);box(s*.8f,s*1.1f,.42f,.86f,3.3f,4.4f,v(.55f,.55f,.56f));fender(s*.6f,s*1.24f,5.9f,.58f,.70f,dk,.3f,2.84f);}
  box(-.5f,.5f,.6f,.9f,2.5f,7.6f,dk);
  // carroceria de madeira e lona
  spec=.15f;V wd=v(.80f,.12f,.06f);for(int s=-1;s<2;s+=2){for(int i=0;i<3;i++)box(s*1.22f-.02f,s*1.22f+.02f,1.06f+i*.17f,1.20f+i*.17f,3.0f,7.7f,i==1?v(.95f,.86f,.62f):wd);for(int i=0;i<8;i++)box(s*1.25f-.02f,s*1.25f+.02f,1.0f,1.58f,3.02f+i*.665f,3.10f+i*.665f,v(.30f,.16f,.08f));}
  for(int i=0;i<3;i++)box(-1.22f,1.22f,1.06f+i*.17f,1.20f+i*.17f,2.98f,3.02f,wd);box(-1.22f,1.22f,.96f,1.06f,3.0f,7.7f,v(.25f,.15f,.09f));
  // lona: ondulada entre os arcos
  int L=60;for(int i=0;i<L;i++){float z0=2.98f+4.72f*i/L,z1=2.98f+4.72f*(i+1)/L;float b0=.05f*fabsf(sinf(z0*3.3f)),b1=.05f*fabsf(sinf(z1*3.3f));S a={z0,1.24f-b0*.3f,1.50f,3.06f-b0,7},c={z1,1.24f-b1*.3f,1.50f,3.06f-b1,7};S q[2]={a,c};loft(q,2,yel,i==0);}
  for(int i=0;i<8;i++){float z=3.02f+i*.665f;for(int s=-1;s<2;s+=2)quad(v(s*1.262f,2.35f,z+.02f),v(s*1.262f,2.35f,z+.05f),v(s*1.262f,1.12f,z+.35f),v(s*1.262f,1.12f,z+.32f),v(.42f,.26f,.08f));}
  FILE*o=fopen("gen/truck.f32","wb");fwrite(im,4,W*H*4,o);fclose(o);}
