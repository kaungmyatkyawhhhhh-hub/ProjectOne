"""The AMG grille: wire mesh, twin blade, a plain round piece in the middle (no sign)."""
from kit import *; import photo
F0=frame((0,1,0))
def face(x,z,b=0.): return np.stack([x,-2.2275+.30*x*x+(z-.60)*.167+b,z],-1)      # the grille's own curve; b = metres back
def turned(R,c,n=48):
    """a body of revolution round the y axis: R = (radius, y)"""
    a=np.linspace(0,2*np.pi,n,endpoint=False); G=np.array([np.c_[c[0]+r*np.cos(a),np.full(n,c[1]+y),c[2]+r*np.sin(a)] for r,y in R]); P=grid(np.concatenate([G,G[:,:1]],1)); return P
def build(ring):
    """ring = the edge of the opening (x, z)"""
    q=Polygon(ring).buffer(0); out={}; f=lambda b:(lambda p:face(p[:,0],p[:,1],b))
    out['Body_Grille']=wires(q.buffer(.006),F0,f(.022),(.022,.0115),.0014,.004); out['Body_Under']=fill(q.buffer(.02),F0,f(.075),.06,.03)
    # twin blade: upper wide one, a dark gap, a thin lower one; they thin out to the ends
    X=np.linspace(-.473,.473,41); e=(np.abs(X)/.473)**1.3; B=[]; U=.624+.003*e; H=.0215-.007*e; V=.581+.011*e; K=.009-.003*e
    for mid,h,dep,fr in ((U,H,.044,-.012),(V,K,.030,-.006)):
        P=face(X,mid,fr); s=[(-1,.30),(-.35,.96),(.35,1.0),(.80,.62),(1,.0),(.86,-.55),(.45,-.92),(-.2,-1),(-1,-.6)]
        G=np.array([P+np.c_[X*0,X*0-dep*.5*(u-1),h*v] for u,v in s]); g=grid(np.concatenate([G,G[:1]]).transpose(1,0,2)); B.append(outward(cat(g,fan(G[:,0][::-1]),fan(G[:,-1]))))
    out['Body_Chrome_Satin']=cat(*B); m=((U-H)+(V+K))/2; k=(U-H)-(V+K)
    P=face(X,m,.006); G=np.array([P+np.c_[X*0,X*0+v,k*w] for w,v in ((.75,.02),(.6,.002),(-.6,.002),(-.75,.02))]); g=grid(G); out['Body_Trim_Gloss']=g if flat(g)[:,1].mean()<0 else g[:,::-1]
    # the round piece: satin ring, black glass dome
    c=(0,-2.262,.598); rg=turned([(.080,.045),(.0925,.040),(.0955,.020),(.0945,.006),(.0915,-.001),(.0875,-.0035),(.0835,-.001),(.0820,.004),(.0815,.012)],c,56); dm=turned([(.0818,.0075),(.078,.0058),(.066,.0028),(.045,-.0005),(.022,-.0022),(.0004,-.0026)],c,56)
    fx=lambda P,o:P if (flat(P)*(P.mean(1)-np.array(o))).sum()>0 else P[:,::-1]
    out['Body_Chrome_Satin']=cat(out['Body_Chrome_Satin'],fx(rg,(0,-2.19,.598))); out['Body_Trim_Gloss']=cat(out['Body_Trim_Gloss'],fx(dm,(0,-2.0,.598))); return out
