// encoder / parameter search for stub.asm.  cm payload SEG iters seed -> param.inc payload.cm
#include <cstdio>
#include <cstdlib>
#include <cstdint>
#include <cstring>
#include <cmath>
#include <vector>
#include <thread>
typedef std::vector<uint8_t> Buf; static Buf in; static size_t SEG;
struct Par { uint8_t m[33]; float d, lr, w0; uint32_t mul; };
static uint8_t *T[2];
static double fast(const Par &P, uint8_t *tab, size_t a, size_t b) {
  memset(tab, 0, 2u<<24); double bits = 0; float lg[256]; for (int i=0;i<256;i++) lg[i]=logf(i+P.d);
  std::vector<float> W(768*16, 0.f); float lr=P.lr/4096/4096*1.f; lr = P.lr/4096.f; const float K=1;
  uint64_t hist = 0; for (size_t p = a>8?a-8:0; p<a; p++) hist = hist<<8|in[p];
  const uint8_t *mk = P.m + (a>=SEG?17:1);
  for (size_t pos=a; pos<b; pos++) { uint32_t hb[16];
    for (int i=0;i<16;i++) { uint32_t h=0x500000+i*4096+(a>=SEG?65536:0); uint64_t s=hist; for (int m=mk[i];m;m>>=1,s>>=8) if(m&1){h=(h^(uint8_t)s)*P.mul;h=h<<9|h>>23;} hb[i]=h; }
    uint32_t c=1; float *w1=&W[(uint8_t)hist*16],*w3=&W[(512+(uint8_t)(hist>>8))*16];
    for (int k=7;k>=0;k--) { int bit=in[pos]>>k&1; float *w2=&W[(256+c)*16],x[16],S=0; uint8_t *s[16];
      for (int i=0;i<16;i++){ s[i]=tab+((hb[i]^c^256)*P.mul>>8)*2; x[i]=lg[s[i][1]]-lg[s[i][0]]; }
      for (int i=0;i<16;i++) S+=(w1[i]+w2[i]+w3[i]+P.w0)*x[i];
      float p=1/(1+expf(-S)); p=p<1e-8f?1e-8f:p; float q=bit?p:1-p; if(q<1e-8f)q=1e-8f; bits-=log2f(q); float e=(bit-p)*lr;
      for (int i=0;i<16;i++){ w1[i]+=e*x[i]; w2[i]+=e*x[i]; w3[i]+=e*x[i]; }
      for (int i=0;i<16;i++){ uint8_t &A=s[i][bit],&o=s[i][!bit]; if(A<255)A++; if(o>2)o=2+(o>>3); }
      c=c*2+bit; }
    hist=hist<<8|in[pos]; }
  return bits/8;
}

static double fast2(const Par &P, uint8_t *tab, const uint8_t *in, size_t a, size_t b) {
  memset(tab, 0, 2u<<24); double bits = 0; float lg[256]; for (int i=0;i<256;i++) lg[i]=logf(i+P.d);
  std::vector<float> W(768*16, 0.f); float lr=P.lr/4096/4096*1.f; lr = P.lr/4096.f; const float K=1;
  uint64_t hist = 0; for (size_t p = a-8; p<a; p++) hist = hist<<8|in[p];
  const uint8_t *mk = P.m + 17;
  for (size_t pos=a; pos<b; pos++) { uint32_t hb[16];
    for (int i=0;i<16;i++) { uint32_t h=0x500000+i*4096+65536; uint64_t s=hist; for (int m=mk[i];m;m>>=1,s>>=8) if(m&1){h=(h^(uint8_t)s)*P.mul;h=h<<9|h>>23;} hb[i]=h; }
    uint32_t c=1; float *w1=&W[(uint8_t)hist*16],*w3=&W[(512+(uint8_t)(hist>>8))*16];
    for (int k=7;k>=0;k--) { int bit=in[pos]>>k&1; float *w2=&W[(256+c)*16],x[16],S=0; uint8_t *s[16];
      for (int i=0;i<16;i++){ s[i]=tab+((hb[i]^c^256)*P.mul>>8)*2; x[i]=lg[s[i][1]]-lg[s[i][0]]; }
      for (int i=0;i<16;i++) S+=(w1[i]+w2[i]+w3[i]+P.w0)*x[i];
      float p=1/(1+expf(-S)); p=p<1e-8f?1e-8f:p; float q=bit?p:1-p; if(q<1e-8f)q=1e-8f; bits-=log2f(q); float e=(bit-p)*lr;
      for (int i=0;i<16;i++){ w1[i]+=e*x[i]; w2[i]+=e*x[i]; w3[i]+=e*x[i]; }
      for (int i=0;i<16;i++){ uint8_t &A=s[i][bit],&o=s[i][!bit]; if(A<255)A++; if(o>2)o=2+(o>>3); }
      c=c*2+bit; }
    hist=hist<<8|in[pos]; }
  return bits/8;
}
#include <string>
#include <algorithm>
#include <chrono>
struct Id{int p,f;std::string n;int fix;int cnt=0;}; struct Tk{int id;std::string t;};
static std::vector<Id> I; static std::vector<Tk> K; static std::string pre;
static std::string build(const std::vector<std::string>&N){std::string o=pre;for(auto&k:K)o+=k.id<0?k.t:N[k.id];return o;}
int main(int c,char**v){ // ren SECONDS SEED THREADS
  Par P;FILE*f=fopen("cm.par","rb");fread(&P,sizeof P,1,f);fclose(f);
  f=fopen("a.elf","rb");Buf e(1<<22);e.resize(fread(e.data(),1,e.size(),f));fclose(f);
  f=fopen("ren.in","rb");int ni,nt;fscanf(f,"%d %d",&ni,&nt);char nm[64];for(int i=0;i<ni;i++){Id d;int fx;fscanf(f,"%d %d %63s %d",&d.p,&d.f,nm,&fx);d.n=nm;d.fix=fx;I.push_back(d);}fgetc(f);
  for(int i=0;i<nt;i++){int id,l;fscanf(f,"%d %d",&id,&l);fgetc(f);std::string t(l,0);if(id<0)fread(&t[0],1,l,f);K.push_back({id,t});if(id>=0)I[id].cnt++;}fclose(f);
  std::vector<std::string>N;for(auto&d:I)N.push_back(d.n);std::string t0;for(auto&k:K)t0+=k.id<0?k.t:N[k.id];
  auto at=std::search(e.begin(),e.end(),t0.begin(),t0.end());pre=std::string((size_t)(at-e.begin())>=8&&at!=e.end()?std::string(at-8,at):std::string(8,'0'));
  int nth=atoi(v[3]);uint8_t*T_[8];for(int i=0;i<nth;i++)T_[i]=(uint8_t*)malloc(2u<<24);
  SEG=8;auto ev=[&](const std::vector<std::string>&n,int t){std::string s=build(n);return fast2(P,T_[t],(const uint8_t*)s.data(),8,s.size());};
  double best=ev(N,0);printf("start %.2f, %d symbols\n",best,ni);fflush(stdout);double st=best;
  srand(atoi(v[2]));auto T0=std::chrono::steady_clock::now();long tries=0,acc=0;double lastp=0;
  auto confl=[&](int a,int b){auto&x=I[a];auto&y=I[b];if(a==b)return false;bool gx=x.f<0,gy=y.f<0;if(gx&&gy)return x.p==0||y.p==0||x.p==y.p;if(gx)return x.p==0||x.p==y.p;if(gy)return y.p==0||y.p==x.p;return x.p==y.p&&x.f==y.f;};
  std::vector<int>W;for(int i=0;i<ni;i++)if(!I[i].fix)for(int k=0;k<1+(int)sqrt((double)I[i].cnt);k++)W.push_back(i);
  auto propose=[&](std::vector<std::string>&n)->bool{n=N;int m=1+(rand()%4==0);while(m--){int i=W[rand()%W.size()];std::string c;
      if(rand()%10<8)c=N[W[rand()%W.size()]];else{const char*A="abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ";c=A[rand()%52];if(rand()%3==0)c+=A[rand()%26];}
      if(c==n[i]||c=="if"||c=="in"||c=="do")return false;int j=-1,cn=0;for(int q=0;q<ni;q++)if(n[q]==c&&confl(i,q)){j=q;cn++;}
      if(cn>1)return false;if(cn==1){if(I[j].fix)return false;for(int q=0;q<ni;q++)if(q!=i&&n[q]==n[i]&&confl(j,q))return false;n[j]=n[i];}n[i]=c;}return true;};
  double lim=atof(v[1]);
  while(1){double el=std::chrono::duration<double>(std::chrono::steady_clock::now()-T0).count();if(el>lim)break;if(el-lastp>300){lastp=el;printf("%.0fs %ld tries %ld acc %.2f\n",el,tries,acc,best);fflush(stdout);}
    std::vector<std::string>n[8];double r[8];for(int t=0;t<nth;t++)while(!propose(n[t]));std::vector<std::thread>th;for(int t=0;t<nth;t++)th.emplace_back([&,t]{r[t]=ev(n[t],t);});for(auto&t:th)t.join();
    int b=0;for(int t=1;t<nth;t++)if(r[t]<r[b])b=t;tries+=nth;if(r[b]<best-.005||(r[b]<best+.02&&rand()%8==0)){if(r[b]<best)acc++;best=r[b];N=n[b];}}
  printf("end %.2f (%.2f) after %ld tries\n",best,best-st,tries);
  f=fopen("ren.out","w");for(auto&s:N)fprintf(f,"%s\n",s.c_str());fclose(f);
}
