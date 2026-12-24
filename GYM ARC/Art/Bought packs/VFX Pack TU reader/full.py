from rb import *
import math
def floats(b,j,n): return struct.unpack_from('<%df'%n,b,j)
def loadfull(f):
    d,C,inst,par,props,k=load(f);i=32
    while i<len(d):
        k=d[i:i+4].rstrip(b'\0').decode();c,u,_=struct.unpack('<III',d[i+4:i+16]);i+=16;raw=d[i:i+(c or u)];i+=c or u
        if k=='END':break
        if k!='PROP':continue
        if c:raw=lz4(raw,u)
        t,l=struct.unpack('<II',raw[:8]);p=raw[8:8+l].decode();n,R=C[t];T=raw[8+l] if len(raw)>8+l else 0;b=raw[9+l:];N=len(R);V=None
        if T in(0x15,0x16):
            w=3 if T==0x15 else 5;j=0;V=[]
            for _ in R:
                q=struct.unpack_from('<I',b,j)[0];j+=4;V.append([floats(b,j+4*w*x,w) for x in range(q)]);j+=4*w*q
        elif T==0x17:V=[floats(b,8*x,2) for x in range(N)]
        elif T in(0xD,0xE):
            w=2 if T==0xD else 3;A=[[rf(v) for v in il(b[4*N*x:],N)] for x in range(w)];V=list(zip(*A))
        elif T==0x10:
            j=0;M=[]
            for _ in R:
                q=b[j];j+=1
                if q==0:M.append(floats(b,j,9));j+=36
                else:M.append(('id',q))
            A=[[rf(v) for v in il(b[j+4*N*x:],N)] for x in range(3)];V=[(m,z) for m,z in zip(M,zip(*A))]
        elif T==0x1A:V=[tuple(b[x+N*y] for y in range(3)) for x in range(N)]
        if V:
            for r,v in zip(R,V):props[r][p]=v
    return inst,par,props
I3=(1,0,0,0,1,0,0,0,1)
def rot(m):
    if m[0]!='id':return m
    q=m[1]-1;x,y=q//6,q%6
    ax=lambda n:tuple((1 if n<3 else -1) if a==n%3 else 0 for a in range(3))
    X,Y=ax(x),ax(y);Z=(X[1]*Y[2]-X[2]*Y[1],X[2]*Y[0]-X[0]*Y[2],X[0]*Y[1]-X[1]*Y[0])
    return tuple(v for r in zip(X,Y,Z) for v in r)
mv=lambda m,v:tuple(sum(m[3*r+c]*v[c] for c in range(3)) for r in range(3))
mm=lambda a,b:tuple(sum(a[3*r+k]*b[3*k+c] for k in range(3)) for r in range(3) for c in range(3))
