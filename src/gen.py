# sh/*.glsl + tl.glsl -> sh.bin, the minified shader text
import re,sys,collections
from minify import *
r=lambda n:open(f'../sh/{n}.glsl').read()
com=r('common')
com=com.replace('uniform vec4 U[24];\nuniform sampler2D N,A,F;','layout(location=0)uniform vec4 U[24];layout(binding=0)uniform sampler2D N;layout(binding=1)uniform sampler2D A;layout(binding=2)uniform sampler2D F;layout(binding=3)uniform sampler2D M;')
post=r('post').replace('uniform sampler2D M;\n','')
parts=[com]+[r(f's{i}') for i in range(7)]+[r('bloom'),post,r('main'),open('tl.glsl').read()]
parts=[mini(p) for p in parts]
CL=[('float fr=mix(1.5,1.5,1.);',''),('p*fr+','p*1.5+'),('float gy=RO.y-0.;',''),('float sx=0.;',''),('abs(length((g.xz-vec2(0.,.0))/vec2(2.4,.55))-0.)','length(g.xz/vec2(2.4,.55))'),
('p*vec3(5.,5.,5.)+vec3(0.,-T*.0,0.)','p*5.'),('float ts=(-6.8-ro.z+ro.y*0.-(ro.y)*0.)/rd.z;',''),('ts=dot(vec3(0.,0.,-6.8)-ro,sn)','float ts=dot(vec3(0.,0.,-6.8)-ro,sn)'),
('+.35/(r+.05)*.0-0.',''),('*mix(1.,smoothstep(-.18,.18,b-(.55-l*1.35)),1.)','*smoothstep(-.18,.18,b-(.55-l*1.35))'),('*.25*4./4.','*.25'),('sag*-1.+.1-.2,0.','sag-.1,0.') if 0 else ('',''),
('vec2(pd.xy',"vec2(pd.xy"),('atan(v.y,v.x)*1.','atan(v.y,v.x)'),('l=max(l,h)','l=max(l,h)')]
CL+=[('vec3 hue(float h){return clamp(abs(fract(h+vec3(0.,.667,.333))*6.-3.)-1.,0.,1.);}',"")]
CL=[x for x in CL if x[0]!='atan(v.y,v.x)*1.']
for a,b in CL:
    if not a or a==b: continue
    n=sum(p.count(a) for p in parts)
    if not n: print('NOT FOUND',a)
    parts=[p.replace(a,b) for p in parts]
# unused macros / functions in the common part
allt='\n'.join(parts)
for n in re.findall(r'#define (\w+)',parts[0]):
    if len(re.findall(r'\b%s\b'%n,allt))==1: parts[0]=re.sub(r'#define %s\b.*\n'%n,'',parts[0]); print('drop macro',n)
fn=re.findall(r'(?:float|vec[234]|mat2|void) (\w+)\(',allt)
print('unused fn',[n for n in fn if len(re.findall(r'\b%s\b'%n,allt))==1 and n!='main'])
def num(s):
    s=re.sub(r'(?<![\w.])0+\.(\d+)',r'.\1',s)
    s=re.sub(r'(?<![\w.])(\d*\.\d*?)0+(?![\d.eE])',lambda k:k[1] if k[1]!='.' else '0.',s)
    return s
parts=[num(p) for p in parts]
kw=set('''layout location binding uniform sampler2D out in inout const int float bool void vec2 vec3 vec4 ivec2 mat2 mat3 if else for while return break continue discard true false bool struct version core define
main elif endif ifndef VAR gl_FragCoord sin cos tan asin acos atan pow exp exp2 log sqrt abs sign floor fract mod min max acos clamp mix step smoothstep length distance dot cross normalize reflect texelFetch textureLod greaterThanEqual'''.split())
ids=collections.Counter()
strip=[re.sub(r'\.[a-z]+','',p) for p in parts]
for p in strip:
    for w in re.findall(r'\b[A-Za-z_]\w*\b',re.sub(r'\b\d[\w.]*','',p)): 
        if w not in kw: ids[w]+=1
used=set(ids)|kw
import string
import os
MODE=os.environ.get('REN','1')
cand=[a+b for a in string.ascii_lowercase for b in string.ascii_lowercase if a+b not in used and a+b not in('if','in','do')]
ren={}
single=[x for x in string.ascii_letters+'_' if x not in used]
print('free single',single)
for w,c in ids.most_common():
    if MODE=='0': break
    if len(w)>(1 if MODE in '34' else 2): ren[w]=single.pop(0) if MODE in '24' and single else cand.pop(0)

print(len(ids),'ids; renamed',ren)
def sub(p):
    return re.sub(r'(?<![\w.])([A-Za-z_]\w*)\b',lambda k:ren.get(k[1],k[1]),p)
parts=[sub(p) for p in parts]
parts[0]='#version 430\n'+parts[0]
blob=b'\0'.join(p.rstrip('\n').encode()+(b'\n' if i in(0,) or 1 else b'') for i,p in enumerate(parts))+b'\0'

# --- scoped renaming: every local variable of every function is its own symbol; names.json holds the names found by ren.cpp
import json
KW=kw|{'elif','endif','ifndef'}
gl0=set(re.findall(r'#define (\w+)',parts[0]))|set('UNAFMO')
def funcs(p):
    # spans of function definitions: (start,end)
    out=[]
    for m in re.finditer(r'(?:^|(?<=[;}\n ]))(?:float|bool|vec[234]|mat[23]|void|vec4) \w+\(',p):
        j=m.end();d=1
        while d: d+={'(':1,')':-1}.get(p[j],0);j+=1
        if p[j]!='{': continue
        j+=1;d=1
        while d: d+={'{':1,'}':-1}.get(p[j],0);j+=1
        out.append((m.start(),j))
    return out
glob=[]
for k,p in enumerate(parts):
    s=p;
    for a,b in reversed(funcs(p)): s=s[:a]+re.match(r'\w+ (\w+)\(',s[a:b])[1]+' '+s[b:]
    s=re.sub(r'\w+ \w+\([^)]*\);','',s)
    s=re.sub(r'\b\d[\w.]*','',re.sub(r'(?<=[\w\])])\.[a-z]+','',s))
    glob.append({w for w in re.findall(r'[A-Za-z_]\w*',s) if w not in KW})
FIX=set('UNAFMO')|{ren.get('render','render')}
toks=[];sym={}
for k,p in enumerate(parts):
    F=funcs(p);G=glob[k]|glob[0];pos=0
    for m in re.finditer(r'#version[^\n]*|\d[\w.]*|\.\d[\w.]*|(?<=[\w\])])\.[a-z]+|[A-Za-z_]\w*',p):
        w=m[0]
        if not re.match(r'[A-Za-z_]',w) or w in KW: continue
        f=next((i for i,(a,b) in enumerate(F) if a<=m.start()<b),-1)
        if w in glob[0] and (k==0 or w not in glob[k] or True) and not(f>=0 and w not in G): key=(0,-1,w) if w in glob[0] else (k,-1,w)
        elif w in glob[k]: key=(k,-1,w)
        else: key=(k,f,w)
        toks.append((k,p[pos:m.start()],None)); toks.append((k,w,key)); pos=m.end(); sym.setdefault(key,w)
    toks.append((k,p[pos:]+('\n' if not p.endswith('\n') else '')+'\0' if 0 else p[pos:].rstrip('\n')+'\n\0',None))
ids={k:i for i,k in enumerate(sym)}
nm={}
if os.path.exists('names.json') and os.environ.get('REN')!='0':
    for a,b,c,d in json.load(open('names.json')): nm[(a,b,c)]=d
name={k:k[2] if k[2] in FIX else nm.get(k,k[2]) for k in ids}
bad=[]
gn=[{name[k] for k in ids if k[1]==-1 and k[0] in(0,p)} for p in range(12)]
for p in range(12):
    L=[x for x,_ in {(name[k],k[2]) for k in ids if k[1]==-1 and k[0] in(0,p)}] # a prototype in part 0 may share its name
    if len(L)!=len(set(L)): bad.append(('global',p,[x for x in L if L.count(x)>1]))
for (p,f) in {k[:2] for k in ids if k[1]>=0}:
    L=[name[k] for k in ids if k[:2]==(p,f) and not(name[k]==k[2] and (0,-1,k[2]) in ids)]
    if len(L)!=len(set(L)) or set(L)&gn[p] or set(L)&KW: bad.append((p,f,set(L)&gn[p]))
if bad and nm: print('names.json is stale (%s): ignoring'%bad[:2]); name={k:k[2] for k in ids}
blob=''.join(name[k] if k else t for _,t,k in toks).encode()
with open('ren.in','wb') as f:
    f.write(('%d %d\n'%(len(ids),len(toks))).encode())
    for k,i in ids.items(): f.write(('%d %d %s %d\n'%(k[0],k[1],name[k],k[2] in FIX)).encode())
    for p,t,k in toks: f.write(('%d %d\n'%(ids[k] if k else -1,len(t))).encode()+(b'' if k else t.encode()))
json.dump([list(k) for k in ids],open('ren.keys','w'))
open('sh.bin','wb').write(blob); print('shader blob',len(blob))
