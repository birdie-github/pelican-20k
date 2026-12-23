// h1(-512..511) as Mesa evaluates it -> web/h1.json, so the browser plants its palms in the same places
#define GL_GLEXT_PROTOTYPES
#include <cstdio>
#include <X11/Xlib.h>
#include <GL/glx.h>
#include <GL/glext.h>
int main(){Display*d=XOpenDisplay(0);int at[]={GLX_RGBA,0};auto v=glXChooseVisual(d,0,at);XSetWindowAttributes a;a.colormap=XCreateColormap(d,DefaultRootWindow(d),v->visual,0);a.border_pixel=0;
Window w=XCreateWindow(d,DefaultRootWindow(d),0,0,64,64,0,v->depth,1,v->visual,CWColormap|CWBorderPixel,&a);glXMakeCurrent(d,w,glXCreateContext(d,v,0,1));
const char*s="#version 430\nout vec4 O;float h1(float n){return fract(sin(n*12.9898)*43758.5453);}void main(){O=vec4(h1(floor(gl_FragCoord.x)-512.));}";GLuint p=glCreateShaderProgramv(GL_FRAGMENT_SHADER,1,&s),fb,t;
glGenFramebuffers(1,&fb);glGenTextures(1,&t);glBindTexture(GL_TEXTURE_2D,t);glTexImage2D(GL_TEXTURE_2D,0,GL_R32F,1024,1,0,GL_RED,GL_FLOAT,0);glBindFramebuffer(GL_FRAMEBUFFER,fb);glFramebufferTexture2D(GL_FRAMEBUFFER,GL_COLOR_ATTACHMENT0,GL_TEXTURE_2D,t,0);glViewport(0,0,1024,1);glUseProgram(p);glRects(-1,-1,1,1);
static float o[1024];glReadPixels(0,0,1024,1,GL_RED,GL_FLOAT,o);printf("[");for(int i=0;i<1024;i++)printf(i?",%.7g":"%.7g",o[i]);printf("]");}
