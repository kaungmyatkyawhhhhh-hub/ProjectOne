# One painted finish for every button and panel (white and black see-through), 9-sliced: slice 30 of 96, drawn at half size
import numpy as np; from PIL import Image
S=4; n=96*S; y,x=np.mgrid[0:n,0:n]+.5
def rr(x0,y0,x1,y1,r):
    cx,cy=(x0+x1)/2,(y0+y1)/2; qx,qy=np.abs(x-cx)-((x1-x0)/2-r),np.abs(y-cy)-((y1-y0)/2-r)
    return np.hypot(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-r
u=S; full=rr(0,0,n,n,16*u); face=rr(0,0,n,n-9*u,16*u); inn=rr(2.4*u,2.4*u,n-2.4*u,n-11.4*u,13.6*u)
w=np.zeros((n,n)); b=np.zeros((n,n)); ins=full<0
lip=ins&(face>=0); b[lip]=.42
rim=(face<0)&(inn>=0); w[rim]=np.interp(y[rim]/n,[0,.1,.31,.69,1],[.75,.6,.22,.22,.1])
g=(inn<0)&(y<30*u); w[g]=np.interp(y[g]/u,[2,30],[.17,.10]); mid=(inn<0)&(y>=30*u)&(y<48*u); w[mid]=.10; low=(inn<0)&(y>=66*u); b[low]=np.interp(y[low]/u,[66,86],[0,.12])
im=np.zeros((n,n,4)); im[...,:3]=np.where((w>b)[...,None],255,0); im[...,3]=np.maximum(w,b)*255
Image.fromarray(im.astype("uint8")).resize((96,96),Image.LANCZOS).save("icons/plate.png")
