# width profile (in head widths) per height (in head heights from the head top) for the sheet's front/side view vs a render
import numpy as np, sys
from PIL import Image
from scipy import ndimage
def mask_sheet(path, x0, x1):
    a=np.asarray(Image.open(path).convert('RGB')).astype(int)[:, x0:x1]
    d=np.sqrt((a[...,0]-255)**2+a[...,1]**2+(a[...,2]-255)**2)
    m=d>110; lab,n=ndimage.label(m); sz=ndimage.sum(m,lab,range(1,n+1)); return lab==(1+np.argmax(sz))
def mask_render(path):
    a=np.asarray(Image.open(path).convert('RGB')).astype(int)
    bg=a[5,5]; d=np.abs(a-bg).sum(-1); m=d>25; lab,n=ndimage.label(m); sz=ndimage.sum(m,lab,range(1,n+1)); return lab==(1+np.argmax(sz))
def head_box(m, frac=0.16):
    ys=np.where(m.any(1))[0]; top,bot=ys[0],ys[-1]; H=bot-top
    return top, bot, H
def profile(m, head_w, top, samples):
    out=[]
    for t in samples:
        y=int(top+t*head_w)
        if y>=m.shape[0]: out.append(0); continue
        xs=np.where(m[y])[0]; out.append(round((xs[-1]-xs[0])/head_w,2) if len(xs) else 0)
    return out
