import sys,json,numpy as np; S=sys.argv[1]; sys.path[:0]=['tools/newcar/m3f80',S]
from curve3 import *
C={k:np.array(v,float) for k,v in json.load(open(S+'/lamp.json')).items()}; P={k:np.array(v) for k,v in json.load(open(S+'/P.json')).items()}
def between(k,a,b,via):
    c=C[k]; n=len(c); i,j,m=[np.abs(c-q).sum(1).argmin() for q in (a,b,via)]
    f=[(i+t)%n for t in range(n)]; w=f[:f.index(j)+1]; 
    if m not in w: f=[(i-t)%n for t in range(n)]; w=f[:f.index(j)+1]
    return c[w[4:-4]]
def px(k,p): return view(k).px(p)[:2]
def seg(views,a,b,via): return {k:[between(k,px(k,P[a]),px(k,P[b]),px(k,np.array(via)))] for k in views}
o=fit(seg(['w1','c02','a02'],'U','S','x' and P['T']),[P['U'],[.72,2.13,.96],P['T'],[.76,2.06,.82],[.70,2.17,.79],P['S']],k=16,smooth=.004,say='outer',ends={0:P['U'],-1:P['S']})
t=fit(seg(['w1','w1*','c02','a02'],'V','I',(P['V']+P['I'])/2),[P['V'],P['I']],k=5,smooth=.05,say='top',ends={0:P['V'],-1:P['I']})
b=fit(seg(['w1','w1*','c02','c02*','a02'],'I','S',[.36,2.32,.82]),[P['I'],[.35,2.32,.84],[.39,2.32,.78],[.45,2.31,.777],P['S']],k=10,smooth=.004,say='bottom',ends={0:P['I'],-1:P['S']})
np.savez(S+'/lampcurves.npz',outer=o,top=t,bottom=b)
for n,q in (('outer',o),('top',t),('bottom',b)): print(n,q[::25].round(3).tolist())
from rail import show
show([(o,(0,255,0)),(t,(255,255,0)),(b,(255,0,255))],(('w1',(760,380,1860,560)),('c02',(90,380,960,540)),('a02',(40,320,540,450))),S+'/k.png')
