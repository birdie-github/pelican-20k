#!/bin/bash
# pv.sh WIDTH "frames" COLS out.jpg : build a preview binary and tile the frames
python3 gen.py | grep -E 'NOT|rror'; ./build.sh p.elf $(cat flags.txt) -DPW=$1 -DPREVIEW=1 2>&1 | grep -v RWX; xvfb-run -a ./chk
rm -rf /tmp/pv; mkdir -p /tmp/pv; export OUT=/tmp/pv CAPT="$2" LP_NATIVE_VECTOR_WIDTH=256
timeout 590 xvfb-run -a -s "-screen 0 1920x1080x24" env LD_PRELOAD=$PWD/shim2.so ./p.elf >/tmp/pv.log 2>&1
python3 - $3 $4 <<'P'
import cv2,glob,numpy as np,sys
f=sorted(glob.glob('/tmp/pv/*.ppm'));c=int(sys.argv[1]);I=[]
for x in f:
    i=cv2.imread(x);cv2.putText(i,x[-9:-4],(4,14),0,.45,(255,255,255),1);I.append(i)
while len(I)%c:I.append(I[0]*0)
cv2.imwrite(sys.argv[2],np.vstack([np.hstack(I[k:k+c]) for k in range(0,len(I),c)]),[1,88]);print(len(f),'frames')
P
