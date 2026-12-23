// The soundtrack as a tracker: one synth voice, one drum voice, and the score as text. No samples.
static const int N = SR*165/2;
static const float TAU = 6.2831853f, S16 = SR*60.f/128.f/4;   // samples per 16th
static float busM[N*2], busR[N*2], busE[N*2], busD[N*2], ech[N*2], mix_[N*2], tape[N], duck[N*2];
static uint32_t rs = 7;
static float rnd() { rs ^= rs<<13; rs ^= rs>>17; rs ^= rs<<5; return (int32_t)rs * 4.6566e-10f; }
static float cl(float x, float a, float b) { return x<a?a:x>b?b:x; }
static void put(float *b, int i, float l, float r) { i %= N; b[i*2] += l; b[i*2+1] += r; }
static float blep(float t, float dt) { if (t < dt) { t /= dt; return t+t-t*t-1; } if (t > 1-dt) { t = (t-1)/dt; return t*t+t+t+1; } return 0; }
#include "score.inc"
enum { SAW, PULSE, TRI, SINE };

static void note(const Ins &I, int s, int n, float m, float vel, float pan, float rate) {
  if (s < 41*16*S16-9) m += (int)(cl(s/S16/8-70, 0, 12)+.01f);                       // bars 35-41 climb a whole octave, a semitone per half bar
  int R = (int)(I.r*SR);
  float ph[8], lp[2] = {}, bp[2] = {}, dc[2] = {}, dt[8], ga[2][8], nm = I.vol*vel/sqrtf(I.uni);
  for (int u = 0; u < I.uni; u++) {
    float x = I.uni > 1 ? 2.f*u/(I.uni-1)-1 : 0; ph[u] = I.uni > 1 ? rnd()*.5f+.5f : 0;
    dt[u] = 440*exp2f((m-69+x*I.det)/12)/SR; float p = cl(pan + (u&1?-1:1)*fabsf(x)*I.wid, -1, 1);
    for (int c = 0; c < 2; c++) ga[c][u] = nm*sqrtf(1-(c?-p:p));
  }
  float g = 0, bend = 1, e = 0, w = 0;
  for (int i = 0; i < n+R; i++) {
    float t = i/(float)SR;
    if ((i & 15) == 0) {
      bend = (1 + I.vib*.0578f*sinf(TAU*5.6f*t)*cl((t-.15f)*4,0,1)) * exp2f(I.gl*i/(12.f*n));
      w = rate > 0 ? .5f-.5f*cosf(TAU*rate*i/(S16*4)) : expf(-t/I.cd);          // wobble, or a plain decay
      g = 2*sinf(3.14159f*cl(I.cut + I.env*w*(rate > 0 ? w : 1),40,13500)/(2*SR));
      e = I.s + (1-I.s)*expf(-(t-I.a)*3/I.d);
    }
    float am = t < I.a ? t/I.a : e, o2[2] = {}; if (i > n) am *= 1-(i-n)/(float)R;
    for (int u = 0; u < I.uni; u++) {
      float d = dt[u]*bend, p = ph[u], o;
      if (I.fm > 0) { p += I.fm*(.3f+w)*sinf(TAU*p); p -= floorf(p); }              // growl
      if (I.wave == SAW) o = 2*p-1-blep(p,d);
      else if (I.wave == PULSE) { float q = p+1-I.pw; if (q >= 1) q -= 1; o = (p<I.pw?1:-1) + blep(p,d) - blep(q,d); }
      else if (I.wave == TRI) o = 4*fabsf(p-.5f)-1;
      else o = sinf(TAU*p);
      o2[0] += o*ga[0][u]; o2[1] += o*ga[1][u];
      ph[u] += d; if (ph[u] >= 1) ph[u] -= 1;
    }
    for (int c = 0; c < 2; c++) {
      if (I.cut > 0) { for (int k = 0; k < 2; k++) { lp[c] += g*bp[c]; bp[c] += g*(o2[c]-lp[c]-(1.6f*(1-I.res)+.08f)*bp[c]); } o2[c] = lp[c]; }
      float x = o2[c]; if (I.drv > 0) { x *= 1+I.drv/nm*.5f; x /= sqrtf(1+x*x/(nm*nm)); dc[c] += .025f*(x-dc[c]); x -= dc[c]; }   // grit, minus the rumble
      o2[c] = x*am;
    }
    put(busM, s+i, o2[0], o2[1]); put(busR, s+i, o2[0]*I.rev, o2[1]*I.rev); put(busE, s+i, o2[0]*I.echo, o2[1]*I.echo);
  }
}
// percussion: pitched thump + filtered noise
static void hit(const Hit &h, int s, float v, float pan) {
  float ph = 0, l = 0, b = 0, g = 2*sinf(3.14159f*fabsf(h.hp)/SR);
  for (int i = 0; i < SR; i++) {
    float t = i/(float)SR, w = rnd(); ph += (h.f1+(h.f0-h.f1)*expf(-t/h.fd))/SR;
    l += g*b; float k = w-l-1.2f*b; b += g*k;
    float x = (h.tone*sinf(TAU*ph)*expf(-t/h.td) + h.noise*(h.hp > 0 ? k : b)*expf(-t/h.nd))*h.vol*v*cl(i/20.f,0,1);
    put(busD, s+i, x*(1-pan), x*(1+pan)); put(busR, s+i, x*h.rev, x*h.rev);
    float &q = duck[s+i]; q = fmaxf(q, h.dk*expf(-t*h.dr));
  }
}
static const uint8_t CH[4][3] = {{57,60,64},{57,60,65},{55,60,64},{55,59,62}}, RT[4] = {33,29,36,31};   // Am F C G
static void play() {
  for (const char *p = SCORE; *p; ) {
    // header: instrument, first bar, last bar, steps/bar, length, velocity, wobble rate, octave; then the pattern
    float h[8]; for (float &x : h) x = *p++-'0';
    const char *q = p; int n = 0; while (*p != '\n') p++, n++; p++;
    for (int i = 0; i < (h[cE]-h[cB])*h[cD]; i++) {
      int c = q[i%n], b = (int)(h[cB]+i/h[cD])%4, k = 1; if (c == '.' || c == '-') continue;
      while (q[(i+k)%n] == '-' && k < n) k++;
      int s = (int)((h[cB]+i/h[cD])*16*S16+.5f); float pan = sinf(i*2.1f);
      if (h[cI] >= NINS) hit(DR[(int)h[cI]-NINS], s, (c-'0')*h[cV]/64, pan*.25f);
      else { const Ins &I = IN[(int)h[cI]];
        note(I, s, (int)((k-1+h[cL]/4)*16/h[cD]*S16), (c >= 'a' ? RT[b]+c-'a' : c >= '@' ? c : CH[b][(c-'0')%3]+(c-'0')/3*12)+h[cO]*12-36, h[cV]/16, pan*I.pan, h[cR]); }
    }
  }
}
static void comb(const float *in, float *out) {                 // stereo Schroeder/Moorer; run twice so the tail wraps round the loop
  static const short C[8] = {1557,1617,1491,1422,1277,1356,1188,1116}, A[4] = {556,441,341,225};
  static float cb[2][8][3000], ab[2][4][700];
  for (int ch = 0; ch < 2; ch++) {
    float lp[8] = {};
    for (int j = 0; j < N*2; j++) { int i = j%N;
      float x = in[i*2+ch]*.05f + in[i*2+1-ch]*.015f, y = 0;
      for (int k = 0; k < 8; k++) { float &o = cb[ch][k][j%(C[k]*3/2+ch*29)]; y += o; lp[k] = o*.75f+lp[k]*.25f; o = x+lp[k]*.875f; }
      for (int k = 0; k < 4; k++) { float &o = ab[ch][k][j%(A[k]+ch*23)], z = o; o = y+z*.5f; y = z-y*.5f; }
      if (j >= N) out[i*2+ch] = y;
    }
  }
}
void synth(int16_t *pcm) {
  play();
  for (int j = 0; j < N*4; j++) {                              // echo: dotted eighth ping-pong, twice round the loop
    int i = j%(N*2), d = (i-(int)(S16*3)*2+N*2)%(N*2); ech[i] = busE[d]*(i&1?.6f:1)+ech[d^1]*.45f;
  }
  for (int i = 0; i < N*2; i++) { busM[i] += ech[i]*.8f; busR[i] += ech[i]*.25f; }
  comb(busR, mix_);
  int a = 41*16*S16, e = 42*16*S16;
  // what each 16th from bar 34 on does to the finished mix: digits stutter, u stutters ever faster, r backwards, h half speed, c crushed, q nothing at all
  static const char GL[] = "............hhqq" "............2.4." "........r...44uu" "..2...c...4.r.8." ".4..c.2.h.8.rcuu" "4.c.8.r.2.4.c.uu" "4c8r.2u8cr4.uuuu";
  float mute = 1; float lo[2] = {}, hi[2] = {}, l[2] = {}, l2[2] = {}; double pos = a;
  for (int i = 0; i < N*2; i++) { int c = i&1; float D = 1-duck[i/2]; mix_[i] = mix_[i]*(.4f+.6f*D) + busM[i]*D + busD[i]; }
  for (int i = 0; i < N; i++) {
    float u = cl((i-a)/(float)(e-a),0,1), f; if (i < a) {
      pos = i; mute = 1; int q = (int)(i/S16)-34*16, j = q;
      if (q >= 0) {
        char x = GL[q]; while (j && GL[j-1] == x) j--;
        double b = (34*16+j)*(double)S16, d = i-b;
        if (x < '9' && x > '0') pos = b+fmod(d, S16/(x-'0'));
        if (x == 'u') pos = b+fmod(d, S16/(4+(int)(d/S16*2)*4));
        if (x == 'r') pos = b+S16-d;
        if (x == 'h') pos = b+d/2;
        if (x == 'c') pos = i-i%14;
        if (x == 'q') mute = 0;
      }
    }
    int k = (int)pos; f = pos-k; pos += 1-.93f*u;                                // the last bar is swallowed: tape stop,
    float g = cl(1.1f*powf(1-u,1.6f)+.004f,0,1);                                 // closing filter, silence
    for (int c = 0; c < 2; c++) {
      float m = mix_[k*2+c]+(mix_[k*2+2+c]-mix_[k*2+c])*f;
      if (i > a) { l[c] += g*(m-l[c]); l2[c] += g*(l[c]-l2[c]); m = i < e ? (l2[c]*(1-u*u*.3f)+.5f*sinf(TAU*(48*(u-.35f*u*u))*1.875f)*sinf(3.14159f*u))*cl((1-u)*30,0,1) : i > 42.4f*16*S16 ? busM[i*2+c] : 0; }
      lo[c] += .023f*(m-lo[c]); hi[c] += .18f*(m-hi[c]); m = (m+.85f*(m-hi[c])-.32f*lo[c])*1.12f*mute;   // tilt: trim mud, add air
      pcm[i*2+c] = (int16_t)(cl(m/sqrtf(1+m*m*.55f)*.53f, -.985f, .985f)*32767);
    }
  }
}
