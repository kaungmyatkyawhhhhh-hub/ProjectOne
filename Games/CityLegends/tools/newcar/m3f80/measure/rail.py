import sys,json,numpy as np,cv2; S=sys.argv[1]; sys.path.insert(0,'tools/newcar/m3f80')
from curve3 import *
C={k:np.array(v,float) for k,v in json.load(open(S+'/dark.json')).items()}
def sel(k,f,brk=3):
    c=C[k]; i=np.where(f(c[:,0],c[:,1]))[0]; return [c[r] for r in np.split(i,np.where(np.diff(i)>1)[0]+1) if len(r)>8]
line=lambda x,x0,y0,x1,y1: y0+(x-x0)*(y1-y0)/(x1-x0)
seen={'c01':sel('c01',lambda x,y:(x<758)&(x>622)&(y<338)&(y>112)),
'c02':sel('c02',lambda x,y:(x>905)&(x<1150)&(y>105)&(y<306)),
'a02':sel('a02',lambda x,y:(x>535)&(x<850)&(y<265)&(y>88)&(y>line(x,535,140,900,60))),
'w1':sel('w1',lambda x,y:(x<840)&(y>172)&(y<318)),
'w1*':sel('w1',lambda x,y:(x>1500)&(y>164)&(y<312)),
'c02*':sel('c02',lambda x,y:(x>345)&(x<545)&(y>line(x,345,309,550,166)-6)&(y<line(x,345,309,550,166)+6)),
'a02*':sel('a02',lambda x,y:(x>262)&(x<470)&(y>line(x,254,280,479,151)-9)&(y<line(x,254,280,479,151)+7)),
'side15':[[(370,381),(379,374),(431,342),(483,312),(505,298.6)],[(505,298.6),(538,287.6),(580,284),(649,280),(700,279.7),(750,280.7),(787,285),(821,292),(863,303),(900,317),(925,331),(959,348),(994,365),(1011,372)]]}
for k,v in seen.items(): print(k,[(len(q),np.round(q[0]).tolist(),np.round(q[-1]).tolist()) for q in v])
st=[(.70,-.60,.98),(.65,-.4,1.14),(.60,-.15,1.31),(.56,.1,1.38),(.55,.5,1.40),(.54,.9,1.38),(.55,1.2,1.33),(.57,1.5,1.2),(.6,1.75,1.12)]
def tri(*o):
    A=np.zeros((3,3));b=np.zeros(3)
    for n,x,y in o: e,d=view(n).ray(x,y); M=np.eye(3)-np.outer(d,d); A+=M; b+=M@e
    return np.linalg.solve(A,b)
a=tri(('side15',370,381),('c01',757,339)); z=tri(('w1',838,322),('c02',905,306),('w1*',1643,314)); print('ends',a,z); st[0]=a; st[-1]=z
X=fit(seen,st,k=18,smooth=.006,say='rail',ends={0:a,-1:z},near=lambda X:[(0,int(t),v,1.) for y,v in ((.05,.565),(.2,.557),(.35,.553),(.5,.552),(.65,.552),(.8,.553),(.95,.554),(1.1,.556)) for t in [np.abs(X[:,1]-y).argmin()]]); np.save(S+'/rail.npy',X)
for p in X[::15]: print(p.round(3))
R=[]
def show(lines,views,out):
    R=[]
    for k,b in views:
        v=View(k); i=v.i.copy()
        for X,col in lines:
            for sx in (1,-1): cv2.polylines(i,[v.px(X*[sx,1,1])[:,:2].round().astype(int)],False,col,1)
        i=i[b[1]:b[3],b[0]:b[2]]; R.append(cv2.resize(i,(1400,int(1400*i.shape[0]/i.shape[1]))))
    cv2.imwrite(out,np.vstack(R))
if __name__=='__main__': show([(X,(0,0,255)),(np.load(S+'/frame.npy'),(255,0,0))],(('side15',(320,250,1100,420)),('a02',(200,60,1500,310)),('c02',(300,90,1500,380)),('c01',(230,90,1420,400)),('w1',(600,90,1700,440))),S+'/k.png')
