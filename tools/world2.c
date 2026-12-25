// Transamazonica: mesmos quadros do world.c, com outro cenario. O corredor de mata faz o papel do tunel.
#include "comum2.h"
#define DT GR   // terra
#define DU LC   // poeira clara
#define MU BR   // barro escuro
#define L0 -6.4f
#define R0 3.0f
static int bgk;
static float ridge(float u,int s,float a){return a*(sinf(u*.021f+s)+.6f*sinf(u*.047f+s*2.3f)+.3f*sinf(u*.113f+s*5.1f)+.12f*sinf(u*.31f+s));}
static void backdrop(float yaw){int sh=((int)floorf(yaw*F/8+.5f))*8;for(int x=0;x<W;x++){int u=x-W/2+sh;for(int y=0;y<H;y++){V c;float hy=HY;
  if(y<hy)c=mix(col(SK),col(FG),fminf(1,floorf((y+3)/6.f)/5.f));else c=col(MG);
  // cumulos altos
  {static const float C[9][4]={{-150,13,20,4},{-138,9,11,5},{-20,9,24,4},{-30,5,12,4},{-8,5,10,4},{96,15,22,3.5f},{104,11,11,4},{190,8,18,4},{198,5,9,4}};int uu=((u+240)%480+480)%480-240;
   for(int q=0;q<9;q++){float ex=(uu-C[q][0])/C[q][2],ey=(y-C[q][1])/C[q][3];if(ex*ex+ey*ey<1&&(y<=C[q][1]+1||C[q][3]<4.5f))c=(y>C[q][1]+1.5f)?col(H3):col(WH);}}
  // linha da floresta: longe e perto
  if(y>hy-4-ridge(u,2,1.3f)-(rs(u>>2)&1))c=col(H2);
  if(y>hy-1-ridge(u,7,1.6f)-(rs((u>>2)*5+1)%3))c=col(H1);
  if(y>hy+5-ridge(u,11,1.5f))c=col(DG);
  if(bgk==3){ // fumaca de queimada ao longe
    float px=u-40-(hy-y)*1.1f;float w=3+(hy-y)*.35f;if(y<hy-3&&y>3&&fabsf(px-2*sinf(y*.5f))<w)c=col(H3);}
  fb[y][x]=dith(c,x,y);zb[y][x]=0;}}}
enum{P_VILA,P_TUNNEL,P_PONTE,P_CUT,P_PASTO,P_BARRO,P_MATA,P_RIO};
typedef struct{int len;float k,g;int prof;}Sec;
typedef struct{const char*nm;int n,bg;float fs,fd;Sec s[14];}Mod;
#define MODS 6
static const Mod M[MODS]={
 {"vila",88,1,50,330,{{34,0,0,P_VILA},{24,2.5f,2,P_PASTO},{20,0,0,P_MATA},{400,0,0,P_TUNNEL}}},
 {"mata",8,1,500,900,{{500,0,0,P_TUNNEL}}},
 {"ponte",92,1,60,380,{{16,0,0,P_TUNNEL},{20,4,-5,P_MATA},{22,0,0,P_PONTE},{22,-5,5,P_MATA},{8,0,0,P_MATA},{400,0,0,P_TUNNEL}}},
 {"atoleiro",90,1,60,340,{{16,0,0,P_TUNNEL},{12,0,4,P_CUT},{20,-7,5,P_CUT},{22,-3,2,P_BARRO},{16,5,0,P_CUT},{400,0,0,P_TUNNEL}}},
 {"queimada",92,3,70,420,{{16,0,0,P_TUNNEL},{10,0,0,P_PASTO},{26,-7,2,P_PASTO},{24,7,-2,P_PASTO},{8,0,0,P_MATA},{400,0,0,P_TUNNEL}}},
 {"balsa",82,2,70,460,{{15,0,0,P_TUNNEL},{12,0,-3,P_MATA},{22,3,-4,P_PASTO},{500,0,0,P_RIO}}},
};
static int prof(int i){return i<0?T[0].prof:T[i].prof;}
#define RIO 98
static void muro(int i,float x,float s,float h,int q){ // parede de mata: base escura, barriga e copa
  unsigned r=rs((i>>2)*7+q*131);V a=(r&3)==0?col(DG):col(MG);
  quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*1.2f,h*.42f),at(i,x+s*1.2f,h*.42f),(r>>3&3)==0?col(MG):col(DG));
  quad(at(i,x+s*1.2f,h*.42f),at(i+1,x+s*1.2f,h*.42f),at(i+1,x+s*2.6f,h),at(i,x+s*2.6f,h),a);
  quad(at(i,x+s*2.6f,h),at(i+1,x+s*2.6f,h),at(i+1,x+s*12,h*1.25f),at(i,x+s*12,h*1.25f),col(DG));}
static void segment(int m,int i,int t){int p=prof(i);int tun=p==P_TUNNEL;float d=(i-t)*ST;
  haze=0;if(tun){fogc=(V){0,.6f,0};fogs=14;fogd=74;if(T[t].prof!=P_TUNNEL){int j=i;while(j>0&&prof(j-1)==P_TUNNEL)j--;float pd=(j-t)*ST;fogs=pd-6;fogd=pd+30;}}
  else{fogc=col(FG);fogs=M[m].fs;fogd=M[m].fd;}
  if(m==5&&i>=RIO){if(i>RIO+90)return; // agua ate a outra margem
    fogs=900;fogd=1000;quad(at(i,-140,-1.0f),at(i,140,-1.0f),at(i+1,140,-1.0f),at(i+1,-140,-1.0f),((i>>2)&3)==1?col(H3):col(SK));return;}
  V dt=tun?col(MU):col(DT),du=tun?col(DT):col(MU),mu=tun?col(AS):col(MU);
  #define STR(x0,x1,y,k) quad(at(i,x0,y),at(i,x1,y),at(i+1,x1,y),at(i+1,x0,y),k)
  if(p==P_PONTE){ // ponte de madeira: pranchas atravessadas, trilho e guarda-corpo
    quad(at(i,L0+1.0f,0),at(i,R0-.6f,0),at(i+1,R0-.6f,0),at(i+1,L0+1.0f,0),(i&1)?col(MU):col(AS));
    for(int q=0;q<2;q++){float c=q?-3.66f:0;STR(c-1.35f,c-.55f,.02f,col(DU));STR(c+.55f,c+1.35f,.02f,col(DU));}
    for(int q=0;q<2;q++){float x=q?R0-.6f:L0+1.0f,o=q?.3f:-.3f;quad(at(i,x,.0f),at(i+1,x,.0f),at(i+1,x,.35f),at(i,x,.35f),col(MU));quad(at(i,x,.35f),at(i+1,x,.35f),at(i+1,x+o,.35f),at(i,x+o,.35f),col(DU));
      if(i%4==0)box(i,.3f,x+o*.2f,x+o,.0f,1.15f,col(AS));quad(at(i,x+o*.6f,.95f),at(i+1,x+o*.6f,.95f),at(i+1,x+o*.6f,1.15f),at(i,x+o*.6f,1.15f),col(DU));
      float s=q?1:-1;quad(at(i,x+o,-1.6f),at(i+1,x+o,-1.6f),at(i+1,x+s*70,-1.6f),at(i,x+s*70,-1.6f),((i>>2)&3)==2?col(H2):col(H1));} // igarape escuro
    return;}
  quad(at(i,L0,0),at(i,R0,0),at(i+1,R0,0),at(i+1,L0,0),dt);
  if(p==P_BARRO){ // atoleiro
    STR(L0+.5f,R0-.5f,.01f,mu);
    for(int q=0;q<2;q++){float c=q?-3.66f:0;STR(c-1.25f,c-.7f,.02f,((i>>2)&1)?col(H2):col(AS));STR(c+.7f,c+1.25f,.02f,((i>>2)&1)?col(AS):col(H2));}}
  else{for(int q=0;q<2;q++){float c=q?-3.66f:0;STR(c-1.1f,c-.8f,.02f,du);STR(c+.8f,c+1.1f,.02f,du);}
    if((i&7)<4)STR(-2.05f,-1.61f,.02f,tun?col(MG):col(LG));}
  if(tun){for(int q=0;q<2;q++){float x=q?R0:L0,s=q?1:-1;unsigned r=rs(((i&7)>>1)*5+q);
      quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*1.2f,.3f),at(i,x+s*1.2f,.3f),(i&4)?col(MG):col(DG));
      quad(at(i,x+s*1.2f,.3f),at(i+1,x+s*1.2f,.3f),at(i+1,x+s*1.7f,3.6f),at(i,x+s*1.7f,3.6f),(r&3)==1?col(MG):col(DG));
      quad(at(i,x+s*1.7f,3.6f),at(i+1,x+s*1.7f,3.6f),at(i+1,x-s*.2f,6.4f),at(i,x-s*.2f,6.4f),(r&1)?col(DG):col(MG));
      quad(at(i,x-s*.2f,6.4f),at(i+1,x-s*.2f,6.4f),at(i+1,-1.7f,7.8f),at(i,-1.7f,7.8f),col(DG));
      if((i&7)==q*4)box(i,.4f,x+s*1.0f,x+s*1.4f,0,5.6f,col(AS));}
    if((i&7)==4||(i&7)==5){nofog=(d<90);quad(at(i,-4.4f,7.0f),at(i+1,-4.4f,7.0f),at(i+1,-3.2f,7.35f),at(i,-3.2f,7.35f),col(LG));quad(at(i,.4f,7.0f),at(i+1,.4f,7.0f),at(i+1,1.4f,6.8f),at(i,1.4f,6.8f),col(LG));nofog=0;}
    return;}
  for(int q=0;q<2;q++){float x=q?R0:L0,s=q?1:-1;int nx=prof(i+6);
    quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*.8f,0),at(i,x+s*.8f,0),col(MU));x+=s*.8f;
    if(p==P_CUT||p==P_BARRO){ // barranco de laterita
      float h=2.6f;quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*1.4f,h),at(i,x+s*1.4f,h),((i>>2)&3)==q?col(MU):col(DT));
      quad(at(i,x+s*1.4f,h),at(i+1,x+s*1.4f,h),at(i+1,x+s*4,h+1.2f),at(i,x+s*4,h+1.2f),col(MG));quad(at(i,x+s*4,h+1.2f),at(i+1,x+s*4,h+1.2f),at(i+1,x+s*16,h+9),at(i,x+s*16,h+9),col(DG));
      if(i%6==q*3)tree(i+.5f,x+s*(3.4f+rf(i)*1.5f),h+.8f,4.4f,i*2+q);if(i%11==4)tree(i+.4f,x+s*(6.5f+rf(i+3)*2),h+2,6.5f,(i*4+q)|3);}
    else if(p==P_MATA){quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*3.4f,.2f),at(i,x+s*3.4f,.2f),(i&4)?col(MG):col(LG));muro(i,x+s*3.4f,s,nx==P_TUNNEL?8:7,q);
      if(i%7==q*3)tree(i+.5f,x+s*(4.2f+rf(i)),1.0f,5.5f,(i*2+q)|((i%3)?0:3));if(i%19==5+q*8)box(i,.5f,x+s*3.0f,x+s*3.6f,0,11,col(H3));}
    else if(p==P_PASTO||p==P_VILA){
      quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*26,.3f),at(i,x+s*26,.3f),((i>>2)&3)?col(LG):col(MG));quad(at(i,x+s*26,.3f),at(i+1,x+s*26,.3f),at(i+1,x+s*32,6.5f),at(i,x+s*32,6.5f),col(DG));
      if(p==P_PASTO){ // cerca, tocos queimados e castanheiras
        if(i%6==0)box(i,.15f,x+s*2.4f,x+s*2.55f,0,1.3f,col(AS));
        if(i%9==q*4)box(i,.4f,x+s*(5+rf(i)*6),x+s*(5.5f+rf(i)*6),0,1.5f+rf(i+2)*4,col(m==4?K:AS));
        if(i%23==7+q*11){float X=x+s*(9+rf(i)*3);box(i,.5f,X-.3f,X+.3f,0,9,col(H3));bill(i-.05f,X,10.5f,3.4f,2.0f,col(DG),9);bill(i-.1f,X-.5f,11.2f,2.3f,1.2f,col(MG),8);}}}
    else{ // beira do rio
      quad(at(i,x,0),at(i+1,x,0),at(i+1,x+s*12,-.3f),at(i,x+s*12,-.3f),i>RIO-8?col(DU):((i>>2)&3)?col(LG):col(MG));quad(at(i,x+s*12,-.3f),at(i+1,x+s*12,-.3f),at(i+1,x+s*50,-.4f),at(i,x+s*50,-.4f),col(MG));
      if(i%13==q*6&&i<RIO-4)tree(i+.4f,x+s*(5+rf(i)*4),0,4.2f,i*4+3);}}
}
static void portal(int i){haze=0;fogc=col(FG);float T0=11;V c=col(DG),e=col(MG); // entrada da mata
  float X[8]={L0-1.7f,L0-1.3f,L0+.2f,L0+2.6f,R0-2.6f,R0-.2f,R0+1.3f,R0+1.7f},Y[8]={0,3.6f,6.4f,7.5f,7.5f,6.4f,3.6f,0};
  quad(at(i,L0-40,0),at(i,X[0],0),at(i,X[1],T0),at(i,L0-40,T0-1),c);quad(at(i,X[7],0),at(i,R0+40,0),at(i,R0+40,T0-1),at(i,X[6],T0),c);
  for(int q=1;q<6;q++)quad(at(i,X[q],Y[q]),at(i,X[q+1],Y[q+1]),at(i,X[q+1],T0),at(i,X[q],T0),c);
  for(int q=0;q<8;q++)bill(i-.2f,X[q],Y[q]+1.3f,1.9f,1.5f,(q&1)?e:c,8);
  for(int q=-5;q<6;q++)bill(i-.1f,-1.7f+q*5.5f,T0+((q*q)&3)*.7f,3.6f,2.8f,(q&1)?e:c,9);
  for(int q=0;q<2;q++){float s=q?1:-1,x=q?X[7]:X[0];for(int k=0;k<4;k++)bill(i-.3f-k*.05f,x+s*(2.5f+k*4),2.2f+(k&1)*3.0f,2.9f,2.4f,(k&1)?e:col(k==2?LG:MG),8);box(i-.6f,.3f,x+s*3.4f,x+s*4.0f,0,10,col(H3));}}
static void casa(float n,float x,float s,V par,V tel){ // casinha de madeira sobre a grama
  float X0=x,X1=x+s*6;float a=fminf(X0,X1),b=fmaxf(X0,X1);box(n,5,a,b,0,2.7f,par);float m=(a+b)/2;V p[3]={atf(n-.1f,a-.5f,2.7f),atf(n-.1f,b+.5f,2.7f),atf(n-.1f,m,4.4f)};poly(p,3,tel);
  float N=n+5/ST;quad(atf(n-.1f,a-.5f,2.7f),atf(N,a-.5f,2.7f),atf(N,m,4.4f),atf(n-.1f,m,4.4f),tel);quad(atf(n-.1f,b+.5f,2.7f),atf(N,b+.5f,2.7f),atf(N,m,4.4f),atf(n-.1f,m,4.4f),sc(tel,.75f));
  brect(n-.05f,m-.5f,m+.5f,0,2.0f,col(AS));brect(n-.05f,a+.7f,a+1.7f,1.1f,2.0f,col(K));}
static void objs(int m,int t){
  #define NEAR(n) ((n)>t+2&&(n)<t+VIEW)
  haze=0;fogc=col(FG);fogs=M[m].fs;fogd=M[m].fd;V gs=(V){0,2,0},wh=col(WH),ye=col(YE),k=col(K);
  if(m==0){ if(NEAR(14))casa(14,R0+5,1,col(H3),col(RD));if(NEAR(24))casa(24,L0-4.5f,-1,col(DU),col(AS));if(NEAR(36))casa(36,R0+6,1,col(SK),col(MU));
    if(NEAR(22))sign(22,6.6f,1.9f,5.4f,2.7f,gs,wh,"BR-230","ALTAMIRA",2);if(NEAR(50))sign(50,6.3f,1.8f,4.6f,2.2f,ye,k,"SEM","ASFALTO",2);}
  if(m==2){ if(NEAR(28))sign(28,5.6f,1.9f,3.2f,1.9f,ye,k,"PONTE","DEVAGAR",1);}
  if(m==3){ if(NEAR(30))sign(30,5.6f,3.0f,4.4f,2.0f,ye,k,"ATOLEIRO",0,2);}
  if(m==4){ for(int q=0;q<3;q++){int n=44+q*5;float x=(q&1?R0+7.f:L0-8.f)+q*.8f;if(NEAR(n)){V b=q==1?col(MU):col(WH);box(n,1.6f,x-.5f,x+.5f,.8f,1.8f,b);brect(n-.05f,x-.3f,x+.3f,1.5f,2.2f,b);box(n,1.6f,x-.45f,x-.25f,0,.8f,b);box(n,1.6f,x+.25f,x+.45f,0,.8f,b);}}
    if(NEAR(62))sign(62,5.6f,1.9f,3.2f,1.9f,ye,k,"GADO NA","PISTA",1);}
  if(m==5){ if(NEAR(46))sign(46,6.2f,1.9f,4.6f,2.3f,gs,wh,"BALSA","1000 M",2);
    int g=RIO;if(NEAR(g)){fogs=900;fogd=1000; // balsa atracada
      box(g,16,L0-1.5f,R0+1.5f,-1,.25f,col(AS));quad(atf(g-1.5f,L0+.4f,.02f),atf(g-1.5f,R0-.4f,.02f),atf(g+.2f,R0-.4f,.35f),atf(g+.2f,L0+.4f,.35f),col(YE));
      box(g+1,14,L0-1.6f,L0-1.3f,.25f,1.3f,col(WH));box(g+1,14,R0+1.3f,R0+1.6f,.25f,1.3f,col(WH));
      box(g+9,4,R0+1.8f,R0+5.4f,-1,5.4f,col(WH));brect(g+8.9f,R0+2.2f,R0+5.0f,3.4f,4.6f,col(SK));brect(g+8.9f,R0+1.8f,R0+5.4f,1.4f,2.1f,col(RD));box(g+9,4,R0+1.5f,R0+5.7f,5.4f,5.8f,col(RD));
      box(g+6,5,L0+.6f,L0+3.0f,.25f,3.2f,col(YE));}}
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
