#define GL_GLEXT_PROTOTYPES
#include <cstdio>
#include <cstring>
#include <X11/Xlib.h>
#include <X11/Xutil.h>
#include <GL/glx.h>
#include <GL/glext.h>
int main(){Display*d=XOpenDisplay(0);int at[]={GLX_RGBA,GLX_DOUBLEBUFFER,0};auto v=glXChooseVisual(d,0,at);XSetWindowAttributes a;a.colormap=XCreateColormap(d,DefaultRootWindow(d),v->visual,0);a.border_pixel=0;
Window w=XCreateWindow(d,DefaultRootWindow(d),0,0,64,64,0,v->depth,1,v->visual,CWColormap|CWBorderPixel,&a);glXMakeCurrent(d,w,glXCreateContext(d,v,0,1));
static char b[99999];FILE*f=fopen("sh.bin","rb");fread(b,1,99999,f);const char*q=b,*s[13];for(auto&p:s){p=q;q+=strlen(q)+1;}
int bad=0;for(int i=0;i<10;i++){const char*k[3]={s[0],i<9?s[i+1]:s[11],i<7?s[10]:""};GLuint p=glCreateShaderProgramv(GL_FRAGMENT_SHADER,3,k);GLint ok;glGetProgramiv(p,GL_LINK_STATUS,&ok);if(!ok){static char l[4000];glGetProgramInfoLog(p,4000,0,l);printf("prog %d: %.900s\n",i,l);bad=1;}}
puts(bad?"SHADERS BAD":"shaders ok");return bad;}
