# silhouette IoU: sheet panel vs render, both keyed on magenta, scaled by a shared unit (px per unit), aligned on bbox centre
import sys, numpy as np
from PIL import Image
def mask(im):
    a=np.asarray(im.convert('RGB')).astype(int); return ~((a[:,:,0]>180)&(a[:,:,1]<90)&(a[:,:,2]>180))
def crop(m):
    ys,xs=np.nonzero(m); return m[ys.min():ys.max()+1, xs.min():xs.max()+1]
def iou(sheet, box, sheet_ppu, render, render_ppu, save=None):
    s=crop(mask(Image.open(sheet).crop(box)))
    r=crop(mask(Image.open(render)))
    k=sheet_ppu/render_ppu
    r=np.asarray(Image.fromarray(r.astype(np.uint8)*255).resize((max(1,round(r.shape[1]*k)),max(1,round(r.shape[0]*k))),Image.NEAREST))>127
    H=max(s.shape[0],r.shape[0])+4; W=max(s.shape[1],r.shape[1])+4
    A=np.zeros((H,W),bool); B=np.zeros((H,W),bool)
    A[(H-s.shape[0])//2:(H-s.shape[0])//2+s.shape[0],(W-s.shape[1])//2:(W-s.shape[1])//2+s.shape[1]]=s
    B[(H-r.shape[0])//2:(H-r.shape[0])//2+r.shape[0],(W-r.shape[1])//2:(W-r.shape[1])//2+r.shape[1]]=r
    if save:
        v=np.zeros((H,W,3),np.uint8); v[A&B]=(200,200,200); v[A&~B]=(255,60,60); v[B&~A]=(60,120,255); Image.fromarray(v).save(save)
    return (A&B).sum()/(A|B).sum(), s.shape, r.shape
if __name__=='__main__':
    sheet,render_dir,ppu_sheet,ppu_render=sys.argv[1],sys.argv[2],float(sys.argv[3]),float(sys.argv[4])
    for view,box in zip(sys.argv[5::2], sys.argv[6::2]):
        b=tuple(int(x) for x in box.split(','))
        print(view, iou(sheet,b,ppu_sheet,f'{render_dir}/{view}.png',ppu_render,f'{render_dir}/iou_{view}.png'))
