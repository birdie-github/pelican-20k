# carry names.json over an edit that adds, drops or moves functions: trfuncs.py OLD_LOG NEW_LOG OLD_NAMES OLD_SHADER_DIR
import json,re,ast,string,sys
r=lambda f:ast.literal_eval(open(f).read().split('renamed ')[1].strip())
o,n=r(sys.argv[1]),r(sys.argv[2]);inv={v:k for k,v in o.items()};tr=lambda w:n.get(inv.get(w,w),inv.get(w,w))
F=lambda p:[m[1] for m in re.finditer(r'(?:^|(?<=[;}\n ]))(?:float|bool|vec[234]|mat[23]|void) (\w+)\([^;{]*\)\s*\{',re.sub(r'/\*.*?\*/','',open(p).read(),flags=re.S)) if m[1]!='hue']
O=sys.argv[4];fm={k:(F(O+'/'+f+'.glsl'),F(('' if f=='tl' else '../sh/')+f+'.glsl')) for k,f in {0:'common',4:'s3',7:'s6',10:'main',11:'tl'}.items()}
keys=[tuple(k) for k in json.load(open('ren.keys'))];K=set(keys);out={}
for a,b,c,d in json.load(open(sys.argv[3])):
    A=[a]
    if a in fm and b>=0:
        f=fm[a][0][b]
        for q in [a,0]:
            if q in fm and f in fm[q][1]: a,b=q,fm[q][1].index(f);break
        else: continue
    k=(a,b,tr(c))
    if k in K: out[k]=d
used=set(out.values())|{k[2] for k in keys}
free=(a+b for a in string.ascii_letters for b in string.ascii_letters if a+b not in used and a+b not in('if','in','do'))
miss=[k for k in keys if k not in out]
for k in miss: out[k]=next(free)
json.dump([list(k)+[d] for k,d in out.items()],open('names.json','w'));print(len(keys),'names,',len(miss),'new')
