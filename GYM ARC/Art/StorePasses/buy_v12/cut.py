import numpy as np
from PIL import Image
from scipy import ndimage as nd
im=np.asarray(Image.open('sheet.png').convert('RGB')).astype(float)
M=np.array([255,0,255.]); d=np.sqrt(((im-M)**2).sum(-1))
bgc=d<90
lab,n=nd.label(bgc); border=set(np.unique(np.r_[lab[0],lab[-1],lab[:,0],lab[:,-1]]))-{0}
bg=np.isin(lab,list(border))
a=np.where(bg,np.clip((d-45)/110,0,1),1.0)
# soft global pass for enclosed pockets (gift bow holes)
a=np.where(d<150,np.minimum(a,np.clip((d-40)/110,0,1)),a)
aa=a[...,None]; rgb=np.where(aa>0.01,(im-(1-aa)*M)/np.maximum(aa,0.01),0); rgb=np.clip(rgb,0,255)
rgba=np.dstack([rgb,a*255]).astype(np.uint8)
lab2,n2=nd.label(a>0.5); objs=nd.find_objects(lab2)
names={}
out=[]
for i,s in enumerate(objs):
    h=s[0].stop-s[0].start; w=s[1].stop-s[1].start
    if h*w<4000: continue
    out.append((s[0].start,s[1].start,s))
out.sort(key=lambda t:(t[0]>500,t[1]))
nm=['buy','gifttile','limited','timer','gifticon']
for k,(y,x,s) in enumerate(out):
    y0=max(0,s[0].start-4);y1=s[0].stop+4;x0=max(0,s[1].start-4);x1=s[1].stop+4
    Image.fromarray(rgba[y0:y1,x0:x1]).save(nm[k]+'.png'); print(nm[k],x1-x0,y1-y0)
