# hill-climb over data layout and compiler flags, scored by packed size of the code half
import json,os,random,subprocess,sys,time,shutil,concurrent.futures as cf
T=float(sys.argv[1]); random.seed(int(sys.argv[2])); W=int(sys.argv[3])
S=open('score.py').read(); ns={}
exec(S[:S.index('LAY=')].replace("exec(open('score.txt').read())",'') ,ns)
base=json.load(open('layout.json')) if os.path.exists('layout.json') else {}
cur={'ins_fields':base.get('ins_fields','wave pw uni det a d s r cut env cd res vib vol rev echo wid pan fm drv gl'.split()),'hit_fields':base.get('hit_fields','f0 f1 fd td tone noise nd hp vol rev dk dr'.split()),'cols':base.get('cols','I B E D L V R O'.split()),'ins':base.get('ins',list(ns['INS'])),'dr':base.get('dr',list(ns['DR']))}
for i in range(W):
    os.makedirs('L%d'%i,exist_ok=True)
    for f in 'tiny.cpp synth_d.inc font.bin sh.bin build.sh link.ld cm cm.par score.py score.txt imports.bin flags.txt'.split(): shutil.copy(f,'L%d/'%i)
off=None
def ev(i,L):
    d='L%d'%i; json.dump(L,open(d+'/layout.json','w'))
    o=subprocess.run('python3 score.py >/dev/null && PASSES=1 ./build.sh b $(cat flags.txt) && EST=1 ./cm b $(python3 -c "print(open(\'b\',\'rb\').read().index(open(\'sh.bin\',\'rb\').read()))") 0 1',shell=True,cwd=d,capture_output=True,text=True).stdout
    try: return float(o.split('(')[1].split('+')[0])
    except Exception: return 1e9
best=ev(0,cur); print('start',best,flush=True); t0=time.time(); n=0
with cf.ThreadPoolExecutor(W) as ex:
    while time.time()-t0<T:
        c=[]
        for i in range(W):
            L={k:list(v) for k,v in cur.items()}
            for _ in range(random.choice([1,1,2,3])):
                k=random.choice(['ins_fields','ins_fields','hit_fields','cols','ins','dr']); v=L[k]; a=random.randrange(len(v)); b=random.randrange(len(v)); x=v.pop(a); v.insert(b,x)
            c.append(L)
        r=list(ex.map(ev,range(W),c)); n+=W; j=min(range(W),key=lambda q:r[q])
        if r[j]<best-.01: best=r[j]; cur=c[j]; json.dump(cur,open('layout.json','w')); print('%.0fs %d %.1f'%(time.time()-t0,n,best),flush=True)
print('end',best,n)
