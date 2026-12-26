# python cut.py <out folder> <sheet A> <sheet B>: cuts ChatGPT's sheets into the 12 pictures, same 256 px square, margins and soft shadow as ours (../ready.py); says how well each outline still matches ours
import sys,os,numpy as np
from scipy.ndimage import label,gaussian_filter,binary_dilation
from PIL import Image,ImageFilter
from sheets import SETS
S=256
def key(im):
    a=np.asarray(im.convert('RGB')).astype(float);e=np.concatenate([a[:6].reshape(-1,3),a[-6:].reshape(-1,3),a[:,:6].reshape(-1,3),a[:,-6:].reshape(-1,3)]);k=np.median(e,0)
    d=np.sqrt(((a-k)**2).sum(-1));bg=d<60;L,n=label(bg);size=np.bincount(L.ravel());big=size>=60;big[0]=False;bg=big[L] # (the holes in a handle or a plate count too)
    near=binary_dilation(bg,iterations=3);al=np.where(near,np.clip((d-35)/150,0,1),1.0);al[bg]=0
    rgb=np.where(al[...,None]>.02,(a-(1-al[...,None])*k)/np.maximum(al[...,None],.02),0)
    # what is left of the key colour in the edge: pull it down to the other channels
    hi=k>128;o=rgb[...,~hi].max(-1);m=binary_dilation(bg,iterations=5)
    if hi.sum()==1:g=int(np.argmax(hi));rgb[...,g]=np.where(m,np.minimum(rgb[...,g],np.maximum(rgb[...,(g+1)%3],rgb[...,(g+2)%3])),rgb[...,g])
    else:g=int(np.argmin(hi));x=np.clip(np.minimum(rgb[...,(g+1)%3],rgb[...,(g+2)%3])-rgb[...,g],0,None)*m;rgb[...,(g+1)%3]-=x;rgb[...,(g+2)%3]-=x
    return np.dstack([np.clip(rgb,0,255),al*255]).astype(np.uint8)
def pieces(p):
    im=Image.open(p);W,H=im.size;q=key(im);L,n=label(q[...,3]>40);out=[]
    for i in range(6):
        m=np.zeros((H,W),bool)
        for c in range(1,n+1):
            ys,xs=np.nonzero(L==c)
            if len(ys)>150 and int(xs.mean()/W*3)+3*int(ys.mean()/H*2)==i:m|=L==c
        o=q.copy();o[...,3]=np.where(binary_dilation(m,iterations=2),o[...,3],0);out.append(Image.fromarray(o))
    return out
def box(a):return a.crop(a.getchannel('A').point(lambda v:255*(v>8)).getbbox())
def fit(a):
    a=box(a);k=(S-14)/max(a.size);a=a.resize((round(a.width*k),round(a.height*k)),Image.LANCZOS);x,y=(S-a.width)//2,(S-a.height)//2-2;o=Image.new('RGBA',(S,S));m=Image.new('L',(S,S));m.paste(a.getchannel('A'),(x,y+8))
    m=m.filter(ImageFilter.GaussianBlur(5)).point(lambda v:round(v*.42));s=Image.new('RGBA',(S,S),(8,10,14,255));s.putalpha(m);t=Image.new('RGBA',(S,S));t.paste(a,(x,y));return Image.alpha_composite(Image.alpha_composite(o,s),t)
if __name__=='__main__':
    os.makedirs(sys.argv[1],exist_ok=True)
    for (k,(_,names)),p in zip(SETS.items(),sys.argv[2:]):
        for n,new,old in zip(names,pieces(p),pieces(f'ours_{k}.png')):
            f=fit(new);f.save(f'{sys.argv[1]}/{n}.png');g=fit(old);A,B=[np.asarray(x)[...,3]>150 for x in(f,g)];iou=(A&B).sum()/(A|B).sum()
            print(f'{n:14}outline {iou:.3f}','ok' if iou>.93 else 'LOOK: shape or angle changed')
