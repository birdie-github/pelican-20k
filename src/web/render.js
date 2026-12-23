// WebGL2 port of tiny.cpp's frame loop, running in a worker. Messages: init | still{f} | run{a,b}
let gl,cv,P=[],TG=[],tx=[],U=new Float32Array(96),W=1920,H=1080,ST=6;
const post=(m,t)=>postMessage(m,t||[]);
const bind=(u,t)=>{gl.activeTexture(gl.TEXTURE0+u);gl.bindTexture(gl.TEXTURE_2D,t)};
const par=(a,b)=>{gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MAG_FILTER,a);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_MIN_FILTER,b)};
async function init(){
  cv=new OffscreenCanvas(W,H);gl=cv.getContext('webgl2',{antialias:false,alpha:false,preserveDrawingBuffer:true,powerPreference:'high-performance'});
  gl.getExtension('EXT_color_buffer_float');gl.getExtension('OES_texture_float_linear');const par8=gl.getExtension('KHR_parallel_shader_compile');
  const S=(t,s)=>{const x=gl.createShader(t);gl.shaderSource(x,s);gl.compileShader(x);return x};
  const V=`#version 300 es
void main(){gl_Position=vec4(gl_VertexID==1?3.:-1.,gl_VertexID==2?3.:-1.,0,1);}`;
  const t0=performance.now(),v=S(gl.VERTEX_SHADER,V);
  for(let i=0;i<10;i++){const p=gl.createProgram(),f=S(gl.FRAGMENT_SHADER,SH[0]+SH[i<9?i+1:11]+(i<7?SH[10]:''));gl.attachShader(p,v);gl.attachShader(p,f);gl.linkProgram(p);P[i]={p,f}}
  for(let i=0;i<10;i++){const q=P[i];
    while(par8&&!gl.getProgramParameter(q.p,par8.COMPLETION_STATUS_KHR))await new Promise(r=>setTimeout(r,20));
    if(!gl.getProgramParameter(q.p,gl.LINK_STATUS))throw Error('prog '+i+': '+(gl.getShaderInfoLog(q.f)+gl.getProgramInfoLog(q.p)).slice(0,600));
    gl.useProgram(q.p);q.u=gl.getUniformLocation(q.p,'U');['N','A','F','M','Hh'].forEach((n,k)=>{const l=gl.getUniformLocation(q.p,n);if(l)gl.uniform1i(l,k)})}
  const nz=new Uint8Array(262144);let x=1;
  for(let i=0;i<65536;i++){x^=x<<13;x^=x>>>17;x^=x<<5;nz[i*4+1]=x>>>11}
  for(let i=0;i<65536;i++)nz[i*4]=nz[((((i>>8)+17)&255)*256+((i+37)&255))*4+1];
  const ft=new Uint8Array(24*1024),text=(o,s)=>{for(const c of s){for(let i=0;i<40;i++)ft[o+(i%8)*1024+(i>>3)]=((FONT[(c.charCodeAt(0)-32)*5+(i>>3)]||0)>>(i%8)&1)?255:0;o+=6}};
  text(8192,"*** PELICAN.EXE *** 0% TEXTURES 0% MODELS 100% PELICAN ... GREETINGS TO EVERY BIRD ON A BIKE ...");text(16384," .:-=+*#%@0173$&?XZ~");
  gl.pixelStorei(gl.UNPACK_ALIGNMENT,1);tx=[gl.createTexture(),gl.createTexture()];
  bind(0,tx[0]);gl.texImage2D(gl.TEXTURE_2D,0,gl.RGBA8,256,256,0,gl.RGBA,gl.UNSIGNED_BYTE,nz);par(gl.LINEAR,gl.LINEAR);
  bind(2,tx[1]);gl.texImage2D(gl.TEXTURE_2D,0,gl.R8,1024,24,0,gl.RED,gl.UNSIGNED_BYTE,ft);par(gl.NEAREST,gl.NEAREST);
  bind(4,gl.createTexture());gl.texImage2D(gl.TEXTURE_2D,0,gl.R32F,1024,1,0,gl.RED,gl.FLOAT,new Float32Array(H1));par(gl.NEAREST,gl.NEAREST);
  gl.activeTexture(gl.TEXTURE1);
  [[W,H],[W,H],[W/4,H/4],[160,90],[320,180],[24,14]].forEach(([w,h],i)=>{const t=TG[i]={w,h,fb:gl.createFramebuffer(),tex:gl.createTexture(),rb:gl.createRenderbuffer()};
    gl.bindTexture(gl.TEXTURE_2D,t.tex);gl.texImage2D(gl.TEXTURE_2D,0,i<5?gl.RGBA16F:gl.RGBA32F,w,h,0,gl.RGBA,gl.FLOAT,null);
    if(i==5)par(gl.NEAREST,gl.NEAREST);else if(i>2)par(gl.NEAREST,gl.NEAREST_MIPMAP_NEAREST);else par(gl.LINEAR,gl.LINEAR_MIPMAP_LINEAR);
    gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_S,gl.CLAMP_TO_EDGE);gl.texParameteri(gl.TEXTURE_2D,gl.TEXTURE_WRAP_T,gl.CLAMP_TO_EDGE);if(i<5)gl.generateMipmap(gl.TEXTURE_2D);
    gl.bindFramebuffer(gl.FRAMEBUFFER,t.fb);gl.framebufferTexture2D(gl.FRAMEBUFFER,gl.COLOR_ATTACHMENT0,gl.TEXTURE_2D,t.tex,0);
    gl.bindRenderbuffer(gl.RENDERBUFFER,t.rb);gl.renderbufferStorage(gl.RENDERBUFFER,gl.DEPTH24_STENCIL8,w,h);gl.framebufferRenderbuffer(gl.FRAMEBUFFER,gl.DEPTH_STENCIL_ATTACHMENT,gl.RENDERBUFFER,t.rb);
    const s=gl.checkFramebufferStatus(gl.FRAMEBUFFER);if(s!=gl.FRAMEBUFFER_COMPLETE)throw Error('fb '+i+' '+s)});
  gl.disable(gl.DITHER);
  return {compile:Math.round(performance.now()-t0),err:gl.getError()};
}
function draw(p,fb,w,h,strips=1){
  gl.bindFramebuffer(gl.FRAMEBUFFER,fb);gl.viewport(0,0,w,h);U[4]=w;U[5]=h;gl.useProgram(P[p].p);if(P[p].u)gl.uniform4fv(P[p].u,U);
  if(strips<2)return gl.drawArrays(gl.TRIANGLES,0,3);
  gl.enable(gl.SCISSOR_TEST);                       // short command buffers keep the rest of the desktop responsive
  for(let i=0;i<strips;i++){const a=Math.round(h*i/strips);gl.scissor(0,a,w,Math.round(h*(i+1)/strips)-a);gl.drawArrays(gl.TRIANGLES,0,3);gl.flush()}
  gl.disable(gl.SCISSOR_TEST);
}
const one=new Uint8Array(4);
function frame(f){
  U.fill(0);U[0]=f/30;draw(9,TG[5].fb,24,14);gl.readPixels(0,0,24,1,gl.RGBA,gl.FLOAT,U);
  const sc=U[23*4+1]|0;let src=TG[U[23*4+2]|0];
  bind(3,TG[5].tex);bind(1,TG[1].tex);
  draw(sc,src.fb,src.w,src.h,src.w>400?ST:1);
  if(sc>1){
    gl.bindFramebuffer(gl.READ_FRAMEBUFFER,src.fb);gl.bindFramebuffer(gl.DRAW_FRAMEBUFFER,TG[1].fb);gl.blitFramebuffer(0,0,W,H,0,0,W,H,gl.COLOR_BUFFER_BIT,gl.NEAREST);
    gl.bindFramebuffer(gl.FRAMEBUFFER,TG[1].fb);gl.clear(gl.STENCIL_BUFFER_BIT);gl.bindTexture(gl.TEXTURE_2D,TG[0].tex);gl.enable(gl.STENCIL_TEST);
    for(let i=1;i<3;i++){const m=i>1;gl.colorMask(m,m,m,m);gl.stencilFunc(i<2?gl.ALWAYS:gl.EQUAL,1,255);gl.stencilOp(gl.KEEP,gl.KEEP,gl.REPLACE);U[3]=i;draw(sc,TG[1].fb,W,H,i>1?ST*2:1)}
    gl.disable(gl.STENCIL_TEST);src=TG[1];
  }
  gl.bindTexture(gl.TEXTURE_2D,src.tex);gl.generateMipmap(gl.TEXTURE_2D);U[84]=src.w;U[85]=src.h;
  draw(7,TG[2].fb,W/4,H/4);bind(3,TG[2].tex);draw(8,null,W,H);
  gl.readPixels(0,0,1,1,gl.RGBA,gl.UNSIGNED_BYTE,one);bind(3,TG[5].tex);
}
// run{discard:true} times a render without keeping it
onmessage=async e=>{const m=e.data;try{
  if(m.cmd=='init')post({ok:await init()});
  if(m.cmd=='still'){const t=performance.now();frame(m.f);const ms=performance.now()-t;
    post({ok:{f:m.f,ms:Math.round(ms),err:gl.getError()},bmp:await createImageBitmap(cv)})}
  if(m.cmd=='run'){const out=[];let bytes=0,bad=null;
    const enc=new VideoEncoder({output:c=>{const b=new Uint8Array(c.byteLength);c.copyTo(b);if(!m.discard)out.push(b);bytes+=b.length},error:x=>bad=x});
    enc.configure({codec:m.hevc?'hev1.1.6.L153.B0':'avc1.640033',width:W,height:H,bitrate:m.rate||80e6,framerate:30,latencyMode:'quality',[m.hevc?'hevc':'avc']:{format:'annexb'}});
    const t=performance.now(),T=[];
    for(let f=m.a;f<m.b;f++){const q=performance.now();frame(f);T.push(Math.round(performance.now()-q));if(gl.isContextLost()||bad)throw Error('stopped at '+f+' '+bad);
      const v=new VideoFrame(cv,{timestamp:Math.round((f-m.a)*1e6/30)});enc.encode(v,{keyFrame:(f-m.a)%30==0});v.close();
      while(enc.encodeQueueSize>4)await new Promise(r=>setTimeout(r,1));
      if(f%5==0)post({prog:f+1-m.a,of:m.b-m.a,s:(performance.now()-t)/1000})}
    await enc.flush();post({ok:{frames:T.length,sec:(performance.now()-t)/1000,bytes,err:gl.getError(),T},blob:new Blob(out)})}
}catch(x){post({ok:{error:String(x)}})}};
