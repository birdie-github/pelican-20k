void main(){
  vec2 f=gl_FragCoord.xy;ivec2 i=ivec2(f);
  if(AAP>.5&&AAP<1.5){ /* edge finder: discards flat pixels, leaving them out of the stencil */
    vec3 c=texelFetch(A,i,0).xyz,l=c,h=c;
    for(int k=0;k<4;k++){vec3 s=texelFetch(A,i+ivec2(k==0?1:k==1?-1:0,k==2?1:k==3?-1:0),0).xyz;l=min(l,s);h=max(h,s);}
    l=l/(1.+l);h=h/(1.+h);
    vec3 d=h-l;
    if(U[23].w<=0.&&max(d.x,max(d.y,d.z))<.075)discard;
    O=vec4(0);return;
  }
  vec3 s=vec3(0.);int k=0,n=1;
  bool ph=U[23].w>0.; /* photographic: a real shutter and aperture, so every pixel is an average of many samples */
  if(AAP>1.5){if(ph)n=28;else{s=min(texelFetch(A,i,0).xyz,vec3(6.));k=1;n=4;}}
  for(;;){
    vec2 o=k==0?vec2(0.):k==1?vec2(.375,.125):k==2?vec2(-.125,.375):vec2(-.25,-.375);
    if(ph&&n>1){vec4 j=fract(float(k)*vec4(.8566,.7339,.6287,.5386)+vec4(h2(f),h2(f+7.),h2(f+13.),h2(f+29.)));
      o=j.xy-.5;BL=(fract(float(k)/28.+h2(f+3.))-.5)*U[23].w;AP=sqrt(j.z)*vec2(cos(j.w*6.2832),sin(j.w*6.2832));} /* exits at the bottom: software renderers would otherwise shade once more for nothing */
    vec3 c=render(f+o).xyz;
    c=mix(vec3(0.),c,vec3(greaterThanEqual(c,vec3(0.)))); /* NaN never leaves the building */
    s+=min(c,vec3(n==1?60.:6.));
    if(++k>=n)break;
  }
  O=vec4(s/float(n),1.);
}
