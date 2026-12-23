#define _GNU_SOURCE
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/syscall.h>
#include <GL/gl.h>
#include <GL/glx.h>
/* CAPT="f0 f1 f2 ..." frame numbers -> $OUT/%05d.ppm ;  CAPR="a b" -> raw rgb on $OUT (fifo/pipe) */
static int n=-1,cnt; static double L[4096]; static FILE*raw;
static double now(){struct timespec t;syscall(228,1,&t);return t.tv_sec+t.tv_nsec*1e-9;}static double cpu(){struct timespec t;syscall(228,2,&t);return t.tv_sec+t.tv_nsec*1e-9;}static double t0,c0;
static void init(void){t0=now();c0=cpu();char*c=getenv("CAPT");if(c){for(c=strtok(strdup(c)," ");c;c=strtok(0," "))L[cnt++]=atof(c);}else{int a,b;sscanf(getenv("CAPR"),"%d %d",&a,&b);for(;a<b;a++)L[cnt++]=a;raw=fopen(getenv("OUT"),"wb");}}
int clock_gettime(clockid_t c,struct timespec*t){if((unsigned long)__builtin_return_address(0)>0x20000000UL)return syscall(228,c,t);
 if(n<0)init();double v=n<0?0:L[n]/30;n++;t->tv_sec=v;t->tv_nsec=(v-(long)v)*1e9+.5;return 0;}
void glXSwapBuffers(Display*d,GLXDrawable w){static unsigned char p[1920*1080*3],q[1920*1080*3];glPixelStorei(GL_PACK_ALIGNMENT,1);GLint vp[4];glGetIntegerv(GL_VIEWPORT,vp);int W=vp[2],H=vp[3];glReadPixels(0,0,W,H,GL_RGB,GL_UNSIGNED_BYTE,p);
 for(int y=0;y<H;y++)memcpy(q+y*W*3,p+(H-1-y)*W*3,W*3);
 if(raw)fwrite(q,1,W*H*3,raw);else{char f[99];char h[99];sprintf(f,"%s/%05d.ppm",getenv("OUT"),(int)L[n-1]);sprintf(h,"%s.part",f);FILE*o=fopen(h,"wb");fprintf(o,"P6 %d %d 255\n",W,H);fwrite(q,1,W*H*3,o);fclose(o);rename(h,f);}
 if(getenv("TLOG")){FILE*l=fopen(getenv("TLOG"),"a");double a=now(),b=cpu();fprintf(l,"frame %d wall %.2f cpu %.2f\n",(int)L[n-1],a-t0,b-c0);t0=a;c0=b;fclose(l);}
 if(n==cnt){if(raw)fclose(raw);_exit(0);}}
#include <dlfcn.h>
void glRects(GLshort a,GLshort b,GLshort c,GLshort d){static void(*r)(GLshort,GLshort,GLshort,GLshort);if(!r)r=dlsym(RTLD_NEXT,"glRects");
 if(!getenv("PLOG")){r(a,b,c,d);return;}glFinish();double t=now();GLuint q;static GLint pr;glGetIntegerv(0x8B8D,&pr);r(a,b,c,d);glFinish();FILE*l=fopen(getenv("PLOG"),"a");fprintf(l,"%d prog %d %.2f\n",(int)L[n-1],pr,now()-t);fclose(l);}
