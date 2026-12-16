import numpy as np, sys
from PIL import Image
def crop(m):
    ys,xs=np.nonzero(m); return m[ys.min():ys.max()+1, xs.min():xs.max()+1]
def fit(m,H):
    return np.asarray(Image.fromarray(m.astype(np.uint8)*255).resize((int(m.shape[1]*H/m.shape[0]),H)))>127
def iou(sheet_box, render, H=400):
    im=np.asarray(Image.open("sheet_turnaround.png").convert("RGB")).astype(int)
    x0,y0,x1,y1=sheet_box; im=im[y0:y1,x0:x1]
    a=crop(~((im[:,:,0]>200)&(im[:,:,1]<90)&(im[:,:,2]>200)))
    b=crop(np.asarray(Image.open(render).convert("RGBA"))[:,:,3]>128)
    A=fit(a,H); B=fit(b,H); w=max(A.shape[1],B.shape[1])
    pa=np.zeros((H,w),bool); pb=np.zeros((H,w),bool)
    pa[:,(w-A.shape[1])//2:(w-A.shape[1])//2+A.shape[1]]=A; pb[:,(w-B.shape[1])//2:(w-B.shape[1])//2+B.shape[1]]=B
    return round((pa&pb).sum()/(pa|pb).sum(),3), round(a.shape[1]/a.shape[0],3), round(b.shape[1]/b.shape[0],3)
print("FRONT", iou((460,25,790,392),"gate/B90_front.png"))
print("SIDE ", iou((225,425,530,781),"gate/B90_side.png"))
