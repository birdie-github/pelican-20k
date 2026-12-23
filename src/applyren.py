import json
k=json.load(open('ren.keys'));n=open('ren.out').read().split()
assert len(k)==len(n);json.dump([x+[y] for x,y in zip(k,n)],open('names.json','w'))
