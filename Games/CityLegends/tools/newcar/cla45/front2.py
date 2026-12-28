"""CLA 45 front bumper, second half: black splitter, wire meshes, the cut in the old bumper, all put together."""
from kit import *; from front1 import *; from front0 import Nose; import photo
def even(T,sig,vec=False):
    """a line from the middle outwards, evened out; it goes on mirrored past the middle and straight past its end"""
    n=len(T); m=T[1:][::-1]*[-1,1,1]; e=T[-1]*2-T[-n:-1][::-1] if not vec else np.repeat(T[-1:],n-1,0); A=np.vstack([m,T,e]); k=np.exp(-.5*(np.arange(-3*sig,3*sig+1)/sig)**2); k/=k.sum(); B=np.stack([np.convolve(A[:,i],k,'same') for i in range(3)],1)[n-1:2*n-1]
    if not vec: w=np.clip((n-1-np.arange(n))/8,0,1)[:,None]; B=B*w+T*(1-w); B[0,0]=0
    return B
def splitter(nose):
    """gloss black blade under the whole nose; upper edge, lower edge, how far it stands out"""
    top=[(0,.257),(.10,.257),(.20,.2555),(.30,.250),(.38,.241),(.44,.2385),(.55,.2425),(.64,.2425),(.72,.2400),(.775,.2355),(.807,.231),(.824,.215),(.834,.190)]
    T=spline(on_nose(nose,top),64); T[0,0]=0; T=even(T,2); x=T[:,0]; L=np.array([.183,.183,.184,.187,.186,.182,.178,.176,.174,.173,.173,.174,.178]); zl=np.interp(x,[q[0] for q in top],L); a=np.gradient(T,axis=0); a[0]=[1,0,0]; N=np.cross(a,[0,0,1]); N/=np.linalg.norm(N,axis=1,keepdims=True); N[N[:,1]>0]*=-1; N=even(N,5,True); N/=np.linalg.norm(N,axis=1,keepdims=True)
    out=np.interp(x,[0,.3,.42,.7,.80,.834],[.030,.026,.020,.024,.016,.002]); H=T[:,2]-zl; up=np.array([0,0,1.]); R=[]
    for u,v in ((-1.6,.02),(-.35,.03),(-.05,.015),(.22,0),(.34,-.03),(.40,-.09),(.62,-.40),(.92,-.74),(1.0,-.86),(.98,-.95),(.86,-1.0),(.2,-1.02),(-2.6,-1.0)): R.append(T+N*(out*u)[:,None]+up*(H*v)[:,None] if u>-1 else T+N*(-.035 if v>0 else -.12)+up*(H*v)[:,None])
    G=np.array(R); P=grid(G); P=P if (flat(P)@np.array([0,-1,0.])).mean()>0 else P[:,::-1]; return cat(P,fan(G[:,-1]))
def side_of(nose,X):
    "points at a height, x as asked, on the side of the nose (where x hardly changes any more y comes from the line of the arch)"
    out=[]
    for x,y,z in X: L=nose.at(z); i=np.argmin(np.abs(L[:,0]-x)+(L[:,1]<-1.9)); out.append(L[i])
    return np.array(out)
def build(paint,ph=photo):
    """paint = list of triangle sets of the old body; gives back the old ones cut, and the new pieces by part name"""
    al=np.concatenate(paint); nose=Nose(al); S=scoop(nose,ph); T,CR,MI=S['T'],S['CR'],S['MI']; out={}
    # where the old bumper is cut: above the winglet, and a level line where its own intake was
    up=on_nose(nose,[(.285,.404),(.292,.425),(.312,.442),(.345,.4515),(.40,.4535),(.50,.4535),(.60,.4535),(.68,.4545)]); up=np.vstack([round_corners(up,.02,4,False),T[(T[:,0]>.70)|(T[:,2]<.40)][T[(T[:,0]>.70)|(T[:,2]<.40)][:,0]>.6]])
    o=on_nose(nose,[(.8495,.375),(.852,.34),(.8515,.30),(.848,.26),(.845,.235),(.842,.210)]); o[:,0]=np.minimum(o[:,0],.853); o=side_of(nose,o)
    cut=np.vstack([up,o,[(.90,-1.70,.10),(.2,-2.4,.10),(-.1,-2.4,.10),(-.1,-2.4,.32),(.2,-2.24,.35),(.27,-2.24,.395)]]); poly=Polygon(flatten(cut,F)).buffer(0)
    Fr=tuple(v*np.array([-1,1,1]) for v in F); C=[]; mid=Polygon([(-.5,.08),(.5,.08),(.5,.33),(-.5,.33)]); F0=frame((0,1,0))
    for P in paint:
        c=P.mean(1); f=flat(P); ok=(c[:,1]<-1.70); g=(P[:,:,2].min(1)<.47)
        P=clip(P,F,poly,False,ok&g&(P[:,:,0].max(1)>.02)); c=P.mean(1); ok=(c[:,1]<-1.70)&(P[:,:,2].min(1)<.47); P=clip(P,Fr,poly,False,ok&(P[:,:,0].min(1)<-.02)); c=P.mean(1); P=clip(P,F0,mid,False,c[:,1]<-1.9); C.append(P)
    bl=up[up[:,0]<.72]; k=T[(T[:,0]<.72)]; b=band(nose,al,up[up[:,0]<.705],np.vstack([CR[:-1],k]))
    B=S['B']; i0=np.argmin(np.linalg.norm(B-T[-1],axis=1)); i1=np.argmin(np.linalg.norm(B-MI[0],axis=1)); low=on_nose(nose,[(.832,.208),(.80,.205),(.70,.205),(.55,.205),(.44,.205)])
    o=np.vstack([T[np.argmin(np.abs(T[:,2]-.40)+(T[:,0]<.8)):-1],o]); b2=band(nose,al,o,np.vstack([B[i0:i1+1],low[::-1][:-1]]))
    # a strip of paint 4 mm behind the seam between old and new skin: no pinholes
    k=up[:-6] if len(up)>12 else up; a=np.gradient(k,axis=0); nn=np.cross(a,[0,0,1.]); nn/=np.maximum(np.linalg.norm(nn,axis=1,keepdims=True),1e-9); nn[(nn*[1,-1,0]).sum(1)<0]*=-1; bs=grid(np.array([k-nn*.004+[0,0,.007],k-nn*.004-[0,0,.007]])); f=(flat(bs)*[1,-1,0]).sum(1)<0; bs[f]=bs[f][:,::-1]
    out['paint_new']=both(cat(S['paint'],b,b2,S['edge'],bs))
    out['Body_Trim_Gloss']=cat(both(winglet(nose,T,ph)),both(splitter(nose)))
    # wire mesh of the side intakes, on the slope behind the opening
    G2=nose.sheet([(.20,.164),(.262,.126),(.28,.114),(.33,.080),(.38,.054),(.43,.036),(.48,.026)]); q=Polygon(flatten(S['O'],F)).buffer(.011); sf=lambda M:(lambda p:drape(p[:,:1]*F[0]+p[:,1:]*F[1]+F[2]*-3,M,F[2],back=0))
    w=wires(q,F,sf(G2),(.026,.0125),.0017,.005); w=w[~np.isnan(w).any((1,2))]; deep=nose.sheet([(.15,.21),(.52,.10)]); bk=fill(q.buffer(.012),F,sf(deep),.05,.03)
    # middle intake: one mesh over the whole width
    e=MI[:, [0,2]]; ring=np.vstack([e,[(.0,.412)],e[::-1]*[-1,1],[(-.40,.225),(.40,.225)]]); q0=Polygon(np.vstack([e,e[::-1]*[-1,1]])).union(Polygon([(-.437,.262),(.437,.262),(.437,.225),(-.437,.225)])).buffer(.006)
    m2=nose.sheet([(.15,.075),(.30,.060),(.50,.050)]); m2=both(m2); s0=sf(m2); s0=lambda p:drape(np.c_[p[:,0]+3e-5,p[:,0]*0-4,p[:,1]],m2,(0,1,0),back=0)
    w0=wires(q0,F0,s0,(.026,.0125),.0017,.005); w0=w0[~np.isnan(w0).any((1,2))]; m3=both(nose.sheet([(.15,.16),(.50,.13)])); b0=fill(q0.buffer(.02),F0,lambda p:drape(np.c_[p[:,0]+3e-5,p[:,0]*0-4,p[:,1]],m3,(0,1,0),back=0),.08,.05)
    # a flat bar above the splitter, as on the real one
    bar=on_nose(nose,[(x,.262) for x in np.linspace(0,.425,14)]); bar[:,1]+=.030; bar=sweep(np.vstack([(bar*[-1,1,1])[::-1],bar[1:]]),[(-.012,-.006),(-.012,.003),(-.009,.006),(.02,.006),(.02,-.006)],(0,0,1))
    out['Body_Grille']=cat(both(w),w0,bar); out['Body_Under']=cat(both(bk),b0); out['_S']=S; out['_nose']=nose
    return C,out
