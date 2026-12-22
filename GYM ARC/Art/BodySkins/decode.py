# live body meshes dumped read-only from BodyStagesR15 -> live/<stage>_<part>.npz (P in -0.5..0.5 of the part size, uv, F)
import base64,numpy as np,glob,os
H=os.path.dirname(os.path.abspath(__file__))
for f in sorted(glob.glob(H+'/live/*.txt')):
    for l in open(f).read().split('\n'):
        q=l.split(' ')
        if len(q)!=5: continue
        g,n,v,t=q[0],q[1],int(q[2]),int(q[3])
        try: b=base64.b64decode(q[4],validate=True)
        except Exception: print('cut',g,n);continue
        if len(b)!=v*10+t*6: print('cut',g,n,len(b));continue
        a=np.frombuffer(b[:v*10],'<i2').reshape(-1,5).astype(float);F=np.frombuffer(b[v*10:],'<u2').reshape(-1,3)
        np.savez(f'{H}/live/{g}_{n}.npz',P=a[:,:3]/50000,uv=a[:,3:]/10000,F=F);print(g,n,v,t,(a[:,3:]/10000).min(0).round(3),(a[:,3:]/10000).max(0).round(3))
