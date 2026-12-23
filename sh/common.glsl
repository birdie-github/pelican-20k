uniform vec4 U[24];
uniform sampler2D N,A,F;
out vec4 O;
#define T U[0].x
#define B U[0].y
#define KK U[0].z
#define AAP U[0].w
#define R U[1].xy
#define FADE U[1].z
#define RO U[2].xyz
#define FOV U[2].w
#define BP U[6].xyz
#define WH (U[10].x+BL)
#define WS U[10].y
#define FL U[10].z
#define PO U[10].w
#define GLS U[11].x
#define SCF U[11].y
#define HB U[11].w
#define TRV (U[16].x+BL)
#define Q U[17]
#define Q2 U[18]
const float PI=3.14159265;
float BL=0.;vec2 AP=vec2(0.); /* where in the shutter and in the lens this sample is */
mat2 rot(float a){float c=cos(a),s=sin(a);return mat2(c,-s,s,c);}
float h1(float n){return fract(sin(n*12.9898)*43758.5453);}
float h2(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
float n2(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);return textureLod(N,(i+f+.5)/256.,0.).y;}
float n3(vec3 x){vec3 i=floor(x),f=fract(x);f=f*f*(3.-2.*f);vec2 u=i.xy+vec2(37.,17.)*i.z+f.xy;vec2 g=textureLod(N,(u+.5)/256.,0.).yx;return mix(g.x,g.y,f.z);}
float fb2(vec2 p){float a=.5,s=0.;for(int i=0;i<5;i++){s+=a*n2(p);p=mat2(1.6,1.2,-1.2,1.6)*p;a*=.5;}return s;}
float fb3(vec3 p){float a=.5,s=0.;for(int i=0;i<4;i++){s+=a*n3(p);p=p.yzx*2.03+3.1;a*=.5;}return s;}
float fall(float r){float q=sqrt(r);return q*r/1.5+2.*q-log((q+1.)/(q-1.));} /* far-away clock time a freely falling thing still needs at radius r (rs = c = 1) */
vec2 u2(vec2 a,vec2 b){return a.x<b.x?a:b;}
float cap(vec3 p,vec3 a,vec3 b,float r){vec3 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.))-r;}
float con(vec3 p,vec3 a,vec3 b,float r,float s){vec3 q=p-a,d=b-a;float h=clamp(dot(q,d)/dot(d,d),0.,1.);return length(q-d*h)-mix(r,s,h);}
float ell(vec3 p,vec3 r){float k=length(p/r);return k*(k-1.)/length(p/(r*r));}
float sm(float a,float b,float k){float h=max(k-abs(a-b),0.)/k;return min(a,b)-h*h*k*.25;}
float bx(vec3 p,vec3 b,float r){p=abs(p)-b;return length(max(p,0.))+min(max(p.x,max(p.y,p.z)),0.)-r;}

/* ---- the pelican, the bicycle, and nothing else that matters ----
 materials: 1 feather 2 bill 3 pouch 4 eye 5 leg 6 paint 7 chrome 8 rubber 9 leather 10 dark feather 11 scarf 12 shades 13 lamp 14 skin */
vec2 bird(vec3 p){
  vec3 q=vec3(p.xy,abs(p.z));
  bool rt=p.z>0.;
  /* wheels (one evaluated, mirrored in x) */
  vec2 w=p.xy-vec2(p.x<0.?-1.5:1.5,1.);
  float r=length(w);
  vec2 d=vec2(length(vec2(r-.93,p.z))-.068,8.);
  d=u2(d,vec2(length(max(abs(vec2(r-.845,p.z))-vec2(.022,.03),0.))-.008,7.));
  float n=PI/9.,a=mod(atan(w.y,w.x)+WH,n)-n*.5;
  d=u2(d,vec2(max(length(vec2(r*sin(a),q.z-.1*(1.-r/.85)))-.009,r-.85),7.));
  d=u2(d,vec2(max(r-.065,q.z-.14),7.));
  d=u2(d,vec2(max(length(max(abs(vec2(r-1.07,p.z))-vec2(.004,.075),0.))-.01,(p.x<0.?-w.x*.35:w.x*.6)-w.y+.1),6.));
  /* frame */
  float f=cap(p,vec3(-.25,.95,0),vec3(-.62,2.2,0),.05);
  f=min(f,cap(p,vec3(-.25,.95,0),vec3(1.06,2.08,0),.06));
  f=min(f,cap(p,vec3(-.6,2.12,0),vec3(.98,2.36,0),.048));
  f=min(f,cap(p,vec3(1.1,1.98,0),vec3(.96,2.48,0),.07));
  f=min(f,cap(q,vec3(-.25,.95,.07),vec3(-1.5,1.,.13),.03));
  f=min(f,cap(q,vec3(-.6,2.1,.05),vec3(-1.5,1.,.13),.026));
  f=min(f,cap(q,vec3(1.1,2.,.1),vec3(1.24,1.55,.12),.036));
  f=min(f,cap(q,vec3(1.24,1.55,.12),vec3(1.5,1.,.13),.032));
  d=u2(d,vec2(f,6.));
  /* steel */
  f=cap(p,vec3(-.62,2.2,0),vec3(-.7,2.5,0),.032);
  f=min(f,cap(p,vec3(.96,2.48,0),vec3(.92,2.72,0),.035));
  f=min(f,cap(q,vec3(.92,2.72,0),vec3(.9,2.74,.46),.028));
  vec2 c=p.xy-vec2(-.25,.95);
  float cr=length(c);
  f=min(f,max(abs(cr-.24)-.035,abs(p.z-.14)-.012));
  vec3 pd=(rt?U[14]:U[15]).xyz;
  vec3 ab=vec3(-.25,.95,.2);
  f=min(f,cap(q,ab,vec3(pd.xy+vec2(0.,-.07),.2),.028));
  f=min(f,cap(q,vec3(-.25,.95,0),ab,.04));
  f=min(f,cap(p,vec3(-.25,1.2,.14),vec3(-1.5,1.09,.14),.013));
  f=min(f,cap(p,vec3(-.25,.7,.14),vec3(-1.5,.91,.14),.013));
  d=u2(d,vec2(f,7.));
  f=min(bx(q-vec3(pd.xy+vec2(0.,-.075),.34),vec3(.11,.018,.1),.01),cap(q,vec3(.9,2.74,.46),vec3(.6,2.68,.52),.042));
  f=min(f,sm(ell(p-vec3(-.82,2.55,0),vec3(.27,.085,.21)),cap(p,vec3(-.8,2.56,0),vec3(-.4,2.57,0),.055),.1));
  d=u2(d,vec2(f,9.));
  d=u2(d,vec2(con(p,vec3(1.08,2.34,0),vec3(1.24,2.34,0),.06,.11),13.));

  /* legs */
  vec3 kn=(rt?U[12]:U[13]).xyz;
  d=u2(d,vec2(min(con(q,kn,pd,.055,.04),ell(q-pd-vec3(.13,-.03,0.),vec3(.23,.035,.05+.09*clamp((p.x-pd.x)*3.,0.,1.)))),5.));
  /* body */
  vec3 e=p-vec3(-.42,3.24,0);
  e.xy=vec2(e.x*.9+e.y*.435,e.y*.9-e.x*.435);
  float b=ell(e,vec3(.98,.6,.55));
  b=sm(b,con(q,vec3(-.42,2.95,.27),kn,.26,.075),.2);
  float hb=HB;
  vec3 h=vec3(.62+hb*.5,4.9+hb*.3,0);
  b=sm(b,con(p,vec3(.15,3.5,0),vec3(.62,3.85,0),.4,.24),.3);
  b=sm(b,con(p,vec3(.62,3.85,0),vec3(.42+hb*.2,4.4,0),.23,.165),.15);
  b=sm(b,con(p,vec3(.42+hb*.2,4.4,0),h,.165,.16),.12);
  b=sm(b,ell(p-h-vec3(.1,.02,0),vec3(.29,.215,.205)),.12);
  b=sm(b,con(p,h+vec3(-.12,.08,0),h+vec3(-.45,.12+.03*sin(T*9.),0),.06,.008),.1);
  b=sm(b,con(p,h+vec3(-.13,0.,0),h+vec3(-.43,-.03+.03*sin(T*9.+1.),0),.06,.008),.1);
  /* tail */
  b=sm(b,ell(p-vec3(-1.42,2.86,0),vec3(.42,.07,.27)),.2);
  float bm=1.;
  /* wings: arms on the bars, or spread */
  float ar=1.-smoothstep(0.,.35,WS);
  if(ar>0.){
    float g=con(q,vec3(-.05,3.58,.4),vec3(.12,3.02,.74),.2*ar,.12*ar);
    g=min(g,con(q,vec3(.12,3.02,.74),vec3(.74,2.76,.53),.13*ar,.06*ar));
    vec3 z=q-vec3(-.55,3.18,.5);z.xy=vec2(z.x*.9+z.y*.42,z.y*.9-z.x*.42);
    g=sm(g,ell(z,vec3(.8,.36,.13)*ar),.12);
    if(g<b)bm=(p.x<-.75-.12*sin(p.y*30.))?10.:1.;
    b=sm(b,g,.05);
  }
  if(WS>.02){
    float z=(q.z-.25)/(3.2*WS),s=clamp(z,0.,1.);
    float y=3.62+FL*(s*s*1.5-.12)+.3*sin(s*PI)*(.6+.4*WS);
    float fx=.38+.42*sin(s*2.5)-1.*s*s;
    float fr=abs(fract(q.z*3.1)-.5);
    float ch=mix(1.15,.34,s*s*s)-.13*fr*(1.+s);
    vec2 v=vec2(p.x-fx+ch*.5,p.y-y+.12*(p.x-fx)*(p.x-fx));
    float th=.012+.055*(1.-s)*smoothstep(-.6,.5,v.x/ch)+.012*fr;
    float g=(length(max(vec3(abs(v.x)-ch*.5,abs(v.y)-th,abs(q.z-.25-1.6*WS)-1.6*WS),0.))-.015)*.62;
    if(g<b)bm=(s>.62||v.x<-ch*.12)?10.:1.;
    b=min(b,g);
  }
  d=u2(d,vec2(b,bm));
  /* bill */
  vec3 k=p-h-vec3(.3,0.,0);
  float ba=-.27+hb*.25;k.xy=rot(ba)*k.xy;
  float x=clamp(k.x/1.72,0.,1.);
  f=bx(k-vec3(.86,0.,0),vec3(.86,.035-.018*x+.03*(1.-x)*(1.-x),mix(.115,.06,x)),.02);
  f=min(f,cap(k,vec3(1.7,0.,0),vec3(1.77,-.09,0),.035));
  d=u2(d,vec2(f*.95,2.));
  float sg=PO*(1.+.12*sin(T*8.+k.x*3.));
  f=max(ell(k-vec3(.66,-.05,0),vec3(.8,.1+sg,.12+.05*PO)),k.y+.045);
  f=sm(f,cap(k,vec3(0.,-.07,0),vec3(1.64,-.07,0),.03),.05);
  d=u2(d,vec2(f*.9,3.));
  /* eye, skin, shades, scarf */
  vec3 ey=vec3(p.xy,q.z)-h-vec3(.2,.07,.165);
  d=u2(d,vec2(ell(ey,vec3(.1,.085,.04)),14.));
  d=u2(d,vec2(length(ey-vec3(.01,.0,.012))-.05,4.));
  if(GLS>.0){
    vec3 g=vec3(p.xy,q.z)-h-vec3(.06,.075+(1.-GLS)*2.2,0.);
    float v=ell(g,vec3(.37,.3,.262)),l=mix(.03,-.19,smoothstep(.08,.2,q.z))+.25*max(-g.x,0.),k=-g.x-.03;
    d=u2(d,vec2(max(abs(v)-.006,max(max(g.y-.15,l-g.y),k))*.8,12.));
    d=u2(d,vec2(min(max(abs(v)-.02,max(abs(g.y-.16)-.02,k))*.8,cap(g,vec3(0.,.13,.26),vec3(-.36,.08,.2),.022)),6.));
  }
  if(SCF>0.){
    vec3 s=p-vec3(.5,4.12,0);s.xy=rot(-.25)*s.xy;
    f=length(vec2(length(s.xz)-.2,s.y*.75))-.075;
    float l=clamp((.42-p.x)/1.9,0.,1.);
    vec3 v=p-vec3(0.,4.1+.18*sin(p.x*3.4+T*11.)*l+.1*l,.12+.22*sin(p.x*2.3+T*8.)*l);
    v.y+=v.z*.3;
    float g=length(max(vec3(abs(p.x+.53)-.95,abs(v.y)-.11-.05*l,abs(v.z)-.012),0.))-.012;
    d=u2(d,vec2(min(f,g*.6),11.));
  }
  return d;
}
vec3 bn(vec3 p,float e){
  vec3 n=vec3(0.);
  for(int i=0;i<4;i++){vec3 k=.5773*(2.*vec3(((i+3)>>1)&1,(i>>1)&1,i&1)-1.);n+=k*bird(p+k*e).x;}
  return normalize(n);
}
vec2 bbox(vec3 ro,vec3 rd){
  float z=mix(.95,3.6,step(.02,WS));
  vec3 c=vec3(.05,2.6+(z>1.?.4:0.),0),b=vec3(2.65,2.72+(z>1.?.5:0.),z);
  vec3 m=1./rd,n=m*(ro-c),k=abs(m)*b,a=-n-k,e=-n+k;
  return vec2(max(max(a.x,a.y),a.z),min(min(e.x,e.y),e.z));
}
/* returns t, material (0 = miss), nearest miss distance */
vec3 march(vec3 ro,vec3 rd,float mx,int st){
  vec2 b=bbox(ro,rd);
  float t=max(b.x,0.),e=min(b.y,mx),m=0.,nr=9.;
  if(t<e)for(int i=0;i<st;i++){
    vec2 d=bird(ro+rd*t);
    nr=min(nr,d.x);
    if(d.x<.0009*t){m=d.y;break;}
    t+=d.x;
    if(t>e)break;
  }
  return vec3(t,m,nr);
}
float shad(vec3 ro,vec3 rd,float k,int st){
  vec2 b=bbox(ro,rd);
  float t=max(b.x,.03),s=1.;
  if(t<b.y)for(int i=0;i<st;i++){
    float d=bird(ro+rd*t).x;
    s=min(s,k*d/t);
    t+=clamp(d,.03,.5);
    if(s<.02||t>b.y)break;
  }
  s=clamp(s,0.,1.);return s*s*(3.-2.*s);
}
float occ(vec3 p,vec3 n){
  float o=0.;for(int i=1;i<4;i++){float h=.09*float(i*i);o+=max(h-bird(p+n*h).x,0.)/h*.33;}
  return clamp(1.-o,0.,1.);
}
/* world <-> bike */
vec3 toB(vec3 v){return vec3(dot(v,U[7].xyz),dot(v,U[8].xyz),dot(v,U[9].xyz));}
vec3 toW(vec3 v){return U[7].xyz*v.x+U[8].xyz*v.y+U[9].xyz*v.z;}
/* albedo + feather bump. g = gloss, rf = mirror */
vec3 mat(float m,vec3 p,inout vec3 n,out float g,out float rf){
  g=.15;rf=0.;
  vec3 c=vec3(1.);
  if(m<1.5||(m>9.5&&m<10.5)){
    vec2 u=vec2(p.x*.9+p.y*.435,p.y*.9-p.x*.435)*vec2(7.,9.);
    if(WS>.02&&abs(p.z)>.6)u=vec2(p.z*3.1+.5,p.x*3.);
    float ro=floor(u.x);u.y+=mod(ro,2.)*.5;
    vec2 f=fract(u)-.5;
    float e=smoothstep(.1,.5,length(f*vec2(.8,1.)+vec2(.22,0.)));
    float hd=smoothstep(4.05,4.5,p.y);
    e*=1.-hd;
    n=normalize(n+vec3(-f.x*.3,f.y*.25,f.y*.12)*(1.-hd)+(n3(p*vec3(40.,60.,40.))-.5)*.25);
    c=m<5.?mix(vec3(.93,.92,.89),vec3(.66,.65,.67),e*.7):mix(vec3(.05,.05,.06),vec3(.015),e);
    c=mix(c,vec3(.98,.86,.55),hd*.55*step(m,5.));
    if(m<5.)c*=mix(vec3(1.),vec3(1.,.93,.86),smoothstep(3.3,2.6,p.y));
    g=.1;
  }else if(m<2.5){c=mix(vec3(1.,.55,.1),vec3(.95,.7,.42),smoothstep(.02,.0,abs(p.z)-.03));g=.7;}
  else if(m<3.5){vec2 fo=rot(HB*.25)*(p.xy-vec2(.92,4.9)-HB*vec2(.5,.3));c=vec3(1.,.42,.1)*(.8+.2*sin(fo.x*9.+fo.y*46.+1.2));g=.6;} /* folds ride along with the bill */
  else if(m<4.5){c=vec3(.012);g=3.;rf=.12;}
  else if(m<5.5){c=vec3(1.,.4,.06);g=.4;}
  else if(m<6.5){c=U[19].xyz;g=2.;rf=.12;}
  else if(m<7.5){c=vec3(.7,.72,.75);g=2.;rf=.6;}
  else if(m<8.5){c=vec3(.025);n=normalize(n+vec3(0.,0.,.4*sin(atan(p.y-1.,p.x+(p.x<0.?1.5:-1.5))*90.+WH*90.)));g=.15;}
  else if(m<9.5){c=vec3(.34,.13,.05);g=.5;}
  else if(m<11.5){c=vec3(.85,.03,.05);g=.1;}
  else if(m<12.5){c=.5+.5*cos(6.2831*(p.y*1.8+n.y*.3-n.x*.3+vec3(.85,.33,.62)));g=4.;rf=.3;}
  else if(m<13.5){c=vec3(1.,.95,.75);g=1.;}
  else {c=vec3(1.,.72,.3);g=.4;}
  return c;
}
vec4 render(vec2 fc);
vec3 ray(vec2 fc){vec2 u=(2.*fc-R)/R.y;return normalize(U[3].xyz*u.x+U[4].xyz*u.y+U[5].xyz*FOV);}
/* overlapping plumage: rows of rounded feathers pointing at the tail, small and downy up the neck. returns shade, bends the normal */
float plume(vec3 p,inout vec3 n){
  float k=smoothstep(3.5,4.5,p.y),b=0.;
  vec2 u=vec2(mix(p.x*.9+p.y*.435,p.y,k),p.y*.9-p.x*.435+abs(p.z)*.8);
  if(WS>.02&&abs(p.z)>.6)u=vec2(p.x*.8,p.z*1.7);
  u=mix(vec2(6.,7.5),vec2(17.,15.),k)*(u+.05*vec2(n2(p.xy*3.),n2(p.yz*3.+9.)));
  float sh=1.,o=1.;
  for(int i=2;i>=0;i--){
    float r=floor(u.x)+float(i),s=(r-u.x)/2.,y=u.y+.5*mod(r,2.)+.3*h1(r),id=floor(y);y=fract(y)-.5;
    float e=.62*sqrt(max(1.-s*s*1.02,0.))-abs(y);
    if(s>-.01&&(e>0.||i==0)){
      float q=n2(vec2(s*5.+id*7.,(y+sign(y)*s*.35)*34.));
      o=sh*(.8+.13*h2(vec2(r,id))+.3*q-.14*s*s)*mix(.86,1.,smoothstep(0.,.12,e+.12*q));
      b=y;n=normalize(n+(1.-k*.7)*vec3(-.16*s,.34*y+.3*(q-.5),.2*y*sign(p.z)));break;}
    sh=min(sh,.72+.28*smoothstep(0.,-.35,e));
  }
  return o;
}
void skin(float m,vec3 p,inout vec3 n,inout vec3 a,inout float g){
    if(m<1.5||m>9.5&&m<10.5){float f=plume(p,n);a=m<2.?mix(vec3(1.,.97,.92),vec3(1.,.86,.62),smoothstep(4.3,4.8,p.y)*.35)*f:vec3(.035,.032,.035)*(f+.4);}
    if(m==2.||m==3.){float k=fb2(vec2(p.x*2.+p.y*.6,p.y*22.+p.x*5.)),x=smoothstep(2.9,.9,p.x);
      a=m==2.?mix(vec3(1.,.72,.2),vec3(1.,.45,.12),x*.6)*(.75+.6*k):mix(vec3(.95,.5,.13),vec3(.9,.3,.09),x)*(.6+.7*k)*mix(1.,.9,smoothstep(.5,.7,n2(p.xy*vec2(5.,9.)+k*3.)));g=.35;}
}
/* sunlight leaking through thin parts, 0 to 1 */
float leak(vec3 p,vec3 l,vec3 n){return smoothstep(-.09,.12,bird(p+l*.2).x)*smoothstep(.5,-.3,dot(n,l));}
