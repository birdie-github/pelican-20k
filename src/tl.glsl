/* the director: writes all 24 uniforms of the frame, one per pixel */
vec4 V[24];
/* flight plan of pelican i at bar q: echelon past the planet, then a line that winds into a vortex and drains into the hole */
vec4 P(int i,float q,out vec3 u){
  float f=float(i),r=6.4*f-38.4,w=abs(r)/38.4,e=clamp((q-4.-w)/2.,0.,1.),k=max(q-2.7,0.),a=k*k*(1.5-w)+5.*e*e;
  u=vec3(0.,1.,0.);
  float S=T/1.875-26.;
  if(S<1.85){ /* the leader glides into frame, the others peel in from behind the camera one after another */
    w=1.-clamp(i>0?(q-.72-.045*f)/.5:q/.34,0.,1.);
    return vec4(vec3(-3.1*f,.45*sin(q*3.75+f*1.9)+.3*f,-6.3*f)+(i>0?vec3(-34.,16.,30.+6.*f):vec3(-7.,-2.5,6.))*w*w*w,1.);
  }
  vec3 n=vec3(0.,sin(a),cos(a))*(r<0.?-1.:1.);
  S=1.-clamp((q-1.88-.16*w)/.6,0.,1.);S*=S*S;
  u=normalize(mix(u,-n,smoothstep(3.2,4.4,q)));
  return vec4(vec3(95.*smoothstep(2.5,4.4,q)+195.*pow(e,2.4),(1.-smoothstep(2.8,3.6,q))*.5*sin(q*3.75+f*1.9),0.)+vec3(-95.,9.+2.*sin(f*2.4),0.)*S+n*abs(r)*(1.+.2*smoothstep(2.8,4.4,q))*(1.-e*e*e),e<1.?1.+1.3*smoothstep(2.8,4.6,q):0.);
}
void main(){
  float t=T,b=t/1.875,e=b*4.,s,k,a,m,v=t*9.,w=0.,p=.24,h=0.,c=1.,f=1.8,o=0.,g=0.,n=0.,l=.1,x=0.,u=0.,q=0.,y=1.,i=0.,d=1.,j=1.,z=.06*sin(e*PI*2.),r=b>=8.&&b<42.?exp(-fract(e)*4.5):0.;
  vec3 C=vec3(0.,2.4,10.),D=vec3(0.,2.4,0.),E=vec3(0.),G=vec3(1.),H=vec3(0.,.33,.36),I=vec3(.62,.34,-.66);
  for(int i=0;i<24;i++)V[i]=vec4(0.);
  if(b<4.||b>=42.){
    if(b>5.){t-=22.5;b-=12.;}
    j=l=y=0.;
    V[17]=vec4(3.05,.3,2.3,mod(floor(t*8.+.001),480.));
    if(b>=30.){
      k=smoothstep(30.5,31.3,b);k=smoothstep(0.,1.,k);
      s=.10625;a=s*pow(3.05/s,k);m=(a-s)/(3.05-s);
      V[17]=vec4(a,mix(vec2(.86,4.68),vec2(.3,2.3),m),b<31.25?0.:V[17].w);
    }
    V[18].x=min(abs(b-2.86),min(abs(b-3.),abs(b-3.62)))<.035?.05:1.;
  }else if(b<8.){
    i=1.;j=y=d=0.;s=b<6.?10.:15.;
    a=floor(t*s)/s;v=a*5.;z=.06*sin(a/.46875*PI*2.);
    C=vec3(.3,3.4,40.);D=vec3(.3,2.35,0.);f=13.;H=vec3(.3);x=.1;l=0.;q=exp(56.-b*14.);V[23].z=3.;
    if(b>=6.){V[23].z=4.;v=a*7.;D.y=2.3;f=12.2;H=vec3(.9,.1,.15);x=.35;l=.07;q+=.8*exp(84.-b*14.);V[17].x=1.;}
    V[17].y=(b-6.)*281.25-250.;
  }else if(b<12.){
    i=2.;v=t*11.;s=b-8.;
    k=s/2.-1.;
    if(s<2.){a=mix(1.05,.62,s/2.);C=vec3(9.*cos(a)-1.,1.1+.5*s,9.*sin(a)+1.);D=vec3(-.1,2.75,0.);f=1.95;}
    else{C=mix(vec3(-1.6,.45,8.2),vec3(1.8,2.6,8.8),smoothstep(0.,1.,k));D=mix(vec3(.3,2.1,0.),vec3(.4,2.9,0.),k);f=mix(1.7,2.05,k);o=.06*(1.-k);}
    H=vec3(1.,.1,.6);l=.42;u=.8;V[22].w=1.05;x=.1;q=exp(-s*9.);G=vec3(1.,.4,.8);
  }else if(b<18.){
    i=3.;V[23].w=.17;v=t*10.;s=b-12.;k=fract(s);D=vec3(.15,2.75,0.);
    if(s<2.){C=mix(vec3(5.6,1.35,7.),vec3(2.,2.5,8.3),smoothstep(0.,2.,s));f=2.05;}
    else if(s<3.){C=mix(vec3(3.9,4.5,3.1),vec3(3.4,5.2,3.6),k);D=vec3(.95,4.45,0.);f=1.75;}
    else if(s<4.){C=mix(vec3(-5.2,.55,4.),vec3(-4.4,1.5,5.4),k);D=vec3(.3,2.35,0.);f=1.35;}
    else{
      w=smoothstep(0.,.32,s-4.);
      if(s<5.){E=vec3(0.,9.*k*k,-7.*smoothstep(.2,1.,k));g=.42*smoothstep(.02,.3,k)-.12*smoothstep(.6,1.,k);C=vec3(5.8-2.5*k,.7+E.y*.55,7.8+E.z*.7);D=E+vec3(.2,2.7,0.);f=1.25;}
      else{E=vec3(0.,27.5+3.*k,-7.);g=.16;n=-.16+.2*k;a=mix(2.25,.85,k);C=E+vec3(11.*cos(a),3.4-1.6*k,11.*sin(a));D=E+vec3(.4,2.7,0.);f=1.95;I.y=.2;}
      c=.6;
    }
    V[18].xyz=normalize(I);V[17]=vec4(s>=4.25?1.:0.,.03,0.,0.);
    l=.13;u=.5;V[22].w=.92;q=.8*exp(-s*7.)+smoothstep(5.82,6.,s);G=vec3(1.,.93,.8);p=.24+.03*sin(e*PI);
  }else if(b<22.){
    i=4.;s=b-18.;v=200.+s*28.125+4.*s*s;w=.86;c=.8;
    o=.25*sin(s*1.7);n=.35*sin(s*2.1);g=.06*sin(s*3.);E.y=.25*sin(s*2.4)-.4;f=1.05;k=s/1.5;
    if(s<1.5){C=mix(vec3(-6.8,4.5,1.6),vec3(-5.6,3.2,-1.8),k);D=vec3(2.5,2.7,0.);}
    else if(s<3.){C=mix(vec3(6.6,1.5,2.),vec3(5.6,3.9,1.8),k-1.);D=vec3(0.,2.9,0.);}
    else{k=s-3.;C=mix(vec3(-5.,1.8,-1.4),vec3(-8.4,3.,0.),k);D=vec3(4.,2.7,0.);f=mix(1.,.72,k);V[17].w=k*k;V[18].x=.04;}
    V[17].xyz=vec3(1.2+.1*sin(s*1.6),s<1.5?0.:s<3.?6.:9.,s*.17);
    H=vec3(.9,.1,.3);l=.2;u=.8;V[22].w=1.05;q=exp(-s*6.);G=vec3(1.,.93,.8);
  }else if(b<26.){
    i=5.;s=b-22.;v=t*8.;j=y=0.;
    /* 2, 4, 8, 16 cuts per bar; ordered so neighbours have similar brightness */
    k=floor(s);a=exp2(k+1.);m=floor(fract(s)*a);
    int S=int[](0,1, 13,3,4,2, 8,14,19,10,16,6,5,12, 15,41,17,49,7,45,11,64,37,50,35,36,42,44,38,51)[int(a-2.+m)];
    V[17].y=float(S/32);m=float(S%32);k=fract(fract(s)*a)*2./a;
    a=1.57-.14*(mod(m*5.+V[17].y*3.,7.)-3.);bool W=m>5.&&m!=9.&&m!=13.&&m!=16.&&m!=19.;
    k=(W?11.5:9.4)-k;C=vec3(k*cos(a),2.6+.5*mod(m*3.,4.),k*sin(a));D=vec3(.25,2.6,0.);f=W?2.2:m==2.?1.8:2.15;
    w=W?.9:0.;V[17].x=m;H=vec3(.05,.4,.7);l=m==1.||m==3.||m==7.||m==9.||m==15.||m==17.?.12:0.;h=W?1.:0.;
  }else{
    i=6.;s=b-26.;v=t*12.;w=1.;c=1.2;H=vec3(1.,.65,.1);
    h=1.-smoothstep(.3,.6,s);h=1.-h*h;V[23].w=s<2.75?.17:0.;
    m=0.;V[17]=vec4(290.,2.6,0.,s<1.85?0.:9.);V[18].z=.15;V[23].x=1.;
    if(s<1.1){k=smoothstep(.55,1.1,s);C=mix(vec3(3.2,5.5,2.5),vec3(6.8,4.6,7.6),k);D=mix(vec3(1.05,4.8,0.),vec3(-.6,3.4,0.),k);f=1.8;}
    else if(s<1.85){k=smoothstep(1.,1.95,s);C=mix(vec3(13.,3.,5.),vec3(9.,10.5,11.),k);D=mix(vec3(-4.,3.4,-5.),vec3(-8.,1.6,-11.),k);f=1.5;o=.1-.2*k;}
    else{V[23].x=0.;V[18].z=1.;V[19].w=.3;
      if(s<4.){k=smoothstep(1.7,4.,s);C=mix(vec3(-38.,14.,10.),vec3(-30.,6.5,-3.),k);D=mix(vec3(30.,3.,0.),vec3(60.,2.5,0.),k);f=1.3;}
      else{
        /* the flock is gone at 7: hold everything and go once around the hole, over the disk, through its plane, under it */
        k=smoothstep(7.,14.,s);a=s/6.-2./3.-k;m=1.35*smoothstep(.12,.75,a)+6.2832*k;x=.6*sin(6.2832*k);h=smoothstep(7.,8.,s);
        D=vec3(290.,2.6,0.);C=D+(1.-.8*k*(1.-k))*mix(mix(320.,105.,smoothstep(.1,.6,a)),58.,smoothstep(.78,1.,a))*vec3(-cos(m),.012+.12*sin(a*PI)+x,sin(m));C.z-=3.-3.*smoothstep(0.,.2,a);
        f=mix(1.3,1.55,a);o=.4*sin(a*4.5);
        m=smoothstep(.9,.995,a);V[18].x=m;V[18].z=1.2;V[19].w=.3-.3*h+1.2*smoothstep(.8,.95,a)*(1.-m);r*=1.-m;y=1.-m;V[22].w=1.+.15*a;x=0.;c=1.+h;h=1.;}
    }
    l=.22-.22*m;u=(.55+c*r-r)*(1.-m);q=exp(-s*5.);f*=1.+.02*r*c;c=1.2;
  }
  for(int i=0;i<2;i++){
    a=float(i)*PI-v/2.6*c;
    vec2 P=vec2(.17+.36*cos(a),.36*sin(a)-1.93);k=min(length(P),2.395);
    a=atan(P.y,P.x)+acos((k*k-.096)/(2.36*k));
    V[12+i]=vec4(1.18*cos(a)-.42,2.95+1.18*sin(a),.36,0.);
    V[14+i]=vec4(P.x-.42,P.y+2.95,.34,0.);
  }
  vec3 J=normalize(D-C),K=normalize(cross(J,vec3(0.,1.,0.))),L=cross(K,J);
  V[0]=vec4(t,b,r,0.);V[1].z=y;V[2]=vec4(C,f);
  V[3].xyz=K*cos(o)+L*sin(o);V[4].xyz=L*cos(o)-K*sin(o);V[5].xyz=J;V[6].xyz=E;
  J=vec3(-sin(g),cos(g),0.);K=vec3(0.,0.,1.);
  V[7].xyz=vec3(cos(g),sin(g),0.);V[8].xyz=J*cos(n)+K*sin(n);V[9].xyz=K*cos(n)-J*sin(n);
  V[10]=vec4(mod(v,2.*PI),w,.42*sin(e*PI)+.18,p);V[11]=vec4(h,d,0.,z);
  V[16].x=v;V[19].xyz=H;V[20]=vec4(j,l,u,x);
  V[21].z=min(q,1.)*(b<17.8||b>=18.?.8:1.);
  V[22]=vec4(G,V[22].w==0.?1.:V[22].w);V[23].y=i;
  O=V[int(gl_FragCoord.x)];
  if(gl_FragCoord.y>1.){ /* rows 1..13: where each pelican has been. texel 0 = now, 18 = heading, 19 = up, 20 = where it let go + time since */
    int I=int(gl_FragCoord.y)-1,k=int(gl_FragCoord.x);
    s=b-26.;a=k<18?float(k)*(.04+.0024*float(k)):0.;
    vec3 Z=vec3(290.,2.6,0.);
    /* r = 15 rs: from here on gravity does the choreography */
    c=9.;m=3.6;
    if(s>3.6)for(int n=0;n<16;n++){d=(c+m)*.5;if(length(P(I,d,K).xyz-Z)<135.)c=d;else m=d;}
    s-=a;m=max(s-c,0.)*62.;s=min(s,c);
    O=P(I,s,J);if(m<=0.)O.x-=55.*a;
    vec3 X=normalize((O-P(I,s-a-.01,K)).xyz+vec3(.55,0.,0.));J=normalize(J-X*dot(J,X));O.xyz+=J*O.w;
    if(k<18&&m>0.){
      X=(O.xyz-Z)/9.;d=length(X);c=1.;q=d;
      for(int n=0;n<16;n++){y=(c+q)*.5;if(fall(y)>fall(d)-m)q=y;else c=y;}
      X*=q/d;X.yz=rot(4./sqrt(q)-4./sqrt(d))*X.yz;O.xyz=Z+X*9.;
    }
    if(k==18)O=vec4(X,m>54.?0.:O.w);if(k==19)O.xyz=J;if(k==20)O.w=m;
  }
}
