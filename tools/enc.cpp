// quadros -> fluxo de tiles para SCREEN 4 (dois tercos independentes, nomes em tabela dupla)
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <vector>
#include <array>
#include <map>
#include <unordered_map>
#include <algorithm>
#include <string>
using namespace std;typedef unsigned char u8;typedef unsigned long long u64;
#ifdef EST3
#include "pal3.h"
#elif defined(EST2)
#include "pal2.h"
#else
static const u8 PAL[16][3]={{0,0,0},{0,2,1},{1,3,1},{3,5,1},{2,2,2},{4,4,4},{6,6,5},{7,7,7},{2,4,3},{3,5,5},{5,6,6},{3,5,7},{6,7,7},{4,2,1},{7,5,1},{6,1,1}};
#endif
// vista 0: rua toda, da faixa da direita; vista 1: so o chao (fileiras 6 a 9), da faixa da esquerda
const int CH=10,FW=352,XL[2][10]={{3,3,3,3,3,3,2,3,4,4},{0,0,0,0,0,0,3,4,5,6}},XR[2][10]={{2,2,2,2,2,2,3,4,5,5},{0,0,0,0,0,0,2,3,4,4}};
static int NCV[2],T0V[2],CRV[2][400],CXV[2][400];static void mkc(){for(int v=0;v<2;v++){int n=0;for(int r=v?6:0;r<CH;r++){if(r==6)T0V[v]=n;for(int c=-XL[v][r];c<28+XR[v][r];c++){CRV[v][n]=r;CXV[v][n]=64+c*8;n++;}}NCV[v]=n;}}
static int D[16][16];
struct Tile{u8 p[64];bool operator==(const Tile&o)const{return!memcmp(p,o.p,64);}};
struct HH{size_t operator()(const Tile&t)const{const u64*q=(const u64*)t.p;u64 h=1469598103934665603ull;for(int i=0;i<8;i++){h^=q[i];h*=0x9E3779B97F4A7C15ull;h^=h>>29;}return h;}};
static bool uni(const Tile&a){const u64*q=(const u64*)a.p;u64 v=a.p[0]*0x0101010101010101ull;for(int i=0;i<8;i++)if(q[i]!=v)return false;return true;}
static int dist0(const Tile&a,const Tile&b,int lim=1<<30){int s=0;for(int y=0;y<8;y++){for(int x=0;x<8;x++)s+=D[a.p[y*8+x]][b.p[y*8+x]];if(s>lim)return s;}return s;}
static int dist(const Tile&a,const Tile&b,int lim=1<<30){int e=dist0(a,b,lim);if(e&&uni(b))e+=e<400?400:600;return e;}
static void two(u8*r){int c[16]={0},n=0;for(int i=0;i<8;i++)if(!c[r[i]]++)n++;if(n<=2)return;int be=1<<30,ba=0,bb=0;for(int a=0;a<16;a++)if(c[a])for(int b=a+1;b<16;b++)if(c[b]){int e=0;for(int k=0;k<16;k++)if(c[k])e+=c[k]*min(D[k][a],D[k][b]);if(e<be){be=e;ba=a;bb=b;}}for(int i=0;i<8;i++)r[i]=D[r[i]][ba]<=D[r[i]][bb]?ba:bb;}
typedef array<u8,8> Col;
static Col ideal(const Tile&t){Col c;int prev=-1;for(int y=0;y<8;y++){int a=t.p[y*8],b=a;for(int x=1;x<8;x++)if(t.p[y*8+x]!=a)b=t.p[y*8+x];if(a>b)swap(a,b);if(a==b)c[y]=0xF0;else c[y]=a<<4|b,prev=c[y];if(a==b)c[y]=a<<4|a;}
  // linhas de cor unica herdam o par vizinho que ja contenha a cor
  for(int k=0;k<8;k++)for(int y=0;y<8;y++){int a=c[y]>>4,b=c[y]&15;if(a!=b)continue;for(int d=-1;d<=1;d+=2){int z=y+d;if(z<0||z>7)continue;int p=c[z]>>4,q=c[z]&15;if(p!=q&&(p==a||q==a)){c[y]=c[z];break;}}}return c;}
static vector<Col> cols;static vector<u64> pool;struct Rom{int pat,col;Tile px;};static unordered_map<Tile,Rom,HH> memo;static int THP=40;static long npool=0,nreuse=0;
static Rom rom(const Tile&t){auto it=memo.find(t);if(it!=memo.end())return it->second;
  if(uni(t)){int v=t.p[0];for(size_t i=0;i<cols.size();i++){bool k=true;for(int y=0;y<8;y++)if((cols[i][y]&15)!=v)k=false;if(k){Rom r;r.pat=0;r.col=i;r.px=t;memo[t]=r;return r;}}}
  // melhores colunas de cor
  vector<pair<int,int>> cand;for(size_t i=0;i<cols.size();i++){int e=0;for(int y=0;y<8;y++){int a=cols[i][y]>>4,b=cols[i][y]&15;for(int x=0;x<8;x++)e+=min(D[t.p[y*8+x]][a],D[t.p[y*8+x]][b]);}cand.push_back({e,(int)i});}sort(cand.begin(),cand.end());
  int best=1<<30,bp=-1,bc=-1;int K=min<int>(6,cand.size());
  for(int k=0;k<K;k++){if(cand[k].first>cand[0].first+THP)break;const Col&c=cols[cand[k].second];int w[8];u64 bits=0;for(int y=0;y<8;y++){int a=c[y]>>4,b=c[y]&15;w[y]=D[a][b];for(int x=0;x<8;x++){int v=t.p[y*8+x];if(D[v][a]<D[v][b])bits|=1ull<<(63-(y*8+x));}}
    for(size_t i=0;i<pool.size();i++){u64 d=pool[i]^bits;int e=cand[k].first;for(int y=0;y<8&&e<best;y++)e+=w[y]*__builtin_popcount((d>>(56-8*y))&255);if(e<best){best=e;bp=i;bc=cand[k].second;}}}
  if(best>cand[0].first+THP){const Col&c=cols[cand[0].second];u64 bits=0;for(int y=0;y<8;y++){int a=c[y]>>4,b=c[y]&15;for(int x=0;x<8;x++){int v=t.p[y*8+x];if(a!=b&&D[v][a]<D[v][b])bits|=1ull<<(63-(y*8+x));}}pool.push_back(bits);bp=pool.size()-1;bc=cand[0].second;npool++;}else nreuse++;
  Rom r;r.pat=bp;r.col=bc;for(int y=0;y<8;y++){int a=cols[bc][y]>>4,b=cols[bc][y]&15;for(int x=0;x<8;x++)r.px.p[y*8+x]=(pool[bp]>>(63-(y*8+x)))&1?a:b;}
  memo[t]=r;return r;}
struct Slot{bool used=false;Tile px;int age=0;};
int main(int ac,char**av){mkc();int T1B=0,CB=0,TPB=0,TH0=70,TH1=70,CAP=60,S0=64,S1=92;for(int i=1;i<ac;i++){string s=av[i];auto g=[&](const char*k,int&v){string q=string(k)+"=";if(s.rfind(q,0)==0)v=atoi(s.c_str()+q.size());};g("th0",TH0);g("th1",TH1);g("cap",CAP);g("t1b",T1B);g("cb",CB);g("tpb",TPB);g("thp",THP);g("s0",S0);g("s1",S1);}
  for(int i=0;i<16;i++)for(int j=0;j<16;j++){int dr=PAL[i][0]-PAL[j][0],dg=PAL[i][1]-PAL[j][1],db=PAL[i][2]-PAL[j][2];D[i][j]=2*dr*dr+4*dg*dg+db*db;}
  vector<int> len;{FILE*f=fopen("gen/mods.txt","r");char nm[64];int n;while(fscanf(f,"%s %d",nm,&n)==2)len.push_back(n);fclose(f);}
  int N1=0;for(int n:len)N1+=n;int N=N1*2;vector<u8> raw((size_t)N*FW*88);FILE*f=fopen("gen/frames.raw","rb");fread(raw.data(),1,raw.size()/2,f);fclose(f);f=fopen("gen/framesb.raw","rb");fread(raw.data()+raw.size()/2,1,raw.size()/2,f);fclose(f);
  vector<vector<Tile>> fr(N,vector<Tile>(max(NCV[0],NCV[1])));map<Col,long> freq;
  for(int t=0;t<N;t++){int NC=NCV[t>=N1],*CR=CRV[t>=N1],*CX_=CXV[t>=N1];u8*im=&raw[(size_t)t*FW*88];for(int y=0;y<CH*8;y++)for(int c=0;c<FW/8;c++)two(im+y*FW+c*8);for(int c=0;c<NC;c++){for(int y=0;y<8;y++)memcpy(fr[t][c].p+y*8,im+(CR[c]*8+y)*FW+CX_[c],8);freq[ideal(fr[t][c])]+=1;}}
  // tabela de 256 colunas de cor: gulosa por ganho
  for(int i=0;i<16;i++){Col c;for(int y=0;y<8;y++)c[y]=i<<4|i;cols.push_back(c);}
  {vector<pair<long,Col>> v;for(auto&p:freq)v.push_back({p.second,p.first});sort(v.rbegin(),v.rend());
   auto cd=[&](const Col&want,const Col&have){int e=0;for(int y=0;y<8;y++){int a=want[y]>>4,b=want[y]&15,c=have[y]>>4,d=have[y]&15;e+=min(D[a][c],D[a][d])*4+min(D[b][c],D[b][d])*(a==b?4:3);}return e;};
   vector<long> err(v.size(),4000);while(cols.size()<256&&cols.size()<v.size()){long b=-1;int bi=0;for(size_t i=0;i<v.size();i++){long g=err[i]*v[i].first;if(g>b){b=g;bi=i;}}if(b<=0)break;cols.push_back(v[bi].second);for(size_t i=0;i<v.size();i++)err[i]=min<long>(err[i],cd(v[i].second,v[bi].second));}
   fprintf(stderr,"colunas %zu -> %zu\n",v.size(),cols.size());}
  pool.push_back(0);
  vector<u8> st;vector<array<int,3>> idx;const int BK=8192;long sU=0,sC=0,sE=0;int mU=0;vector<u8> dec(N*256*80,0);double tot=0;int t=0;
  vector<u8> stb;vector<array<int,3>> idxb;double tb=0;
  for(int vw=0;vw<2;vw++){int NC=NCV[vw],T0=T0V[vw],*CR=CRV[vw],*CX_=CXV[vw];if(vw){stb.swap(st);if(T1B)TH1=T1B;if(CB)CAP=CB;if(TPB)THP=TPB;tb=tot;fprintf(stderr,"A: fluxo %zu desenhos %zu\n",stb.size(),pool.size()*8);}
  for(size_t m=0;m<len.size();m++){vector<Slot> sl(512);vector<int> cell(NC,-1);
    for(int q=0;q<len[m];q++,t++){bool key=q==0;vector<array<int,4>> up[2];vector<int> old=cell;
      for(int th=vw;th<2;th++){int c0=th?T0:0,c1=th?NC:T0,s0=th?256+S1:S0,s1=th?512:256;vector<int> ref(512,0);for(int c=c0;c<c1;c++)if(old[c]>=0)ref[old[c]]++;
        vector<pair<int,int>> w;for(int c=c0;c<c1;c++){int e=cell[c]<0?1<<29:dist(sl[cell[c]].px,fr[t][c]);if(e>TH0||key)w.push_back({e,c});}
        stable_sort(w.begin(),w.end(),[](auto&a,auto&b){return a.first>b.first;});
        vector<pair<int,int>> need;// procura entre os slots prontos
        for(auto&pr:w){int c=pr.second,b=min(TH1,pr.first-1),bi=-1;for(int s=s0;s<s1;s++)if(sl[s].used){int e=dist(sl[s].px,fr[t][c],b);if(e<=b){b=e-1;bi=s;if(e==0)break;}}if(bi>=0){cell[c]=bi;}else need.push_back(pr);}
        // livres: nem na tela atual, nem ja escolhidos neste quadro
        vector<int> now(512,0);for(int c=c0;c<c1;c++)if(cell[c]>=0)now[cell[c]]++;
        vector<int> fre;for(int s=s0;s<s1;s++)if(!ref[s]&&!now[s])fre.push_back(s);
        // evita gastar slots com o futuro proximo
        auto soon=[&](int s){if(!sl[s].used)return 0;for(int d=1;d<4&&q+d<len[m];d++)for(int c=c0;c<c1;c++)if(!dist(sl[s].px,fr[t+d][c],0))return 4-d;return 0;};
        if(!key)stable_sort(fre.begin(),fre.end(),[&](int a,int b){return soon(a)<soon(b);});
        size_t fi=0;int cap=key?999:(th?CAP/2+4:CAP);if(m>1&&q>=8&&q<=11)cap=70;
        // os que ficam, em ordem de tela, para gerar corridas
        if((int)need.size()>cap)need.resize(cap);if(!key&&need.size()>fre.size())need.resize(fre.size());
        vector<int> fs(fre.begin(),fre.begin()+min(fre.size(),need.size()));sort(fs.begin(),fs.end());sort(need.begin(),need.end(),[](auto&a,auto&b){return a.second<b.second;});
        for(auto&pr:need){int c=pr.second;int b=TH1,bi=-1;for(auto&u:up[th]){int e=dist(sl[u[3]].px,fr[t][c],b);if(e<=b){b=e-1;bi=u[3];}}if(bi>=0&&(cell[c]<0||b+1<pr.first)){cell[c]=bi;continue;}
          if(fi>=fs.size()){int bb=1<<30;for(int s=s0;s<s1;s++)if(sl[s].used){int e=dist(sl[s].px,fr[t][c],bb);if(e<bb){bb=e;bi=s;}}if(cell[c]<0||bb<pr.first)cell[c]=bi;continue;}
          Rom r=rom(fr[t][c]);int s=fs[fi++];sl[s].used=true;sl[s].px=r.px;up[th].push_back({s&255,r.pat,r.col,s});cell[c]=s;}
      }
      // grava
      vector<u8> o;for(int th=vw;th<2;th++){o.push_back(up[th].size());for(auto&u:up[th]){o.push_back(u[0]);o.push_back(u[1]&255);o.push_back(u[1]>>8);o.push_back(u[2]);}sU+=up[th].size();}
      mU=max<int>(mU,q?up[0].size()+up[1].size():0);
      size_t cs=o.size();{int c=0;auto chg=[&](int i){return i<NC&&(key||cell[i]!=old[i]);};auto V=[&](int i){return (u8)(cell[i]&255);};
        while(c<NC){if(!chg(c)){int e=c;while(e<NC&&!chg(e))e++;if(e==NC)break;int n=e-c;while(n){int k=min(n,63);o.push_back(k);n-=k;}c=e;continue;}
          int r=1;while(chg(c+r)&&V(c+r)==V(c)&&r<64)r++;int i2=1;while(chg(c+i2)&&V(c+i2)==(u8)(V(c)+i2)&&i2<64)i2++;
          if(i2>=3&&i2>=r){o.push_back(0x80|(i2-1));o.push_back(V(c));c+=i2;}else if(r>=3){o.push_back(0xC0|(r-1));o.push_back(V(c));c+=r;}
          else{int e=c;while(chg(e)&&e-c<64){if(chg(e+1)&&chg(e+2)&&((V(e)==V(e+1)&&V(e+1)==V(e+2))||((u8)(V(e)+1)==V(e+1)&&(u8)(V(e)+2)==V(e+2))))break;e++;}if(e==c)e=c+1;o.push_back(0x40|(e-c-1));for(int i=c;i<e;i++)o.push_back(V(i));c=e;}}
        o.push_back(0);}
      sC+=o.size()-cs;if(vw){int L=o.size();o.insert(o.begin(),(u8)(L&255));o.insert(o.begin(),(u8)(L>>8));}
      if(!vw&&st.size()/BK!=(st.size()+o.size())/BK){st.push_back(0xFF);while(st.size()%BK)st.push_back(0xFF);}
      if(key)(vw?idxb:idx).push_back({(int)st.size(),len[m],t});st.insert(st.end(),o.begin(),o.end());
      for(int c=0;c<NC;c++){tot+=dist(sl[cell[c]].px,fr[t][c]);for(int y=0;y<8;y++)if(CX_[c]>=64&&CX_[c]<288)memcpy(&dec[t*256*80+(CR[c]*8+y)*256+CX_[c]-48],sl[cell[c]].px.p+y*8,8);}
    }static long pu=0;static size_t pp=0,ps=0;if(!m)ps=0;fprintf(stderr,"  mod %zu q %d tiles/q %.1f novos/q %.1f fluxo/q %.0f\n",m,len[m],(double)(sU-pu)/len[m],(double)(pool.size()-pp)/len[m],(double)(st.size()-ps)/len[m]);pu=sU;pp=pool.size();ps=st.size();}}
  st.swap(stb);fprintf(stderr,"B: fluxo %zu erro %.0f (A %.0f)\n",stb.size(),(tot-tb)/N1,tb/N1);f=fopen("gen/streamb.bin","wb");fwrite(stb.data(),1,stb.size(),f);fclose(f);f=fopen("gen/idxb.txt","w");for(auto&a:idxb)fprintf(f,"%d %d %d\n",a[0],a[1],a[2]);fclose(f);
  fprintf(stderr,"fluxo %zu + desenhos %zu = %zu KB | %.1f tiles/q (max %d) nomes %.0f B/q reuso %ld/%ld erro %.0f\n",st.size(),pool.size()*8,(st.size()+pool.size()*8)/1024,(double)sU/N,mU,(double)sC/N,nreuse,npool,tot/N);
  f=fopen("gen/dec.raw","wb");fwrite(dec.data(),1,dec.size()/2,f);fclose(f);f=fopen("gen/decb.raw","wb");fwrite(dec.data()+dec.size()/2,1,dec.size()/2,f);fclose(f);f=fopen("gen/stream.bin","wb");fwrite(st.data(),1,st.size(),f);fclose(f);
  f=fopen("gen/pool.bin","wb");for(u64 v:pool)for(int i=7;i>=0;i--)fputc(v>>(i*8)&255,f);fclose(f);f=fopen("gen/cols.bin","wb");for(auto&c:cols)fwrite(c.data(),1,8,f);fclose(f);
  f=fopen("gen/idx.txt","w");for(auto&a:idx)fprintf(f,"%d %d %d\n",a[0],a[1],a[2]);fclose(f);}
