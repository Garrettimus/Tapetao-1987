// Renderiza os trechos da serra vistos da cabine: 256x88 indices de paleta
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#ifndef W
#define W 352
#endif
#define H 88
#define F 160.f
#define CX (W/2.f)
#define HY 33.f      // linha do horizonte
#define CAMH 2.5f
#ifndef LAT
#define LAT 0
#endif
#define ST 1.5f
#ifndef OUT
#define OUT "gen/frames.raw"
#endif      // metros por quadro
#define VIEW 130
typedef unsigned char u8; typedef struct{float x,y,z;}V;
static const u8 PAL[16][3]={{0,0,0},{0,2,1},{1,3,1},{3,5,1},{2,2,2},{4,4,4},{6,6,5},{7,7,7},{2,4,3},{3,5,5},{5,6,6},{3,5,7},{6,7,7},{4,2,1},{7,5,1},{6,1,1}};
enum{K,DG,MG,LG,AS,GR,LC,WH,H1,H2,H3,SK,FG,BR,YE,RD};
static float zb[H][W];static u8 fb[H][W];
static float fogd=400,fogs=60;static V fogc={6,7,7};static float dark=0; // dark: 1 = dentro do tunel
static unsigned rs(unsigned a){a=(a^61)^(a>>16);a*=9;a^=a>>4;a*=0x27d4eb2d;a^=a>>15;return a;}
static float rf(unsigned a){return (rs(a)&0xffff)/65536.f;}
// ---- pontilhado ordenado: par de cores + razao em quartos
static u8 mixA[16][16][16],mixB[16][16][16],mixR[16][16][16];
static void mkmix(void){for(int r=0;r<16;r++)for(int g=0;g<16;g++)for(int b=0;b<16;b++){float c[3]={r*7/15.f,g*7/15.f,b*7/15.f};float be=1e9;
  for(int i=0;i<16;i++)for(int j=i;j<16;j++)for(int k=0;k<(i==j?1:3);k++){float t=k==0?(i==j?0:.25f):k==1?.5f:.75f,e=0,s=0;
    for(int q=0;q<3;q++){float w=q==1?1.4f:1,d=PAL[i][q]*(1-t)+PAL[j][q]*t-c[q];e+=w*d*d;d=PAL[i][q]-PAL[j][q];s+=w*d*d;}
    e+=s*(i==j?0:.09f)+(i!=j?.12f:0);if(e<be){be=e;mixA[r][g][b]=i;mixB[r][g][b]=j;mixR[r][g][b]=t*4+.1f;}}}}
static int q15(float v){int i=v*15/7+.5f;return i<0?0:i>15?15:i;}
static int flatd=0;
static u8 dith(V c,int x,int y){if(flatd){float be=1e9;int b=0;for(int i=0;i<16;i++){float r=PAL[i][0]-c.x,g=PAL[i][1]-c.y,l=PAL[i][2]-c.z,e=r*r+1.6f*g*g+l*l;if(e<be){be=e;b=i;}}return b;}int r=q15(c.x),g=q15(c.y),b=q15(c.z);static const u8 m[2][2]={{0,2},{3,1}};return m[y&1][x&1]<mixR[r][g][b]?mixB[r][g][b]:mixA[r][g][b];}
static V col(int i){V v={PAL[i][0],PAL[i][1],PAL[i][2]};return v;}
static V mix(V a,V b,float t){V r={a.x+(b.x-a.x)*t,a.y+(b.y-a.y)*t,a.z+(b.z-a.z)*t};return r;}
static V sc(V a,float t){V r={a.x*t,a.y*t,a.z*t};return r;}
static V cam;static float cs,sn;
static V tocam(V p){float dx=p.x-cam.x,dz=p.z-cam.z;V r={dx*cs-dz*sn,p.y-cam.y,dx*sn+dz*cs};return r;}
static int nofog=0;static float haze=0;static V hzc={6,7,7};
static void tri(V a,V b,V c,V color){ // ja em coordenadas de tela com 1/z em z
  float x0=fminf(a.x,fminf(b.x,c.x)),x1=fmaxf(a.x,fmaxf(b.x,c.x)),y0=fminf(a.y,fminf(b.y,c.y)),y1=fmaxf(a.y,fmaxf(b.y,c.y));
  int ix0=x0<0?0:x0,ix1=x1>W-1?W-1:x1,iy0=y0<0?0:y0,iy1=y1>H-1?H-1:y1;float ar=(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);if(fabsf(ar)<1e-6)return;ar=1/ar;
  for(int y=iy0;y<=iy1;y++)for(int x=ix0;x<=ix1;x++){float px=x+.5f,py=y+.5f;float w1=((px-a.x)*(c.y-a.y)-(py-a.y)*(c.x-a.x))*ar,w2=((b.x-a.x)*(py-a.y)-(b.y-a.y)*(px-a.x))*ar,w0=1-w1-w2;if(w0<0||w1<0||w2<0)continue;
    float z=a.z*w0+b.z*w1+c.z*w2;if(z<=zb[y][x])continue;zb[y][x]=z;V k=color;if(!nofog){float d=1/z;float f=(d-fogs)/(fogd-fogs);f=f<0?0:f>1?1:f;f=floorf(f*8)/8;k=mix(k,fogc,f);if(haze>0)k=mix(k,hzc,haze);}fb[y][x]=dith(k,x,y);}}
static void poly(V*p,int n,V color){V c[12],o[14];int m=0;for(int i=0;i<n;i++)c[i]=tocam(p[i]);const float N=1.2f;
  for(int i=0;i<n;i++){V a=c[i],b=c[(i+1)%n];if(a.z>=N)o[m++]=a;if((a.z>=N)!=(b.z>=N)){float t=(N-a.z)/(b.z-a.z);o[m++]=mix(a,b,t);}}
  if(m<3)return;for(int i=0;i<m;i++){float iz=1/o[i].z;o[i].x=CX+F*o[i].x*iz;o[i].y=HY-F*o[i].y*iz;o[i].z=iz;}for(int i=1;i<m-1;i++)tri(o[0],o[i],o[i+1],color);}
static void quad(V a,V b,V c,V d,V k){V p[4]={a,b,c,d};poly(p,4,k);}
// ---- caminho
typedef struct{float x,y,z,h,k,g;int prof;}Node;static Node T[1200];
static V at(int n,float x,float y){Node*p=&T[n];V r={p->x+x*cosf(p->h),p->y+y,p->z-x*sinf(p->h)};return r;}
static V atf(float n,float x,float y){int i=n;float f=n-i;return mix(at(i,x,y),at(i+1,x,y),f);}
static void bill(float n,float x,float y,float r,float ry,V k,int seg){V p[12];V c=atf(n,x,y);for(int i=0;i<seg;i++){float a=i*6.28318f/seg;p[i]=(V){c.x+cs*cosf(a)*r,c.y+sinf(a)*ry,c.z-sn*cosf(a)*r};}poly(p,seg,k);}
static void brect(float n,float x0,float x1,float y0,float y1,V k){quad(atf(n,x0,y0),atf(n,x1,y0),atf(n,x1,y1),atf(n,x0,y1),k);}
static void box(float n,float len,float x0,float x1,float y0,float y1,V k){float m=n+len/ST;brect(n,x0,x1,y0,y1,k);V s=sc(k,.72f);quad(atf(n,x0,y0),atf(m,x0,y0),atf(m,x0,y1),atf(n,x0,y1),s);quad(atf(n,x1,y0),atf(m,x1,y0),atf(m,x1,y1),atf(n,x1,y1),s);quad(atf(n,x0,y1),atf(n,x1,y1),atf(m,x1,y1),atf(m,x0,y1),sc(k,1.1f));}
static void tree(float n,float x,float y,float s,unsigned id){V d=col(DG),m=col(MG),l=col(LG);float q=.8f+.4f*rf(id);s*=q;if((id&3)==3){ // palmito / embauba
    brect(n,x-.12f,x+.12f,y,y+s*1.3f,col(GR));bill(n-.05f,x,y+s*1.45f,s*.55f,s*.3f,m,8);bill(n-.1f,x-.1f*s,y+s*1.55f,s*.4f,s*.17f,l,8);return;}
  bill(n,x,y+s*.55f,s*.62f,s*.6f,d,9);bill(n-.05f,x-.1f*s,y+s*.72f,s*.46f,s*.38f,m,9);bill(n-.1f,x-.2f*s,y+s*.88f,s*.24f,s*.17f,l,7);}
static void euca(float n,float x,float s){if(haze>=0&&(n-0)>0&&fogd<100){brect(n,x-.14f,x+.14f,0,s*1.5f,col(LC));bill(n-.05f,x,s*1.5f,s*.42f,s*.62f,col(MG),8);return;}brect(n,x-.14f,x+.14f,0,s*1.5f,col(LC));bill(n-.05f,x,s*1.5f,s*.42f,s*.62f,col(MG),9);bill(n-.1f,x-.12f*s,s*1.7f,s*.25f,s*.33f,col(LG),8);}
#include "font5.h"
static void sign(float n,float x,float y,float w,float h,V bg,V fg,const char*t1,const char*t2,int posts){
  if(posts==1){brect(n+.02f,x-.09f,x+.09f,0,y,col(GR));}else if(posts==2){brect(n+.02f,x-w*.35f-.08f,x-w*.35f+.08f,0,y,col(GR));brect(n+.02f,x+w*.35f-.08f,x+w*.35f+.08f,0,y,col(GR));}
  brect(n,x-w/2,x+w/2,y,y+h,fg);float b=h*.05f;brect(n-.02f,x-w/2+b,x+w/2-b,y+b,y+h-b,bg);int lines=t2?2:1;const char*tt[2]={t1,t2};
  for(int l=0;l<lines;l++){const char*s=tt[l];int L=strlen(s);float px=(w*.88f)/(L*6-1);float py=h*(lines==2?.32f:.55f)/7;if(px>py*.95f)px=py*.95f;float x0=x-px*(L*6-1)/2,y0=y+h*(lines==2?(l==0?.90f:.45f):.78f);
    for(int i=0;i<L;i++){int c=s[i]-32;if(c<0||c>=64)continue;for(int r=0;r<7;r++)for(int q=0;q<5;q++)if(FONT5[c][r]>>(4-q)&1){int e=q;while(e<4&&FONT5[c][r]>>(3-e)&1)e++;brect(n-.04f,x0+(i*6+q)*px,x0+(i*6+e+1)*px,y0-(r+1)*py,y0-r*py,fg);q=e;}}}}
// ---- fundo pintado (deslocado em passos de 8 pixels)
static int bgk;
static float ridge(float u,int s,float a){return a*(sinf(u*.021f+s)+.6f*sinf(u*.047f+s*2.3f)+.3f*sinf(u*.113f+s*5.1f)+.12f*sinf(u*.31f+s));}
static void backdrop(float yaw){int sh=((int)floorf(yaw*F/8+.5f))*8;for(int x=0;x<W;x++){int u=x-W/2+sh;for(int y=0;y<H;y++){V c;
  if(bgk==0){c=fogc;}
  else{float hy=HY;if(y<hy)c=mix(col(SK),col(FG),fminf(1,floorf((y+3)/6.f)/5.f));else c=col(H3);
    // nuvens
    float cl=sinf(u*.03f+y*.25f)+sinf(u*.071f-y*.31f+2);if(y<20&&cl>1.25f)c=col(WH);
    if(bgk==1){ // mar de morros
      if(y>hy-9-ridge(u,1,3.0f))c=col(H3);if(y>hy-4-ridge(u,4,4.2f))c=col(H2);if(y>hy+5-ridge(u,9,5.2f))c=col(H1);
      float r3=hy+17-ridge(u,14,5.f);if(y>r3){c=col(MG);if(sinf(u*.39f)+sinf(y*.6f+u*.17f)>.9f)c=col(DG);if(y>r3+18)c=mix(col(MG),col(DG),.5f);}}
    else{ // Baixada: mar, ilhas, cidade e canais
      if(y>=hy-1)c=col(SK);if(y>=hy+1&&y<hy+3)c=col(H2);
      float isl=hy-1-fmaxf(0,ridge(u+60,3,3.5f)-1);if(y>=isl&&y<=hy+1)c=col(H2);
      if(y>=hy+3)c=col(H1);
      if(y>=hy+4&&y<hy+20){float cn=hy+11+5*sinf(u*.024f+1)+2*sinf(u*.07f);if(fabsf(y-cn)<1.3f+(y-hy)*.06f)c=col(H3);}
      int cu=u>>2;unsigned q=rs(cu*7+3);int top=hy+3-(q&7)*(sinf(u*.013f+.7f)>.1f);if(sinf(u*.013f+.7f)>-.2f&&y>=top&&y<hy+4&&(q>>4&3))c=col((q>>7&1)?WH:H3);
      if(y>hy+20-ridge(u,14,4.f)){c=col(MG);if(sinf(u*.39f)+sinf(y*.6f+u*.17f)>.9f)c=col(DG);}
      // chamines de Cubatao
      if(sinf(u*.013f+.7f)<-.55f){int m=((u%23)+23)%23;if(m<2&&y>hy-9+(q&3)&&y<hy+8)c=col(m?GR:LC);if(m<8&&y>hy-15&&y<hy-8&&sinf((m+y)*.9f)>-.4f)c=col(LC);if(y>hy+4&&y<hy+9&&m>2&&m<15)c=col(m&1?GR:LC);}}}
  fb[y][x]=dith(c,x,y);zb[y][x]=0;}}}
// ---- trechos
enum{P_GRASS,P_TUNNEL,P_VIA,P_CUT,P_CUTR,P_FLAT};
typedef struct{int len;float k,g;int prof;}Sec;
typedef struct{const char*nm;int n,bg;float fs,fd;Sec s[14];}Mod;
#define MODS 6
static const Mod M[MODS]={
 {"planalto",88,0,14,62,{{24,0,0,P_GRASS},{24,2.5f,3,P_GRASS},{16,0,4,P_GRASS},{14,0,0,P_CUT},{400,0,0,P_TUNNEL}}},
 {"tunel",8,0,500,900,{{500,0,0,P_TUNNEL}}},
 {"viaduto",92,1,70,420,{{16,0,-3,P_TUNNEL},{12,0,-5,P_VIA},{44,8.5f,-6,P_VIA},{8,0,-6,P_VIA},{8,0,-4,P_CUT},{400,0,0,P_TUNNEL}}},
 {"serra",90,1,60,380,{{16,0,-3,P_TUNNEL},{10,0,-6,P_CUT},{40,-8.5f,-6,P_CUTR},{12,3,-6,P_CUTR},{8,0,-3,P_CUT},{400,0,0,P_TUNNEL}}},
 {"baixada",92,2,90,600,{{16,0,-3,P_TUNNEL},{10,0,-6,P_VIA},{26,-7,-6,P_VIA},{24,7,-6,P_VIA},{8,0,-3,P_CUT},{400,0,0,P_TUNNEL}}},
 {"chegada",82,2,90,600,{{15,0,-3,P_TUNNEL},{12,0,-6,P_VIA},{20,3,-5,P_VIA},{500,0,0,P_FLAT}}},
};
static int prof(int i){return i<0?T[0].prof:T[i].prof;}
#define L0 -10.0f
#define R0 4.0f
static void segment(int m,int i,int t){int p=prof(i);V a,b;int tun=p==P_TUNNEL;float d=(i-t)*ST;
  // luz dentro do tunel cai com a distancia
  float lum=1;if(tun){lum=.62f;}
  V asph=mix(col(AS),col(GR),tun?.0f:.12f);if(p==P_VIA)asph=col(GR);else asph=col(AS);
  haze=0;if(tun){fogc=(V){0,0,0};fogs=18;fogd=78;if(T[t].prof!=P_TUNNEL){int j=i;while(j>0&&prof(j-1)==P_TUNNEL)j--;float pd=(j-t)*ST;fogs=pd-6;fogd=pd+34;if(m!=1){float h=(pd-M[m].fs)/(M[m].fd-M[m].fs);haze=h<0?0:h>1?1:floorf(h*8)/8;}}}else{fogc=col(FG);if(m==1)fogc=(V){0,0,0};fogs=M[m].fs;fogd=M[m].fd;}
  // asfalto
  quad(at(i,L0,0),at(i,R0,0),at(i+1,R0,0),at(i+1,L0,0),asph);
  V ln=tun?mix(col(WH),col(YE),.4f):col(WH);
  #define STR(x0,x1,y,k) quad(at(i,x0,y),at(i,x1,y),at(i+1,x1,y),at(i+1,x0,y),k)
  STR(1.75f,1.95f,.02f,ln);STR(-9.3f,-9.1f,.02f,tun?ln:col(YE));
  if((i&7)<3){STR(-1.95f,-1.77f,.02f,ln);STR(-5.55f,-5.37f,.02f,ln);}
  if(p==P_VIA&&(i%10)==0)quad(at(i,L0,.015f),at(i,R0,.015f),atf(i+.25f,R0,.015f),atf(i+.25f,L0,.015f),col(AS));
  if(tun){V wl=col(BR),wd=sc(col(BR),.6f),up=col(AS);
    quad(at(i,L0,0),at(i+1,L0,0),at(i+1,L0-.6f,3.0f),at(i,L0-.6f,3.0f),wl);quad(at(i,R0,0),at(i+1,R0,0),at(i+1,R0+.6f,3.0f),at(i,R0+.6f,3.0f),wl);
    float X[8]={L0-.6f,L0+.4f,L0+3,L0+5.6f,R0-5.6f,R0-3,R0-.4f,R0+.6f},Y[8]={3,5.2f,7,7.6f,7.6f,7,5.2f,3};
    for(int q=0;q<7;q++)quad(at(i,X[q],Y[q]),at(i+1,X[q],Y[q]),at(i+1,X[q+1],Y[q+1]),at(i,X[q+1],Y[q+1]),q==3?col(K):col(AS));
    if((i&7)==4){nofog=(d<100);V y=mix(col(YE),col(WH),.35f);quad(at(i,L0+.6f,5.1f),at(i+1,L0+.6f,5.1f),at(i+1,L0+1.6f,5.7f),at(i,L0+1.6f,5.7f),y);quad(at(i,R0-.6f,5.1f),at(i+1,R0-.6f,5.1f),at(i+1,R0-1.6f,5.7f),at(i,R0-1.6f,5.7f),y);nofog=0;}
    return;}
  if(p==P_VIA){V c=col(LC),s=col(GR);for(int q=0;q<2;q++){float x=q?R0:L0,o=q?.35f:-.35f;quad(at(i,x,0),at(i+1,x,0),at(i+1,x,.85f),at(i,x,.85f),(i%8)?c:s);quad(at(i,x,.85f),at(i+1,x,.85f),at(i+1,x+o,.85f),at(i,x+o,.85f),col(WH));}
    return;}
  // laterais com grama / barranco
  for(int q=0;q<2;q++){float x=q?R0:L0,s=q?1:-1;int hi=(p==P_CUT)||(p==P_CUTR&&q==0);int drop=(p==P_CUTR&&q==1);
    V g1=((i>>2)&1)?col(MG):col(MG);if(p==P_GRASS||p==P_FLAT)g1=((i>>2)&3)?col(MG):col(LG);
    quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*1.0f,.0f),at(i,x+s*1.0f,.0f),col(BR));
    if(hi){unsigned r=rs((i>>2)*3+q);V a0=(r&3)==0?col(MG):col(BR);
      quad(at(i,x+s,0),at(i+1,x+s,0),at(i+1,x+s*2.6f,3.2f),at(i,x+s*2.6f,3.2f),a0);quad(at(i,x+s*2.6f,3.2f),at(i+1,x+s*2.6f,3.2f),at(i+1,x+s*6,8),at(i,x+s*6,8),((i>>3)&1)?col(MG):col(DG));quad(at(i,x+s*6,8),at(i+1,x+s*6,8),at(i+1,x+s*14,18),at(i,x+s*14,18),col(DG));
      if(i%5==0)tree(i+.5f,x+s*(4.2f+rf(i)*1.5f),4.2f,4.0f,i*2+q);if(i%7==1)tree(i+.5f,x+s*(7.f+rf(i+9)*2),8.5f,5.5f,i*5+q);}
    else if(drop){ // guard-rail e abismo
      quad(at(i,x+s*.6f,.45f),at(i+1,x+s*.6f,.45f),at(i+1,x+s*.6f,.8f),at(i,x+s*.6f,.8f),col(LC));if(i%3==0)box(i,.15f,x+s*.6f,x+s*.75f,0,.8f,col(GR));
      quad(at(i,x+s,0),at(i+1,x+s,0),at(i+1,x+s*3,-1.5f),at(i,x+s*3,-1.5f),g1);if(i%6==2)tree(i+.5f,x+s*(4.f+rf(i)*3),-3.5f,3.6f,i*2+q);}
    else{quad(at(i,x+s,0),at(i+1,x+s,0),at(i+1,x+s*60,p==P_FLAT?-.3f:.4f),at(i,x+s*60,p==P_FLAT?-.3f:.4f),g1);
      if(p==P_GRASS){if(i%8==q*3)euca(i+.4f,x+s*(5+rf(i)*5),5.5f);if(i%12==4)tree(i+.3f,x+s*(3.2f+rf(i+5)*2),0,2.0f,i*4+q);}
      else{if(i%10==q*4)tree(i+.4f,x+s*(6+rf(i)*6),0,3.0f,i*4+q);if(i%16==5&&q)box(i,.3f,x+s*3.0f,x+s*3.3f,0,8,col(GR));}}}
}
static void portal(int i){haze=0;V c=col(LC),s=col(GR);fogc=col(FG);float X[8]={L0-.6f,L0+.4f,L0+3,L0+5.6f,R0-5.6f,R0-3,R0-.4f,R0+.6f},Y[8]={3,5.2f,7,7.6f,7.6f,7,5.2f,3};float T0=10.2f;
  quad(at(i,L0-9,0),at(i,L0,0),at(i,L0-.6f,3),at(i,L0-9,3),c);quad(at(i,R0,0),at(i,R0+9,0),at(i,R0+9,3),at(i,R0+.6f,3),c);
  quad(at(i,L0-9,3),at(i,L0-.6f,3),at(i,L0+.4f,T0),at(i,L0-9,T0),c);quad(at(i,R0+.6f,3),at(i,R0+9,3),at(i,R0+9,T0),at(i,R0-.4f,T0),c);
  for(int q=0;q<7;q++)quad(at(i,X[q],Y[q]),at(i,X[q+1],Y[q+1]),at(i,X[q+1],T0),at(i,X[q],T0),(q&1)?c:mix(c,s,.25f));
  quad(atf(i-.1f,L0-9,T0-.7f),atf(i-.1f,R0+9,T0-.7f),atf(i-.1f,R0+9,T0),atf(i-.1f,L0-9,T0),s);
  for(int q=-3;q<4;q++){float x=-3+q*7.5f;tree(i+.5f,x,T0-.5f,5.5f,q+40);}quad(at(i+1,L0-16,T0),at(i+1,R0+16,T0),at(i+6,R0+12,T0+12),at(i+6,L0-12,T0+12),col(DG));
  for(int q=0;q<2;q++){float s=q?1:-1,x=(q?R0:L0)+s*8.9f;quad(at(i,x,-14),at(i,x+s*34,-22),at(i+4,x+s*30,2),at(i,x,T0),col(DG));quad(at(i,x,T0),at(i+4,x+s*30,2),at(i+9,x+s*18,T0+7),at(i+6,x,T0+12),col(DG));for(int e=0;e<4;e++)tree(i-.3f,x+s*(2+e*4.5f),T0-3-e*3.2f,5.f,e*7+q);}}
static void placa(float n,float x,const char*t){brect(n+.02f,x-.07f,x+.07f,0,1.6f,col(GR));bill(n,x,2.2f,.85f,.85f,col(RD),12);bill(n-.03f,x,2.2f,.62f,.62f,col(WH),12);
  for(int i=0;i<2;i++)for(int r=0;r<7;r++)for(int q=0;q<5;q++)if(FONT5[t[i]-32][r]>>(4-q)&1)brect(n-.06f,x-.44f+i*.47f+q*.082f,x-.44f+i*.47f+(q+1)*.082f,2.5f-(r+1)*.09f,2.5f-r*.09f,col(K));}
static void objs(int m,int t){
  #define NEAR(n) ((n)>t+2&&(n)<t+VIEW)
  haze=0;
  #define FOGN fogc=col(FG);fogs=M[m].fs;fogd=M[m].fd;
  FOGN
  V gs=(V){0,2,1},wh=col(WH),ye=col(YE),k=col(K);
  if(m==0){ if(NEAR(26))sign(26,7.0f,1.7f,5.2f,2.9f,gs,wh,"SANTOS","CUBATAO",2); if(NEAR(48))placa(48,5.7f,"60");
    if(NEAR(66)){ // orelhao de emergencia
      brect(66.02f,5.6f,5.8f,0,1.1f,col(GR));bill(66,5.7f,1.75f,.72f,.8f,col(YE),9);bill(65.95f,5.7f,1.55f,.48f,.52f,col(BR),8);}
    if(NEAR(68))sign(68,6.4f,1.9f,4.2f,2.2f,ye,k,"NEBLINA",0,2);}
  if(m==2){ if(NEAR(34))sign(34,5.9f,1.9f,3.0f,1.9f,ye,k,"DESCIDA","PERIGOSA",1); if(NEAR(80))placa(80,5.6f,"60");}
  if(m==3){ if(NEAR(32))sign(32,6.6f,1.8f,4.2f,2.2f,ye,k,"USE FREIO","MOTOR",2); if(NEAR(70))placa(70,5.5f,"60");
    if(NEAR(88)){bill(88,5.7f,1.75f,.72f,.8f,col(YE),9);brect(88.02f,5.6f,5.8f,0,1.1f,col(GR));}}
  if(m==4){ if(NEAR(36))placa(36,5.5f,"60"); if(NEAR(66))sign(66,5.9f,1.9f,3.0f,1.9f,ye,k,"TESTE OS","FREIOS",1);}
  if(m==5){ if(NEAR(56)){sign(56,-3.6f,5.4f,9,3.6f,gs,wh,"SANTOS","CUBATAO",0);box(56.1f,.4f,L0-1.4f,L0-1.0f,0,8.4f,col(GR));box(56.1f,.4f,R0+1.0f,R0+1.4f,0,8.4f,col(GR));}
    if(NEAR(72)){sign(72,7.4f,1.9f,5.4f,2.7f,gs,wh,"PEDAGIO","1000 M",2);}
    int g=112; if(NEAR(g)){box(g,5,L0-4,R0+6,5.2f,6.6f,col(LC));brect(g-.05f,L0-4,R0+6,5.5f,6.1f,col(RD));for(int q=0;q<5;q++)box(g,5,L0-1+q*3.9f,L0+.1f+q*3.9f,0,5.2f,col(q&1?YE:LC));}}
}
int main(int c,char**v){mkmix();int only=c>1?atoi(v[1]):-1;FILE*o=fopen(OUT,"wb"),*tb=fopen("gen/tab.raw","wb"),*mf=fopen("gen/mods.txt","w");
 for(int m=0;m<MODS;m++){if(only>=0&&only!=m)continue;int n=0;float x=0,y=0,z=0,h=0,kc=0,gc=M[m].s[0].g*.01f;if(m==1)gc=0;gc=0;
  for(int s=0;s<14&&M[m].s[s].len;s++)for(int i=0;i<M[m].s[s].len&&n<900;i++){const Sec*q=&M[m].s[s];kc+=(q->k*.001f*ST-kc)*.16f;gc+=(q->g*.01f-gc)*.12f;T[n]=(Node){x,y,z,h,kc,gc,q->prof};n++;h+=kc;x+=sinf(h)*ST;z+=cosf(h)*ST;y+=gc*ST;}
  fprintf(mf,"%s %d\n",M[m].nm,M[m].n);bgk=M[m].bg;flatd=0;
  for(int t=0;t<M[m].n;t++){float yaw=T[t].h+(T[t+9].h-T[t].h)*.45f;cs=cosf(yaw);sn=sinf(yaw);cam=at(t,LAT,CAMH);
    int intun=T[t].prof==P_TUNNEL;fogc=intun&&m==1?(V){0,0,0}:col(FG);
    // dentro do tunel, ve-se o fundo so pela boca
    int ex=-1;for(int i=t;i<t+VIEW;i++)if(T[i].prof!=P_TUNNEL){ex=i;break;}
    if(m==1||(intun&&ex<0)){memset(fb,K,sizeof fb);memset(zb,0,sizeof zb);}else backdrop(yaw);
    if(intun&&ex>=0&&t<8){}
    flatd=1;int st=t-0;for(int i=st+VIEW-1;i>=st;i--){if(i<0)continue;segment(m,i,t);}
    if(T[t+VIEW-1].prof==P_TUNNEL){haze=0;if(M[m].fd<100&&!intun){int j=t+VIEW-1;while(j>0&&T[j-1].prof==P_TUNNEL)j--;float h=((j-t)*ST-M[m].fs)/(M[m].fd-M[m].fs);haze=h<0?0:h>1?1:floorf(h*8)/8;}nofog=0;fogc=(V){0,0,0};fogs=0;fogd=1;quad(at(t+VIEW-1,L0-3,-3),at(t+VIEW-1,R0+3,-3),at(t+VIEW-1,R0+3,12),at(t+VIEW-1,L0-3,12),col(K));haze=0;}
    // boca de entrada
    for(int i=t+1;i<t+VIEW;i++)if(T[i].prof==P_TUNNEL&&T[i-1].prof!=P_TUNNEL){fogs=M[m].fs;fogd=M[m].fd;portal(i);}
    objs(m,t);
    // saida do tunel: a claridade vai crescendo nos primeiros quadros
    if(m>1&&t<9)for(int yy=0;yy<H;yy++)for(int xx=0;xx<W;xx++){float d=zb[yy][xx]>0?1/zb[yy][xx]:999;if(d>(ex-t)*ST-1)fb[yy][xx]=FG;}
    flatd=0;fwrite(fb,1,sizeof fb,o);
    // tabela: 6 distancias x (x faixa direita, x faixa do meio, y) + curva + rampa
    static const float D[5]={9,14,22,34,52};u8 r[17];for(int q=0;q<5;q++){float nn=t+D[q]/ST;V a=tocam(atf(nn,0,0)),b=tocam(atf(nn,-3.66f,0));float xa=128+F*a.x/a.z,xb=128+F*b.x/b.z,yy=HY-F*a.y/a.z;r[q*3]=xa<0?0:xa>255?255:xa;r[q*3+1]=xb<0?0:xb>255?255:xb;r[q*3+2]=yy<0?0:yy>95?95:yy;}
    r[15]=(signed char)(T[t+4].k/ST*1000*8);r[16]=(signed char)(T[t].g*400);fwrite(r,1,17,tb);
  }}
 fclose(o);fclose(tb);fclose(mf);}
