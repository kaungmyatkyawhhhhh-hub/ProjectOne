# chalk puff sprite for the inventory equip moment (white, soft, lumpy cloud; tinted in Roblox)
import numpy as np
from PIL import Image, ImageFilter
rng=np.random.default_rng(7); N=256
y,x=np.mgrid[0:N,0:N]/N
a=np.zeros((N,N))
for _ in range(14):
    cx,cy=rng.normal(0.5,0.12,2); r=rng.uniform(0.09,0.2)
    a+=np.exp(-((x-cx)**2+(y-cy)**2)/(2*r*r))*rng.uniform(0.5,1)
a=a/a.max()
noise=np.array(Image.fromarray((rng.random((64,64))*255).astype('uint8')).resize((N,N),Image.BICUBIC))/255
a=np.clip(a*(0.75+0.5*noise)-0.12,0,1)
edge=np.clip(1-((x-0.5)**2+(y-0.5)**2)/0.2,0,1)
a=(a*edge)**1.3
img=np.zeros((N,N,4),'uint8'); img[...,:3]=255; img[...,3]=(a/a.max()*255).astype('uint8')
Image.fromarray(img).filter(ImageFilter.GaussianBlur(2)).save("chalk_puff.png")
print("ok")
