"""Flat yellow letters of an ad picture get the owner's pack gradient: white straight down to #FFF947 (owner, 27 Dec). Finds the flat yellow fronts itself, inside the box.
python -X utf8 -I gpt/flat_letters.py in.png out.jpg x0,y0,x1,y1   (box in 1920x1080 pixels round the word)"""
import sys; from PIL import Image,ImageFilter; import numpy as np; from scipy import ndimage as nd
im=Image.open(sys.argv[1]).convert("RGB"); A=np.asarray(im).astype(float); H,W,_=A.shape; x0,y0,x1,y1=map(int,sys.argv[3].split(","))
hsv=np.asarray(im.convert("HSV")).astype(float); hue,sat,val=hsv[...,0]*360/255,hsv[...,1]/255,hsv[...,2]/255
box=np.zeros((H,W),bool); box[y0:y1,x0:x1]=True
c=box&(hue>43)&(hue<62)&(sat>.6)&(val>.86); c=nd.binary_opening(c,iterations=2); lab,n=nd.label(c); size=nd.sum(c,lab,range(1,n+1)); keep=np.isin(lab,[i+1 for i,s in enumerate(size) if s>4000]); keep=nd.binary_closing(keep,iterations=4)&box
ys,xs=np.where(keep); a,b=np.percentile(ys,.5),np.percentile(ys,99.5); print("letters found",int((size>4000).sum()),"x",xs.min(),xs.max(),"y",int(a),int(b))
f=np.asarray(Image.fromarray((nd.binary_dilation(keep,iterations=1)*255).astype("uint8")).filter(ImageFilter.GaussianBlur(1))).astype(float)[...,None]/255
t=np.clip((np.arange(H)-a)/(b-a),0,1)[:,None,None]; G=np.array([255,255,255.])*(1-t)+np.array([255,249,71.])*t
o=np.clip(A*(1-f)+G*f,0,255); Image.fromarray(o.astype("uint8")).save(sys.argv[2],quality=95)
for y in (int(a+(b-a)*k) for k in (.1,.5,.9)): q=f[y,:,0]>.99; print(y,"face",o[y][q].mean(0).round().astype(int),"pack",G[y,0].round().astype(int))
