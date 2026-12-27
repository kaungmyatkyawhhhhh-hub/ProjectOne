# python cut2.py <out folder> <sheet letter> <ChatGPT's picture> : cuts one of the 12 sheets of sheets2.py, same finish as cut.py, compares each outline with ours
import sys,os,numpy as np
from scipy.ndimage import label,binary_dilation
from PIL import Image
from sheets2 import SETS2
from cut import key,fit
def pieces(p,c,r,n):
    q=key(Image.open(p));H,W=q.shape[:2];L,k=label(q[...,3]>40);own=np.zeros(k+1,int)-1
    for i in range(1,k+1):
        ys,xs=np.nonzero(L==i)
        if len(ys)>60:own[i]=int(xs.mean()/W*c)+c*int(ys.mean()/H*r)
    out=[]
    for i in range(n):
        o=q.copy();o[...,3]=np.where(binary_dilation(own[L]==i,iterations=2),o[...,3],0);out.append(Image.fromarray(o))
    return out
if __name__=='__main__':
    os.makedirs(sys.argv[1],exist_ok=True);k=sys.argv[2];_,c,r,names=SETS2[k]
    for n,a,b in zip(names,pieces(sys.argv[3],c,r,len(names)),pieces(f'ours_{k}.png',c,r,len(names))):
        f,g=fit(a,name=n),fit(b);f.save(f'{sys.argv[1]}/{n}.png');A,B=[np.asarray(x)[...,3]>150 for x in(f,g)];iou=(A&B).sum()/(A|B).sum();print(f'{n:18}outline {iou:.3f}','ok' if iou>.93 else 'LOOK: shape or angle changed')
