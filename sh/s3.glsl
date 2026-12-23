/* act IV: golden hour */
#define L U[18].xyz
#define SUN vec3(3.1,1.95,1.02)
vec3 sky(vec3 d,int o){
  float y=max(d.y,0.),s=max(dot(d,L),0.);
  vec3 c=mix(vec3(1.05,.52,.24),vec3(.42,.5,.66),smoothstep(0.,.22,y));
  c=mix(c,vec3(.08,.22,.47),smoothstep(.1,.8,y));
  c+=vec3(1.,.5,.18)*(.55*pow(s,6.)+.5*pow(s,40.));
  c+=vec3(1.,.9,.7)*(9.*smoothstep(.9988,.9993,s)+1.2*pow(s,500.));
  if(o>0){
    vec2 u=d.xz/(y+.09)*.75+vec2(TRV*.006+T*.02,0.);
    float f=fb2(u*vec2(.8,1.4)+fb2(u*.7)*.9);
    float e=fb2((u+normalize(L.xz)*-.22)*vec2(.8,1.4)+fb2(u*.7)*.9);
    float a=smoothstep(.42,.72,f)*smoothstep(.0,.12,y);
    vec3 k=mix(vec3(1.7,.95,.55),vec3(.46,.41,.47),clamp((e-.3)*2.4,0.,1.));
    c=mix(c,k*(1.+1.5*pow(s,8.)),a*.88);
  }
  if(o>1){
    float x=atan(d.x,-d.z);
    for(int i=0;i<3;i++){float fi=float(i);
      float h=(.1-.027*fi)*pow(n2(vec2(x*(3.+fi*2.)+fi*7.+TRV*.0012*(1.+fi),fi)),1.6)*1.7+.012*n2(vec2(x*40.+TRV*.0012*(1.+fi)*10.,fi))-.004;
      h*=smoothstep(.0,.5,abs(x-.35)+fi*.03);
      c=mix(c,mix(vec3(.85,.5,.38),vec3(.32,.25,.36),.25+fi*.25)*(1.+.7*pow(s,5.)),smoothstep(.0015,-.0015,d.y-h));}
  }
  return c;
}
vec2 cell(float x){float i=floor(x/13.);return vec2(i,h1(i));}
vec2 env(vec3 p){
  p.x+=TRV;
  vec3 q=p;
  /* fence */
  q.x=mod(p.x,3.2)-1.6;q.z+=3.1;
  vec2 d=vec2(length(max(abs(q-vec3(0,.5,0))-vec3(.075,.55,.075),0.))-.015,1.);
  float sag=.1*(1.-q.x*q.x/2.56);
  d=u2(d,vec2(min(length(q.yz-vec2(.62-sag*-1.+.1-.2,0.)),length(q.yz-vec2(.92+sag-.1,0.)))-.022,2.));
  /* palms */
  vec2 c=cell(p.x);
  q=p-vec3(c.x*13.+4.+5.*c.y,0.,-5.1-1.1*fract(c.y*7.));
  float H=5.4+2.*fract(c.y*13.),y=clamp(q.y/H,0.,1.);
  q.x-=(c.y-.4)*2.6*y*y+.12*sin(T*1.6+c.y*9.)*y*y;
  d=u2(d,vec2((length(q.xz)-.2+.07*y-.02*abs(fract(q.y*3.)-.5)-.1*exp(-q.y*3.))*.8+max(q.y-H,0.),3.));
  q.y-=H;
  float r=length(q.xz),a=atan(q.z,q.x)+c.y*6.,k=2.*PI/9.,id=floor(a/k);a=mod(a,k)-k*.5;
  float w=abs(r*sin(a)),lh=.75*r-(.27+.05*h1(id))*r*r+.05*sin(T*3.+id*2.);
  float le=max(max(abs(q.y-lh+w*.7)-.018,w-.42*sin(clamp(r/3.1,0.,1.)*3.)*(.72+.28*step(.35,fract(r*7.+w*4.)))),r-3.1)*.5;
  d=u2(d,vec2(le,4.));
  d=u2(d,vec2(length(vec3(abs(q.x)-.16,q.y+.12,abs(q.z)-.16))-.13,5.));
  return d;
}
vec2 emarch(vec3 ro,vec3 rd,float mx,int st){
  float a=(-7.8-ro.z)/rd.z,b=(-2.-ro.z)/rd.z,t=max(min(a,b),0.),e=min(max(a,b),mx);
  a=(10.-ro.y)/rd.y;b=(-.1-ro.y)/rd.y;t=max(t,min(a,b));e=min(e,max(a,b));
  e=min(e,95.);
  float m=0.;
  if(t<e)for(int i=0;i<st;i++){vec2 d=env(ro+rd*t);if(d.x<.0014*t){m=d.y;break;}t+=d.x;if(t>e)break;}
  return vec2(t,m);
}
float dens(vec3 p){
  p.x+=TRV*1.;
  float h=(p.y-13.)/13.;
  float f=n3(p*.085)*.6+n3(p*.21+7.)*.3+n3(p*.6+3.)*.15+n3(p*1.7)*.07;
  return clamp((f-.6+Q.y)*5.,0.,1.)*smoothstep(0.,.15,h)*smoothstep(1.,.55,h);
}
vec4 render(vec2 fc){
  vec3 rd=ray(fc),ro=RO,c;
  float F=dot(BP+vec3(.4,3.3,0.)-ro,U[5].xyz);
  vec3 ls=(U[3].xyz*AP.x+U[4].xyz*AP.y)*.055;
  rd=normalize(rd*F/dot(rd,U[5].xyz)-ls);ro+=ls;
  vec3 lo=toB(ro-BP),ld=toB(rd),lL=toB(L);
  float t=1e4;
  vec3 h=march(lo,ld,99.,100);
  if(h.y>0.)t=h.x;
  bool low=Q.x<.5;
  vec2 e=emarch(ro,rd,t,low?90:50);
  if(e.y>0.){t=e.x;h.y=0.;}
  vec3 n;
  float fog=1.;
  if(h.y>0.){
    vec3 p=lo+ld*t;n=bn(p,.0025);
    vec3 n0=n;float g,rf;
    vec3 a=mat(h.y,p,n,g,rf);
    float s=shad(p+n0*.02,lL,14.,26),o=occ(p,n0);
    vec3 W=toW(n);
    bool fe=h.y<1.5||h.y>9.5&&h.y<10.5;
    if(fe)n=n0;skin(h.y,p,n,a,g);
    W=toW(n);
    float df=max(dot(n,lL),0.)*s,wr=max(dot(n,lL)*.5+.5,0.);
    /* sky from above, sunlit grass and road from below, and light leaking through whatever is thin */
    vec3 am=mix(vec3(.4,.33,.16)*(.6+.4*smoothstep(3.5,0.,p.y)),vec3(.4,.52,.78),smoothstep(-.7,.8,W.y))+vec3(.5,.3,.17)*wr*wr;
    c=a*(SUN*1.25*df+am*o*mix(o,1.,.4));
    float le=leak(p,lL,n0);
    if(h.y==3.)le=.35+.65*le;
    if(fe||h.y==3.||h.y==11.)c+=SUN*le*(h.y==3.?vec3(1.,.28,.05)*.6:h.y==11.?a*.16:a*vec3(.6,.42,.28));
    if(fe)c+=a*SUN*.5*pow(max(dot(ld,lL),0.),2.)*pow(max(1.-abs(dot(n0,ld)),0.),2.);
    vec3 rr=reflect(rd,W);
    float fr=pow(clamp(1.-dot(-ld,n),0.,1.),4.);
    c=mix(c,sky(rr,0)*(rr.y<0.?.35:1.)*(h.y>6.5&&h.y<7.5?vec3(.9):vec3(1.)),clamp(rf+fr*.45*min(g,1.),0.,1.)*o);
    c+=SUN*s*g*pow(max(dot(reflect(ld,n),lL),0.),h.y>3.5&&h.y<4.5?200.:50.)*.8;
    if(fe)c+=sky(rd,0)*.18*fr*o;
    if(h.y==13.)c=vec3(2.6,2.3,1.6);
  }else if(e.y>0.){
    vec3 p=ro+rd*t;
    vec2 k=vec2(.004+.0006*t,0.);
    n=normalize(vec3(env(p+k.xyy).x-env(p-k.xyy).x,env(p+k.yxy).x-env(p-k.yxy).x,env(p+k.yyx).x-env(p-k.yyx).x));
    vec3 a=e.y<1.5?vec3(.5,.36,.24)*(.7+.5*n3(vec3((p.x+TRV)*30.,p.y*4.,p.z*30.))):e.y<2.5?vec3(.6,.5,.36):e.y<3.5?vec3(.3,.2,.13)*(.6+.6*fract(p.y*3.)):e.y<4.5?vec3(.13,.26,.05):vec3(.25,.12,.04);
    c=a*(SUN*max(dot(n,L),0.)+mix(vec3(.5,.3,.18),vec3(.42,.5,.72),n.y*.5+.5)*.8);
    if(e.y==4.)c+=vec3(.4,.5,.05)*.7*pow(max(dot(rd,L),0.),3.);
  }else if(rd.y<0.){
    t=-ro.y/rd.y;
    vec3 p=ro+rd*t;
    if(p.z>-6.8||rd.z>0.){
      vec2 w=vec2(p.x+TRV,p.z);
      float az=abs(w.y),fd=exp(-t*.03);
      vec3 gr=mix(vec3(.17,.23,.05),vec3(.42,.36,.12),n2(w*vec2(.5,.9))*.7+.3*n2(w*9.));
      gr*=.55+.75*n2(w*vec2(16.,7.))*fd+.3*(1.-fd);
      vec3 rc=vec3(.2,.185,.19)*(.78+.3*n2(w*vec2(1.,3.))+.34*(n2(w*46.)-.5)*fd);
      float ln=smoothstep(.07,.05,abs(az-2.05))+smoothstep(.06,.045,abs(w.y+.95))*step(fract(w.x/5.),.55);
      rc=mix(rc,vec3(.85,.8,.68),clamp(ln,0.,1.)*(.65+.35*n2(w*20.)));
      float ed=smoothstep(2.35,2.5,az+.22*n2(w*4.));
      vec3 a=mix(rc,gr,ed);
      a=mix(a,vec3(.75,.58,.36),smoothstep(-5.6,-6.7,w.y+n2(w*.8)*1.));
      float s=1.;
      s=min(s,shad(lo+ld*t+lL*.002,lL,7.,26));
      vec2 es=emarch(p+vec3(0.,.02,0.),L,60.,26);
      s*=es.y>0.?.12:1.;
      n=normalize(vec3((n2(w*7.)-.5)*.5*ed,1.,(n2(w*7.+9.)-.5)*.5*ed));
      c=a*(SUN*max(dot(n,L),0.)*1.25*s+vec3(.4,.46,.62)*.8);
      c+=(1.-ed)*s*SUN*.1*pow(max(dot(reflect(rd,vec3(0,1,0)),L),0.),6.);
    }else{
      /* beach slope, then ocean at y=-3 */
      float ts=(-6.8-ro.z+ro.y*0.-(ro.y)*0.)/rd.z;
      vec3 sn=normalize(vec3(0.,1.,-.55));
      ts=dot(vec3(0.,0.,-6.8)-ro,sn)/dot(rd,sn);
      float to=(-3.-ro.y)/rd.y;
      vec3 q=ro+rd*to;
      t=to;
      bool sand=dot(rd,sn)<0.&&ts<to&&ts>0.;
      if(sand){
        t=ts;p=ro+rd*t;vec2 w=vec2(p.x+TRV,p.z);
        c=vec3(.78,.6,.4)*(.85+.25*n2(w*2.)+.1*n2(w*30.))*(SUN*max(dot(sn,L),0.)*.9+vec3(.4,.45,.6));
      }else{
        vec2 w=vec2(q.x+TRV,q.z);
        float k=1./(1.+to*.02);
        vec2 g=vec2(0.);float am=.3,fq=.7;
        for(int i=0;i<5;i++){vec2 u=w*fq+vec2(T*(.8+.3*float(i)),T*.5)*(mod(float(i),2.)*2.-1.);
          g+=am*(vec2(n2(u),n2(u+vec2(17.3,9.1)))-.5);w=rot(.9)*w;fq*=2.1;am*=mix(.62,.8,k);}
        g*=mix(.25,1.,k);
        n=normalize(vec3(g.x*.55,1.,g.y*.55));
        vec3 rr=reflect(rd,n);rr.y=abs(rr.y)+.01;
        float fr=.03+.97*pow(1.-max(dot(-rd,n),0.),5.);
        c=mix(vec3(.0,.13,.17)+vec3(.0,.1,.08)*smoothstep(-40.,-12.,q.z),sky(rr,0),min(fr*.85+.05,1.));
        c+=vec3(3.,1.7,.7)*2.2*pow(max(dot(rr,L),0.),mix(60.,260.,k));
        float sh=-12.3-q.z+1.2*sin(q.x*.13+TRV*.13+T*.6)+1.6*n2(vec2((q.x+TRV)*.5,T*.3));
        float fm=smoothstep(.5,.75,n2(vec2((q.x+TRV)*3.,q.z*4.+T))*.6+.5*exp(-abs(sh)*1.4)+.4*exp(-abs(sh-5.-sin(T*.7))*1.6));
        c=mix(c,vec3(1.35,1.1,.95),fm*smoothstep(30.,5.,sh));
      }
    }
    fog=exp(-t*.0035);
    c=mix(sky(normalize(vec3(rd.x,.015,rd.z)),0),c,fog);
  }else{c=sky(rd,2);t=1e4;}
  /* clouds worth flying through */
  if(Q.x>.5){
    float a=(13.-ro.y)/rd.y,b=(26.-ro.y)/rd.y,s=max(min(a,b),0.),e=min(min(max(a,b),t),150.);
    if(s<e){
      float dt=(e-s)/30.,tr=1.;vec3 ac=vec3(0.);
      dt=max(dt,.35);
      s+=dt*h2(fc+fract(T)*61.);
      float ph=.75+1.3*pow(max(dot(rd,L),0.),5.);
      for(int i=0;i<30;i++){
        if(s>e||tr<.03)break;
        vec3 p=ro+rd*s;float d=dens(p);
        if(d>.005){
          float l=exp(-1.9*dens(p+L*1.1)-1.9*dens(p+L*3.));
          vec3 k=mix(vec3(.25,.24,.42),vec3(2.4,1.5,.88)*ph,l)+vec3(.12,.16,.25)*(p.y-13.)*.06;
          float al=1.-exp(-d*dt*.75);
          k=mix(k,sky(rd,0),1.-exp(-s*.006));
          ac+=tr*al*k;tr*=1.-al;
        }
        s+=dt;
      }
      c=c*tr+ac;
    }
  }
  /* sun bloom + ghosts */
  vec3 lv=vec3(dot(L,U[3].xyz),dot(L,U[4].xyz),dot(L,U[5].xyz));
  if(lv.z>0.){
    vec2 s=lv.xy/lv.z*FOV,u=(2.*fc-R)/R.y;
    float v=smoothstep(2.2,1.2,length(s));
    c+=v*vec3(1.,.5,.2)*.16*exp(-length(u-s)*1.3);
    for(int i=1;i<5;i++){float f=float(i);vec2 g=-s*(f*.38-.5);float r=.05+.05*h1(f);
      c+=v*.035*(.5+.5*cos(vec3(0,2,4)+f*1.7))*smoothstep(r,r*.8,length(u-g));}
  }
  c=mix(vec3(dot(c,vec3(.3,.59,.11))),c,.8)*vec3(1.02,1.,.96);
  return vec4(c,1.);
}
