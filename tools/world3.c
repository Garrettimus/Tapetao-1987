// Rio-Santos: mar a esquerda, serra a direita. O corredor de mata atlantica faz o papel do tunel.
#define EST3
#include "comum2.h"
#define SEA H2     // mar raso
#define DEEP H1    // mar fundo
#define SAND LC
#define L0 -6.0f
#define R0 2.5f
static int bgk;
static float ridge(float u,int s,float a){return a*(sinf(u*.021f+s)+.6f*sinf(u*.047f+s*2.3f)+.3f*sinf(u*.113f+s*5.1f)+.12f*sinf(u*.31f+s));}
static void backdrop(float yaw){int sh=((int)floorf(yaw*F/8+.5f))*8;for(int x=0;x<W;x++){int u=x-W/2+sh;for(int y=0;y<H;y++){V c;float hy=HY;
  if(y<hy)c=mix(col(SK),col(FG),fminf(1,floorf((y+3)/6.f)/5.f));else c=y<hy+3?col(DEEP):y<hy+9?mix(col(DEEP),col(SEA),.5f):col(SEA);
  {static const float C[6][4]={{-120,12,20,3.5f},{-108,8,11,4},{-14,7,22,3.5f},{-2,4,10,3},{110,9,20,3.5f},{180,6,16,3}};
   for(int q=0;q<6;q++){float ex=(u-C[q][0])/C[q][2],ey=(y-C[q][1])/C[q][3];if(ex*ex+ey*ey<1)c=(y>C[q][1]+1.5f)?col(H3):col(WH);}}
  // ilhas
  {static const float I[4][3]={{-150,26,7},{-92,14,5},{-52,20,6},{-128,10,3}};for(int q=0;q<4;q++){float e=(u-I[q][0])/I[q][1];if(e*e<1&&y<hy&&y>hy-I[q][2]*(1-e*e)-(rs(u>>2)&1))c=q==1?col(H1):col(MG);}}
  // serra do mar, a direita
  float a=(u+4)*.17f;if(a>15)a=15;if(a>0){if(y>hy-a-ridge(u,2,2.0f))c=col(H1);float b=(u-14)*.15f;if(b>10)b=10;if(b>0&&y>hy-b-ridge(u,7,1.8f))c=col(DG);if(u>30&&y>hy-(b-7)-ridge(u,11,1.4f))c=col(MG);}
  fb[y][x]=dith(c,x,y);zb[y][x]=0;}}}
enum{P_VILA,P_TUNNEL,P_PRAIA,P_COSTAO,P_BARR,P_MATA};
typedef struct{int len;float k,g;int prof;}Sec;
typedef struct{const char*nm;int n,bg;float fs,fd;Sec s[14];}Mod;
#define MODS 6
static const Mod M[MODS]={
 {"vila",88,1,60,420,{{34,0,0,P_VILA},{24,-3,1,P_PRAIA},{20,0,0,P_MATA},{400,0,0,P_TUNNEL}}},
 {"mata",8,1,500,900,{{500,0,0,P_TUNNEL}}},
 {"praia",92,1,80,480,{{16,0,0,P_TUNNEL},{8,0,-2,P_MATA},{28,5,0,P_PRAIA},{28,-5,0,P_PRAIA},{8,0,0,P_MATA},{400,0,0,P_TUNNEL}}},
 {"barreira",90,1,70,440,{{16,0,0,P_TUNNEL},{14,0,4,P_COSTAO},{26,3,2,P_BARR},{22,-7,-1,P_COSTAO},{8,0,0,P_MATA},{400,0,0,P_TUNNEL}}},
 {"costao",92,1,80,480,{{16,0,0,P_TUNNEL},{6,0,0,P_MATA},{30,8,3,P_COSTAO},{28,-8,-3,P_COSTAO},{8,0,0,P_MATA},{400,0,0,P_TUNNEL}}},
 {"posto",82,1,80,480,{{15,0,0,P_TUNNEL},{10,0,0,P_MATA},{26,-4,-2,P_PRAIA},{500,0,0,P_VILA}}},
};
#define BQ0 45     // queda de barreira: nos 45 a 55 do trecho 3
#define BQ1 55
static int prof(int i){return i<0?T[0].prof:T[i].prof;}
static void muro(int i,float x,float s,float h,int q){ // parede de mata: base escura, barriga e copa
  unsigned r=rs((i>>2)*7+q*131);V a=(r&3)==0?col(DG):col(MG);
  quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*1.2f,h*.42f),at(i,x+s*1.2f,h*.42f),(r>>3&3)==0?col(MG):col(DG));
  quad(at(i,x+s*1.2f,h*.42f),at(i+1,x+s*1.2f,h*.42f),at(i+1,x+s*2.6f,h),at(i,x+s*2.6f,h),a);
  quad(at(i,x+s*2.6f,h),at(i+1,x+s*2.6f,h),at(i+1,x+s*12,h*1.25f),at(i,x+s*12,h*1.25f),col(DG));}
static void coqueiro(float n,float x,float y,float s){V m=col(MG),l=col(LG);brect(n,x-.13f,x+.13f,y,y+s*.55f,col(BR));brect(n,x+.02f,x+.28f,y+s*.5f,y+s,col(BR));
  float X=x+.15f,Y=y+s;for(int q=0;q<2;q++){float d=q?1:-1;V a=atf(n-.05f,X,Y+.1f);V p[4]={a,atf(n-.05f,X+d*s*.22f,Y+s*.13f),atf(n-.05f,X+d*s*.42f,Y-s*.10f),atf(n-.05f,X+d*s*.2f,Y+s*.02f)};poly(p,4,q?l:m);
    V r[4]={a,atf(n-.1f,X+d*s*.10f,Y+s*.24f),atf(n-.1f,X+d*s*.32f,Y+s*.16f),atf(n-.1f,X+d*s*.1f,Y+s*.08f)};poly(r,4,q?m:l);
    V z[4]={a,atf(n-.1f,X+d*s*.16f,Y),atf(n-.1f,X+d*s*.26f,Y-s*.26f),atf(n-.1f,X+d*s*.07f,Y-s*.06f)};poly(z,4,m);}}
static void segment(int m,int i,int t){int p=prof(i);int tun=p==P_TUNNEL;float d=(i-t)*ST;
  haze=0;if(tun){fogc=(V){0,.6f,0};fogs=14;fogd=74;if(T[t].prof!=P_TUNNEL){int j=i;while(j>0&&prof(j-1)==P_TUNNEL)j--;float pd=(j-t)*ST;fogs=pd-6;fogd=pd+30;}}
  else{fogc=col(FG);fogs=M[m].fs;fogd=M[m].fd;}
  #define STR(x0,x1,y,k) quad(at(i,x0,y),at(i,x1,y),at(i+1,x1,y),at(i+1,x0,y),k)
  quad(at(i,L0,0),at(i,R0,0),at(i+1,R0,0),at(i+1,L0,0),col(AS));
  STR(1.82f,2.02f,.02f,col(WH));STR(-5.68f,-5.48f,.02f,col(WH));
  if(p==P_COSTAO||p==P_BARR||(i&7)<4)STR(-1.95f,-1.71f,.02f,col(YE));
  if(tun){for(int q=0;q<2;q++){float x=q?R0:L0,s=q?1:-1;unsigned r=rs(((i&7)>>1)*5+q);
      quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*1.2f,.3f),at(i,x+s*1.2f,.3f),(i&4)?col(MG):col(DG));
      quad(at(i,x+s*1.2f,.3f),at(i+1,x+s*1.2f,.3f),at(i+1,x+s*1.7f,3.6f),at(i,x+s*1.7f,3.6f),(r&3)==1?col(LG):(r&1)?col(MG):col(DG));
      quad(at(i,x+s*1.7f,3.6f),at(i+1,x+s*1.7f,3.6f),at(i+1,x-s*.2f,6.4f),at(i,x-s*.2f,6.4f),(r&1)?col(DG):col(MG));
      quad(at(i,x-s*.2f,6.4f),at(i+1,x-s*.2f,6.4f),at(i+1,-1.7f,7.8f),at(i,-1.7f,7.8f),col(DG));
      if((i&7)==q*4)box(i,.4f,x+s*1.0f,x+s*1.4f,0,5.6f,col(BR));}
    if((i&7)==4||(i&7)==5){nofog=(d<90);quad(at(i,-4.4f,7.0f),at(i+1,-4.4f,7.0f),at(i+1,-3.2f,7.35f),at(i,-3.2f,7.35f),col(LG));quad(at(i,.4f,7.0f),at(i+1,.4f,7.0f),at(i+1,1.4f,6.8f),at(i,1.4f,6.8f),col(LG));nofog=0;}
    return;}
  int nx=prof(i+6);float x=L0;
  if(p==P_MATA){for(int q=0;q<2;q++){float X=q?R0:L0,s=q?1:-1;quad(at(i,X,0),at(i+1,X,0),at(i+1,X+s*3.6f,.2f),at(i,X+s*3.6f,.2f),(i&4)?col(MG):col(LG));muro(i,X+s*3.6f,s,nx==P_TUNNEL?8:7,q);
      if(i%10==q*5)tree(i+.5f,X+s*(4.4f+rf(i)),1.0f,5.5f,(i*2+q)|((i%3)?0:3));}
    return;}
  // ---- lado do mar
  if(p==P_PRAIA||p==P_VILA){
    STR(x-.7f,x,0,col(BR));STR(x-3.4f,x-.7f,0,((i>>2)&3)?col(LG):col(MG));STR(x-13,x-3.4f,-.05f,col(SAND));
    float w=((i>>2)&1)?1.6f:.8f;STR(x-13-w,x-13,-.2f,col(WH));STR(x-34,x-13-w,-.3f,col(SEA));STR(x-120,x-34,-.3f,col(DEEP));
    if(i%11==4)coqueiro(i+.5f,x-2.6f-rf(i)*1.2f,0,6.2f+rf(i+1)*1.5f);
    if(i%31==11)box(i,2.5f,x-9.5f,x-8.2f,0,.7f,(i&1)?col(RD):col(WH));} // canoa na areia
  else{ // costao: defensa, pedra e mar la embaixo
    STR(x-1.1f,x,0,col(BR));quad(at(i,x-.6f,.45f),at(i+1,x-.6f,.45f),at(i+1,x-.6f,.8f),at(i,x-.6f,.8f),col(WH));if(i%4==0)box(i,.2f,x-.75f,x-.6f,0,.8f,col(GR));
    quad(at(i,x-1.1f,0),at(i+1,x-1.1f,0),at(i+1,x-3.4f,-9),at(i,x-3.4f,-9),((i>>2)&1)?col(GR):col(AS));
    float w=((i>>2)&1)?2.6f:1.2f;STR(x-3.4f-w,x-3.4f,-9,col(WH));STR(x-40,x-3.4f-w,-9.1f,col(SEA));STR(x-150,x-40,-9.1f,col(DEEP));}
  // ---- lado da serra
  x=R0;STR(x,x+.7f,0,col(BR));x+=.7f;
  if(p==P_PRAIA||p==P_VILA){STR(x,x+9,.05f,((i>>2)&3)?col(LG):col(MG));
    quad(at(i,x+9,.05f),at(i+1,x+9,.05f),at(i+1,x+15,5),at(i,x+15,5),((i>>2)&3)==1?col(DG):col(MG));quad(at(i,x+15,5),at(i+1,x+15,5),at(i+1,x+34,17),at(i,x+34,17),col(DG));
    if(p==P_PRAIA&&i%12==3)tree(i+.5f,x+6+rf(i)*3,0,4.6f,i*2);}
  else{float h=4.2f;V a=p==P_BARR?(((i>>2)&3)==2?col(GR):col(BR)):((i>>2)&3)==1?col(BR):col(GR);
    quad(at(i,x,0),at(i+1,x,0),at(i+1,x+1.5f,h),at(i,x+1.5f,h),p==P_BARR&&((i>>2)&3)==2?col(GR):a);
    quad(at(i,x+1.5f,h),at(i+1,x+1.5f,h),at(i+1,x+5,h+3.5f),at(i,x+5,h+3.5f),p==P_BARR&&i>=BQ0-3&&i<BQ1+3?col(BR):col(MG));quad(at(i,x+5,h+3.5f),at(i+1,x+5,h+3.5f),at(i+1,x+18,h+15),at(i,x+18,h+15),p==P_BARR&&i>=BQ0&&i<BQ1?col(BR):col(DG));
    if(i%7==2&&!(p==P_BARR&&i>=BQ0-3&&i<BQ1+3))tree(i+.5f,x+3.0f+rf(i)*1.5f,h+1.2f,4.2f,i*2);}
  if(m==3&&i>=BQ0&&i<BQ1){ // terra e pedra na faixa da direita
    float q0=sinf((i-BQ0)*3.14159f/(BQ1-BQ0)),q1=sinf((i+1-BQ0)*3.14159f/(BQ1-BQ0));float a0=.6f+1.9f*q0,a1=.6f+1.9f*q1,e0=1.0f-2.0f*q0,e1=1.0f-2.0f*q1;
    quad(at(i,e0,0),at(i+1,e1,0),at(i+1,e1+1.2f,a1*.75f),at(i,e0+1.2f,a0*.75f),col(BR));quad(at(i,e0+1.2f,a0*.75f),at(i+1,e1+1.2f,a1*.75f),at(i+1,R0+1.6f,a1+1.4f),at(i,R0+1.6f,a0+1.4f),(i%3)==1?col(AS):col(BR));
    if(i==BQ0)quad(at(i,e0,0),at(i,R0+1.0f,0),at(i,R0+1.6f,a0+1.4f),at(i,e0+1.2f,a0*.75f),col(BR));
    if(i%3==0)bill(i+.2f,e0+.9f,a0*.5f+.2f,.75f,.6f,col(GR),7);if(i%4==1)bill(i+.2f,1.9f,a0+.7f,.9f,.7f,col(GR),7);if(i==BQ0+4){bill(i,2.7f,2.7f,.9f,.6f,col(DG),8);bill(i-.05f,2.5f,2.9f,.6f,.35f,col(MG),7);}}
}
static void portal(int i){haze=0;fogc=col(FG);float T0=11;V c=col(DG),e=col(MG); // entrada da mata
  float X[8]={L0-1.7f,L0-1.3f,L0+.2f,L0+2.6f,R0-2.6f,R0-.2f,R0+1.3f,R0+1.7f},Y[8]={0,3.6f,6.4f,7.5f,7.5f,6.4f,3.6f,0};
  quad(at(i,L0-40,0),at(i,X[0],0),at(i,X[1],T0),at(i,L0-16,T0*.62f),c);quad(at(i,L0-40,0),at(i,L0-16,0),at(i,L0-16,T0*.62f),at(i,L0-32,2.2f),c);quad(at(i,X[7],0),at(i,R0+40,0),at(i,R0+40,T0-1),at(i,X[6],T0),c);
  for(int q=1;q<6;q++)quad(at(i,X[q],Y[q]),at(i,X[q+1],Y[q+1]),at(i,X[q+1],T0),at(i,X[q],T0),c);
  for(int q=0;q<8;q++)bill(i-.2f,X[q],Y[q]+1.3f,1.9f,1.5f,(q&1)?e:c,8);
  for(int q=-2;q<6;q++)bill(i-.1f,-1.7f+q*5.5f,T0+((q*q)&3)*.7f,3.6f,2.8f,(q&1)?e:c,9);
  for(int q=0;q<2;q++){float s=q?1:-1,x=q?X[7]:X[0];for(int k=0;k<4;k++)bill(i-.3f-k*.05f,x+s*(2.5f+k*4),2.2f+(k&1)*3.0f,2.9f,2.4f,(k&1)?e:col(k==2?LG:MG),8);box(i-.6f,.3f,x+s*3.4f,x+s*4.0f,0,10,col(H3));}}
static void casa(float n,float x,float s,V par,V tel){ // casinha de madeira sobre a grama
  float X0=x,X1=x+s*6;float a=fminf(X0,X1),b=fmaxf(X0,X1);box(n,5,a,b,0,2.7f,par);float m=(a+b)/2;V p[3]={atf(n-.1f,a-.5f,2.7f),atf(n-.1f,b+.5f,2.7f),atf(n-.1f,m,4.4f)};poly(p,3,tel);
  float N=n+5/ST;quad(atf(n-.1f,a-.5f,2.7f),atf(N,a-.5f,2.7f),atf(N,m,4.4f),atf(n-.1f,m,4.4f),tel);quad(atf(n-.1f,b+.5f,2.7f),atf(N,b+.5f,2.7f),atf(N,m,4.4f),atf(n-.1f,m,4.4f),sc(tel,.75f));
  brect(n-.05f,m-.5f,m+.5f,0,2.0f,col(AS));brect(n-.05f,a+.7f,a+1.7f,1.1f,2.0f,col(K));}
static void igreja(float n,float x){V w=col(WH);box(n,8,x,x+5,0,4.2f,w);V p[3]={atf(n-.05f,x-.2f,4.2f),atf(n-.05f,x+5.2f,4.2f),atf(n-.05f,x+2.5f,6.0f)};poly(p,3,w);
  box(n-.1f,2,x+5,x+7,0,6.6f,w);brect(n-.2f,x+5.6f,x+6.4f,5.0f,6.1f,col(K));V q[3]={atf(n-.15f,x+4.8f,6.6f),atf(n-.15f,x+7.2f,6.6f),atf(n-.15f,x+6,8.0f)};poly(q,3,col(RD));
  brect(n-.1f,x+1.8f,x+3.2f,0,2.4f,col(H1));brect(n-.1f,x+.5f,x+1.2f,2.4f,3.4f,col(H1));brect(n-.1f,x+3.8f,x+4.5f,2.4f,3.4f,col(H1));}
static void barco(float n,float x,float y,V c){box(n,3,x-1.6f,x+1.6f,y,y+.9f,c);box(n+.4f,1.4f,x-.8f,x+.5f,y+.9f,y+2.0f,col(WH));brect(n+.3f,x+.7f,x+.82f,y+.9f,y+3.6f,col(AS));}
static void objs(int m,int t){
  #define NEAR(n) ((n)>t+2&&(n)<t+VIEW)
  haze=0;fogc=col(FG);fogs=M[m].fs;fogd=M[m].fd;V gs=(V){0,2,0},wh=col(WH),ye=col(YE),k=col(K);
  if(m==0){ if(NEAR(52))barco(52,L0-26,-.3f,col(RD));if(NEAR(16))casa(16,R0+4,1,col(WH),col(RD));if(NEAR(27))igreja(27,R0+4.4f);if(NEAR(42))casa(42,R0+4.2f,1,col(YE),col(RD));
    if(NEAR(22))sign(22,5.2f,1.9f,4.4f,2.5f,gs,wh,"BR-101","UBATUBA",2);}
  if(m==2){ if(NEAR(58))barco(58,L0-24,-.3f,col(YE));if(NEAR(40))barco(40,L0-30,-.3f,col(RD));if(NEAR(48))sign(48,4.9f,1.8f,3.2f,1.9f,gs,wh,"PRAIA",0,1);}
  if(m==3){ if(NEAR(29))sign(29,L0-2.6f,1.7f,3.4f,2.1f,ye,k,"QUEDA DE","BARREIRA",1);}
  if(m==4){ if(NEAR(66))barco(66,L0-34,-9,col(WH));if(NEAR(26))sign(26,L0-2.6f,1.7f,3.2f,2.1f,ye,k,"CURVAS","5 KM",1);}
  if(m==5){ if(NEAR(44))sign(44,5.0f,1.9f,4.0f,2.3f,gs,wh,"POSTO","1000 M",2);
    int g=103;if(NEAR(g+8)){fogs=900;fogd=1000; // posto de gasolina a beira-mar
      box(g+9,7,R0+4,R0+13,0,3.4f,col(WH));brect(g+8.9f,R0+5,R0+8,.9f,2.4f,col(SK));brect(g+8.9f,R0+9.5f,R0+11,0,2.4f,col(AS));
      box(g+1,.4f,R0+3.4f,R0+3.8f,0,4.2f,col(H3));box(g+1,.4f,R0+10.4f,R0+10.8f,0,4.2f,col(H3));box(g+1,8,R0+1.4f,R0+12.6f,4.2f,5.2f,col(WH));brect(g+.9f,R0+1.4f,R0+12.6f,4.2f,4.7f,col(RD));
      box(g+3,1,R0+5.2f,R0+6.2f,0,1.7f,col(RD));box(g+3,1,R0+7.6f,R0+8.6f,0,1.7f,col(YE));}
    if(NEAR(g-6))sign(g-6,R0+2.4f,2.6f,2.6f,1.7f,col(RD),wh,"POSTO",0,1);if(NEAR(96))barco(96,L0-24,-.3f,col(RD));}
}
int main(int c,char**v){mkmix();FILE*o=fopen(OUT,"wb"),*tb=fopen("gen/tab.raw","wb"),*mf=fopen("gen/mods.txt","w"),*tl=fopen("gen/tleft.inc","w");
 for(int m=0;m<MODS;m++){int n=0;float x=0,y=0,z=0,h=0,kc=0,gc=0;
  for(int s=0;s<14&&M[m].s[s].len;s++)for(int i=0;i<M[m].s[s].len&&n<900;i++){const Sec*q=&M[m].s[s];kc+=(q->k*.001f*ST-kc)*.16f;gc+=(q->g*.01f-gc)*.12f;T[n]=(Node){x,y,z,h,kc,gc,q->prof};n++;h+=kc;x+=sinf(h)*ST;z+=cosf(h)*ST;y+=gc*ST;}
  fprintf(mf,"%s %d\n",M[m].nm,M[m].n);bgk=M[m].bg;flatd=0;
  int fl=0;if(m==1)fl=255;else for(int t=M[m].n-1;t>=0&&T[t].prof==P_TUNNEL;t--)fl++;fprintf(tl,"%s%d",m?",":" db ",fl);
  for(int t=0;t<M[m].n;t++){float yaw=T[t].h+(T[t+9].h-T[t].h)*.45f;cs=cosf(yaw);sn=sinf(yaw);cam=at(t,LAT,CAMH);
    int intun=T[t].prof==P_TUNNEL;fogc=col(FG);
    int ex=-1;for(int i=t;i<t+VIEW;i++)if(T[i].prof!=P_TUNNEL){ex=i;break;}
    if(m==1||(intun&&ex<0)){for(int y=0;y<H;y++)for(int x=0;x<W;x++){fb[y][x]=K;zb[y][x]=0;}}else backdrop(yaw);
    flatd=1;for(int i=t+VIEW-1;i>=t;i--)segment(m,i,t);
    if(T[t+VIEW-1].prof==P_TUNNEL){haze=0;nofog=0;fogc=(V){0,0,0};fogs=0;fogd=1;quad(at(t+VIEW-1,L0-6,-3),at(t+VIEW-1,R0+6,-3),at(t+VIEW-1,R0+6,12),at(t+VIEW-1,L0-6,12),col(K));}
    for(int i=t+1;i<t+VIEW;i++)if(T[i].prof==P_TUNNEL&&T[i-1].prof!=P_TUNNEL){fogs=M[m].fs;fogd=M[m].fd;portal(i);}
    objs(m,t);
    if(m>1&&t<9)for(int yy=0;yy<H;yy++)for(int xx=0;xx<W;xx++){float d=zb[yy][xx]>0?1/zb[yy][xx]:999;if(d>(ex-t)*ST-1)fb[yy][xx]=FG;}
    flatd=0;fwrite(fb,1,sizeof fb,o);
    static const float D[5]={9,14,22,34,52};u8 r[17];for(int q=0;q<5;q++){float nn=t+D[q]/ST;V a=tocam(atf(nn,0,0)),b=tocam(atf(nn,-3.66f,0));float xa=128+F*a.x/a.z,xb=128+F*b.x/b.z,yy=HY-F*a.y/a.z;r[q*3]=xa<0?0:xa>255?255:xa;r[q*3+1]=xb<0?0:xb>255?255:xb;r[q*3+2]=yy<0?0:yy>95?95:yy;}
    r[15]=(signed char)(T[t+4].k/ST*1000*8);r[16]=(signed char)(T[t].g*400);fwrite(r,1,17,tb);
  }}
 fprintf(tl,"\n");fclose(tl);fclose(o);fclose(tb);fclose(mf);}
