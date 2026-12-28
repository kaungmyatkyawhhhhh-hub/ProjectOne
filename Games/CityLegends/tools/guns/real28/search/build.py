import json,re,sys
import numpy as np
from scipy.signal import butter,sosfilt
from meas import load,db,R,get
names={k:v['name'].replace(' (SFX)','') for k,v in json.load(open('db.json',encoding='utf-8')).items()}
names.update({k:v for k,v in json.load(open('D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/tools/sound/names.json',encoding='utf-8')).items() if k not in names})
HP=butter(4,250,'hp',fs=R,output='sos');C={}
def wav(i):
    if i not in C: C[i]=load(i)[:,0]
    return C[i]
def top(x,ms):
    w=int(ms*R/1000);p=np.pad(x**2,(0,w));c=np.cumsum(np.concatenate([[0],p]));return float(db(((c[w:]-c[:-w])/w).max()))
TIGHT=dict(snap=4,impact=4,body=6,thump=8,signature=6,texture=8,spray=8)
def cut(i,a,b,limit,speed,tight=None):
    x=wav(i);n=len(x)
    f=db((x[:n//96*96].reshape(-1,96)**2).mean(1));A,B=int(a*500),min(int(b*500),len(f));w=f[A:B];t=w.max()
    s=A+int(np.where(w>t-20)[0][0]);e=A+int(np.where(w>t-38)[0][-1])
    frm=max(0,s*.002-.006);to=min(n/R,e*.002+.03,b)
    if tight is not None: # (28 Dec, blind judge: slow starts) skip the lead-in: 1 ms before it comes within `tight` dB of its first loud moment
        y=x[int(frm*R):int((frm+.04)*R)];e=db((y[:len(y)//48*48].reshape(-1,48)**2).mean(1));frm+=max(0,int(np.where(e>e.max()-tight)[0][0])-1)/1000
    if limit: to=min(to,frm+limit*speed*.92)
    return round(frm,3),round(to,3)
def seg(i,frm,to): return wav(i)[int(frm*R):int(to*R)]
def layer(l,loud):
    ts=[]
    for t in l['takes']:
        i,a,b=str(t[0]),t[1] if len(t)>1 else 0,t[2] if len(t)>2 else 99
        sp=l.get('speed',1);frm,to=cut(i,a,b,l.get('limit'),sp,l.get('tight',TIGHT.get(l.get('role'))));x=seg(i,frm,to);hp=sosfilt(HP,np.concatenate([np.zeros(480),wav(i)]))[480:][int(frm*R):int(to*R)]
        ts.append(dict(id=i,speed=sp,frm=frm,to=to,t2=top(x,2),ph=top(hp,50),pk=float(20*np.log10(abs(x).max()+1e-9))))
    target=loud+l.get('db',0);m=np.mean([target-t['t2']+t['ph'] for t in ts]) # the layer's middle by the old 2 ms rule, the takes even on a phone (50 ms, over 250 Hz)
    for t in ts:
        g=target-t['t2'] if l.get('role')=='thump' else m-t['ph'];t['gain']=g;t['vol']=round(10**(g/20),3) # (a thump has nothing over 250 Hz to go by: even in its loudest 2 ms)
        if g>20: print('  TOO QUIET',t['id'],round(g,1))
    return ts
def render(ev,pick,vol=1):
    L=[]
    for ts in ev:
        t=ts[pick%len(ts)];x=seg(t['id'],t['frm'],t['to'])*t['vol']*vol;sp=t['speed']
        n=int(len(x)/sp);y=np.interp(np.arange(n)*sp,np.arange(len(x)),x);k=min(n,int(.04*R));y[-k:]*=np.linspace(1,0,k)**2;L.append(y)
    o=np.zeros(max(map(len,L)))
    for y in L:o[:len(y)]+=y
    return o
