import numpy as np
from PIL import Image,ImageFilter
from scipy.signal import fftconvolve
exec(open('four.py').read().split("S=Image")[0])
R="C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/UIKit/look_a_26dec/ready/"
def pic(p,s,rot):
    a=Image.open(p).convert('RGBA').resize((s,s),Image.LANCZOS);return a.rotate(rot,Image.BICUBIC,expand=False) if rot else a
def match(cap,a,box):
    x0,y0,x1,y1=box;c=cap[y0:y1,x0:x1];A=np.asarray(a).astype(float);w=(A[...,3]>250).astype(float)
    if w.sum()<30:return 1e9,0,0
    e=0
    for ch in range(3):
        t=A[...,ch];C=c[...,ch];e=e+fftconvolve(C*C,w[::-1,::-1],'valid')-2*fftconvolve(C,(w*t)[::-1,::-1],'valid')+(w*t*t).sum()
    i=np.unravel_index(np.argmin(e),e.shape);return (max(e[i],0)/w.sum()/3)**.5,x0+i[1],y0+i[0]
def go(cap_id,items,out):
    im=Image.open(T+cap_id+'.jpg').convert('RGB');cap=np.asarray(im).astype(float);res=im.copy()
    for n,rng,rot,box in items:
        best=min((match(cap,pic(R+n+'.png',s,rot),box)+(s,) for s in rng if s<min(box[2]-box[0],box[3]-box[1])),key=lambda v:v[0]);err,x,y,s=best;print(n,'err %.1f'%err,x,y,s)
        o=pic(R+n+'.png',s,rot);q=pic('ready2/'+n+'.png',s,rot);reg=im.crop((x,y,x+s,y+s))
        A=np.asarray(o).astype(float);C=np.asarray(reg).astype(float);al=A[...,3:]/255
        d=np.abs(C-A[...,:3]).max(-1);covered=(A[...,3]>230)&(d>75) # word or badge on top of the picture
        k=Image.fromarray((covered*255).astype(np.uint8)).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(.7));keep=np.asarray(k)[...,None]/255.
        # behind the edge: undo ours, then put the new one on it
        bg=np.where(al<.9,(C-al*A[...,:3])/np.maximum(1-al,.1),C);Q=np.asarray(q).astype(float);qa=Q[...,3:]/255
        N=np.clip(bg,0,255)*(1-qa)+Q[...,:3]*qa;N=np.where(np.maximum(al,qa)>.02,N,C);N=N*(1-keep)+C*keep
        res.paste(Image.fromarray(np.clip(N,0,255).astype(np.uint8)),(x,y))
    res.save(out)
go('1798330758943-5t07e7',[('shop',range(108,124),0,(10,30,170,210)),('dumbred',range(134,152),20,(0,190,190,380)),('bag',range(108,124),0,(10,355,170,530)),('more',range(108,124),0,(10,515,175,690)),('coins',range(30,46),0,(280,18,335,68)),('xmas',range(48,64),0,(1482,0,1553,66))],'real2_phone.png')
go('1798330754374-homuqi',[('shop',range(76,92),0,(5,110,120,250)),('dumbred',range(94,110),20,(0,225,130,370)),('bag',range(76,92),0,(5,345,120,480)),('more',range(76,92),0,(5,460,125,595)),('coins',range(30,46),0,(280,18,335,68)),('xmas',range(48,64),0,(1482,0,1553,66))],'real2_pc.png')
a=Image.open(T+'1798330758943-5t07e7.jpg');b=Image.open('real2_phone.png');S=Image.new('RGB',(1500,1000));
for k,i in enumerate((a,b)):S.paste(i.crop((0,40,190,700)).resize((288,1000)),(k*300,0))
a=Image.open(T+'1798330754374-homuqi.jpg');b=Image.open('real2_pc.png')
for k,i in enumerate((a,b)):S.paste(i.crop((0,110,130,600)).resize((265,1000)),(610+k*275,0)); S.paste(i.crop((270,0,740,80)).resize((330,56)),(1165,k*70)); S.paste(i.crop((1400,0,1559,90)).resize((320,181)),(1165,200+k*200))
S.save('ov.png')
