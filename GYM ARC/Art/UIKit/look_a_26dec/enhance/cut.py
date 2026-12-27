# python cut.py <out folder> <sheet A> <sheet B>: cuts ChatGPT's sheets into the 12 pictures, same 256 px square, margins and soft shadow as ours (../ready.py); says how well each outline still matches ours
import sys,os,numpy as np
from scipy.ndimage import label,gaussian_filter,binary_dilation,distance_transform_edt
from PIL import Image,ImageFilter
from sheets import SETS
S=256
def key(im):
    a=np.asarray(im.convert('RGB')).astype(float);e=np.concatenate([a[:6].reshape(-1,3),a[-6:].reshape(-1,3),a[:,:6].reshape(-1,3),a[:,-6:].reshape(-1,3)]);k=np.median(e,0)
    d=np.sqrt(((a-k)**2).sum(-1));bg=d<60;L,n=label(bg);size=np.bincount(L.ravel());big=size>=6;big[0]=False;bg=big[L] # (the holes in a handle or a plate count too)
    hk=k>128;x=a[...,hk].min(-1)-a[...,~hk].max(-1);x0=k[hk].min()-k[~hk].max() # (how much of the key colour is in a pixel = how see-through it is; no object on a sheet has that colour)
    near=binary_dilation(bg|(x>70),iterations=3);al=np.where(near,1-np.clip((x-14)/(x0-34),0,1),1.0);al[bg&(x>x0*.8)]=0
    rgb=np.where(al[...,None]>.02,(a-(1-al[...,None])*k)/np.maximum(al[...,None],.02),0)
    # what is left of the key colour in the edge: pull it down to the other channels
    hi=k>128;o=rgb[...,~hi].max(-1);m=binary_dilation(bg,iterations=5)
    if hi.sum()==1:g=int(np.argmax(hi));rgb[...,g]=np.where(m,np.minimum(rgb[...,g],np.maximum(rgb[...,(g+1)%3],rgb[...,(g+2)%3])),rgb[...,g])
    else:g=int(np.argmin(hi));x=np.clip(np.minimum(rgb[...,(g+1)%3],rgb[...,(g+2)%3])-rgb[...,g],0,None)*m;rgb[...,(g+1)%3]-=x;rgb[...,(g+2)%3]-=x
    # greys and blacks caught a little of the sheet's colour as a mirror would: a small tint goes everywhere, a real colour stays
    if hi.sum()==1:x=rgb[...,g]-np.maximum(rgb[...,(g+1)%3],rgb[...,(g+2)%3]);x=np.where(x>0,x*np.clip((34-x)/14,0,1),0);rgb[...,g]-=x
    else:x=np.minimum(rgb[...,(g+1)%3],rgb[...,(g+2)%3])-rgb[...,g];x=np.clip(x,0,None);rgb[...,(g+1)%3]-=x;rgb[...,(g+2)%3]-=x # (nothing on a pink sheet is pink)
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
LIFT={'bag':.5,'shop':.5,'rank_HollowKing':.95,'rank_Bloodiron':.95}
# colours ChatGPT drifted away from (a fresh checker's list, 27 Dec): name -> (hue from, to, new hue, saturation x, brightness x)
TONE={'rank_Regular':[(.04,.089,.096,.98,.9)],'f_MassGainer':[(.09,.16,.104,.84,.95)],'f_Shake':[(.7,.84,.727,.95,1.03)],'belt':[(.03,.12,.055,1,.95)]}
YELLOW=('f_','fire','supps','stamina','belt','exp2','expclock','crewstar','bar','dna','rank_Powerhouse','sleigh') # (their yellow is a paint or a light, not gold)
def tone(a,name):
    from matplotlib.colors import rgb_to_hsv,hsv_to_rgb
    A=np.asarray(a).astype(float)/255;h=rgb_to_hsv(A[...,:3]);H,W=h.shape[:2];y,x=np.mgrid[:H,:W]
    for lo,hi,to,sx,vx in TONE.get(name,()):
        k=(h[...,0]>lo)&(h[...,0]<hi)&(h[...,1]>.25);h[...,0]=np.where(k,(h[...,0]+to-np.median(h[...,0][k]))%1,h[...,0]);h[...,1]=np.where(k,np.clip(h[...,1]*sx,0,1),h[...,1]);h[...,2]=np.where(k,np.clip(h[...,2]*vx,0,1),h[...,2])
    if not name.startswith(YELLOW): # one gold everywhere, like the coins
        k=(h[...,0]>.088 if name in('rank_Rookie','rank_Regular') else h[...,0]>.07)&(h[...,0]<.16)&(h[...,1]>.3);b=k&(h[...,2]>.3)&(A[...,3]>.9)
        if name=='rank_Regular':b&=y>H*.8;k&=y>H*.8
        if b.sum()>150:
            h[...,0]=np.where(k,np.clip(h[...,0]+.1165-np.median(h[...,0][b]),.06,.15),h[...,0]);v=np.median(h[...,2][b])
            if v<.78:h[...,2]=np.where(k,h[...,2]**(np.log(.8)/np.log(v)),h[...,2])
    A[...,:3]=hsv_to_rgb(h)
    if name=='rank_Graveborn':q=np.clip((.31-np.hypot(x-W/2,y-H*.56)/W)/.02,0,1)*np.clip((.22-h[...,1])/.06,0,1);A[...,:3]=np.clip(A[...,:3]*(1+q[...,None]*np.array([.07,.02,-.12])),0,1)
    return Image.fromarray((np.clip(A,0,1)*255).astype(np.uint8))
def edge(a,name=''): # dark objects on dark steel (27 Dec: the bags sank into the gym): the dark parts a little lighter, a thin cool light along the outline. Bright parts stay
    A=np.asarray(a).astype(float);al=A[...,3]/255;l=A[...,:3].mean(-1);dark=(A[...,:3].max(-1)[al>.5]<95).mean()>.28
    if dark:v=A[...,:3]/255;w=np.clip((150-l)/110,0,1)[...,None];A[...,:3]=255*(v*(1-w)+v**LIFT.get(name,.64)*w)
    sat=A[...,:3].max(-1)-A[...,:3].min(-1);l=A[...,:3].mean(-1);grey=(np.clip((30-sat)/12,0,1)*np.clip((175-l)/45,0,1))[...,None] # dark greys: the cool steel of the menus, not the sheet's green
    A[...,:3]=A[...,:3]*(1-grey*.85)+l[...,None]*np.array([.965,.995,1.075])*grey*.85
    if name in('rank_IronBeast','rank_Nameless'): # (their plate is the black one, inside a bright ring)
        H,W=al.shape;y,x=np.mgrid[:H,:W];cy,R=(.47,.335) if name=='rank_IronBeast' else (.56,.30);r=np.hypot(x-W/2,y-H*cy)/W;q=np.clip((R-r)/.02,0,1)[...,None]*np.clip((34-sat)/10,0,1)[...,None]*np.clip((120-l)/25,0,1)[...,None];A[...,:3]*=1-q*.55
    d=distance_transform_edt(np.pad(al>.5,1))[1:-1,1:-1];gy,gx=np.gradient(gaussian_filter(al,3));n=np.hypot(gx,gy)+1e-6;side=np.clip(.6+.4*(gx*.5+gy*.8)/n,0,1)
    rim=np.clip(1-d/5.5,0,1)**1.2*side*(d>0)*np.clip(1.15-A[...,:3].mean(-1)/255*1.2,0,1);A[...,:3]+=(np.array([214,226,246])-A[...,:3])*(rim*(.72 if dark else .5))[...,None]
    return Image.fromarray(np.clip(A,0,255).astype(np.uint8))
def fit(a,lit=True,name=''):
    a=box(a);k=(S-14)/max(a.size);a=a.resize((round(a.width*k),round(a.height*k)),Image.LANCZOS);a=edge(tone(a,name),name) if lit else a;x,y=(S-a.width)//2,(S-a.height)//2-2;o=Image.new('RGBA',(S,S));m=Image.new('L',(S,S));m.paste(a.getchannel('A'),(x,y+8))
    m=m.filter(ImageFilter.GaussianBlur(5)).point(lambda v:round(v*.42));s=Image.new('RGBA',(S,S),(8,10,14,255));s.putalpha(m);t=Image.new('RGBA',(S,S));t.paste(a,(x,y));return Image.alpha_composite(Image.alpha_composite(o,s),t)
if __name__=='__main__':
    os.makedirs(sys.argv[1],exist_ok=True)
    for (k,(_,names)),p in zip(SETS.items(),sys.argv[2:]):
        for n,new,old in zip(names,pieces(p),pieces(f'ours_{k}.png')):
            f=fit(new,name=n);f.save(f'{sys.argv[1]}/{n}.png');g=fit(old);A,B=[np.asarray(x)[...,3]>150 for x in(f,g)];iou=(A&B).sum()/(A|B).sum()
            print(f'{n:14}outline {iou:.3f}','ok' if iou>.93 else 'LOOK: shape or angle changed')
