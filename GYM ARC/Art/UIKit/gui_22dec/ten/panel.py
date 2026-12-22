"""Blind panel + 1M simulated kids.
 python panel.py sheets OUTDIR SEED cols name=path name=path ...   -> j1.jpg..j8.jpg (own shuffle each, letters only) + key.json
 python panel.py sim votes.json                                     -> fits a choice model to the rankings and simulates 1,000,000 kids
The 1M only spreads the judges' votes over the age mix and shows the doubt. It is NOT a million opinions."""
import sys,json,random,os
import numpy as np
JUDGES=[('j1','8-10'),('j2','8-10'),('j3','8-10'),('j4','8-10'),('j5','11-13'),('j6','11-13'),('j7','14-18'),('j8','14-18')];MIX={'8-10':.60,'11-13':.25,'14-18':.15}   # mix = our guess from the owner's words
def sheets(out,seed,cols,items):
    from PIL import Image,ImageDraw,ImageFont
    os.makedirs(out,exist_ok=True);f=ImageFont.truetype('arialbd.ttf',30);w,h=760,464;K={}
    for i,(j,_) in enumerate(JUDGES):
        o=list(items);random.Random(seed*100+i).shuffle(o);K[j]={chr(65+k):n for k,(n,_) in enumerate(o)};R=-(-len(o)//cols);Z=Image.new('RGB',(cols*(w+12)+12,R*(h+46)+8),'#15161a');d=ImageDraw.Draw(Z)
        for k,(n,p) in enumerate(o):
            m=Image.open(p).convert('RGB');s=min(w/m.width,h/m.height);m=m.resize((round(m.width*s),round(m.height*s)),1);x,y=12+k%cols*(w+12),6+k//cols*(h+46);d.text((x+4,y+4),chr(65+k),font=f,fill='#fff');Z.paste(m,(x,y+42))
        Z.save(f'{out}/{j}.jpg',quality=90)
    json.dump(K,open(f'{out}/key.json','w'));print('ok')
def pl(R,W,names,it=400):   # Plackett-Luce by MM, light prior so nobody is at 0
    s={n:1. for n in names}
    for _ in range(it):
        num={n:.25 for n in names};den={n:.25*2/(s[n]+1) for n in names}
        for r,w in zip(R,W):
            for k in range(len(r)-1):
                t=sum(s[n] for n in r[k:]);num[r[k]]+=w
                for n in r[k:]: den[n]+=w/t
        s={n:num[n]/den[n] for n in names};g=np.exp(np.mean(np.log(list(s.values()))));s={n:v/g for n,v in s.items()}
    return s
def sim(v,N=1_000_000,B=200):
    J=list(v);names=sorted({n for j in J for n in v[j]});age=dict(JUDGES);rng=np.random.default_rng(1);tot=np.zeros(len(names));shares=[]
    by={a:np.zeros(len(names)) for a in MIX}
    for b in range(B):   # each batch redraws the judges, so the doubt about the judges is inside the result
        batch=np.zeros(len(names))
        for a,m in MIX.items():
            g=[j for j in J if age[j]==a];o=[j for j in J if age[j]!=a];pick=list(rng.choice(g,len(g)));R=[v[j] for j in pick]+[v[j] for j in o];W=[1.]*len(pick)+[.25]*len(o)
            s=pl(R,W,names,60);p=np.array([s[n] for n in names]);p/=p.sum();c=rng.multinomial(int(N*m/B),p);batch+=c;by[a]+=c
        tot+=batch;shares.append(batch/batch.sum())
    S=np.array(shares);win=np.bincount(S.argmax(1),minlength=len(names))/B
    print(f'{int(tot.sum()):,} simulated kids');print(f'{"":22}first pick  range (90%)   8-10  11-13  14-18  avg rank  chance it is really 1st')
    for i in np.argsort(-tot):
        n=names[i];rk=np.mean([v[j].index(n)+1 for j in J]);print(f'{n:22}{100*tot[i]/tot.sum():6.1f}%  {100*np.quantile(S[:,i],.05):4.0f}-{100*np.quantile(S[:,i],.95):<4.0f}%   '+''.join(f'{100*by[a][i]/by[a].sum():6.1f}%' for a in MIX)+f'{rk:8.1f}{100*win[i]:12.0f}%')
if __name__=='__main__':
    if sys.argv[1]=='sheets': sheets(sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),[tuple(a.split('=',1)) for a in sys.argv[5:]])
    else: sim(json.load(open(sys.argv[2])))
