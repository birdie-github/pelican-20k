/* act VI: every art movement, one beat each */
vec3 gp,gn,ga;float gm,gt,gnr,gl;
void gb(vec2 fc){
  vec3 rd=ray(fc),lo=toB(RO-BP),ld=toB(rd),h=march(lo,ld,99.,80);
  gm=h.y;gt=h.x;gnr=h.z;gn=-ld;ga=vec3(0.);gl=0.;gp=lo+ld*h.x;
  if(gm>0.){float g,rf;gn=bn(gp,.004);vec3 n=gn;ga=mat(gm,gp,n,g,rf);if(gm==7.)ga=vec3(.7,.75,.85);
    gl=clamp(.22+.8*max(dot(gn,toB(normalize(vec3(.45,.7,.55)))),0.)+.12*gn.y,0.,1.)*(.4+.6*occ(gp,gn));}
}
float edge(float w){return gm<=0.&&gnr<w?1.:gm>0.&&abs(dot(gn,toB(ray(gl_FragCoord.xy))))<.28?1.:0.;}
vec3 hue(float h){return .5+.5*cos(6.2831*(h+vec3(0.,.33,.67)));}
vec4 render(vec2 fc){
  int s=int(Q.x);
  vec2 u=(2.*fc-R)/R.y;vec3 c=vec3(0.);
  float S=R.y/1080.;
  /* pick the sample point per style, march once, then paint */
  vec2 g0=fc,w=vec2(0.);float va=9.,vb=9.,br=0.,b2=0.;
  if(s==1){vec2 z=vec2(12.,16.)*S;g0=(floor(fc/z)+.5)*z;}
  else if(s==2)g0=mod(fc,R*.5)*2.;
  else if(s==4)g0=(floor(fc/S/20.)+.5)*20.*S;
  else if(s==5){vec2 g=fc/S/46.,i=floor(g);
    for(int y=-1;y<2;y++)for(int x=-1;x<2;x++){vec2 k=i+vec2(x,y),q=k+.15+.7*vec2(h2(k),h2(k+7.7));float d=length(g-q);if(d<va){vb=va;va=d;w=q;}else vb=min(vb,d);}
    g0=w*46.*S;}
  else if(s==6){vec2 p=fc/S,v=vec2(n2(p*.006),n2(p*.006+9.))-.5,e=p-vec2(1450.,800.);
    float an=atan(v.y,v.x)+atan(e.y,e.x)*exp(-dot(e,e)/2e5);
    vec2 d=vec2(cos(an),sin(an)),q=vec2(dot(p,d),dot(p,vec2(-d.y,d.x)));
    br=n2(vec2(q.x*.025,q.y*.16));b2=n2(vec2(q.x*.06,q.y*.4));g0=fc+(vec2(br,b2)-.5)*26.*S;}
  else if(s==16)g0=(floor(fc/S/15.)+.5)*15.*S;
  else if(s==18){float a=abs(mod(atan(u.y,u.x)+T*.3,PI/4.)-PI/8.);g0=(length(u)*vec2(cos(a),sin(a))*1.1+vec2(-.35,.25)+R/R.y)*R.y*.5;}
  else if(s==7)g0=fc+vec2(step(.93,h1(floor(fc.y/S/28.)+floor(T*20.)))*50.*S*sin(T*90.),0.);
  gb(g0);
  if(s==0){ /* blueprint */
    vec2 g=abs(fract(fc/S/45.)-.5),k=abs(fract(fc/S/225.)-.5);
    c=vec3(.02,.12,.38)+.05*smoothstep(.47,.5,max(g.x,g.y))+.09*smoothstep(.49,.5,max(k.x,k.y));
    if(gm>0.){vec3 w=abs(fract(gp*4.)-.5);c+=vec3(.05,.08,.14)*gl+.16*smoothstep(.45,.5,max(w.x,w.y));}
    c=mix(c,vec3(.75,.88,1.),edge(.02));
    float r=abs(length(u-vec2(-.1,-.1))-.93);c+=.3*smoothstep(.003,.0,r)*step(.5,fract(atan(u.y+.1,u.x+.1)*12.));
  }else if(s==1){ /* ascii */
    vec2 z=vec2(12.,16.)*S,i=floor(fc/z);
    float v=gm>0.?.15+.85*pow(gl*dot(ga,vec3(.4,.45,.3))+.05,.6):.16*n2(i*.2+T*2.);
    int g=int(clamp(v*10.,0.,9.));vec2 q=floor(fract(fc/z)*vec2(6.,8.));
    float b=texelFetch(F,ivec2(g*6+int(q.x),16+7-int(q.y)),0).x;
    c=vec3(.0,.02,.005)+b*(gm>0.?vec3(.35,1.,.45)*(.6+.9*v):vec3(.05,.3,.12));
  }else if(s==2){ /* pop art, in fours */
    vec2 k=step(R*.5,fc);float id=k.x+2.*k.y;vec2 f=mod(fc,R*.5)*2.;
    vec3 bg=id<1.?vec3(.95,.12,.35):id<2.?vec3(.05,.55,.75):id<3.?vec3(.98,.7,.03):vec3(.4,.15,.65);
    vec3 fg=id<1.?vec3(1.,.85,.1):id<2.?vec3(1.,.35,.55):id<3.?vec3(.1,.35,.85):vec3(.35,.9,.55);
    vec2 h=rot(.5)*fc/S/11.;float dt=length(fract(h)-.5);
    c=bg*mix(1.,.8,step(dt,.25));
    if(gm>0.){float l=gl*(gm<1.5?1.2:.75);c=l>.62?vec3(1.,.97,.9):mix(fg,fg*.25,step(dt,.68-l));if(gm==10.||gm==8.||gm==4.)c=vec3(.03);if(gm==2.||gm==3.)c=bg.x>.9&&bg.y>.5?vec3(.95,.15,.2):vec3(1.,.75,.1);}
    c=mix(c,vec3(.02),edge(.03));
  }else if(s==3){ /* thermal */
    float v=gm>0.?.35+.6*pow(max(dot(gn,-toB(ray(fc))),0.),.8)*(gm<1.5?1.:gm<5.5?.9:gm<9.?.35:.6):.06+.12*n2(u*3.+T);
    v=floor(v*26.)/26.;c=clamp(vec3(v*2.6-.8,v*2.6-1.55,v<.45?sin(v*7.):v*5.-3.9),0.,1.);
  }else if(s==4){ /* voxels */
    float z=20.*S;vec2 i=floor(fc/z),f=fract(fc/z);
    c=gm>0.?ga*(.25+gl)*1.1:mix(vec3(.12,.35,.6),vec3(.3,.6,.75),u.y*.5+.5);
    if(gm<=0.&&u.y<-.62)c=vec3(.12,.4,.12)*(.8+.4*h2(i+floor(vec2(TRV*1.,0.))));
    float r=length(f-.5);c*=.92+.16*step(r,.32);c+=.12*smoothstep(.05,0.,abs(r-.32))*(f.y-f.x);c*=.72+.28*step(.05,min(f.x,f.y));
  }else if(s==5){ /* stained glass */
    float a=va,b=vb;
    vec2 r=(2.*w*46.*S-R)/R.y;
    c=gm>0.?ga*(.4+gl)*1.25:hue(floor(atan(r.y-.1,r.x)*3.8197)/12.+.5*floor(length(r)*3.)*.33)*vec3(.55,.42,.75)*.8;
    c*=.75+.5*n2(fc/S*.06);c*=.6+.8*exp(-length(u)*.6);c*=smoothstep(.03,.1,b-a);
  }else if(s==6){ /* oils */
    vec2 p=fc/S,e=p-vec2(1450.,800.);
    
    float y=u.y+.25*br;
    c=mix(vec3(.05,.16,.5),vec3(.25,.5,.75),br*1.1-.05);c=mix(c,vec3(.95,.8,.25),smoothstep(.62,.9,b2)*.6);
    c=mix(c,vec3(1.,.8,.2)*1.1,smoothstep(130.,60.,length(e)+50.*br)+.5*exp(-abs(length(e)-210.)/26.)*b2*2.*.6);
    if(y<-.45)c=mix(vec3(.12,.28,.12),vec3(.75,.62,.15),br);
    if(gm>0.)c=ga*(.3+gl*.95)+(gl<.5?vec3(.03,.07,.2):vec3(.1,.07,0.));
    c*=.72+.55*b2;
  }else if(s==7){ /* hologram */
    float gli=step(.93,h1(floor(fc.y/S/28.)+floor(T*20.)));
    float sl=.65+.35*sin(fc.y/S*1.6+T*20.);
    c=vec3(.0,.015,.04)+vec3(.0,.09,.14)*exp(-abs(u.x)*1.6)*(u.y+1.2)*.5;
    if(gm>0.){float f=pow(max(1.-abs(dot(gn,toB(ray(fc)))),0.),1.6);c+=vec3(.15,.85,1.)*(f*1.7+.14+.18*gl)*sl+vec3(1.,.2,.8)*f*f*.5;}
    c+=vec3(.2,.9,1.)*.7*exp(-abs(length(vec2(u.x,(u.y+.86)*4.))-.9)*18.);
  }else if(s==8){ /* engraving */
    vec3 pa=vec3(.86,.78,.62)*(.95+.05*n2(fc/S*.02));vec2 q=fc/S;
    float l=gm>0.?gl*dot(ga,vec3(.4,.4,.2))+.1+gl*.3:.78-.2*n2(vec2(u.x*2.,u.y*7.))+.1*u.y;
    float w=gm>0.?gn.y*14.+gn.x*8.:0.;
    float a=abs(fract((q.y+q.x*.5+w)/7.)-.5)*2.,b=abs(fract((q.y-q.x*.7+w)/7.)-.5)*2.;
    float k=smoothstep(-.18,.18,a-(1.-l*1.35))*mix(1.,smoothstep(-.18,.18,b-(.55-l*1.35)),1.);
    c=mix(vec3(.13,.07,.04),pa,k);c=mix(c,vec3(.13,.07,.04),edge(.014));
  }else if(s==9){ /* matrix-ish code rain, solid light */
    vec2 z=vec2(18.,24.)*S,i=floor(fc/z);
    float sp=.5+h1(i.x),tr=fract(-(i.y/45.)*-1.+T*sp*.9+h1(i.x*3.));float ch=floor(h2(i+floor(T*8.*sp))*10.);
    vec2 q=floor(fract(fc/z)*vec2(6.,8.));float b=texelFetch(F,ivec2(int(ch+10.)*6+int(q.x),16+7-int(q.y)),0).x;
    float v=pow(tr,3.);c=vec3(.15,1.,.4)*b*v*(gm>0.?1.4*gl+.6:.3);
    if(gm>0.)c+=vec3(.02,.2,.08)*gl+vec3(.3,1.,.5)*pow(max(1.-abs(dot(gn,toB(ray(fc)))),0.),2.5);
  }else if(s==10){ /* facets */
    vec3 q=floor(gn*2.3+.5)/2.3;
    c=mix(vec3(.98,.45,.4),vec3(.35,.2,.55),clamp(.5-u.y*.6+.08*floor(4.*abs(fract(u.x*1.4+floor(u.y*4.)*.5)-.5)),0.,1.))*.75;
    if(gm>0.)c=mix(ga,vec3(1.),.08)*(.35+.75*max(dot(normalize(q+.001),toB(normalize(vec3(.4,.7,.6)))),0.))+vec3(.12,.05,.15);
  }else if(s==12){ /* normals */
    c=gm>0.?gn*.5+.5:vec3(.32,.3,.55)+.12*u.y;
  }else if(s==13){ /* chalk */
    float d=n2(fc/S*.35)*n2(fc/S*.03+3.);c=vec3(.06,.13,.1)+.09*n2(u*3.);c+=.85*edge(.028)*smoothstep(.05,.3,d);
    if(gm>0.)c+=ga*gl*.55*step(.5,fract((fc.x+fc.y)/S/9.))*smoothstep(.1,.4,d);
  }else if(s==14){ /* contour map */
    float v=gm>0.?gt*5.+gn.y:8.*n2(u*1.6)+3.*n2(u*4.);c=gm>0.?mix(vec3(.93,.86,.68),ga,.45):mix(vec3(.5,.7,.55),vec3(.8,.78,.58),fract(floor(v)*.17));
    c*=1.-.6*smoothstep(.38,.5,abs(fract(v)-.5));c=mix(c,vec3(.3,.12,.05),edge(.02));
  }else if(s==15){ /* x-ray */
    c=vec3(.01,.02,.05);if(gm>0.)c+=vec3(.5,.8,1.)*(.08+pow(max(1.-abs(dot(gn,toB(ray(fc)))),0.),1.3)*(gm>5.5&&gm<9.?1.2:.8));
  }else if(s==16){ /* cross-stitch */
    vec2 f=fract(fc/S/15.);float d=min(abs(f.x-f.y),abs(f.x+f.y-1.));c=gm>0.?ga*(.35+gl):vec3(.62,.2,.25)*(.8+.4*step(.5,fract((floor(fc.x/S/15.)+floor(fc.y/S/15.))/8.)));
    c=mix(vec3(.75,.7,.6)*.6,c*(1.15-d),smoothstep(.24,.14,d));
  }else if(s==17){ /* neon tube */
    c=vec3(.03,.01,.05)*(1.+n2(u*9.));vec3 k=hue(u.x*.3+T*.2);c+=gm>0.?k*pow(max(1.-abs(dot(gn,toB(ray(fc)))),0.),3.)*1.5+.02:k*.02/(gnr+.012)+.6*smoothstep(.02,.0,gnr);
  }else if(s==18){ /* kaleidoscope */
    c=gm>0.?ga*(.3+gl):hue(length(u)*.8-T*.4+.1*floor(abs(atan(u.y,u.x))*2.546))*.45;
  }else if(s==19){ /* saturday morning */
    float a=step(.5,fract(atan(u.y+.2,u.x)*2.546+T*.15));c=mix(vec3(.95,.6,.12),vec3(.95,.74,.2),a);
    if(gm>0.)c=ga*(gl>.6?1.15:gl>.33?.8:.5)+.04;c=mix(c,vec3(.03),edge(.045));
  }else if(s==20){ /* one bit */
    vec2 k=floor(fc/S/4.);float l=gm>0.?gl*dot(ga,vec3(.4,.4,.2))+.1:.42-.25*u.y;c=vec3(.88,.9,.84)*step(h2(k)*.5+.5*fract(k.x*.5+k.y*.25),l)+.05;
  }else{ /* solid gold */
    c=vec3(.10,.02,.03)*(1.4-length(u)*.6)*(1.+.5*sin(atan(u.y,u.x)*24.+T*3.));
    if(gm>0.){vec3 r=reflect(ray(fc),toW(gn));float e=.25+.75*smoothstep(-.1,.25,r.y+.15*sin(r.x*7.+T*4.))+2.5*pow(max(dot(r,normalize(vec3(.4,.6,.6))),0.),40.);
      c=vec3(1.,.66,.2)*e*(.5+.5*occ(gp,gn))*1.05;if(gm==4.||gm==12.)c=vec3(.02)+.2*e;}
  }
  c=Q.y<.5?c:Q.y<1.5?c.brg:c.gbr;
  return vec4(pow(max(c,0.),vec3(2.2)),1.);
}
