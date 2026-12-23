strace -e trace=write -s 200000 -xx env -u DISPLAY ./tiny 2>/tmp/o; python3 -c "
l=[x for x in open('/tmp/o').read().split('\n') if x.startswith('write(3')][0];d=bytes.fromhex(l[l.index('\"')+1:l.rindex('\"')].replace('\\\\x',''));a=open('a.elf','rb').read()
print('decoded == original:',d[:len(a)]==a and not any(d[len(a):]),len(a))"
