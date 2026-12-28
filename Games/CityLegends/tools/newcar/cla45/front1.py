"""CLA 45 front bumper: the scoops, the side intakes and the black winglets over them (left side, mirrored by the caller).
Every line was measured in two photos (photo.py) and lies on the smooth nose (front0.Nose)."""
from kit import *
F=frame((-.64,.77,0))
STRIP=[(.4705,.401),(.567,.425),(.66,.446),(.754,.4635),(.800,.4635),(.8235,.456),(.838,.437),(.8455,.413),(.8475,.385)]   # x, z: upper edge of the winglet
OUTER=[(.8465,.372),(.839,.344),(.831,.307),(.820,.276),(.806,.260),(.788,.2545)]; TRAY=[(.701,.2565),(.567,.2565),(.485,.250),(.437,.243)]
MID=[(.437,.243),(.416,.279),(.385,.330),(.356,.374),(.340,.391),(.318,.401),(.285,.403)]                                      # outer edge of the middle intake
def on_nose(nose,xz):
    """x, z -> point on the smooth nose (by x up to .75, the side of the nose bends away after that: nearest x still works)"""
    out=[]
    for x,z in xz: L=nose.at(z); out.append([x,np.interp(x,L[:,0],L[:,1]),z])
    return np.array(out)
def scoop(nose,ph):
    T=spline(on_nose(nose,STRIP+OUTER[:2]),44); T=T; OU=spline(on_nose(nose,OUTER[1:]),16); TR=spline(on_nose(nose,[OUTER[-1]]+TRAY),26); MI=spline(on_nose(nose,MID),24)
    G=nose.sheet([(.20,.150),(.262,.112),(.28,.100),(.33,.066),(.38,.040),(.43,.022),(.48,.012)])
    top=[(1088,370),(1070,352),(1000,330),(800,292),(600,254),(470,243),(400,250),(350,280),(312,325),(290,365)]; side=[(290,365),(330,418),(380,464),(430,498)]; bot=[(430,498),(480,511),(700,525),(880,535),(925,533),(955,523),(985,505)]; inn=[(985,505),(1030,445),(1088,370)]
    o=[ph.on('intake',q,G) for q in (top,side,bot,inn)]; assert not np.isnan(np.concatenate(o)).any(),o
    o=[spline(o[0],44+7),spline(o[1],16),spline(o[2],26),spline(o[3],14)]
    Bi=MI[::-1]                                             # from the top corner of the middle intake down: the web's edge
    CR=spline(np.vstack([MI[-6],on_nose(nose,[(.38,.4035),(.43,.402)]),T[0]]),8)
    # ring: over the top (from the web's top corner), down outside, along the tray, up the web
    B=np.vstack([CR[:-1],T,OU[1:],TR[1:],MI[1:-6]]); O=np.vstack([np.vstack([np.repeat(o[0][:1],0,0),o[0]]),o[1][1:],o[2][1:],o[3][1:-1]])
    k=[0,len(CR)-1+44-1,len(CR)-1+44-1+15,len(CR)-1+44-1+15+25,len(B)]; kO=[0,len(o[0])-1,len(o[0])+14,len(o[0])+14+25,len(O)]; O2=[]
    for i in range(4):
        a=O[kO[i]:kO[i+1]+1] if i<3 else np.vstack([O[kO[3]:],O[:1]]); n=k[i+1]-k[i]; O2.append(resample(a,n+1)[:-1])
    O=np.vstack(O2); assert len(O)==len(B),(len(O),len(B)); n=flat(np.stack([O,np.roll(O,-1,0),np.roll(B,-1,0)],1)); 
    back=np.array([-.45,.89,0]); R=[]
    for s in (0,.03,.10,.22,.38,.55,.72,.86,.95): R.append(B*(1-s)+O*s-back*(-.010*np.sin(np.pi*s))[...,None] if False else B*(1-s)+O*s+back*(.010*np.sin(np.pi*s)))
    c=O.mean(0); r=(O-c); r/=np.linalg.norm(r,axis=1,keepdims=True)
    R+=[O+r*.0002+back*.0015,O+r*.0016+back*.0045,O+r*.003+back*.009,O+r*.005+back*.020]
    P=grid(np.array(R),closed=False); P=grid(np.concatenate([np.array(R),np.array(R)[:,:1]],1)); f=flat(P); 
    if (f@np.array([.6,-.8,0])).mean()<0: P=P[:,::-1]
    # the edge of the middle intake goes in round the corner
    M=MI[::-1]; w=np.array([[0,0],[-.0012,.0045],[-.0045,.010],[-.007,.022],[-.009,.055]]); d=np.array([0,1.,0]); a=np.gradient(M,axis=0); a/=np.linalg.norm(a,axis=1,keepdims=True); sd=np.cross(a,d); sd*=np.sign(sd[:,0:1]); E_=grid(np.array([M-sd*u*-1+d*v for u,v in w]))
    if (flat(E_)[:,0]).mean()>0: E_=E_[:,::-1]
    return dict(paint=cat(P),edge=E_,O=O,G=G,B=B,T=T,MI=MI,CR=CR)
def joined(nose,old,cutline,rows):
    """a surface that follows the old paint at the cut and runs into the smooth nose within 4 cm"""
    M=nose.sheet(rows); ln=LineString(flatten(cutline,F))
    def surf(q):
        X=q[:,:1]*F[0]+q[:,1:]*F[1]+F[2]*-3; a=drape(X,M,F[2],back=0); b=drape(X,old,F[2],back=0); w=np.clip(1-shapely.distance(ln,shapely.points(q))/.04,0,1)[:,None]; w=w*w*(3-2*w)
        bad=np.isnan(b).any(1)|(np.linalg.norm(np.nan_to_num(a)-np.nan_to_num(b),axis=1)>.022); w[bad]=0; b[bad]=0; a=np.where(np.isnan(a),b,a); return a*(1-w)+b*w
    return surf
def band(nose,old,base_line,low):
    """paint between the cut in the old bumper and a new line (the winglet, the tray)"""
    poly=Polygon(flatten(np.vstack([base_line,low[::-1]]),F)).buffer(0)
    return fill(poly,F,joined(nose,old,base_line,[(.17,.004),(.21,0),(.252,0),(.30,0),(.36,0),(.42,0),(.455,0),(.50,0)]),.014,.007)
def winglet(nose,T,ph):
    """black winglet between its two edges as seen in the photo: thin over the intake, a fin that runs down at its outer end"""
    M=nose.sheet([(.20,-.004),(.60,-.004)]); low=[(1183,358),(1000,331),(800,292),(620,259),(480,243),(420,243),(372,262),(330,303),(296,360),(268,386)]
    n=len(T); L=spline(ph.on('intake',low,M),n); a=np.gradient(T,axis=0); D=L-T; N=np.cross(a,D); N/=np.linalg.norm(N,axis=1,keepdims=True); N*=np.sign((N*np.array([.6,-.8,0])).sum(1))[:,None]
    s=np.linspace(0,1,n); h=np.interp(s,[0,.05,.5,.8,.95,1],[.005,.0085,.011,.011,.0085,.004])
    S=[(-.05,-1.2),(-.05,.45),(.03,.9),(.25,1.0),(.6,.85),(.92,.55),(1.0,.2),(1.0,-.5),(.85,-1.4),(.1,-1.4)]
    G=np.array([T+D*u+N*(h*v)[:,None] for u,v in S]); P=grid(np.concatenate([G,G[:1]]).transpose(1,0,2)); return outward(cat(P,fan(G[:,0][::-1]),fan(G[:,-1])))
