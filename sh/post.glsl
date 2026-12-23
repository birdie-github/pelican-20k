uniform sampler2D M;
vec3 aces(vec3 x){return clamp(x*(2.51*x+.03)/(x*(2.43*x+.59)+.14),0.,1.);}
void main(){
  vec2 f=gl_FragCoord.xy,u=f/R,v=u-.5;
  vec4 P=U[20];float S=R.y/1080.;
  vec3 c;
  if(P.z>0.){vec2 d=v*dot(v,v)*P.z*.02;c=vec3(textureLod(A,u+d,0.).x,textureLod(A,u,0.).y,textureLod(A,u-d,0.).z);}
  else c=textureLod(A,u,0.).xyz;
  c+=textureLod(M,u,0.).xyz*P.y;
  c*=U[22].w;
  if(P.x>.5){c=aces(c*.8);float g=dot(c,vec3(.3,.6,.1));c=max(mix(vec3(g),c,1.22),0.);c=mix(c,c*c*(3.-2.*c),.35);}
  c=pow(clamp(c,0.,1.),vec3(1./2.2));
  if(P.x>.5){c*=1.-.55*dot(v,v)*FADE;c+=(h2(f+fract(T)*97.)-.5)*.012;}
  if(P.w>0.){vec2 q=f/S;c*=1.-P.w*(.5+.5*cos(q.y*2.*PI/6.))*.6;c*=1.-P.w*dot(v,v)*.8;}
  c=mix(c,U[22].xyz,U[21].z);
  O=vec4(c,1.);
}
