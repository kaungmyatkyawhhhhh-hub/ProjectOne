"""python seam_seeds.py <work> <out.npz>   points on every border between two road surfaces, in 3D, grouped per place (30 Dec 2026)"""
import numpy as np,os,collections,time,shapely
import sys
W=sys.argv[1]+'/npz/';t0=time.time()
T=[];K=[]
for f in os.listdir(W):
    if f.endswith('.npz'):
        z=np.load(W+f)
        for i,k in enumerate(('R','RA','RC','RU')):
            if k in z.files and len(z[k]): T.append(z[k]);K.append(np.full(len(z[k]),i))
T=np.concatenate(T);K=np.concatenate(K);print(len(T),np.bincount(K),T.dtype)
q=np.round(T*20).astype(np.int64)
v,i=np.unique(q.reshape(-1,3),axis=0,return_inverse=True);I=i.reshape(-1,3)
E=np.concatenate([I[:,[0,1]],I[:,[1,2]],I[:,[2,0]]]);tri=np.tile(np.arange(len(T)),3)
E.sort(1);u,j,c=np.unique(E,axis=0,return_inverse=True,return_counts=True)
print('verts',len(v),'edges',len(u),'use',np.bincount(c)[:6])
o=np.argsort(j);js=j[o];ts=tri[o]
st=np.searchsorted(js,np.arange(len(u)))
two=np.flatnonzero(c==2);a,b=ts[st[two]],ts[st[two]+1]
m=K[a]!=K[b];print('exact border edges',m.sum(),collections.Counter(zip(np.minimum(K[a],K[b])[m].tolist(),np.maximum(K[a],K[b])[m].tolist())))
one=np.flatnonzero(c==1);L=np.hypot(*(v[u[one,0]]-v[u[one,1]])[:,[0,2]].T)/20
print('open edges',len(one),'length',L.sum())
print(time.time()-t0)
from scipy.spatial import cKDTree
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
V=v/20.
mid=[V[u[two[m]]].mean(1)]
# T joints: middle of an open edge on an open edge of another kind
oe=u[one];ok=K[ts[st[one]]]
near=np.zeros(len(oe),bool)
S=shapely.linestrings(V[oe][:,:,[0,2]]);tr=shapely.STRtree(S)
pm=V[oe].mean(1)
i,jj=tr.query(shapely.points(pm[:,[0,2]]),predicate='dwithin',distance=.06)
w=ok[i]!=ok[jj];i,jj=i[w],jj[w]
A,B=V[oe[jj,0]],V[oe[jj,1]];d=(B-A)[:,[0,2]];t=np.clip(((pm[i]-A)[:,[0,2]]*d).sum(1)/np.maximum((d**2).sum(1),1e-9),0,1)
y=A[:,1]+t*(B-A)[:,1];g=abs(y-pm[i,1])<.15
i=np.unique(i[g]);print('T joint border edges',len(i),'length',np.hypot(*(V[oe[i,0]]-V[oe[i,1]])[:,[0,2]].T).sum())
mid.append(pm[i]);mid=np.concatenate(mid)
seg=np.concatenate([V[u[two[m]]],V[oe[i]]])
# sample every 3 along
P=[];O=[]
for k,(a,b) in enumerate(seg):
    n=max(1,int(np.hypot(*(b-a)[[0,2]])//3));s=np.linspace(0,1,n+2)[:,None];P.append(a+(b-a)*s);O.append(np.full(n+2,k))
P=np.concatenate(P);O=np.concatenate(O)
e=cKDTree(P*[1,2,1]).query_pairs(4.0,output_type='ndarray')
l=connected_components(coo_matrix((np.ones(len(e)),e.T),(len(P),)*2),directed=False)[1]
print('clusters',l.max()+1)
np.savez(sys.argv[2],P=P,l=l)
n=np.array([np.ptp(P[q],axis=0).max() for q in np.split(np.argsort(l,kind='stable'),np.cumsum(np.bincount(l))[:-1])])
print('extent',np.percentile(n,[5,25,50,75,90,97,100]).round(1),time.time()-t0)
