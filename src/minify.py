# strips comments and whitespace from GLSL
import re
def mini(s):
    s=re.sub(r'/\*.*?\*/','',s,flags=re.S); s=re.sub(r'//[^\n]*','',s)
    out=[]
    for l in s.split('\n'):
        l=l.strip()
        if not l: continue
        if l[0]=='#': out.append('\n'+l+'\n')
        else:
            l=re.sub(r'\s+',' ',l); l=re.sub(r' ?([-+*/=<>!&|?:;,(){}\[\]^%]) ?',r'\1',l); out.append(l+' ' if l[-1].isalnum() else l)
    return re.sub(r'\n+','\n',''.join(out)).strip()+'\n'
