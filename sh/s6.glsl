/* act VII: ok, everything */
vec3 hue(float h){return clamp(abs(fract(h+vec3(0.,.667,.333))*6.-3.)-1.,0.,1.);}
vec3 space(vec3 d){
  vec3 q=d*2.2+vec3(2.,0.,5.);
  float w=fb3(q+T*.02),f=fb3(q*1.7+w*2.6);
  vec3 c=mix(vec3(.004,.004,.02),vec3(.35,.05,.42),smoothstep(.32,.85,f));
  c=mix(c,vec3(.04,.32,.55),smoothstep(.4,.75,w)*.75*f*1.5);
  c+=vec3(1.4,.5,.22)*pow(smoothstep(.45,.85,f*w*2.1),2.);
  c*=.42;c*=c*1.5+.45;
  for(int i=0;i<2;i++){float s=60.+70.*float(i);vec3 a=abs(d);vec2 u=a.x>a.y&&a.x>a.z?d.yz/d.x:a.y>a.z?d.xz/d.y:d.xy/d.z;
    u=u*s+sign(d.xy)*31.*float(i+1);vec2 k=floor(u);float h=h2(k+float(i)*9.);
    if(h>.9){vec2 g=fract(u)-.5-.5*(vec2(h2(k+3.),h2(k+5.))-.5);c+=mix(vec3(.6,.75,1.),vec3(1.,.75,.5),h2(k+1.))*(h-.9)*26.*exp(-dot(g,g)*70.);}}
  return c;
}
vec3 disk(vec3 p,float r){
  float a=atan(p.z,p.x),v=fb2(vec2(r*2.6,0.)+vec2(cos(a+T*3.2/sqrt(r)-r*.55),sin(a+T*3.2/sqrt(r)-r*.55))*2.2);
  float x=smoothstep(2.3,3.1,r)*smoothstep(9.5,4.,r);
  vec3 c=mix(vec3(1.9,.42,.1),vec3(2.6,2.,1.4),smoothstep(6.5,2.6,r));
  return c*x*(.25+2.6*v*v)*2.2;
}
/* first-order bending still to come between p and infinity, for the part of the way that is not integrated */
vec3 tail(vec3 p,vec3 v){float b=dot(p,v),u=b/length(p);p-=b*v;return p*(1.-1.5*u+.5*u*u*u)/(dot(p,p)+1e-5);}
const int NP=13;
vec3 TC=vec3(0.);bool TD=true;
vec4 dt(int k,int i){return texelFetch(M,ivec2(k,i+1),0);}
vec3 go(int i){return (dt(0,i)-dt(1,i)).xyz*2.5*BL-vec3(5.8,0.,0.)*BL;} /* how far it moves while the shutter is open */ /* the director's flight plan */
/* What is left of a pelican after letting go: every point of it falls freely on its own (from rest at infinity, plus a little spin), and
   we watch from far away. So: long along the fall, thin across it, and never quite seen to cross. Maps x back to the intact bird. */
float WA,WB;
vec3 warp(vec3 x,float t){
  WA=WB=1.;
  if(t<=0.)return x;
  vec3 p=(x-Q.xyz)/Q.w;float r=max(length(p),1.003),Y=fall(r)+t,o=pow(r*sqrt(r)+1.5*t,.6667);
  for(int i=0;i<3;i++)o=max(o-(fall(o)-Y)*(o-1.)/(o*sqrt(o)),1.1);
  p.yz=rot(4./sqrt(o)-4./sqrt(r))*p.yz;
  WA=o/r;WB=sqrt(r/o)*(1.-1./o)/(1.-1./r);
  return Q.xyz+p*WA*Q.w;
}
vec3 un(vec3 v){v.yz=rot(.25)*v.yz;v.xy=rot(-.42)*v.xy;return v;}
float bt=0.,bm=0.,TR=1.;vec3 bp,bd,HX,HW;mat3 mb;vec2 wf;
/* one straight piece of a light ray against the flock */
bool seg(vec3 a,vec3 b){
  float L=length(b-a),e=L;vec3 w=(b-a)/L;
  for(int i=0;i<NP;i++){vec4 X=dt(18,i);if(X.w>0.){
    vec4 D=dt(20,i);vec3 Y=dt(19,i).xyz,o=a-go(i)-dt(0,i).xyz-(D.w>0.?vec3(0.):Y*1.6*X.w);
    float g=dot(o,w),h=g*g-dot(o,o)+17.*X.w*X.w*(D.w>0.?8.:1.);
    if(h>0.){
      float t=max(-g-sqrt(h),0.),q=min(-g+sqrt(h),e);mat3 m=mat3(X.xyz,Y,cross(X.xyz,Y));
      for(int j=0;j<240&&t<q;j++){
        vec3 z=(warp(a+w*t,D.w)-D.xyz-(D.w>0.?vec3(0.):go(i)))*m/X.w+vec3(0.,1.,0.);vec2 d=bird(z);
        if(d.x<.0012*(bt+t)/X.w*max(WA,1.)*.6+.0008){e=t;bm=d.y;bp=z;bd=w*m;HX=a+w*t;HW=w;mb=m;wf=vec2(WA,WB);break;}
        t+=max(d.x*X.w/max(WA,WB)*.85,.004);
      }
    }}}
  bt+=e;
  return e<L;
}
/* light, bent properly (well: Schwarzschild null geodesics, rs = 1) */
vec3 hole(vec3 ro,vec3 rd,out float cap_){
  cap_=0.;
  float s=Q.w;vec3 p=(ro-Q.xyz)/s,v=rd;
  if(s<=0.){seg(ro,ro+rd*400.);return space(rd);}
  p.xy=rot(.42)*p.xy;v.xy=rot(.42)*v.xy;p.yz=rot(-.25)*p.yz;v.yz=rot(-.25)*v.yz;
  float b=dot(p,v),c=dot(p,p)-400.;
  float ds=b*b-c;
  bool far=c>0.&&(ds<0.||b>0.);
  if(c>0.&&seg(ro,ro+rd*(far?400.:(-b-sqrt(ds))*s)))return vec3(0.);
  if(c>0.&&!far){vec3 e=tail(p,v);p+=v*(-b-sqrt(ds));v=normalize(v-e+tail(p,v));}
  vec3 h=cross(p,v);float h2_=dot(h,h);vec3 ac=vec3(0.);float tr=1.;
  if(!far)for(int i=0;i<90;i++){
    float r=length(p);
    if(r<1.02){cap_=1.;break;}
    if(r>20.5)break;
    float dt=clamp(r*.13,.04,1.6);
    vec3 a=-1.5*h2_*p/(r*r*r*r*r);
    v+=a*dt;vec3 o=p;p+=v*dt;
    TR=tr;if(seg(un(o)*s+Q.xyz,un(p)*s+Q.xyz))return ac;
    if(o.y*p.y<0.){vec3 m=mix(o,p,o.y/(o.y-p.y));float q=length(m);
      if(q>2.2&&q<9.6){float dp=1.+.75*dot(normalize(vec3(-m.z,0.,m.x)),normalize(v))*-1.;ac+=tr*disk(m,q)*dp*dp;tr*=1.-.65*smoothstep(9.4,6.,q);}}
  }
  v=normalize(v);v-=tail(p,v);
  v=un(v);
  return ac+(cap_>0.?vec3(0.):space(normalize(v))*tr);
}
vec4 len(vec4 p){
  if(Q.w>0.){vec3 z=p.xyz-Q.xyz,x=normalize(Q.xyz-RO);float d=dot(z,x);z-=x*d;float b=length(z)+.01;
    p.xyz=Q.xyz+x*d+z*(.5+.5*sqrt(1.+4.*Q.w*(length(vec2(b,d))+d)/b/b));}
  return p;
}
vec4 render(vec2 fc){
  vec3 rd=ray(fc),ro=RO,c;bt=bm=0.;TR=1.;
  if(U[23].w>0.){TD=true;TC=vec3(0.);
    if(Q.w<=0.){float F=dot(vec3(.3,4.3,0.)-ro,U[5].xyz);vec3 ls=(U[3].xyz*AP.x+U[4].xyz*AP.y)*.06;rd=normalize(rd*F/dot(rd,U[5].xyz)-ls);ro+=ls;}}
  vec2 u=(2.*fc-R)/R.y;
  float cp;
  c=hole(ro,rd,cp);
  /* gas giant */
  if(U[23].x>0.){
    vec3 pc=vec3(8.,30.,-165.),o=ro-pc;float rr=34.,b=dot(o,rd),h=b*b-dot(o,o)+rr*rr;
    vec3 l=normalize(vec3(.7,.35,.55)),nr=normalize(vec3(.25,1.,.28));
    float tp=1e5;
    if(h>0.&&-b-sqrt(h)>0.){tp=-b-sqrt(h);vec3 n=normalize(o+rd*tp);
      float la=dot(n,nr),f=fb2(vec2(la*9.,atan(n.x,n.z)*1.5+T*.05)*vec2(1.,1.)+fb2(vec2(la*22.,atan(n.x,n.z)*3.))*.6);
      vec3 a=mix(vec3(.95,.55,.3),vec3(.35,.18,.4),smoothstep(.3,.7,f));a=mix(a,vec3(1.,.9,.75),smoothstep(.55,.8,fb2(vec2(la*14.,2.))));
      c=a*(max(dot(n,l),0.)*1.5+.02)+vec3(.4,.5,1.)*.6*pow(clamp(1.-dot(-rd,n),0.,1.),3.)*max(dot(n,l)+.3,0.);}
    float tr=-dot(o,nr)/dot(rd,nr);vec3 q=o+rd*tr;float r=length(q);
    if(tr>0.&&tr<tp&&r>42.&&r<74.){float d=.25+.75*n2(vec2(r*1.3,1.));d*=smoothstep(42.,45.,r)*smoothstep(74.,70.,r)*(1.-.9*smoothstep(1.2,0.,abs(r-59.)));
      float sh=dot(q,l);sh=sh<0.&&length(q-l*sh)<rr?.08:1.;c=mix(c,vec3(1.,.82,.62)*sh*(.5+.8*n2(vec2(r*4.,3.))),d*.85);}
  }
  /* who ordered this many pelicans */
  vec3 l=normalize(vec3(.75,.55,.6)),BG=c;
  float th=dot(Q.xyz-ro,rd);
  if(bm>0.){
    vec3 n=bn(bp,.002+.0008*bt),n0=n;float g,rf;vec3 a=mat(bm,bp,n,g,rf);
    if(bt>14.)n=n0;
    bool fe=bm<1.5||bm>9.5&&bm<10.5;if(fe)n=n0;skin(bm,bp,n,a,g);
    float o=occ(bp,n0),s=bt<16.?shad(bp+n0*.03,l*mb,10.,20):1.;
    vec3 W=mb*n,rh=normalize(HX-Q.xyz);
    if(Q.w>0.)W=normalize(W*wf.x+rh*dot(W,rh)*(wf.y-wf.x));
    vec3 rr=reflect(HW,W);
    float fr=pow(clamp(1.-dot(-bd,n),0.,1.),3.);
    vec3 bh=-rh;
    float le=leak(bp,l*mb,n0);
    c=a*(vec3(1.45,1.27,1.08)*max(dot(W,l),0.)*s+vec3(.11,.095,.2)*(.6+.4*W.y)*o*o+(fe?vec3(.35,.25,.17)*le:bm==3.?vec3(.75,.25,.06)*(.35+.65*le):vec3(0.))+vec3(2.4,1.,.35)*pow(max(dot(W,bh),0.),1.5)*Q2.z);
    c+=(vec3(.2,.7,1.4)*max(-W.z*.6+.5,0.)+vec3(1.3,.2,.9)*max(W.z*.5+.4,0.))*fr*o*(.3+.5*KK);
    vec3 e=space(rr)*2.2+vec3(1.,.8,.5)*(.25+.35*rr.y)+2.5*pow(max(dot(rr,l),0.),40.);
    if(bm==12.)c=a*(.35+e*1.3)+a*2.*pow(.5+.5*sin(rr.y*9.+rr.x*4.+2.),12.);else if(bm==6.||bm==7.)c=mix(c,e*(bm==6.?vec3(1.3,.85,.3):vec3(1.)),bm==6.?.75:.6)*(.4+.6*o);
    c+=vec3(2.)*s*g*pow(max(dot(rr,l),0.),60.)*.5;
    if(bm==13.)c=vec3(5.);
    if(Q.w>0.){ /* light climbing out, off something falling in: redder and dimmer, down to black at the horizon */
      float r=max(length(HX-Q.xyz)/Q.w,1.),G=mix(1.,(1.-1./r)/(1.-dot(HW,rh)/sqrt(r)),smoothstep(20.,8.,r));
      c=BG+TR*c*pow(vec3(G),vec3(1.3,2.6,4.));}
  }
  /* ion exhaust: each trail is the path actually flown, left hanging in space. smooth, so once per pixel will do */
  if(TD){TD=false;for(int i=0;i<NP;i++)if(dt(17,i).w>0.){
    vec4 a=len(dt(0,i)),o=a,b=len(dt(1,i)),n;float g=0.;vec3 G=vec3(0.);
    for(int k=1;;k++){
      n=len(dt(min(k+1,17),i));
      if(b.w>0.){
        vec3 e=b.xyz-a.xyz,w=a.xyz-ro;
        float E=dot(rd,e),f=dot(rd,w),q=clamp((E*f-dot(e,w))/(dot(e,e)-E*E+1e-4),0.,1.),ag=(float(k)-1.+q)/17.;
        vec3 y=.25*q*(1.-q)*(o-a-b+n).xyz;w+=e*q-y+e*dot(y,e)/(dot(e,e)+1e-4); /* bow the segment through its neighbours */
        float t=dot(rd,w),z=(.06+.4*ag)*b.w+t*.0011,d=length(w-rd*t);
        if(t>0.&&t<bt&&(cp<.5||t<th)){
          d=(1.-ag)*(1.-ag)*smoothstep(0.,.02,ag)*(exp(-d*d/z/z)*1.3+.12*z/(d+z*.6))*(Q.w>0.?smoothstep(2.5,9.,length(ro+w-Q.xyz)/Q.w):1.);
          if(d>g){g=d;G=mix(mix(mix(vec3(1.4,1.9,2.4),vec3(.25,.55,2.2),smoothstep(0.,.25,ag)),vec3(.75,.12,.9),smoothstep(.2,.9,ag)),vec3(3.,.7,.1),Q.w>0.?smoothstep(130.,20.,length(ro+w-Q.xyz)):0.);}
        }
      }
      if(k>16)break;
      o=a;a=b;b=n;
    }
    TC+=g*G*(.9+.5*KK);
  }}
  c+=TC;
  /* warp streaks */
  if(U[19].w>0.&&cp<.5){float a=atan(u.y,u.x),r=length(u),k=floor(a*40.),h=h1(k+3.);float z=fract(h*7.+T*(.8+h)+.35/(r+.05)*.0-0.);
    float s=smoothstep(.0,.05,r-z*2.2)*smoothstep(.35*z+.06,.0,r-z*2.2);if(h>.55)c+=mix(vec3(.5,.7,1.),vec3(1.,.6,.8),h1(k))*s*U[19].w*r*smoothstep(.5,.2,abs(fract(a*40.)-.5));}
  /* the end: everything outside the shadow burns to paper */
  float wz=U[18].x;
  if(wz>0.){float r=length(u),m=smoothstep(.803,.797,r);c=mix(c+(wz>.98?400.:60.*wz*wz*wz)*(1.-m)*exp(-max(r-.8,0.)*(1.-wz)*3.),vec3(0.),m*smoothstep(.15,.7,wz));}
  return vec4(c,1.);
}
