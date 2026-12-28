import re,json,sys
from build import *
from recipe import E
K='GunLight GunHeavy GunFast GunFar StunShot GunHitLight GunHitHeavy GunHitFast GunHitFar StunHit'.split()
src=open('D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/src/shared/SoundBank.lua',encoding='utf-8').read()
def cur(k):
    m=re.search(r'\n\t%s = \{(.*?)\n\t\} \},'%k,src,re.S);ls=[]
    for l in m[1].split('\n\t\t{ --')[1:]:
        ls.append([dict(id=a,vol=float(v),speed=float(s),frm=float(f),to=float(t)) for a,v,s,f,t in re.findall(r'id = (\d+), volume = ([\d.]+), speed = ([\d.]+), from = ([\d.]+), to = ([\d.]+)',l)])
    return ls
need={str(t[0]) for k in K for l in E[k]['layers'] for t in l['takes']}|{t['id'] for k in K for l in cur(k) for t in l};get(sorted(need))
def st(ev,n=6):
    r=[]
    for j in range(n):
        o=render(ev,j);p=np.concatenate([np.zeros(480),o,np.zeros(R//2)]);h=sosfilt(HP,p)
        r.append((top(p,2),top(h,50),top(h,100),top(h,400),20*np.log10(abs(o).max())))
    return np.mean(r,0),max(x[2] for x in r)-min(x[2] for x in r)
if __name__=='__main__':
    out={};BASE=json.load(open('built7_before.json'))
    for k in K:
        c,cs=st(BASE[k]);g=E[k]['loud']
        for _ in range(3):
            n=[layer(l,g) for l in E[k]['layers']];s,sp=st(n);g+=c[2]-s[2]
        out[k]=n;g_=round(g,2)
        print(k,'loud',g_,'| now 2ms %.1f ph50 %.1f ph100 %.1f ph400 %.1f pk %.1f'%tuple(c),'| new %.1f %.1f %.1f %.1f pk %.1f'%tuple(s),'spread %.1f was %.1f'%(sp,cs))
        for l,ts in zip(E[k]['layers'],n):
            a=[]
            for t in ts:
                x=seg(t['id'],t['frm'],t['to']);P=np.abs(np.fft.rfft(x))**2;f=np.fft.rfftfreq(len(x),1/R);a.append('%s v%.2f %.0fms lo%.0f%% hi%.0f%%'%(t['id'][-5:],t['vol'],(t['to']-t['frm'])/t['speed']*1000,100*P[f<250].sum()/P.sum(),100*P[f>2500].sum()/P.sum()))
            print('   ',l['role'],'|',' ; '.join(a))
    json.dump(out,open('built7.json','w'))
