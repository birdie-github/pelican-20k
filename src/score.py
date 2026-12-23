# human-readable score -> score.inc.  Pattern chars: . rest, - hold, 0-? chord tones, a-z semitones over the root, @-Z absolute pitch (@ = E)
INS=dict( #    wave pw   uni det  a    d   s   r    cut  env  cd  res vib vol  rev echo wid pan fm drv gl
 BEEP=(1,.5,1,0,.001,.01,1,.004,0,0,1,0,0,.13,0,0,0,0,0,0,0),
 CHIP=(1,.25,1,0,.001,.25,.6,.02,0,0,1,0,.2,.15,0,.25,0,0,0,0,0),
 TRIB=(2,0,1,0,.001,.1,1,.005,0,0,1,0,0,.19,0,0,0,0,0,0,0),
 WBAS=(0,0,2,.08,.002,.18,.5,.02,180,1800,.12,.35,0,.23,0,0,.1,0,0,0,0),
 PAD =(0,0,5,.16,.25,1,.9,.5,700,900,1.5,.1,0,.07,.45,0,1,0,0,0,0),
 LEAD=(0,0,3,.1,.01,.4,.7,.12,1500,3500,.4,.25,.18,.18,.35,.4,.5,0,0,0,0),
 STR =(0,0,5,.13,.14,1,.95,.4,1900,1200,1,.02,.12,.08,.6,0,1,0,0,0,0),
 HORN=(0,0,3,.06,.06,.5,.85,.25,450,1100,.5,.1,.1,.19,.6,0,.5,0,0,0,0),
 HARP=(2,0,1,0,.002,.5,0,.1,0,0,1,0,0,.2,.5,.3,0,.6,0,0,0),
 PLUK=(0,0,3,.12,.002,.16,0,.05,700,6500,.09,.25,0,.12,.35,.4,.8,.5,0,0,0),
 SUB =(3,0,1,0,.004,.3,.9,.03,0,0,1,0,0,.22,0,0,0,0,0,0,0),
 BELL=(3,0,1,0,.001,.5,0,.2,0,0,1,0,0,.12,.5,.4,0,.5,.05,0,0),
 WOB =(0,0,5,.2,.005,1,1,.02,160,6500,1,.7,0,.8,.08,0,.7,0,.1,4,0),
 GROW=(1,.4,3,.12,.003,1,1,.015,500,6000,.1,.6,0,.72,.12,0,.6,0,.33,5,0),
 RISE=(0,0,5,.2,1.5,1,1,.01,900,3000,2,.2,0,.12,.3,.2,1,0,0,0,24),
 TOM =(3,0,1,0,.002,.35,0,.1,0,0,1,0,0,.5,.5,0,0,0,0,0,-10),
 SLID=(1,.5,1,0,.001,.01,1,.004,0,0,1,0,0,.1,0,0,0,0,0,0,29),
)
DR=dict( #  f0 f1 fd td tone noise nd hp vol rev duck rate
 KICK=(210,47,.028,.13,1,.12,.006,2500,.75,0,.42,9),
 SNAR=(260,175,.02,.06,.5,.5,.075,1300,.55,.5,0,9),
 HAT =(1,1,1,.001,0,.5,.03,6500,.24,0,0,9),
 CRAS=(1,1,1,.001,0,.5,.4,4200,.4,.3,0,9),
 BOOM=(300,38,.08,.25,.9,.2,.1,-500,.5,.4,0,9),
 CSNR=(300,120,.02,.03,.4,1,.045,900,.26,0,0,9),
 DKIK=(240,45,.03,.17,1.1,.25,.008,2500,.95,.05,.85,16),
 DSNR=(330,190,.025,.11,.8,.75,.13,1100,.85,.45,.7,16),
)
TH="L-E-H-GEH-E-M-L-O-L-H-JLJ--GC--."
S=[]
def r(i,b,e,d,l,v,w,o,p): S.append((i,b,e,d,l,v,w,o,p.replace(' ','').replace('|','')))
exec(open('score.txt').read())
import json,os
LAY=json.load(open('layout.json')) if os.path.exists('layout.json') else {}
IF='wave pw uni det a d s r cut env cd res vib vol rev echo wid pan fm drv gl'.split(); IT={'wave':'int','uni':'int'}
HF='f0 f1 fd td tone noise nd hp vol rev dk dr'.split(); CF='I B E D L V R O'.split()
io=LAY.get('ins_fields',IF); ho=LAY.get('hit_fields',HF); co=LAY.get('cols',CF)
N=LAY.get('ins',list(INS)); D=LAY.get('dr',list(DR))
assert sorted(io)==sorted(IF) and sorted(ho)==sorted(HF) and sorted(co)==sorted(CF) and sorted(N)==sorted(INS) and sorted(D)==sorted(DR)
out='enum { NINS = %d, %s };\n'%(len(N),', '.join('c%s = %d'%(c,co.index(c)) for c in CF))
import struct
def trunc(x):   # keep 7 mantissa bits, so every constant ends in two zero bytes
    if x==int(x) and abs(x)<256: return x
    return struct.unpack('<f',struct.pack('<I',(struct.unpack('<I',struct.pack('<f',x))[0]+0x8000)&0xffff0000))[0]
f0=lambda x:('%g'%x)+('f' if '.' in '%g'%x or 'e' in '%g'%x else '')
f=lambda x:f0(x) if type(x) is int and abs(x)<256 else repr(trunc(x))+'f'
out+='struct Ins { '+' '.join('%s %s;'%(IT.get(k,'float'),k) for k in io)+' };\nstruct Hit { '+' '.join('float %s;'%k for k in ho)+' };\n'
out+='static const Ins IN[] = {\n'+''.join('  {%s}, // %s\n'%(','.join(f(dict(zip(IF,INS[n]))[k]) for k in io),n) for n in N)+'};\n'
out+='static const Hit DR[] = {\n'+''.join('  {%s}, // %s\n'%(','.join(f(dict(zip(HF,DR[n]))[k]) for k in ho),n) for n in D)+'};\nstatic const char SCORE[] =\n'
for i,b,e,d,l,v,w,o,p in S:
    k=N.index(i) if i in N else len(N)+D.index(i)
    h=dict(zip(CF,(chr(48+int(x)) for x in(k,b,e,d,l,v,w,o)))); h=''.join(h[c] for c in co); assert all(32<ord(c)<127 for c in h),(i,h)
    out+='"%s\\n"\n'%(h+p).replace('\\','\\\\').replace('"','\\"')
open('score.inc','w').write(out+';\n'); print(len(S),'rows',sum(len(x[8])+9 for x in S),'chars')
