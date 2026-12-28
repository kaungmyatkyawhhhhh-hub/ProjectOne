"""Side skirt blade, parking sensors, third brake lamp and mirror lamps."""
from kit import *; import photo
def skirt(paint):
    """gloss black blade along the sill, between its two edges in the photo"""
    up=[(170,429),(250,460),(350,497),(447,533)]; lo=[(176,438),(250,470),(350,508),(450,546)]; A,B=[photo.on('f34R',q,paint) for q in (up,lo)]; print('skirt',A.round(3).tolist(),B.round(3).tolist())
    n=36; y0,y1=-.870,.905; Y=np.linspace(y0,y1,n); s=np.abs(np.linspace(-1,1,n)); A,B=[q[np.argsort(q[:,1])] for q in (A,B)]; za=np.polyval(np.polyfit(A[:,1],A[:,2],1),Y); zb=np.polyval(np.polyfit(B[:,1],B[:,2],1),Y); m=(za+zb)/2; h=np.maximum((za-zb)/2,.008)*(1-s**10*.85); R=[]
    for u,o in ((1.3,-.004),(1.0,.0035),(.75,.010),(.35,.0145),(-.2,.0155),(-.65,.0125),(-.95,.005),(-1.2,-.006)):
        z=m+h*u; t,_=cast(paint,np.c_[Y*0+2,Y,z],[-1,0,0]); x=2-t; x=np.where((x>.7)&(x<1),x,np.nan); i=np.arange(n); ok=~np.isnan(x); x=np.interp(i,i[ok],x[ok]); R.append(np.c_[x+o*(1-s**8*.8)-(.004*s**8),Y,z])
    G=np.array(R); P=grid(G); P=P if flat(P)[:,0].mean()>0 else P[:,::-1]; return P
SENSORS=[('intake',(209,102)),('intake',(790,152)),('rearcorner',(475,370)),('rearcorner',(1182,370)),('diffuser',(527,208))]
def sensors(paint,N):
    """round sensors: a thin dark ring let into the paint"""
    al=np.concatenate(paint); dark=[]
    for v,px in SENSORS:
        X=photo.on(v,[px],al)[0]; e,d=photo.rays(v,[px]); 
        if np.isnan(X).any(): print('sensor missed',v,px); continue
        X[0]=abs(X[0]); t,i=cast(al,X[None]-d*.05*[np.sign(X[0]),1,1],d); n=flat(al[i])[0]; 
        for s in (1,-1):
            Y=X*[s,1,1]; F=frame(-n*[s,1,1]); q=shapely.Point(*flatten(Y,F)); ring=q.buffer(.0106,6).difference(q.buffer(.0090,6)); sf=lambda p:drape(p[:,:1]*F[0]+p[:,1:]*F[1]+F[2]*(Y@F[2]-.08),al,F[2],back=0)+F[2]*.0022
            for j,P in enumerate(paint):
                k=(np.linalg.norm(P.mean(1)-Y,axis=1)<.25)&((flat(P)@F[2])<0); paint[j],N[j]=clip(P,F,ring,False,k,N[j])
            dark.append(fill(ring,F,sf,.05,.006))
    return paint,N,cat(*dark)
def shell(P,d=.004):
    """the same faces, moved out by d: the part that lights up"""
    N=smooth(P,80); return P+N*d
def floor():
    """flat black underside between the wheels"""
    q=[(-1.93,.40),(-1.75,.52),(-.93,.52),(-.86,.76),(.90,.76),(.97,.52),(1.80,.52),(1.90,.46)]; T=np.array([[(-x,y,.205),(x,y,.205)] for y,x in q]); G=grid(T); return G if flat(G)[:,2].mean()<0 else G[:,::-1]
SEAM=[(.2766,.98),(.2820,1.005),(.2850,1.02),(.3370,1.292),(.3420,1.34)]     # between the two doors above the belt line (y, z)
def split_trim(ring,pillar):
    """left side: window surround and middle pillar shared out: (stays on the body, goes with the doors, black strip behind the seam)"""
    F=frame((-1,0,0)); yz=lambda q:[(np.array([0,y,z])@F[0],np.array([0,y,z])@F[1]) for y,z in q]
    seam=LineString(yz(SEAM)); gap=seam.buffer(.0021,cap_style='flat'); low=Polygon(yz([(-.76,.93),(-.76,.99),(-.3,1.0),(.1,1.021),(.277,1.0225),(.6,1.0225),(1.0,1.0205),(1.2,1.0175),(1.238,.9995),(1.238,.93)]))
    m=np.ones(len(ring),bool); body=clip(ring,F,low,False,m); door=clip(clip(ring,F,low,True,m),F,gap,False); p=clip(pillar,F,gap,False); st=clip(pillar,F,seam.buffer(.016,cap_style='flat'),True)-np.array([.007,0,.002]); return body,cat(door,p),st
Y1,ZT=-1.885,(lambda y:np.interp(-np.asarray(y,float),[1.70,1.885],[.292,.250]))
def low_poly(F): return Polygon([(np.array([0,y,z])@F[0],np.array([0,y,z])@F[1]) for y,z in [(-1.60,.05),(-1.60,.292),(-1.70,.292),(Y1,.250),(Y1,.05)]])
def corner_low(P):
    """the bumper's lower corner between wheel arch and splitter: one clean piece (crease and underside from the photo)"""
    L=P[P[:,:,0].min(1)>.5]; n=16; s=np.linspace(0,1,n)**1.1; arch=lambda z:-1.351-np.sqrt(np.maximum(.386**2-(z-.3226)**2,0)); f=1-s
    zc=lambda y:np.interp(-y,[1.70,1.77,1.86,1.94],[.187,.191,.198,.205]); a0=arch(.288); y=a0+(Y1-a0)*s; z0=ZT(y); x0=1.5-cast(L,np.c_[y*0+1.5,np.minimum(y,a0-.010),z0],[-1,0,0])[0]; x0=np.where((x0>.7)&(x0<.9),x0,np.nan); i=np.arange(n); k=~np.isnan(x0); x0=np.interp(i,i[k],x0[k]); R=[]
    for u,dx in ((0,0),(.12,.0002),(.35,.0016),(.6,.0036),(.85,.0058),(1,.0062),(1.08,.0020),(1.24,-.020),(1.27,-.075)):
        z=z0+(zc(y)-z0)*u; yy=arch(z)+(Y1-arch(z))*s; R.append(np.c_[x0+(dx*f if dx>0 else dx),yy,z])
    A=np.array(R); A=np.concatenate([A[:,:1]+[-.022,.001,0],A[:,:1]-[.003,-.0008,0],A],1).transpose(1,0,2); W=grid(A); W=W if flat(W)[:,0].mean()>0 else W[:,::-1]; return both(W)
def corner_low_cut(P):
    F=frame((-1,0,0)); G=low_poly(F)
    for m in (1,-1): Q=P if m==1 else (P*[-1,1,1])[:,::-1]; Q=clip(Q,F,G,False,(Q[:,:,0].min(1)>.5)&(Q[:,:,1].max(1)<-1.5)); P=Q if m==1 else (Q*[-1,1,1])[:,::-1]
    return P
def low_normals(c,P):
    N=smooth(c,42); W=weld_normals(c,N,P,smooth(P),.0015,60); return np.where((c[:,:,2]>ZT(c[:,:,1])-.0015)[:,:,None],W,N)
