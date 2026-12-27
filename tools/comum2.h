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
#ifdef EST3
#include "pal3.h"
#else
#include "pal2.h"
#endif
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
