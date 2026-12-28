from build import *
from recipe import E
need={str(t[0]) for e in E.values() for l in e['layers'] for t in l['takes']};get(list(need))
out={}
for k,e in E.items(): out[k]=[layer(l,e['loud']) for l in e['layers']]
json.dump(out,open('built.json','w'))
def stats(o):
    p=np.concatenate([np.zeros(480),o,np.zeros(R//2)]);h=sosfilt(HP,p);return top(p,2),top(h,100),top(h,400),20*np.log10(abs(o).max())
for k,ts in out.items():
    s=[stats(render(ts,j)) for j in range(max(map(len,ts)))];m=np.mean(s,0)
    print(k.ljust(15),'len',round(max((t['to']-t['frm'])/t['speed'] for l in ts for t in l),2),'2ms %.1f phone100 %.1f phone400 %.1f peak %.1f'%tuple(m),'spread100 %.1f'%(max(x[1] for x in s)-min(x[1] for x in s)),'| gains',[[round(t['gain'],1) for t in l] for l in ts])
