"""Finish of the bright icon: paints the loose white bolt out of the red corner and makes the cyan behind the ball deeper (the ball itself stays bright).
python -X utf8 -I gpt/icon_clean.py in.png out.png"""
import sys; from PIL import Image,ImageFilter; import numpy as np; from scipy import ndimage as nd
A=np.asarray(Image.open(sys.argv[1]).convert("RGB")).astype(float); H,W,_=A.shape; o=A.copy()
soft=lambda m,s:np.asarray(Image.fromarray((m*255).astype("uint8")).filter(ImageFilter.GaussianBlur(s))).astype(float)[...,None]/255
box=np.zeros((H,W),bool); box[:300,40:205]=True; B=A[...,2]; m=box&(B>45)&(A[...,0]>150); lab,n=nd.label(m); s=nd.sum(m,lab,range(1,n+1)); m=lab==1+int(np.argmax(s)); print("bolt",int(m.sum()))
d=nd.binary_dilation(m,iterations=9)&(A[...,0]>150)
col=np.array([np.median(A[:300,x][~nd.binary_dilation(m,iterations=14)[:300,x]&(A[:300,x,0]>200)&(A[:300,x,2]<60)],axis=0) for x in range(30,215)]); col=nd.gaussian_filter1d(col,6,axis=0)
F=o.copy(); F[:300,30:215]=col[None]; big=nd.binary_dilation(m,iterations=30)&box&(A[...,0]>225)&(B<140); big=nd.binary_dilation(d|big,iterations=2); w=soft(big,3)*(A[...,:1]>225); o=o*(1-w)+F*w
c=(A[...,1]>150)&(A[...,2]>170)&(A[...,0]<120); lab,n=nd.label(c); e=set(lab[:,-3:].ravel())|set(lab[255:345,1085:1125].ravel()); e-={0}; r=np.isin(lab,list(e)); print("cyan field",int(r.sum())); r=nd.binary_dilation(r,iterations=1)
k=np.clip((A[...,2:]-A[...,:1])/200,0,1)*soft(r,1.0); y=(np.arange(H)/H)[:,None,None]; mul=np.array([1,.80,.96])*(1-y)+np.array([1,.66,.92])*y; o=o*(1-k)+o*mul*k
# 26 free rows under the letters: the sky colour of every column, then the picture goes back to a square (2 % flatter)
b=o[-1]; sky=~((b.max(1)<110)); xs=np.where(nd.binary_erosion(sky,iterations=8))[0]; row=np.stack([np.interp(np.arange(W),xs,b[xs,i]) for i in range(3)],1); row=nd.gaussian_filter1d(row,8,axis=0); o=np.concatenate([o,np.repeat(row[None],26,0)])
Image.fromarray(np.clip(o,0,255).astype("uint8")).resize((W,H),Image.LANCZOS).save(sys.argv[2])
