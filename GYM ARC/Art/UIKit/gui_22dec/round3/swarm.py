"""swarm panel. sheets: python swarm.py sheets OUT SEED N cols name=path...  | sim: python swarm.py sim votes.json key.json [ours]
votes.json = [{sheet, age, rank:[letters], why}]. 1M simulated kids only spread the real votes over the ages; they add no opinions."""
import sys,json,random,os,numpy as np
sys.path.insert(0,os.path.join(os.path.dirname(os.path.abspath(__file__)),'../ten'));import panel as P
MIX=P.MIX
def sheets(o,seed,n,cols,it): P.JUDGES[:]=[(f's{i}','') for i in range(n)];P.sheets(o,seed,cols,it)
def sim(vf,kf,ours=None,N=1_000_000,B=120):
    K=json.load(open(kf));V=[(v['age'],[K[v['sheet']][c] for c in v['rank']]) for v in json.load(open(vf)) if sorted(v['rank'])==sorted(K[v['sheet']])];names=sorted(V[0][1]);A=np.array([a for a,_ in V]);print(len(V),'valid votes',{a:int((A==a).sum()) for a in MIX});rng=np.random.default_rng(1);S=[];by={a:np.zeros(len(names)) for a in MIX}
    for b in range(B):
        t=np.zeros(len(names))
        for a,m in MIX.items():
            g=np.flatnonzero(A==a);s=P.pl([V[i][1] for i in rng.choice(g,len(g))],[1.]*len(g),names,40);p=np.array([s[n] for n in names]);c=rng.multinomial(int(N*m/B),p/p.sum());t+=c;by[a]+=c
        S.append(t/t.sum())
    S=np.array(S);win=np.bincount(S.argmax(1),minlength=len(names))/B;first={a:np.array([sum(r[0]==n for x,r in V if x==a) for n in names])/max(1,(A==a).sum()) for a in MIX}
    print(f'{"":14}1M kids (90% range)     sim 8-10 11-13 14-18 | real first votes 8-10 11-13 14-18 | avg rank | surely 1st')
    for i in np.argsort(-S.mean(0)): print(f'{names[i]:14}{100*S[:,i].mean():5.1f}% ({100*np.quantile(S[:,i],.05):.0f}-{100*np.quantile(S[:,i],.95):.0f}%)'.ljust(38)+''.join(f'{100*by[a][i]/by[a].sum():5.0f}%' for a in MIX)+'  |          '+''.join(f'{100*first[a][i]:6.0f}%' for a in MIX)+f' | {np.mean([r.index(names[i])+1 for _,r in V]):5.1f}   | {100*win[i]:.0f}%')
    if ours:
        print('\nhead to head: how often a real judge put',ours,'above each rival')
        for n in names:
            if n!=ours: print(f'  vs {n:14}'+''.join(f'{a}: {100*np.mean([r.index(ours)<r.index(n) for x,r in V if x==a]):4.0f}%   ' for a in MIX)+f'all: {100*np.mean([r.index(ours)<r.index(n) for _,r in V]):4.0f}%')
if __name__=='__main__':
    a=sys.argv
    if a[1]=='sheets': sheets(a[2],int(a[3]),int(a[4]),int(a[5]),[tuple(x.split('=',1)) for x in a[6:]])
    else: sim(a[2],a[3],a[4] if len(a)>4 else None)
