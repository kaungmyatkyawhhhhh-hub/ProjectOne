"""Checks on parts.npz: sizes, counts, faces lit from the wrong side, turned faces, both sides alike, faces closer than 3.5 mm that look the same way.
    python tools/newcar/cla45/check.py <parts.npz>"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *; from scipy.spatial import cKDTree
def main(path):
    z=np.load(path); K=sorted(k[:-2] for k in z if k.endswith('/p')); rng=np.random.default_rng(1); allP=[];own=[]
    tot=sum(len(z[k+'/p']) for k in K); print('triangles',tot,'PASS' if tot<=230000 else 'FAIL')
    for k in K:
        P,N=z[k+'/p'],z[k+'/n']; f=flat(P); a=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)/2; e=np.linalg.norm(P-np.roll(P,1,1),axis=2).max(1); fat=2*a/np.maximum(e,1e-9)>.002; d=(N*f[:,None]).sum(2).min(1)
        b=(d<.5)&fat; t=(d<-.3)&fat; m=P*[-1,1,1]; far=cKDTree(P.mean(1)).query(m.mean(1))[0]; one=(far>.03)&(a>2e-5)
        w=['']
        if a[b].sum()>5e-4: q=P[b].mean((1)); w.append('LIT WRONG %.0f cm2 at %s'%(a[b].sum()*1e4,np.average(np.abs(q),axis=0,weights=a[b]).round(2)))
        if a[t].sum()>2e-4: w.append('TURNED %.1f cm2'%(a[t].sum()*1e4))
        if a[one].sum()>1e-3 and not k.startswith('LampFx'): w.append('one side only %.0f cm2 at %s'%(a[one].sum()*1e4,P[one].mean((0,1)).round(2)))
        if len(w)>1: print(k,*w[1:],sep=' | ')
        if not k.startswith('LampFx'): allP.append(P); own.append(np.full(len(P),K.index(k)))
    P=np.concatenate(allP); own=np.concatenate(own); f=flat(P); a=np.linalg.norm(np.cross(P[:,1]-P[:,0],P[:,2]-P[:,0]),axis=1)/2; q=np.ceil(a/1.2e-5).clip(1,4000).astype(int); q[a<1e-7]=0; i=np.repeat(np.arange(len(P)),q); r=rng.random((len(i),2)); s=r.sum(1)>1; r[s]=1-r[s]; X=P[i,0]+(P[i,1]-P[i,0])*r[:,:1]+(P[i,2]-P[i,0])*r[:,1:]; w=a[i]/q[i]
    # neighbours sideways within 2.5 mm that lie .3 to 3.5 mm behind and look the same way
    T=cKDTree(X); R={}; t=np.zeros(len(X)); j=np.full(len(X),-1)
    for lo in range(0,len(X),200000):
        d,o=T.query(X[lo:lo+200000],k=24,distance_upper_bound=.0045); o=np.where(o<len(X),o,0); h=np.arange(lo,lo+len(o)); v=X[o]-X[h][:,None]; dn=-(v*f[i[h]][:,None]).sum(2); side=np.sqrt(np.maximum((v**2).sum(2)-dn**2,0)); ok=(d<1)&(dn>.0003)&(dn<.0035)&(side<.0025)&((f[i[o]]*f[i[h]][:,None]).sum(2)>.985)&(side<dn*2.5); m=ok.any(1); c=ok.argmax(1); j[h[m]]=i[o[np.flatnonzero(m),c[m]]]; t[h[m]]=dn[np.flatnonzero(m),c[m]]
    for q in np.flatnonzero(j>=0): R.setdefault((K[own[i[q]]],K[own[j[q]]]),[]).append(q)
    print('faces closer than 3.5 mm looking the same way:')
    for c,q in sorted(R.items(),key=lambda v:-w[v[1]].sum()): print('  %-24s over %-24s %.1f cm2, gap %.1f mm, at %s'%(*c,w[q].sum()*1e4,np.median(t[q])*1e3,np.median(np.abs(X[q]),axis=0).round(2)))
if __name__=='__main__': main(sys.argv[1])
