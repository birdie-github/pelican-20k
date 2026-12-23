# sh.bin -> one worker script for the browser renderer (web/render.js explains itself)
import json
b=[x.decode() for x in open('sh.bin','rb').read().split(b'\0')][:12]
old='layout(location=0)uniform vec4 U[24];layout(binding=0)uniform sampler2D N;layout(binding=1)uniform sampler2D A;layout(binding=2)uniform sampler2D F;layout(binding=3)uniform sampler2D M;'
assert old in b[0] and b[0].startswith('#version 430\n')
b[0]=b[0].replace('#version 430\n','#version 300 es\nprecision highp float;precision highp int;precision highp sampler2D;\n').replace(old,'uniform vec4 U[24];uniform sampler2D N,A,F,M,Hh;')
import re
m=re.search(r'float h1\(float (\w+)\)\{return ',b[0]); assert m
b[0]=b[0].replace(m[0],m[0].replace('return ','if(%s==floor(%s)&&abs(%s)<512.)return texelFetch(Hh,ivec2(int(%s)+512,0),0).x;return '%((m[1],)*4)))
open('web/pelican_web.js','w').write('const SH=%s,H1=%s,FONT=%s;\n'%(json.dumps(b),open('web/h1.json').read(),list(open('font.bin','rb').read()))+open('web/render.js').read())
import os; os.makedirs('/tmp/es',exist_ok=True)
for i in range(10): open('/tmp/es/%d.frag'%i,'w').write(b[0]+b[i+1 if i<9 else 11]+(b[10] if i<7 else ''))
