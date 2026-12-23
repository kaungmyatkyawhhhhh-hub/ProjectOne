import os
exec(open(os.environ['TEMP']+'/geo3.py',encoding='utf-8').read().split("for i,a in attr.items():")[0])
def desc(i):
    for k in kids.get(i,[]): yield k; yield from desc(k)
B=None
for i,a in attr.items():
    if cls.get(i)=='Model' and name[i]=='InclineBench' and path(i).startswith('Workspace') and i in PP and b'InclineBench' in a: B=i; break
pp=np.array(PP[B][0]); pr=np.array(PP[B][1]).reshape(3,3)
box=[]
W={'Post','TopBar','Horn','HornCollar','JHook','JHookLip','PostCap'}
for k in desc(B):
    if k in CF and k in SZ and (name[k] in W or name.get(par.get(k),'').startswith('Plate')) and name[k]!='NumberFace': box.append((name[k],pr.T@(np.array(CF[k][0])-pp),pr.T@np.array(CF[k][1]).reshape(3,3),np.array(SZ[k])/2))
s3=3**.5/2; up=np.array([0,.5,-s3]); fr=np.array([0,s3,.5]); root=np.array([0,3.2,-.6]); R=np.array([1,0,0.])
# plates on the bar (45s) as thin discs -> boxes
for sx in(-2.45,2.45): box.append(('barplate',np.array([sx,5.1,-1.75]),np.eye(3),np.array([.25,1.1,1.1])*.8))
pts={}
def grid(c,w,h,n=4): return [c+R*x+up*y+fr*.55 for x in np.linspace(-w,w,n) for y in np.linspace(-h,h,n)]
def ev(az,upd,zoom,shift,sc=1.0):
    r=root; f=r+up*(1.5+shift)*1.0
    a=math.radians(az); u=math.radians(upd)
    d=np.array([math.sin(a)*math.cos(u),math.sin(u),math.cos(a)*math.cos(u)]) # feet = +z
    e=f+d*zoom; out={}
    parts={'face':grid(r+up*1.6,.45,.45),'chest':grid(r+up*.5,.8,.6),'arm1':[r+R*1.3+up*.8,r+R*1.35+fr*1.2+up*.6],'arm2':[r-R*1.3+up*.8,r-R*1.35+fr*1.2+up*.6]}
    z=-d; x=np.cross(z,[0,1,0]); x/=np.linalg.norm(x); y=np.cross(x,z); t=math.tan(math.radians(35)) 
    def scr(p):
        q=p-e; D=q@z; return (q@x)/(D*t*1.64),(q@y)/(D*t)
    for n,P_ in parts.items():
        ok=0
        for p in P_:
            hit=False
            for (nm,c,RR_,h) in box:
                o=RR_.T@(e-c); g=RR_.T@(p-e); g=np.where(abs(g)<1e-6,1e-6,g); t0=(-h-o)/g; t1=(h-o)/g
                if max(np.minimum(t0,t1).max(),0)<min(np.maximum(t0,t1).min(),.98): hit=True;break
            sx,sy=scr(p); ok+= (not hit) and abs(sx)<.8 and abs(sy)<.8
        out[n]=ok/len(P_)
    out['turn']=float(fr@d); hx,hy=scr(r-up*.9); out['hip']=(round(hx,2),round(hy,2)); return out
print('now',ev(78,38,6.5,2.4))
res=[]
for az in range(75,181,5):
  for u in range(15,81,5):
    for sh in(-.4,0,.5,1,1.6):
      for z in(6.5,7.5):
        o=ev(az,u,z,sh); 
        if max(abs(o['hip'][0]),abs(o['hip'][1]))<.38 or o['turn']<.35: continue
        res.append((round(1.5*o['face']+o['chest']+.5*(o['arm1']+o['arm2'])+.3*o['turn']-.2*max(0,(u-60)/20)-.05*sh,2),az,u,sh,z,o['face'],o['chest'],o['arm1'],o['arm2'],round(o['turn'],2),o['hip']))
res.sort(reverse=True)
for r_ in res[:14]: print(r_)
print('best per az'); 
for az in range(75,181,15):
    q=[r_ for r_ in res if r_[1]==az]; print(q[0] if q else (az,'none'))
