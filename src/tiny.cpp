// PELICAN: the player. Opens a window, plays the music, draws whatever moment the clock says.
#define GL_GLEXT_PROTOTYPES
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <cmath>
#include <cstdint>
#include <initializer_list>
#include <pthread.h>
#include <time.h>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <GL/gl.h>
#include <GL/glext.h>
#include <GL/glx.h>
#include <link.h>
#ifndef PREVIEW
#define PREVIEW 0   // preview builds: small, no anti-aliasing
#endif
#ifndef PW
#define PW 1920
#endif
enum { SR = 44100, W = PW, H = PW*9/16 };
#include "synth_d.inc"
extern const char SH[]; extern const uint8_t G[][5];
asm(".pushsection .rodata\nG: .incbin \"font.bin\"\n.globl LIBS\nLIBS: .asciz \"libGL.so.1\"\n.asciz \"libX11.so.6\"\n.asciz \"libm.so.6\"\n.asciz \"libc.so.6\"\n"
  ".globl HT\nHT: .incbin \"imports.bin\"\nHTE:\n.section .shz,\"a\"\nSH: .incbin \"sh.bin\"\n.popsection");
static uint8_t fontTex[24*1024];
static void text(uint8_t *o, const char *s) {
  for (; *s; s++, o += 6) for (int i = 0; i < 40; i++) o[i%8*1024+i/8] = -(G[*s-32][i/8] >> i%8 & 1);
}

struct Target { GLuint fb, tex, rb; int w, h; };
static Target tg[6];                                   // A, B, bloom, 160x90, 320x180
static GLuint prog[10], tx[2];
static uint8_t nz[256*256*4];
static int16_t pcm[N*2];
static void bind(int u, GLuint t) { glActiveTexture(GL_TEXTURE0+u); glBindTexture(GL_TEXTURE_2D, t); }
static void par(int mag, int mn) {
  glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, mag); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, mn);
}
static void draw(int p, float (*U)[4], GLuint fb, int w, int h) {
  glBindFramebuffer(GL_FRAMEBUFFER, fb); glViewport(0, 0, w, h);
  U[1][0] = w; U[1][1] = h;
  glUseProgram(prog[p]); glUniform4fv(0, 24, U[0]); glRects(-1, -1, 1, 1);
}
static void *feed(void*) { FILE *p = popen("pacat||aplay -fcd||cat>/dev/null", "w"); for (;;) fwrite(pcm, 4, N, p); }
// Imports without symbol tables: walk every loaded library, hash each exported name, fill the matching GOT slot.
extern const char HT[], HTE[]; extern "C" void *GOT0[];
static void imports() {
  for (link_map *l = ((r_debug*)_DYNAMIC[0].d_un.d_ptr)->r_map->l_next; (l = l->l_next);) {      // skips us and the vdso
    ElfW(Sym) *y; const char *str;
    for (ElfW(Dyn) *d = l->l_ld; d->d_tag; d++) { if (d->d_tag == DT_STRTAB) str = (char*)d->d_un.d_ptr; if (d->d_tag == DT_SYMTAB) y = (ElfW(Sym)*)d->d_un.d_ptr; }
    for (; (char*)y < str; y++) {
      uint32_t h = 0; for (const char *n = str + y->st_name; *n; n++) h = (h ^ *n)*0x2F0B4C00 + (h>>9);
      void **g = GOT0;
      for (const char *q = HT; q < HTE; q += 3, g++) if (!*g && y->st_value && (*(uint32_t*)q ^ h) << 8 == 0) {
        *g = (void*)(l->l_addr + y->st_value);
        if ((y->st_info & 15) == STT_GNU_IFUNC) *g = ((void*(*)())*g)();
      }
    }
  }
}
static void go() {
  imports();
  Display *d = XOpenDisplay(0);
  static int at[] = {GLX_RGBA, GLX_DOUBLEBUFFER, 0};
  XVisualInfo *v = glXChooseVisual(d, 0, at);
  Window root = DefaultRootWindow(d);
  XSetWindowAttributes a; a.colormap = XCreateColormap(d, root, v->visual, 0); a.event_mask = KeyPressMask; a.border_pixel = 0;
  Window w = XCreateWindow(d, root, 0, 0, W, H, 0, v->depth, InputOutput, v->visual, CWColormap|CWEventMask|CWBorderPixel, &a);
  XMapWindow(d, w);
  glXMakeCurrent(d, w, glXCreateContext(d, v, 0, 1));
  synth(pcm);
  const char *s[13], *q = SH;
  for (auto &p : s) { p = q; q += strlen(q)+1; }
  s[12] = s[11]; s[11] = ""; // director last
  for (int i = 0; i < 10; i++) { const char *k[3] = {s[0], s[i < 9 ? i+1 : 12], s[i < 7 ? 10 : 11]}; prog[i] = glCreateShaderProgramv(GL_FRAGMENT_SHADER, 3, k); }
  uint32_t x = 1;
  for (int i = 0; i < 65536; i++) { x ^= x<<13; x ^= x>>17; x ^= x<<5; nz[i*4+1] = x>>11; }
  for (int i = 0; i < 65536; i++) nz[i*4] = nz[(((i>>8)+17&255)*256+(i+37&255))*4+1];
  glGenTextures(2, tx);
  bind(0, tx[0]); glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 256, 256, 0, GL_RGBA, GL_UNSIGNED_BYTE, nz); par(GL_LINEAR, GL_LINEAR);
  text(fontTex+8192, "*** PELICAN.EXE *** 0% TEXTURES 0% MODELS 100% PELICAN ... GREETINGS TO EVERY BIRD ON A BIKE ...");
  text(fontTex+16384, " .:-=+*#%@0173$&?XZ~");
  bind(2, tx[1]); glTexImage2D(GL_TEXTURE_2D, 0, GL_R8, 1024, 24, 0, GL_RED, GL_UNSIGNED_BYTE, fontTex); par(GL_NEAREST, GL_NEAREST);
  glActiveTexture(GL_TEXTURE1);
  static const short dim[6][2] = {{W,H},{W,H},{W/4,H/4},{160,90},{320,180},{24,14}};
  for (int i = 0; i < 6; i++) {
    Target &t = tg[i]; t.w = dim[i][0]; t.h = dim[i][1];
    glGenFramebuffers(1, &t.fb); glGenTextures(1, &t.tex); glGenRenderbuffers(1, &t.rb);
    glBindTexture(GL_TEXTURE_2D, t.tex); glTexImage2D(GL_TEXTURE_2D, 0, i < 5 ? GL_RGBA16F : GL_RGBA32F, t.w, t.h, 0, GL_RGBA, GL_FLOAT, 0);
    if (i > 2) par(GL_NEAREST, GL_NEAREST_MIPMAP_NEAREST); else par(GL_LINEAR, GL_LINEAR_MIPMAP_LINEAR);
    glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_S, GL_CLAMP_TO_EDGE); glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_WRAP_T, GL_CLAMP_TO_EDGE);
    glGenerateMipmap(GL_TEXTURE_2D);
    glBindFramebuffer(GL_FRAMEBUFFER, t.fb); glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, t.tex, 0);
    glBindRenderbuffer(GL_RENDERBUFFER, t.rb); glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH24_STENCIL8, t.w, t.h);
    glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_STENCIL_ATTACHMENT, GL_RENDERBUFFER, t.rb);
  }
  pthread_t th; pthread_create(&th, 0, feed, 0);
  timespec t0, t1; clock_gettime(CLOCK_MONOTONIC, &t0);
  XEvent e; static float U[24][4];
  do {
    clock_gettime(CLOCK_MONOTONIC, &t1);
    U[0][0] = fmod(t1.tv_sec-t0.tv_sec + (t1.tv_nsec-t0.tv_nsec)*1e-9, 82.5);
    draw(9, U, tg[5].fb, 24, 14); glReadPixels(0, 0, 24, 1, GL_RGBA, GL_FLOAT, U);
    int sc = U[23][1]; Target *src = &tg[(int)U[23][2]];
    bind(3, tg[5].tex); bind(1, tg[1].tex);
    draw(sc, U, src->fb, src->w, src->h);
    if (sc > 1) {
      glBindFramebuffer(GL_DRAW_FRAMEBUFFER, tg[1].fb);
      glBlitFramebuffer(0,0,W,H,0,0,W,H,GL_COLOR_BUFFER_BIT,GL_NEAREST);
      glClear(GL_STENCIL_BUFFER_BIT); glBindTexture(GL_TEXTURE_2D, tg[0].tex); glEnable(GL_STENCIL_TEST);
      for (int i = 1; i < (PREVIEW ? 1 : 3); i++) {
        glColorMask(i-1,i-1,i-1,i-1); glStencilFunc(i < 2 ? GL_ALWAYS : GL_EQUAL,1,255); glStencilOp(GL_KEEP,GL_KEEP,GL_REPLACE);
        U[0][3] = i; draw(sc, U, tg[1].fb, W, H);
      }
      glDisable(GL_STENCIL_TEST); src = &tg[1];
    }
    glBindTexture(GL_TEXTURE_2D, src->tex); glGenerateMipmap(GL_TEXTURE_2D);
    U[21][0] = src->w; U[21][1] = src->h;
    draw(7, U, tg[2].fb, W/4, H/4);
    bind(3, tg[2].tex);
    draw(8, U, 0, W, H);
    glXSwapBuffers(d, w);
  } while (!XCheckTypedEvent(d, KeyPress, &e));
}
extern "C" __attribute__((naked, used, externally_visible)) void _start() { asm("call *%0\n mov $231,%%eax\n syscall"::"r"(go)); }
