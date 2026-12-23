/* act V: a different infinity */
vec4 tr;
float fra(vec3 p){
  p.x+=TRV;
  float R_=length(p.yz-vec2(2.6,0.)),b=3.9+.9*sin(p.x*.11)+.6*sin(p.x*.31)-R_,s=1.;
  if(Q.y>0.){ /* fold space around the flight path: mandala architecture */
    float n=PI/Q.y,a=atan(p.z,p.y-2.6)+p.x*Q2.x;a=abs(mod(a,2.*n)-n);p.yz=R_*vec2(cos(a),sin(a))+vec2(2.6,0.);
  }
  p/=5.;p.y+=.35;p.z+=.5;tr=vec4(1e3);
  for(int i=0;i<7;i++){p=-1.+2.*fract(.5*p+.5);float r=dot(p,p);tr=min(tr,vec4(abs(p),r));float k=Q.x/r;p*=k;s*=k;}
  return max(1.4*(length(p.xz)-.12)/s,b);
}
vec3 fn(vec3 p,float e){vec2 k=vec2(1.,-1.);return normalize(k.xyy*fra(p+k.xyy*e)+k.yyx*fra(p+k.yyx*e)+k.yxy*fra(p+k.yxy*e)+k.xxx*fra(p+k.xxx*e));}
vec3 pal(float t){return .5+.5*cos(6.2831*(t+vec3(.0,.18,.42)+Q.z));}
vec3 shadeF(vec3 p,vec3 rd,float t){
  fra(p);vec4 r=tr;
  vec3 n=fn(p,.0012*t+.001);
  float ao=clamp(r.w*2.2,0.,1.);
  vec3 a=pal(r.x*.9+r.z*.5+.1*n.y);a*=a;
  vec3 l=vec3(0.,2.6,0.)-p;float d2=dot(l,l);l/=sqrt(d2);
  vec3 c=a*(3.*max(dot(n,l),0.)/(1.+d2*.02)+.12+.3*max(n.x*-.6+n.y*.5,0.))*ao;
  c+=pal(.5+dot(reflect(rd,n),vec3(.3,.5,.2)))*pow(1.-abs(dot(n,rd)),3.)*.5*ao;
  float w=fract((p.x+TRV)*.045-B*2.);
  c+=pal(.55+r.z)*exp(-r.y*40.)*(.2+4.*exp(-w*7.));
  return c;
}
vec4 render(vec2 fc){
  vec3 rd=ray(fc),ro=RO,c=vec3(0.),gl=vec3(0.);
  vec3 lo=toB(ro-BP),ld=toB(rd);
  vec3 h=march(lo,ld,99.,90);
  float mx=h.y>0.?h.x:60.,t=.05+.1*h2(fc);
  for(int i=0;i<110;i++){float d=fra(ro+rd*t);gl+=pal(tr.x+t*.02)*exp(-abs(d)*7.)*exp(-t*.09)*.02;if(d<.0011*t)break;t+=d;if(t>mx)break;}
  vec3 fg=vec3(.03,.008,.035);
  if(h.y>0.){
    t=h.x;vec3 p=lo+ld*t,n=bn(p,.0025),n0=n;float g,rf;
    vec3 a=mat(h.y,p,n,g,rf);float o=occ(p,n0);
    n=normalize(mix(n0,n,.35));
    vec3 W=toW(n),rr=reflect(rd,W),q=ro+rd*t,e;
    float s=.4;
    for(int i=0;i<34;i++){float d=fra(q+rr*s);if(d<.006*s)break;s+=d*1.1;if(s>40.)break;}
    e=mix(fg,shadeF(q+rr*s,rr,s),exp(-s*s*.0015));
    float fr=pow(clamp(1.-dot(-ld,n),0.,1.),3.);
    vec3 F=h.y<1.5?vec3(.9,.92,1.):h.y<3.5||h.y==5.?vec3(1.,.62,.22):h.y<6.5?vec3(1.,.35,.5):h.y==11.?vec3(1.,.15,.2):vec3(.8,.85,.95);
    if(h.y!=4.&&h.y!=9.&&h.y<12.){c=e*F*1.35*mix(.75,1.4,fr)*(.35+.65*o)+F*(.1+.2*max(W.y,0.)+.55*fr*(.5+KK))*o+F*2.2*pow(max(dot(rr,normalize(vec3(.6,.6,.5))),0.),30.);}
    else c=a*(.6+.6*W.y)*o+e*rf;
    if(h.y==13.)c=vec3(4.);
  }else c=mix(fg,shadeF(ro+rd*t,rd,t),exp(-t*t*.0014));
  c+=gl*(.7+KK);
  c+=vec3(1.,.95,.9)*Q.w*Q.w*4.*pow(max(rd.x,0.),mix(30.,1.,Q.w));
  return vec4(c,1.);
}
