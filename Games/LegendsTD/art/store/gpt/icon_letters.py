"""Flat white fronts of CREATURE TD get the owner's pack gradient, white straight down to #B0B0B0 (owner, 27 Dec: "Yes, the icon too"). Finds the fronts itself: big flat white pieces below y0; the upper line and the TD line each get their own run.
python -X utf8 -I gpt/icon_letters.py in.png out.png y0 ysplit [low grey, b0b0b0]   (y in 1254 px picture) -> 1024x1024"""
import sys; from PIL import Image,ImageFilter; import numpy as np; from scipy import ndimage as nd
im=Image.open(sys.argv[1]).convert("RGB"); A=np.asarray(im).astype(float); H,W,_=A.shape; y0,ys=int(sys.argv[3]),int(sys.argv[4]); g=(sys.argv+["b0b0b0"])[5]; low=np.array([int(g[i:i+2],16) for i in (0,2,4)],float)
c=(A.min(2)>236)&(A.max(2)-A.min(2)<12); c[:y0]=False; lab,n=nd.label(c); o=A.copy(); k=0
sl=nd.find_objects(lab); big=[i+1 for i,s in enumerate(sl) if (lab[s]==i+1).sum()>3500]
lines=[[i for i in big if nd.center_of_mass(lab==i)[0]<ys],[i for i in big if nd.center_of_mass(lab==i)[0]>=ys]]; print("letters",[len(l) for l in lines])
for l in lines:
    m=nd.binary_closing(np.isin(lab,l),iterations=2); yy=np.where(m)[0]; a,b=yy.min(),yy.max()
    f=np.asarray(Image.fromarray((nd.binary_dilation(m,iterations=2)*255).astype("uint8")).filter(ImageFilter.GaussianBlur(.8))).astype(float)[...,None]/255
    t=np.clip((np.arange(H)-a)/(b-a),0,1)[:,None,None]; G=(255*(1-t)+low*t)/255; o=o*(1-f)+o*G*f      # multiply keeps the soft edge to the navy
Image.fromarray(np.clip(o,0,255).astype("uint8")).resize((1024,1024),Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.2,40,2)).save(sys.argv[2])
