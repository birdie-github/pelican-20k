/* act III: 1984, but with more pelicans */
float ridge(float x,float o){return .1+.9*pow(n2(vec2(x*.8+o,o)),1.5)+.25*n2(vec2(x*3.+o,o+4.));}
vec3 sky(vec3 d){
  vec3 c=mix(vec3(.5,.03,.32),vec3(.015,.005,.07),pow(clamp(d.y*1.7,0.,1.),.45));
  vec2 g=vec2(atan(d.z,d.x),asin(clamp(d.y,-1.,1.)));
  vec3 s=normalize(vec3(.25,.23,-1.));
  vec2 q=vec2(dot(d,normalize(cross(s,vec3(0,1,0)))),d.y-s.y)/.34;
  float r=length(q);
  if(dot(d,s)>0.){
    float bar=smoothstep(-.02,.02,sin((q.y-T*.12)*26.)+1.15+q.y*2.6);
    c=mix(c,mix(vec3(1.,.02,.28),vec3(1.25,.62,.04),q.y*.5+.5),smoothstep(1.01,.99,r)*(q.y>.15?1.:bar));
    c+=vec3(.9,.1,.45)*.3*exp(-max(r-1.,0.)*3.);
  }
  vec2 k=floor(d.xy/max(abs(d.z),.3)*140.);
  if(d.y>.1&&r>1.)c+=step(.9965,h2(k))*(.4+.6*sin(T*5.+k.x));
  /* wire mountains */
  for(int i=0;i<2;i++){
    float o=float(i)*9.+3.,h=ridge(g.x*4.+TRV*.004*(1.+float(i)),o)*(.24-.09*float(i))*smoothstep(.05,.5,abs(g.x+1.33)+.12*float(i));
    float e=h-d.y;
    if(e>0.){c=vec3(.03,.0,.07);vec2 w=abs(fract(vec2(g.x*16.+TRV*.016*(1.+float(i)),e*30.+n2(vec2(g.x*20.,1.))))-.5);
      c+=vec3(.1,.7,1.)*.35*smoothstep(.42,.5,max(w.x,w.y));}
    c+=vec3(.2,.9,1.)*exp(-abs(e)*260.)*1.4;
  }
  return c;
}
vec3 neon(vec3 p,vec3 rd,float m){
  vec3 n=bn(p,.003);
  float f=pow(max(1.-abs(dot(n,rd)),0.),2.2);
  vec3 k=m<1.5?vec3(.15,.85,1.):m<3.5||m==14.?vec3(1.,.45,.05):m<4.5?vec3(1.):m<5.5?vec3(1.,.35,.05):m<6.5?vec3(1.,.05,.6):m<7.5?vec3(.5,.6,1.):m<8.5?vec3(.7,.1,1.):m<10.5?vec3(.3,.3,1.):m<11.5?vec3(1.,.1,.3):vec3(1.,.95,.6);
  /* scanning wireframe */
  vec3 w=abs(fract(p*vec3(5.,5.,5.)+vec3(0.,-T*.0,0.))-.5);
  vec3 an=abs(n);
  float g=max(max(smoothstep(.44,.49,w.x)*(1.-an.x),smoothstep(.44,.49,w.y)*(1.-an.y)),smoothstep(.44,.49,w.z)*(1.-an.z));
  if(m>5.5&&m<9.5)g*=.3;
  float sw=exp(-pow(abs(p.y-mod(B*2.,1.)*7.+.5)*2.2,2.));
  vec3 c=k*(.05+.1*max(n.y,0.)+f*1.9+g*(.55+.9*KK)+sw*1.3);
  if(m>12.5&&m<13.5)c=vec3(3.,2.8,2.);
  return c;
}
vec4 render(vec2 fc){
  vec3 rd=ray(fc),ro=RO,c=vec3(0.),th=vec3(1.);
  for(int b=0;b<2;b++){
    vec3 h=march(ro,rd,99.,b==0?90:40);
    if(h.y>0.){c+=th*neon(ro+rd*h.x,rd,h.y);break;}
    if(rd.y>=-.001||b==1){c+=th*(b==1&&rd.y<0.?vec3(0.):sky(rd));break;}
    float t=-ro.y/rd.y;
    vec3 p=ro+rd*t;
    vec2 g=vec2(p.x+TRV,p.z)*.8,w;
    w=vec2(length(vec2(t*.0014)))*vec2(1.3,1.3)*(1.+t*.06);
    vec2 l=smoothstep(w+.03,vec2(.0),abs(fract(g)-.5));
    vec3 gr=vec3(1.,.08,.75)*max(l.x,l.y)*(1.1+1.5*KK)*exp(-t*.022);
    gr+=vec3(1.,.08,.6)*.25*exp(-abs(max(l.x,l.y)-1.)*3.)*exp(-t*.03);
    /* road glow from the wheels */
    gr+=vec3(.15,.7,1.)*.35/(1.+6.*dot(p.xz-vec2(1.5,0.),p.xz-vec2(1.5,0.)))+vec3(.15,.7,1.)*.35/(1.+6.*dot(p.xz+vec2(1.5,0.),p.xz+vec2(1.5,0.)));
    c+=th*mix(gr,vec3(.5,.03,.32)*.9,1.-exp(-t*.008));
    float fr=.18+.7*pow(1.+rd.y,5.);
    th*=fr*exp(-t*.004);
    ro=p+vec3(0.,.002,0.);rd.y=-rd.y;
    rd.xz+=.012*(n2(g*9.)-.5);
  }
  /* headlight beam */
  vec3 a=vec3(1.24,2.34,0.);
  float x=dot(a-RO,ray(fc));
  c+=vec3(1.,.9,.6)*.012/(.01+dot(RO+ray(fc)*x-a,RO+ray(fc)*x-a))*.35;
  return vec4(c,1.);
}
