#!/usr/bin/env python3
"""Incremental renderer. Each frame is cached under a hash of everything that can affect it: the uniforms the director
computes for that instant plus the source of the shaders its scene uses. After an edit, only frames that really changed render again.
  render.py status | run | import SRC:START:COUNT:FRAME ... | assemble audio.wav out.mp4"""
import os,re,sys,glob,time,hashlib,subprocess,numpy as np,cv2
NF=2475; CD='cache'; os.makedirs(CD,exist_ok=True)
def keys():
    subprocess.run('python3 gen.py >/dev/null; xvfb-run -a ./dirdump 0 %d dir.f32'%NF,shell=True,check=True)
    D=np.fromfile('dir.f32',np.float32).reshape(NF,14,24,4)
    r=lambda n:re.sub(r'\s+','',re.sub(r'/\*.*?\*/','',open('../sh/%s.glsl'%n).read(),flags=re.S))
    com=r('common'); i=com.index('if(GLS>.0){'); j=com.index('if(SCF>0.){'); nog=com[:i]+com[j:]
    sh={}
    K=[]
    for f in range(NF):
        U=D[f,0]; sc=int(U[23,1]); g=U[11,0]>0; k=(sc,g)
        if k not in sh: sh[k]=hashlib.sha1((( com if g else nog)+r('s%d'%sc)+r('main')+r('bloom')+r('post')).encode()).digest()
        V=D[f].copy()
        if sc==0: V[0,0,:]=0                                  # the doodle ignores the clock
        if sc!=6: V[1:]=0                                     # only the space act reads the flight plan
        K.append(hashlib.sha1(sh[k]+np.round(V,5).tobytes()).hexdigest()[:20])
    return K,D
P=lambda k:'%s/%s.jpg'%(CD,k)
save=lambda k,im:(cv2.imwrite(CD+'/tmp.jpg',im,[1,98,cv2.IMWRITE_JPEG_SAMPLING_FACTOR,cv2.IMWRITE_JPEG_SAMPLING_FACTOR_444]),os.rename(CD+'/tmp.jpg',P(k)))
if __name__=='__main__':
    K,D=keys(); miss=[f for f in range(NF) if not os.path.exists(P(K[f]))]; cmd=sys.argv[1]
    print(len(miss),'of',NF,'frames to render',[(s,sum(int(D[f,0,23,1])==s for f in miss)) for s in range(7)],flush=True)
    if cmd=='import':
        for a in sys.argv[2:]:
            src,st,n,fr=a.split(':'); st,n,fr=int(st),int(n),int(fr); c=cv2.VideoCapture(src)
            for i in range(st+n):
                ok,im=c.read(); assert ok,(src,i)
                if i>=st: save(K[fr+i-st],im)
        print('imported')
    if cmd=='run':
        subprocess.run('./build.sh r.elf $(cat flags.txt) 2>&1 | grep -v RWX',shell=True)
        uniq=[];seen=set()
        for f in miss:
            if K[f] not in seen: seen.add(K[f]);uniq.append(f)
        out='/dev/shm/rf'; subprocess.run('rm -rf %s; mkdir -p %s'%(out,out),shell=True); t0=time.time(); done=0
        env=dict(os.environ,LP_NATIVE_VECTOR_WIDTH='256',OUT=out)
        for b in range(0,len(uniq),300):
            todo=uniq[b:b+300]; env['CAPT']=' '.join(map(str,todo))
            p=subprocess.Popen('xvfb-run -a -s "-screen 0 1920x1080x24" env LD_PRELOAD=$PWD/shim2.so ./r.elf >/dev/null 2>&1',shell=True,env=env)
            while True:
                end=p.poll() is not None
                for x in sorted(glob.glob(out+'/*.ppm')):
                    save(K[int(x[-9:-4])],cv2.imread(x)); os.remove(x); done+=1
                    if done%25==0: open('render.log','a').write('%d/%d %.0fs\n'%(done,len(uniq),time.time()-t0))
                if end: break
                if time.time()-t0>float(os.environ.get('TLIM','1e9')):
                    subprocess.run('pkill -x r.elf',shell=True); print(done,'rendered this chunk, about',len(uniq)-done,'left'); sys.exit()
                time.sleep(.3)
        open('render.log','a').write('finished %d\n'%done)
    if cmd=='assemble':
        assert not miss
        p=subprocess.Popen(['ffmpeg','-y','-loglevel','error','-f','rawvideo','-pix_fmt','bgr24','-s','1920x1080','-r','30','-i','-','-i',sys.argv[2],'-map','0:v','-map','1:a','-vf','scale=out_color_matrix=bt709:out_range=tv','-c:v','libx264','-preset','medium','-crf','20','-maxrate','18M','-bufsize','30M','-pix_fmt','yuv420p','-colorspace','bt709','-color_primaries','bt709','-color_trc','bt709','-color_range','tv','-af','apad','-t',repr(NF/30),'-c:a','aac','-aac_coder','fast','-aac_tns','0','-aac_is','0','-aac_pns','0','-b:a','320k','-movflags','+faststart',sys.argv[3]],stdin=subprocess.PIPE)
        for k in K: p.stdin.write(cv2.imread(P(k)).tobytes())
        p.stdin.close(); p.wait()
