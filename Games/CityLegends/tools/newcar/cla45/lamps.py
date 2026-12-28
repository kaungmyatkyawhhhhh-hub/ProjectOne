"""Head and tail lamps (left; mirrored by the caller): black or red housing behind the lens, and every light as a piece of its own.
Outlines were drawn on the close-up photos and thrown on to the lens, moved back into the car."""
from kit import *; import photo
class Lamp:
    def __init__(s,lens,v,view):
        s.L,s.v,s.view=lens,np.array(v)/np.linalg.norm(v),view; lo=max(loops(lens),key=len); s.rim=lo
        # the lens, stretched past its edge, so that a piece near the rim still finds it
        c=lo.mean(0); o=(lo-c); nn=smooth(lens,80).reshape(-1,3); vv=lens.reshape(-1,3); nn=nn[np.argmin(((lo[:,None]-vv[None])**2).sum(2),1)]; rad=o-(o*nn).sum(1)[:,None]*nn; tg=np.roll(lo,-1,0)-np.roll(lo,1,0); o=np.cross(tg,nn); o*=np.sign((o*rad).sum()); o=o if view=='taillamp' else rad; o/=np.linalg.norm(o,axis=1,keepdims=True); s.big=cat(lens,grid(np.array([np.vstack([lo,lo[:1]]),np.vstack([lo+o*.06,(lo+o*.06)[:1]])])))
        e,_=photo.rays(view,[(640,400)]); w=c-e; s.F=frame(w)
    def at(s,px,d):
        X=photo.on(s.view,px,s.big+s.v*d); return X
    def housing(s,depth,shrink=.0):
        """back and sides behind the lens"""
        a=s.rim; b=a+s.v*depth; W=grid(np.array([np.vstack([a+s.v*.0025,(a+s.v*.0025)[:1]]),np.vstack([b,b[:1]])])); m=W.mean(1); c=(s.rim+s.v*depth*.5).mean(0); f=((c-m)*flat(W)).sum(1)<0; W=W.copy()
        # sides look to the inside, seen by the nearest middle of the lamp
        W2=W[:,::-1]; q=flat(W); mid=s.rim.mean(0); r=m-mid; r-=(r@s.v)[:,None]*s.v; W=W2 if ((q*r).sum(1)*np.linalg.norm(np.cross(W[:,1]-W[:,0],W[:,2]-W[:,0]),axis=1)).sum()>0 else W; return cat(s.L+s.v*depth,W)
    def piece(s,px,d1,d2,step=.02,bev=.0012,soft=0,hole=None):
        px=np.array(px,float); px=round_corners(px,soft,4) if soft else px; X=s.at(px,d1); q=Polygon(flatten(X,s.F)).buffer(0)
        for d in (d1,d2): q=q.intersection(Polygon(flatten(s.rim+s.v*d,s.F)).buffer(0).buffer(-.0012))   # nothing goes through the housing's sides
        q=max(shapely.get_parts(q),key=lambda g:g.area) if q.geom_type!="Polygon" else q
        if q.area<2e-6: return np.zeros((0,3,3))
        big=s.big+s.v*d1
        sf=lambda x:(lambda p:drape(p[:,:1]*s.F[0]+p[:,1:]*s.F[1]+s.F[2]*((X@s.F[2]).min()-1),s.big+s.v*x,s.F[2],back=0)); out=[]
        for g in shapely.get_parts(q.buffer(-bev)):
            if g.area<1e-6: continue
            face=fill_small(g,s.F,sf(d1),step); out.append(face); r=np.array(g.exterior.segmentize(.006).coords); o=np.array([np.array(q.exterior.interpolate(q.exterior.project(shapely.Point(p))).coords[0]) for p in r]); W=grid(np.array([sf(d1)(r),sf(d1+bev)(o),sf(d2)(o)])); m=flatten(W.mean(1),s.F); c=np.array([q.exterior.interpolate(q.exterior.project(shapely.Point(p))).coords[0] for p in m]); n=flat(W); area=Polygon(o).exterior.is_ccw
            W=W if area_side(W,s.F,r) else W[:,::-1]; out.append(W)
        return cat(*out) if any(len(x) for x in out) else np.zeros((0,3,3))
def curve(px,n=3):
    """soft line through the corners; sharp tips stay"""
    P=np.array(px,float); m=len(P); out=[]
    for i in range(m):
        a,b,c,d=P[i-1],P[i],P[(i+1)%m],P[(i+2)%m]; u=(b-a)/np.linalg.norm(b-a); v=(c-b)/np.linalg.norm(c-b); w=(d-c)/np.linalg.norm(d-c); l=np.linalg.norm(c-b); p=(u+v)/2 if u@v>.6 else v; q=(v+w)/2 if v@w>.6 else v
        for t in np.arange(n)/n: out.append((2*t**3-3*t*t+1)*b+(t**3-2*t*t+t)*l*p+(3*t*t-2*t**3)*c+(t**3-t*t)*l*q)
    return np.array(out)
def edged(lens,w):
    """lens -> clear middle and a black band of w metres along its rim"""
    lo=max(loops(lens),key=len); c=lo.mean(0); n=flat(lens).mean(0); F=frame(-n/np.linalg.norm(n)); q=Polygon(flatten(lo,F)).buffer(0).buffer(-w); return clip(lens,F,q,True),clip(lens,F,q,False)
def area_side(W,F,r):
    """do the sides of a piece look away from it?"""
    c=flatten(W.mean(1),F); n=flatten(flat(W),F); q=Polygon(r).buffer(0); t=c+n*.0015; return (shapely.distance(q,shapely.points(t))-shapely.distance(q,shapely.points(c-n*.0015))).sum()>0
def fill_small(g,F,surf,step):
    try: return fill(g,F,surf,step,.006) if g.area>2e-5 else np.array([surf(np.array(t.exterior.coords)[:3]) for t in shapely.get_parts(cdt(g))])
    except Exception: return np.array([surf(np.array(t.exterior.coords)[:3]) for t in shapely.get_parts(cdt(g))])
def between(a,b,n,gap=.12):
    """two lines -> n little windows between them (photo pixels)"""
    A,B=resample(a,n*8+1),resample(b,n*8+1); g=int(round(8*gap)); return [np.vstack([A[i*8+g:i*8+9-g],B[i*8+g:i*8+9-g][::-1]]) for i in range(n)]
def head(lens):
    L=Lamp(lens,(-.55,.83,-.02),'headlamp'); o={}; o['Body_LampBlack']=L.housing(.055)
    bow=[(282,468),(300,455),(345,439),(480,466),(590,497),(588,505),(480,477),(385,460),(358,472),(350,495),(356,535),(380,585),(425,632),(485,665),(560,688),(660,701),(752,711),(745,719),(640,716),(530,697),(440,666),(370,612),(318,550),(290,505)]
    bow=curve(bow); o['Body_LampStrip']=L.piece(bow,.022,.050,.03)
    ta=[(200,335),(300,340),(430,366),(600,408),(780,457),(950,505),(1062,540)]; tb=[(215,362),(300,385),(420,413),(600,455),(780,500),(930,532),(1055,556)]
    o['Body_LampGuide']=cat(L.piece([(262,314),(330,316),(450,345),(600,385),(760,441),(700,433),(560,400),(400,360)],.012,.05,.03),*[L.piece(q,.018,.05,.05,.0010) for q in between(ta,tb,40,.08)],L.piece([(185,318),(262,322),(340,352),(560,412),(780,462),(950,508),(1078,542),(1066,566),(930,541),(780,509),(600,464),(420,421),(300,392),(205,366)],.0280,.05,.03))
    ga=[(850,548),(885,600),(925,690),(958,745)]; gb=[(905,548),(945,610),(985,690),(1015,758)]; ha=[(925,548),(965,610),(1005,690),(1035,764)]; hb=[(1055,565),(1072,620),(1100,695),(1128,775)]
    o['Body_LampGuide']=cat(o['Body_LampGuide'],L.piece([(842,544),(1062,560),(1080,620),(1110,695),(1138,780),(955,752),(916,690),(876,600)],.0340,.05,.03)); o['Body_LampChrome']=cat(*[L.piece(q,.024,.05,.05,.0010) for q in between(ga,gb,9,.08)+between(ha,hb,15,.08)],L.piece([(655,535),(722,535),(770,572),(812,630),(846,700),(800,699),(665,681),(641,655),(643,590)],.0530,.057,.03))
    # high beam: a bowl of small mirror fields, every field tipped another way
    rim=lambda y:(np.interp(y,[540,600,650,690],[661,652,650,668]),np.interp(y,[540,580,630,690],[718,762,806,838])); fc=[]
    for r in range(5):
        for c in range(5):
            y0,y1=542+r*29,570+r*29; f=lambda y,k:rim(y)[0]+(rim(y)[1]-rim(y)[0])*k; g=.03; fc.append((L.piece([(f(y0,c/5+g/2),y0),(f(y0,(c+1)/5-g/2),y0),(f(y1,(c+1)/5-g/2),y1),(f(y1,c/5+g/2),y1)],.034+.006*((c*2+r*3)%5)/4,.052,.05,.0014)))
    o['Body_LampChrome']=cat(o['Body_LampChrome'],*fc,L.piece([(661,541),(719,541),(765,580),(808,630),(840,690),(668,690),(650,650),(652,600)],.0485,.056,.03))
    # projector: ring, black cone, glass ball
    c=L.at([(520,562)],.030)[0]; e=L.at([(595,562)],.030)[0]; R=.0365; ax=np.array([.10,-.99,.0]); ax/=np.linalg.norm(ax); r_,u_,_=frame(-ax); a=np.linspace(0,2*np.pi,40,endpoint=False)
    turn=lambda S,k=1:(lambda G:grid(np.concatenate([G,G[:,:1]],1)))(np.array([c+r*k*(np.cos(a)[:,None]*r_+np.sin(a)[:,None]*u_)+ax*y for r,y in S])); fx=lambda P:P if (flat(P)@ax).sum()>0 else P[:,::-1]
    o['Body_LampChrome']=cat(o['Body_LampChrome'],fx(turn([(R*1.02,-.02),(R*1.02,.004),(R*.98,.0065),(R*.93,.006),(R*.86,.000),(R*.80,-.008)]))); ball=fx(turn([(R*.80,-.008),(R*.74,.000),(R*.60,.0068),(R*.42,.0115),(R*.22,.0140),(R*.01,.0148)])); o['Body_LampEye']=ball
    o['LampFx_HeadCoreL']=cat(L.piece(bow,.0175,.0195,.03),(ball-c)*.93+c+ax*.0052); o['LampFx_TurnFL']=cat(*[L.piece(q,.0135,.0155,.05,.0010) for q in between(ta,tb,40,.08)]); o['SeeThrough_Lens_Head'],b=edged(lens,.0045); o['Body_LampBlack']=cat(o['Body_LampBlack'],b); return o
def tail(lens):
    L=Lamp(lens,(-.55,-.83,0),'taillamp'); o={}; o['Body_LampRed']=L.housing(.045)
    rev=([(200,668),(330,660),(470,655),(650,654),(832,655)],[(200,683),(330,686),(470,696),(560,712),(640,738),(735,744),(800,705)])
    bow=[(292,575),(400,535),(520,495),(700,455),(850,428),(985,392),(980,470),(955,550),(905,640),(830,720),(745,778),(660,782),(560,745),(450,715),(180,697),(182,688),(450,703),(570,730),(665,764),(738,761),(810,706),(880,625),(928,540),(950,465),(954,418),(850,442),(700,470),(525,510),(405,549),(296,586)]
    bow=curve(bow); ba=[(262,622),(400,603),(560,592),(740,578),(905,556)]; bb=[(262,637),(400,634),(560,633),(740,630),(868,622)]
    ua=[(420,556),(540,518),(700,484),(850,458),(938,440)]; ub=[(430,590),(560,578),(700,566),(820,556),(912,535)]
    o['Body_LampBow']=L.piece(bow,.014,.043,.03); o['Body_LampWhite']=cat(*[L.piece(q,.020,.043,.05) for q in between(*rev,12,.03)]); o['Body_LampStop']=cat(*[L.piece(q,.020,.043,.05,.0010) for q in between(ba,bb,16,.03)])
    o['Body_LampRed2']=cat(*[L.piece(q,.026,.043,.05,.002) for q in between(ua,ub,7,.02)],L.piece([(1012,470),(1096,452),(1100,466),(1008,484)],.016,.043,.03),L.piece([(1002,500),(1112,482),(1085,560),(1020,640),(950,690),(985,600)],.022,.043,.03,.003))
    o['LampFx_TailL']=L.piece(bow,.0095,.0115,.03); o['LampFx_StopL']=cat(*[L.piece(q,.0155,.0175,.05,.0010) for q in between(ba,bb,16,.03)]); o['LampFx_TurnRL']=cat(*[L.piece(q,.0215,.0235,.05,.002) for q in between(ua,ub,7,.02)]); o['LampFx_RevL']=cat(*[L.piece(q,.0155,.0175,.05) for q in between(*rev,12,.03)])
    red,b=edged(lens,.0025); o['Body_LampBlack']=b
    # over the reversing lamp the glass is clear
    q=Polygon(flatten(L.at(curve(np.vstack([rev[0],np.array(rev[1])[::-1]])),0.),L.F)).buffer(.0015); o['SeeThrough_Lens_Red']=clip(red,L.F,q,False); o['SeeThrough_Lens_Head']=clip(red,L.F,q,True); return o
