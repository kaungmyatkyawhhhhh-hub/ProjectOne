"""SHEET | RENDER pictures + overlap of the finished piece's outline. python side_by_side.py"""
import numpy as np,os,json
from PIL import Image
from trace import mask,comps
def crop(im,m,h=620):
    y,x=np.nonzero(m); c=im.convert('RGB').crop((x.min(),y.min(),x.max()+1,y.max()+1)); return c.resize((round(c.width*h/c.height),h),Image.LANCZOS)
for w in('forged','gemstone'):
    os.makedirs(f'{w}/gate',exist_ok=True); A=Image.open(f'{w}/trace_whole.png'); a,m=mask(A); m=max(comps(m),key=lambda c:c.sum()); a[~m]=(150,150,150); A=Image.fromarray(a.astype('uint8'))
    P=Image.open(f'{w}/prev_plate.png'); print(w,P.size,P.mode)
    o=[crop(A,m)]
    for n in('plate','plateback'):
        p=Image.open(f'{w}/prev_{n}.png').convert('RGB'); q=np.asarray(p).astype(int); bg=q[3,3]; k=np.abs(q-bg).sum(2)>14; o.append(crop(p,k) if k.any() else p)
    W=sum(i.width for i in o)+20; s=Image.new('RGB',(W,620),(150,150,150)); x=0
    for i in o: s.paste(i,(x,0)); x+=i.width+10
    s.save(f'{w}/gate/sheet_vs_render.jpg',quality=90)
    t=[Image.open(f'{w}/prev_{n}.png').convert('RGB') for n in('front','three','side','back')]; h=520; t=[i.resize((round(i.width*h/i.height),h)) for i in t]; s=Image.new('RGB',(sum(i.width for i in t),h)); x=0
    for i in t: s.paste(i,(x,0)); x+=i.width
    s.save(f'{w}/gate/worn.jpg',quality=88)
