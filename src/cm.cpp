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
static double cost(const Par &P, double *part=0) { double r[2]; std::thread a([&]{r[0]=fast(P,T[0],0,SEG);}),b([&]{r[1]=fast(P,T[1],SEG,in.size());}); a.join(); b.join(); if(part){part[0]=r[0];part[1]=r[1];} return r[0]+r[1]; }
#pragma GCC push_options
#pragma GCC optimize ("no-fast-math","fp-contract=off")
static Buf exact(const Par &P) {
  uint8_t *tab=T[0]; memset(tab,0,2u<<26); static double W[768][33]; memset(W,0,sizeof W);
  Buf out; uint64_t low=0,hist=0; uint32_t rng=1u<<24;
  auto carry=[&]{ if(low>>32){ for(size_t k=out.size();k--&&++out[k]==0;); low&=0xFFFFFFFF; } };
  for (size_t pos=0;pos<in.size();pos++) { int base=pos<SEG?0:16; uint32_t c=1; int last=(uint8_t)hist,l2=512+(uint8_t)(hist>>8);
    for (int k=7;k>=0;k--) { int bit=in[pos]>>k&1; double S=1,x[33]; uint32_t ixs[33];
      while (rng<1u<<24) { carry(); out.push_back(low>>24); low=low<<8&0xFFFFFFFF; rng<<=8; }
      for (int i=base+1;i<=base+16;i++) { uint32_t h=0x500000+(i-1)*4096; uint64_t q=hist; for(int m=P.m[i];m;m>>=1,q>>=8) if(m&1){h=(h^(uint8_t)q)*P.mul;h=h<<9|h>>23;}
        uint32_t ix=(h^c^256)*P.mul>>5; ixs[i]=ix; volatile double a=((double)tab[ix^1]+(double)P.d)/((double)tab[ix]+(double)P.d); for(int j=0;j<12;j++) a=sqrt(a); a=a-1; x[i]=a;
        volatile double w=W[last][i]+W[256+c][i]; w=w+W[l2][i]; w=w+(double)P.w0; w=w*x[i]; S=S+w; }
      volatile double e=S; for(int j=0;j<12;j++) e=e*e; double p=e/(1+e);
      volatile double bd=(double)(int64_t)(uint32_t)(rng-2)*p; uint32_t bound=(uint32_t)(int64_t)bd+1;
      if(bit) rng=bound; else { low+=bound; rng-=bound; carry(); }
      volatile double er=(double)bit-p; er=er*(double)P.lr;
      for (int i=base+16;i>base;i--) { volatile double g=x[i]*er; W[last][i]=W[last][i]+g; W[l2][i]=W[l2][i]+g; W[256+c][i]=g+W[256+c][i];
        uint8_t &A=tab[ixs[i]^bit],&o=tab[ixs[i]^bit^1]; if(A<255)A++; if(o>2)o=2+(o>>3); }
      c=c*2+bit; }
    hist=hist<<8|in[pos]; }
  // shortest tail inside [low, low+rng)
  uint64_t hi=low+rng-1; for(int n=1;n<=4;n++){ int sh=32-8*n; uint64_t v=(low+((1ull<<sh)-1))>>sh<<sh; if(v<=hi){low=v; carry(); for(int j=0;j<n;j++){out.push_back(low>>24);low=low<<8&0xFFFFFFFF;} break;} }
  while(out.size()&&!out.back())out.pop_back();
  out.erase(out.begin()); return out;
}
#pragma GCC pop_options
int main(int c,char**v){
  FILE*f=fopen(v[1],"rb"); in.resize(1<<22); in.resize(fread(in.data(),1,in.size(),f)); fclose(f); SEG=atoi(v[2]); int it=atoi(v[3]); srand(atoi(v[4]));
  for(auto&t:T)t=(uint8_t*)malloc(2u<<26);
  Par B; if((f=fopen("cm.par","rb"))){fread(&B,sizeof B,1,f);fclose(f);} else { const char*g[2]={"mc5h","mt5h"}; memset(&B,0,sizeof B); for(int k=0;k<2;k++){f=fopen(g[k],"r");int n,l;double d,lr,w;fscanf(f,"%d %lf %lf %lf %d",&n,&d,&lr,&w,&l);for(int i=0;i<16;i++){int m=rand()&255;if(i<n)fscanf(f,"%d",&m);B.m[1+k*16+i]=m;}fclose(f);} B.d=.17;B.lr=.004*4096;B.w0=.055;B.mul=0x2F0B4C47; }
  double p[2],bs=cost(B,p); printf("start %.1f (%.1f+%.1f)\n",bs,p[0],p[1]);
  double T0=c>5?atof(v[5]):0;
  for(int i=0;i<it;i++){ Par q=B; bool glob=i%4==0;
    if(glob){ int r=rand()%4; double m=pow(2,(rand()%200-100)/150.); if(r==0)q.d*=m; else if(r==1)q.lr*=m; else if(r==2)q.w0*=m; else q.mul=(rand()<<1^rand()<<16)|1; double e=cost(q,0); if(e<bs-.01){double z[2];bs=cost(q,p);B=q;} }
    else { for(int k=0;k<2;k++){int i=1+k*16+rand()%16; if(rand()&1)q.m[i]^=1<<rand()%8; else q.m[i]=rand()&255; if(rand()%4==0){int j=1+k*16+rand()%16;q.m[j]^=1<<rand()%8;}} double z[2]; cost(q,z); for(int k=0;k<2;k++) if(z[k]<p[k]-.01){p[k]=z[k];memcpy(B.m+1+k*16,q.m+1+k*16,16);} bs=p[0]+p[1]; }
    if(i%100==99){printf("%d %.1f (%.1f+%.1f) d=%.3f lr=%.5f w0=%.3f\n",i,bs,p[0],p[1],B.d,B.lr/4096,B.w0);fflush(stdout);} }
  f=fopen("cm.par","wb");fwrite(&B,sizeof B,1,f);fclose(f);
  if(getenv("EST"))return 0;
  Buf o=exact(B); f=fopen("payload.cm","wb");fwrite(o.data(),1,o.size(),f);fclose(f);
  auto u=[](double x){unsigned long long r;memcpy(&r,&x,8);return r;};
  f=fopen("param.inc","w");fprintf(f,"LEN equ %zu\nPSEG equ %zu\nPMUL equ 0x%x\nD_ equ 0x%llx\nL_ equ 0x%llx\nW_ equ 0x%llx\n%%define MASKS ",in.size(),SEG,B.mul,u(B.d),u(-(double)B.lr),u(B.w0));
  for(int i=1;i<33;i++)fprintf(f,"%s%d",i>1?",":"",B.m[i]);fprintf(f,"\n");fclose(f); printf("payload %zu -> %zu\n",in.size(),o.size());
}
