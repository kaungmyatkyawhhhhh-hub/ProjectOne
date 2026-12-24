"""same-facing faces on one plane (< 0.05 studs) that overlap, per mesh (flicker test): python tools/trees/overlap.py imports/trees/broadleaf.glb"""
import json, struct, sys, numpy as np
from shapely.geometry import Polygon
b=open(sys.argv[1],'rb').read(); n=struct.unpack('<I',b[12:16])[0]; J=json.loads(b[20:20+n]); B=b[28+n:]
def acc(i):
    a=J['accessors'][i]; v=J['bufferViews'][a['bufferView']]; o=v.get('byteOffset',0)+a.get('byteOffset',0)
    t={5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']]; k={'SCALAR':1,'VEC3':3,'VEC2':2,'VEC4':4}[a['type']]
    return np.frombuffer(B,t,a['count']*k,o).reshape(a['count'],k)
for m in J['meshes']:
    bad=0; T=0; area=1e9
    for p in m['primitives']:
        P=acc(p['attributes']['POSITION'])*3; I=acc(p['indices']).reshape(-1,3); t=P[I]; T+=len(t)
        N=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]); L=np.linalg.norm(N,axis=1); ok=L>1e-6; t,N,L=t[ok],N[ok],L[ok]; N=N/L[:,None]; area=min(area,(L/2).min())
        D=(N*t[:,0]).sum(1)
        for i in range(len(t)):
            c=np.nonzero((N[i+1:]@N[i]>0.9998)&(abs((t[i+1:]@N[i])-D[i]).max(1)<0.05))[0]+i+1
            if not len(c): continue
            u=t[i][1]-t[i][0]; u/=np.linalg.norm(u); w=np.cross(N[i],u); A=Polygon(np.c_[t[i]@u,t[i]@w])
            for j in c:
                if A.intersection(Polygon(np.c_[t[j]@u,t[j]@w])).area>0.02: bad+=1
    print('%-11s tris %5d overlapping same-plane pairs %d smallest face %.4f'%(m['name'],T,bad,area))
