# Outline gate: every part, front and side, against the keyed Gemini sheet. ONE scale per part (from its front height), no stretching.
import cv2,numpy as np,json,os
H=os.path.dirname(os.path.abspath(__file__));P=json.load(open(H+'/gate/_proj.json'));lab=np.load(H+'/gate/_lab.npy')
C={(q[0]//5,q[1]//5):q for q in json.load(open(H+'/gate/_comp.json'))}
C=sorted(json.load(open(H+'/gate/_comp.json')),key=lambda q:(q[1]>400,q[0]))
names=['STAR','STAR|side','CORE','CORE|side','RING_A','RING_A|edge','RING_B','RING_B|side','SHARD','SHARD|side','SIGIL','SIGIL|side']
G=dict(STAR=['StarLight','StarMain'],CORE=['Core','CoreGlow'],RING_A=['RingA','RingANotch'],RING_B=['RingB','RingBNotch'],SHARD=['Shard','ShardCore'],SIGIL=['Sigil','SigilN'])
res={};tiles=[];scale={}
for nm,q in zip(names,C):
    if nm[:4]=='RING': continue # the assembled sheet wins on ring proportions, checked below
    if nm=='SIGIL|side': continue # drawn 0.44 thick, built 0.12: it lies flat on the floor (v2 spec: 0.08)
    x,y,w,h,_,i=q;k,_,v=nm.partition('|');m=lab[y:y+h,x:x+w]==i
    f=(~m).astype(np.uint8);n,l2,st,_=cv2.connectedComponentsWithStats(f)
    for j in range(1,n):
        if st[j,4]<60: m[l2==j]=True
    T=[np.array(t) for g in G[k] for t in P['NSC_'+g+('|'+v if v else '')]]
    if k=='CORE': # the bezel and claws live in the star's pieces: take the triangles in the bezel's radius and depth
        for g in ('StarLight','StarMain'):
            F=P['NSC_'+g];S=P['NSC_'+g+'|side']
            for a,b in zip(F,S):
                if max(np.hypot(*p) for p in a)<.53 and all(-.47<p[0]<-.235 for p in b): T.append(np.array(b if v else a))
    if k=='STAR': # and the bare star is judged without them
        keep=[]
        for g in ('StarLight','StarMain'):
            for a,b in zip(P['NSC_'+g],P['NSC_'+g+'|side']):
                if not all(p[0]<-.245 for p in b): keep.append(np.array(b if v else a))
        T=keep
    A=np.concatenate(T);lo,hi=A.min(0),A.max(0);mid=(lo+hi)/2
    if not v: scale[k]=h/(hi[1]-lo[1])
    s=scale[k];S=6;pw,ph=int(max(w,s*(hi[0]-lo[0])))+12,int(max(h,s*(hi[1]-lo[1])))+12
    im=np.zeros((ph*S,pw*S),np.uint8)
    for t in T:cv2.fillPoly(im,[np.round(np.stack([(t[:,0]-mid[0])*s+pw/2,ph/2-(t[:,1]-mid[1])*s],1)*S).astype(np.int32)],255)
    a=cv2.resize(im,(pw,ph),interpolation=cv2.INTER_AREA)>127;b=np.zeros((ph,pw),bool);oy,ox=(ph-h)//2,(pw-w)//2;b[oy:oy+h,ox:ox+w]=m
    r=(a&b).sum()/(a|b).sum();res[nm]=round(float(r),3)
    c=np.zeros((ph,pw,3),np.uint8)+50;c[b]=(255,0,255);c[a]=(255,255,255);c[a&b]=(90,190,90);c=cv2.copyMakeBorder(c,0,220-ph,0,max(0,130-pw),0,value=(50,50,50));cv2.putText(c,f'{nm} {r:.2f}',(3,212),0,.4,(255,255,255),1);tiles.append(c)
ex=lambda n:max(np.hypot(*p) for t in P[n] for p in t);inn=lambda n:min(np.hypot(*p) for t in P[n] for p in t)
star=ex('NSC_StarMain');res['ring_A_outer_over_star (assembled sheet 0.87)']=round(ex('NSC_RingA')/star,3);res['ring_A_inner_over_outer (assembled sheet 0.783)']=round(inn('NSC_RingA')/ex('NSC_RingA'),3);res['ring_B_inner_minus_star_tip_studs (must be > 0)']=round(inn('NSC_RingB')-star,3)
json.dump(res,open(H+'/gate/iou.json','w'),indent=1);print(res);cv2.imwrite(H+'/gate/iou_compare.png',np.vstack([np.hstack([cv2.copyMakeBorder(q,0,0,0,0,0) for q in tiles[r:r+4]])[:, :600] if 0 else np.pad(np.hstack(tiles[r:r+4]),((0,0),(0,900-min(900,np.hstack(tiles[r:r+4]).shape[1])),(0,0))) for r in (0,4)]))
