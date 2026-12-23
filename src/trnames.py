# carry names.json over an edit to the shaders: trnames.py OLD_RENAME_LOG NEW_RENAME_LOG OLD_NAMES [PART:INDEX of an inserted function]
import re,ast,json,sys,string
r=lambda f:ast.literal_eval(open(f).read().split('renamed ')[1].strip())
o,n=r(sys.argv[1]),r(sys.argv[2]); inv={v:k for k,v in o.items()}
tr=lambda w:n.get(inv.get(w,w),inv.get(w,w))
N=json.load(open(sys.argv[3]))
if len(sys.argv)>4:
    p,f=map(int,sys.argv[4].split(':')); N=[[a,b+(a==p and b>=f),c,d] for a,b,c,d in N]
keys=[tuple(k) for k in json.load(open('ren.keys'))]; K=set(keys)
out={(a,b,tr(c)):d for a,b,c,d in N}; out={k:d for k,d in out.items() if k in K}
miss=[k for k in keys if k not in out]; print(len(keys),len(out),'missing',miss)
used=set(out.values())|{k[2] for k in keys}
free=(a+b for a in string.ascii_letters for b in string.ascii_letters if a+b not in used and a+b not in('if','in','do'))
for k in miss: out[k]=next(free)
json.dump([list(k)+[d] for k,d in out.items()],open('names.json','w'))
