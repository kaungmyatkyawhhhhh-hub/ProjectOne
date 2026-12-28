"""Builds the whole outside of bentz_cla45 from body.npz (body.blend as triangles, extra_bentz_cla45.py dump) -> parts.npz.
    python tools/newcar/cla45/geo.py <body.npz> <parts.npz>"""
import sys, os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from kit import *; import photo, gaps, front2, grille, rear2, rear0, lamps, side
def load(path): z=np.load(path); return {k[:-2]:(z[k],z[k[:-2]+'/n']) for k in z if k.endswith('/p')}
def main(src,dst):
    raw=load(src); d={}
    for k,(P,N) in raw.items(): b=k.split('_p')[0] if k[-1].isdigit() and '_p' in k else k; d.setdefault(b,[]).append((P,N))
    d={k:(np.concatenate([a for a,_ in v]),np.concatenate([b for _,b in v])) for k,v in d.items()}; out={}; nrm={}
    def take(k,box=None,n=None):
        """whole loose pieces out of an old part"""
        P,N=d[k]; g=islands(P); lo,hi=boxes(P,g); ok=np.ones(len(lo),bool) if box is None else ((lo>=np.array(box[:3])-1e-6)&(hi<=np.array(box[3:])+1e-6)).all(1)
        m=ok[g]; d[k]=(P[~m],N[~m]); return P[m],N[m]
    def add(k,P,N=None):
        N=smooth(P,40) if N is None else N; a=out.get(k); out[k]=P if a is None else np.concatenate([a,P]); nrm[k]=N if a is None else np.concatenate([nrm[k],N])
    OP,ON=d['Body_Paint']; X=d['SeeThrough_Window'][0]; g=islands(X); lo,hi=boxes(X,g); i=[i for i in range(g.max()+1) if hi[i,1]<-2 and lo[i,2]>.48][0]; ring=loops(X[g==i])[0][:,[0,2]]
    # old pieces that go: diamond grille, signs, bumper meshes, plate holder, old pipes, chrome strip, old rear insert
    for k,b in (('Body_Trim2',None),('Body_Chrome',[-.5,-2.31,.45,.5,-2.05,.74]),('Body_Lamp',[-.5,-2.31,.45,.5,-2.05,.74]),('SeeThrough_Window',[-.5,-2.31,.45,.5,-2.05,.74]),('Body_Trim',[-1,-3,0,1,-1.7,.5]),('SeeThrough_Window',[-1,-3,0,1,-1.7,.45]),
        ('Body_Trim',[-1,1.7,.1,1,3,.55]),('Body_Chrome',[-1,1.6,.1,1,3,.42]),('Body_Chrome',[-.1,2.2,.8,.1,2.4,1.05]),('SeeThrough_Window',[-1,2.1,.1,1,3,.4])): take(k,b)
    # paint: cut, new skin, sensors
    (a,),f=front2.build([OP]); (a,),r=rear2.build([a],rear0.edge(OP)); [f.pop(k) for k in ('_S','_nose')]; pn=f.pop('paint_new'); rn=r.pop('paint_new')
    both_=cat(a,pn); cl=side.corner_low(both_); a=side.corner_low_cut(a); pn=side.corner_low_cut(pn); P=cat(a,pn,rn,cl); N=np.concatenate([smooth(a,40),smooth(pn,55),smooth(rn,40),side.low_normals(cl,both_)]); NW=weld_normals(P,N,OP,ON); NR=weld_normals(P,N,OP,ON,.003,50); NW=np.where((P[:,:,1]>1.6)[:,:,None],NR,NW); w=(P[:,:,1]>-1.6)|(P[:,:,2]>.42); N=np.where(w[:,:,None],NW,N); kv=lambda T:[r.tobytes() for r in np.round(T.reshape(len(T),9)*1e4).astype(np.int64)]; old=dict(zip(kv(OP),range(len(OP))))
    kp=kv(P); ok=np.array([k in old for k in kp]); N[ok]=ON[[old[k] for k in kp if k in old]]; P,N,K=gaps.open_up(P,N,ok,[photo.on('intake',[(1098,243),(1111,262),(1152,269),(1210,271),(1255,266),(1280,251),(1263,230)],np.concatenate([P,P[:,::-1]*[-1,1,1]]))*[-1,1,1]]); KK=K
    (P,),(N,),dark=side.sensors([P],[N]); add('Body_Paint',P,N); add('Body_Trim',dark)
    for o in (f,r,grille.build(ring)):
        for k,v in o.items():
            if k in ('Body_Under','Body_Grille'): q=np.abs(v[:,:,1]); m=((np.hypot(np.abs(v[:,:,1])-1.351,v[:,:,2]-.3226)<.395)&(np.abs(v[:,:,0])>.45)).any(1); print(k,'out of the wheel house',m.sum()); v=v[~m]   # nothing of the bumpers may stick through the arch liner
            add(k,v)
    add('Body_Trim_Gloss',both(side.skirt(OP)))
    add('Body_Under',side.floor())
    # lamps
    X=d.pop('Body_Lamp2'); g=islands(X[0]); lo,hi=boxes(X[0],g); mir=np.isin(g,np.flatnonzero(lo[:,2]>.9)); M=X[0][mir]; add('Body_LampWhite',M,X[1][mir]); s=M.mean(1)[:,0]>0; out['LampFx_MirrorTurnL']=side.shell(M[s]); out['LampFx_MirrorTurnR']=side.shell(M[~s])
    pick=lambda front:X[0][np.isin(g,[i for i in range(g.max()+1) if lo[i,0]>0 and hi[i,2]<.92 and (hi[i,1]<0)==front])]
    for l,v_ in ((pick(True),(-.55,.83,-.02)),(pick(False),(-.55,-.83,0))):     # the black strips behind the shut lines may not reach into the lamps
        Fv=frame(v_); q=Polygon(flatten(max(loops(l),key=len),Fv)).buffer(0)
        for m_ in (1,-1): c_=(KK*[m_,1,1]).mean(1); near=(np.abs(c_-l.mean((0,1)))<.4).all(1)&(c_[:,0]>.4); KK=clip(KK*[m_,1,1] if m_==1 else (KK*[-1,1,1])[:,::-1],Fv,q,False,near); KK=KK if m_==1 else (KK*[-1,1,1])[:,::-1]
        for m_ in (1,-1):     # nor may the turned-in edges of the paint
            A,B=out['Body_Paint'],nrm['Body_Paint']; A,B=(A,B) if m_==1 else ((A*[-1,1,1])[:,::-1],(B*[-1,1,1])[:,::-1]); c_=A.mean(1); near=(np.abs(c_-l.mean((0,1)))<.4).all(1)&(c_[:,0]>.4); A,B=clip(A,Fv,q.buffer(-.0015),False,near,B); out['Body_Paint'],nrm['Body_Paint']=(A,B) if m_==1 else ((A*[-1,1,1])[:,::-1],(B*[-1,1,1])[:,::-1])
    add('Body_JambCover',KK)
    for o in (lamps.head(pick(True)),lamps.tail(pick(False))):
        for k,v in o.items():
            if k.startswith('LampFx'): out[k]=v; out[k[:-1]+'R']=mirror(v)
            else: add(k,both(v),None if 'Lens' not in k else smooth(both(v),70))
    P,N=out['Body_Paint'],nrm['Body_Paint']; g=islands(P); lo,hi=boxes(P,g); m=((np.abs(hi[:,1]+.519)<.004)&(lo[:,2]>.97))[g]; out['Body_Paint'],nrm['Body_Paint']=P[~m],N[~m]; add('Body_Trim_Gloss',P[m],N[m]); print('mirror caps',m.sum())
    # glass and trim by their real job
    third=take('SeeThrough_Window',[-.3,1.7,1.0,.3,1.85,1.2]); add('Body_LampStop',*third); out['LampFx_Stop']=side.shell(third[0])
    add('Body_Under',*take('SeeThrough_Window',[-1,-3,.05,1,2,.75])); add('Body_Mirror',*take('SeeThrough_Window',[-1.1,-.7,.9,1.1,-.45,1.2])); add('Body_Trim_Frit',*d.pop('SeeThrough_Window'))
    add('SeeThrough_Window_Roof',*take('SeeThrough_Lens',[-.5,-.1,1.35,.5,.8,1.5])); add('SeeThrough_Window_Rear',*take('SeeThrough_Lens',[-.6,1.2,1.0,.6,1.9,1.35])); add('SeeThrough_Window_Front',*take('SeeThrough_Lens',[-.7,-1,.95,.7,-.2,1.4])); add('SeeThrough_Window',*d.pop('SeeThrough_Lens'))
    a,b,c=side.split_trim(take('Body_Chrome',[.59,-.9,.9,.81,1.3,1.35])[0],take('Body_Lamp',[.59,.19,.99,.79,.41,1.33])[0]); take('Body_Chrome',[-.81,-.9,.9,-.59,1.3,1.35]); take('Body_Lamp',[-.79,.19,.99,-.59,.41,1.33])
    add('Body_Trim_Gloss',both(a)); add('Body_Trim_Door',both(b)); add('Body_JambCover',both(c)); P,N=d['Body_Lamp']; m=(np.abs(P[:,:,1].mean(1)-.94)<.04)&(P[:,:,2].min(1)>1.0)&(P[:,:,2].max(1)<1.21)&(np.abs(P[:,:,0]).min(1)>.6); add('Body_Trim_Door',P[m],N[m]); d['Body_Lamp']=(P[~m],N[~m])
    for k in ('Body_Chrome','Body_Lamp'): add('Body_Trim_Gloss',*d.pop(k))
    add('Body_Trim',*d.pop('Body_Trim')); print('left over',{k:len(v[0]) for k,v in d.items() if k not in ('Body_Paint','Body_Trim2') and len(v[0])})
    for k in out: nrm.setdefault(k,smooth(out[k],40)); assert not np.isnan(out[k]).any(),k; print(f'{k:26}{len(out[k]):7}')
    print('all',sum(map(len,out.values()))); 
    # soft shading in the corners (the same recipe as the G 63's: tools/newcar/g63/pack.py)
    sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','g63')); import pack; ao=pack.ambient({k:(out[k],nrm[k]) for k in out}); plain=('SeeThrough','LampFx','Chrome','Mirror','LampStrip','LampGuide','LampWhite','LampRed','LampBow','LampStop')
    ao={k:np.ones_like(v) if any(w in k for w in plain) else (lambda low:low+(1-low)*np.clip(v*1.25,0,1))(.62 if 'Paint' in k else .45) for k,v in ao.items()}
    np.savez(dst,**{k+'/p':out[k] for k in out},**{k+'/n':nrm[k] for k in out},**{k+'/a':ao[k] for k in out})
if __name__=='__main__': main(*sys.argv[1:3])
