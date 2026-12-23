/* act I: a masterpiece */
float sg(vec2 p,vec2 a,vec2 b){vec2 q=p-a,d=b-a;return length(q-d*clamp(dot(q,d)/dot(d,d),0.,1.));}
float el(vec2 p,vec2 r){float k=length(p/r);return k*(k-1.)/length(p/(r*r));}
float tr(vec2 p,vec2 a,vec2 b,vec2 c){
  vec2 e=b-a,f=c-b,g=a-c,v=p-a,w=p-b,x=p-c;
  float s=sign(e.x*g.y-e.y*g.x);
  float m=min(min(sg(p,a,b),sg(p,b,c)),sg(p,c,a));
  float i=min(min(s*(v.x*e.y-v.y*e.x),s*(w.x*f.y-w.y*f.x)),s*(x.x*g.y-x.y*g.x));
  return i>0.?-m:m;
}
vec3 C;float px;
void fil(float d,vec3 c){C=mix(C,c,smoothstep(px,-px,d));}
void ink(float d,float w,vec3 c){C=mix(C,c,smoothstep(px,-px,abs(d)-w));}
void sha(float d,vec3 c){fil(d,c);ink(d,.032,vec3(.05));}
vec4 render(vec2 fc){
  vec2 u=(2.*fc-R)/R.y;
  float z=Q.x;px=1.5*z/R.y;
  vec2 p=Q.yz+u*z;
  float s=Q.w,ez=smoothstep(.11,.45,z),am=.075*min(1.,z/3.)*ez; /* ez: the pupil leaves the black hole as a true circle */
  float fr=mix(1.5,1.5,1.);
  vec2 wo=vec2(n2(p*fr+s*7.3),n2(p*fr+40.+s*3.7))-.5;
  p+=wo*am;
  float bo=.07*mod(s,2.),an=-s*.55;
  C=vec3(1.);
  /* sun */
  vec2 su=p-vec2(4.1,4.75);
  for(int i=0;i<7;i++){float a=float(i)*.9+.2;vec2 d=vec2(cos(a),sin(a));ink(sg(su,d*.72,d*1.08),.035,vec3(1.,.8,.1));}
  fil(length(su)-.55,vec3(1.,.87,.2));
  /* ground */
  ink(p.y+.07-.05*p.x*.2,.045,vec3(.25,.7,.25));
  /* wheels, allegedly */
  vec2 a=p-vec2(-1.55,.95),b=p-vec2(1.62,.8);
  ink(length(a)-.95,.045,vec3(.1));ink(length(b)-.76,.045,vec3(.1));
  for(int i=0;i<3;i++){float t=an+float(i)*PI/3.;vec2 d=vec2(cos(t),sin(t));ink(sg(a,-d*.93,d*.93),.018,vec3(.45));d=vec2(cos(t*1.2),sin(t*1.2));ink(sg(b,-d*.7,d*.7),.018,vec3(.45));}
  /* frame that would not pass inspection */
  vec3 rd=vec3(.88,.15,.15);
  ink(sg(p,vec2(-1.5,1.),vec2(-.7,2.05)),.05,rd);ink(sg(p,vec2(-.7,2.05),vec2(1.15,1.95)),.05,rd);
  ink(sg(p,vec2(-1.5,1.),vec2(-.05,.85)),.05,rd);ink(sg(p,vec2(-.05,.85),vec2(1.15,1.95)),.05,rd);
  ink(sg(p,vec2(1.75,.95),vec2(1.12,2.4)),.05,rd);ink(sg(p,vec2(.85,2.5),vec2(1.35,2.42)),.05,vec3(.1));
  ink(sg(p,vec2(-1.05,2.22),vec2(-.5,2.2)),.07,vec3(.1));
  p.y-=bo;
  /* legs: orange, optimistic */
  vec3 og=vec3(1.,.6,.1);
  float sw=.13*sin(s*1.6);
  ink(sg(p,vec2(-.45,2.7),vec2(-.35+sw,1.5)),.04,og);ink(sg(p,vec2(-.1,2.7),vec2(.12-sw,1.42)),.04,og);
  ink(sg(p,vec2(-.35+sw,1.5),vec2(-.1+sw,1.47)),.04,og);ink(sg(p,vec2(.12-sw,1.42),vec2(.38-sw,1.4)),.04,og);
  /* bird */
  vec3 wh=mix(vec3(1.),vec3(.93,.94,.96),smoothstep(.2,1.2,z));
  sha(tr(p,vec2(-1.25,3.45),vec2(-2.,3.75),vec2(-1.85,3.15)),wh);
  sha(el(p-vec2(-.4,3.3),vec2(1.12,.72)),wh);
  sha(sg(p,vec2(.45,3.6),vec2(.75,4.5))-.17,wh);
  fil(el(p-vec2(-.4,3.3),vec2(1.08,.68)),wh);
  sha(tr(p,vec2(.98,4.78),vec2(2.55,4.4),vec2(.95,4.38)),og);
  sha(el(p-vec2(1.55,4.27),vec2(.52,.2)),vec3(1.,.8,.3));
  sha(length(p-vec2(.78,4.65))-.36,wh);
  sha(el((p-vec2(-.55,3.35))*rot(.25),vec2(.6,.3)),vec3(.82,.84,.88));
  vec2 e=p-wo*am-vec2(.86,4.68);
  float bl=Q2.x;
  e+=wo*am*.4;
  fil(el(e,mix(vec2(.0846),vec2(.085,.085*bl+.004),ez)),vec3(0.));
  return vec4(pow(C,vec3(2.2)),1.);
}
