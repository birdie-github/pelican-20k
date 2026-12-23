void main(){
  vec2 u=gl_FragCoord.xy/R;vec3 c=vec3(0.);float w=.32,s=0.;
  for(int l=2;l<8;l++){vec2 d=vec2(exp2(float(l)))/U[21].xy*.75;float f=float(l);
    vec3 k=textureLod(A,u+d*vec2(1.,.3),f).xyz+textureLod(A,u+d*vec2(-.3,1.),f).xyz+textureLod(A,u-d*vec2(1.,.3),f).xyz+textureLod(A,u-d*vec2(-.3,1.),f).xyz+textureLod(A,u,f).xyz;
    k=max(k/5.-.35,0.);c+=k*w;s+=w;w*=.8;}
  O=vec4(c/s,1.);
}
