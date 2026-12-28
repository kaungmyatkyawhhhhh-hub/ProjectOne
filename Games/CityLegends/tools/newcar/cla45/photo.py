"""The cameras of the reference photos (found by matching lamps, windows and wheels) and rays through their pixels.
All on the car's LEFT side: photos of the right side are mirrored. cams.json: rotation, move, log focal length, picture middle."""
import json, os, numpy as np
HERE=os.path.dirname(os.path.abspath(__file__)); Q=json.load(open(os.path.join(HERE,'cams.json')))
def cr(x,y,w,x0,y0,w0): return ((x-x0)/w0*1280,(y-y0)/w0*1280,w/w0*1280)
CROP={'f34R':('f34R',None),'f34L':('f34L',None),'side':('side',None),'r34':('r34',None),'rearlow':('rearlow',None),
 'headlamp':('f34R',cr(.48,.26,.24,0,.05,1)),'intake':('f34R',cr(.47,.4,.27,0,.05,1)),'front':('f34L',cr(.31,.36,.42,.28,.2,.65)),
 'taillamp':('r34',cr(.28,.24,.24,0,.05,1)),'rearcorner':('r34',cr(.27,.38,.25,0,.05,1)),'diffuser':('r34',cr(.03,.35,.5,0,.05,1))}
CROP['zoom1']=('f34R',cr(.47+.27*80/1280,.4+.27*520/1280,.27*.35,0,.05,1))
RIGHT={'zoom1','f34R','headlamp','intake','r34','taillamp','rearcorner','diffuser'}
def rot(r):
    r=np.array(r,float); a=np.linalg.norm(r); k=r/a; K=np.array([[0,-k[2],k[1]],[k[2],0,-k[0]],[-k[1],k[0],0]]); return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*K@K
def rays(view,px,side=1):
    cam,c=CROP[view]; q,m=Q[cam]; p=np.atleast_2d(np.array(px,float))
    if c: p=np.array(c[:2])+p*c[2]/1280
    f=np.exp(q[6]); R=rot(q[:3]); d=np.c_[(p-np.array(m))/f,np.ones(len(p))]@R; d/=np.linalg.norm(d,axis=1,keepdims=True); e=-R.T@np.array(q[3:6])
    s=np.array([-1,1,1]) if (view in RIGHT) == (side>0) else np.ones(3); return e*s,d*s
def on(view,px,P,side=1):
    """photo pixels -> points on the triangles P (nan where they miss)"""
    from cast import cast
    e,d=rays(view,px,side); t,_=cast(P,np.repeat(e[None],len(d),0),d); X=e+d*t[:,None]; X[t>1e8]=np.nan; return X
