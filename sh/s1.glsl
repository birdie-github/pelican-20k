/* act II: four shades of green, then sixteen whole bits */
float bay(vec2 p){p=floor(p);float r=0.,s=16.;for(int i=0;i<2;i++){vec2 q=mod(p,2.);r+=s*(q.x*2.+q.y*3.-4.*q.x*q.y)/16.*.25*4./4.;p=floor(p/2.);s*=.25;}return r/5.-.5+.05;}
vec4 render(vec2 fc){
  fc=floor(fc);
  vec2 u=(2.*fc-R)/R.y;
  float t=T,md=Q.x,dt=bay(fc),tv=TRV;
  vec3 c;
  float hz=R.y*.34;
  if(md<.5){
    float g=.7;
    /* clouds, hills */
    vec2 k=vec2(fc.x+floor(tv*2.),fc.y);
    float cl=n2(vec2(k.x*.045,k.y*.13+3.));if(fc.y>58.&&cl>.62)g=.95;
    float h1=30.+10.*n2(vec2((fc.x+floor(tv*4.))*.035,2.))+6.*n2(vec2((fc.x+floor(tv*4.))*.11,7.));
    if(fc.y<h1+8.)g=.5;
    float h3=18.+9.*n2(vec2((fc.x+floor(tv*9.))*.06,9.));
    if(fc.y<h3+6.)g=.36;
    if(fc.y<17.){g=.7;float s=mod(fc.x+floor(tv*16.),16.);if(fc.y>14.)g=.1;else if(s<1.||mod(fc.y,7.)<1.)g=.4;}
    c=vec3(g);
  }else{
    /* copper sky */
    float y=fc.y/R.y;
    c=mix(vec3(.95,.45,.35),vec3(.12,.1,.45),smoothstep(.3,1.,y));
    vec2 sp=floor(vec2(fc.x+tv*1.,fc.y));
    if(h2(sp)>.994&&y>.5)c=vec3(1.);
    for(int i=0;i<7;i++){
      float cy=.72+.2*sin(t*1.9+float(i)*.42),d=(y-cy)*R.y/7.;
      float v=1.-d*d;
      if(v>0.)c=mix(c,(.5+.5*cos(vec3(0,2.1,4.2)+float(i)*.8+t))*(.15+v),step(0.,cos(t*1.9+float(i)*.42)+.9)*.9);
    }
    float x=fc.x+floor(tv*3.),m=R.y*(.36+.2*n2(vec2(x*.02,1.))+.05*n2(vec2(x*.09,4.)));
    if(fc.y<m)c=mix(vec3(.42,.2,.5),vec3(.75,.4,.6),step(.5,n2(vec2(x*.12,fc.y*.12+x*.05)))*step(m-fc.y,14.));
    x=fc.x+floor(tv*8.);m=R.y*(.3+.13*n2(vec2(x*.03,5.))+.04*n2(vec2(x*.17,6.)));
    if(fc.y<m)c=mix(vec3(.08,.3,.3),vec3(.15,.5,.35),step(.55,n2(vec2(x*.2,fc.y*.25))));
    if(fc.y<hz){
      float z=40./(hz-fc.y+4.);
      vec2 f=vec2((fc.x-R.x*.5)*z*.02+tv*.55,z*3.);
      c=mix(vec3(.98,.35,.6),vec3(.98,.9,.8),mod(floor(f.x)+floor(f.y),2.));
      c*=mix(1.,.55,z/10.);
    }
  }
  /* the sprite is raymarched. obviously. */
  vec3 rd=ray(fc+.5);
  vec3 h=march(RO,rd,99.,70);
  float gy=RO.y-0.;
  float sx=0.;
  {vec3 g=RO+rd*(-RO.y/rd.y);if(rd.y<0.&&abs(length((g.xz-vec2(0.,.0))/vec2(2.4,.55))-0.)<1.)c*=.45;}
  if(h.y>0.){
    vec3 p=RO+rd*h.x,n=bn(p,.01);float g,rf;
    vec3 a=mat(h.y,p,n,g,rf);n=bn(p,.01);
    float l=.35+.75*max(dot(n,normalize(vec3(.4,.8,.5))),0.)+.25*step(.93,dot(n,normalize(vec3(.3,.8,.6))))*g;
    if(h.y>6.5&&h.y<7.5)a=vec3(.75,.8,.9);
    c=a*l;
    if(md<.5){float q=dot(a,vec3(.35,.5,.25));q=q>.55?1.35:q>.3?.62:.2;c=vec3(q*(.55+.55*l)-.05);}
  }else if(h.z<(md<.5?.085:.045))c=vec3(0.);
  if(md<.5){
    float g=clamp(floor(clamp(c.x,0.,.999)*4.+dt*.55),0.,3.);
    c=g<.5?vec3(.06,.22,.06):g<1.5?vec3(.19,.38,.19):g<2.5?vec3(.545,.675,.06):vec3(.68,.8,.15);
  }else{
    c=pow(clamp(c,0.,1.),vec3(.8));
    /* the mandatory sine scroller */
    float x=fc.x+floor(Q.y),wy=floor(13.*sin(fc.x*.026+t*3.2));
    vec2 k=vec2(x,(fc.y-22.-wy))/2.;
    for(int s=1;s>=0;s--){vec2 q=k+float(s)*vec2(-1.,1.);
      if(q.x>=0.&&q.x<1024.&&q.y>=0.&&q.y<8.&&texelFetch(F,ivec2(q.x,8+7-int(q.y)),0).x>.5)c=s==1?vec3(.05,0.,.15):.62+.38*cos(vec3(0,2,4)+fc.x*.03-t*4.+q.y*.25);
    }
    c=floor(c*7.+dt*.9+.5)/7.;
  }
  return vec4(pow(clamp(c,0.,1.),vec3(2.2)),1.);
}
