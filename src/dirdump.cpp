// evaluates the director for frames a..b and writes 24x14 RGBA32F each
#define GL_GLEXT_PROTOTYPES
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <GL/glx.h>
#include <GL/glext.h>
int main(int c,char**v_){Display*d=XOpenDisplay(0);int at[]={GLX_RGBA,GLX_DOUBLEBUFFER,0};auto v=glXChooseVisual(d,0,at);XSetWindowAttributes a;a.colormap=XCreateColormap(d,DefaultRootWindow(d),v->visual,0);a.border_pixel=0;
Window w=XCreateWindow(d,DefaultRootWindow(d),0,0,64,64,0,v->depth,1,v->visual,CWColormap|CWBorderPixel,&a);glXMakeCurrent(d,w,glXCreateContext(d,v,0,1));
static char b[99999];FILE*f=fopen("sh.bin","rb");fread(b,1,99999,f);const char*q=b,*s[13];for(auto&p:s){p=q;q+=strlen(q)+1;}
const char*k[2]={s[0],s[11]};GLuint p=glCreateShaderProgramv(GL_FRAGMENT_SHADER,2,k),fb,t;glGenFramebuffers(1,&fb);glGenTextures(1,&t);glBindTexture(GL_TEXTURE_2D,t);glTexImage2D(GL_TEXTURE_2D,0,GL_RGBA32F,24,14,0,GL_RGBA,GL_FLOAT,0);glBindFramebuffer(GL_FRAMEBUFFER,fb);glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,t,0);glViewport(0,0,24,14);glUseProgram(p);
FILE*o=fopen(v_[3],"wb");static float U[24*14*4];for(int i=atoi(v_[1]);i<atoi(v_[2]);i++){memset(U,0,sizeof U);U[0]=i/30.;glUniform4fv(0,24,U);glRects(-1,-1,1,1);glReadPixels(0,0,24,14,GL_RGBA,GL_FLOAT,U);fwrite(U,1,sizeof U,o);}}
