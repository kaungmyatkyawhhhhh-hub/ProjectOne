# Blade-Ball-style slanted slab pieces (7 Dec, store-design). White art, tinted in Roblox.
# slab_mask.png: a 15-degree parallelogram (left and right edges lean right), soft 1.5 px AA edge.
# slab_stripes.png: same shape, 3 white diagonal stripes at 35 deg, alpha 0.10 (stripes only).
# tag_mask.png: a squat parallelogram for TRY / LIMITED tags (aspect 3:1).
import numpy as np, math
from PIL import Image
SS=4
def para(w,h,slant_deg,stripes=0,alpha=1.0,stripe_w=0.12,stripe_a=0.10):
    W,H=w*SS,h*SS
    y,x=np.mgrid[0:H,0:W].astype(np.float32)
    off=H*math.tan(math.radians(slant_deg))
    # x offset grows toward the top: left edge at x = off*(1 - y/H)
    left=off*(1-y/H); right=W-off*(y/H)
    inside=(x>=left)&(x<=right)
    a=inside.astype(np.float32)*alpha
    if stripes:
        a2=np.zeros_like(a)
        ang=math.radians(35)
        u=x*math.cos(ang)+y*math.sin(ang)   # distance along the stripe normal
        period=(W*math.cos(ang)+H*math.sin(ang))/(stripes+1)
        sw=stripe_w*W*math.cos(ang)
        for k in range(1,stripes+1):
            c=k*period
            a2=np.maximum(a2,(np.abs(u-c)<sw/2).astype(np.float32))
        a=a2*inside*stripe_a
    img=np.zeros((H,W,4),np.uint8); img[...,:3]=255; img[...,3]=(a*255).astype(np.uint8)
    return Image.fromarray(img).resize((w,h),Image.LANCZOS)
para(1024,256,15).save("slab_mask.png")
para(1024,256,15,stripes=3).save("slab_stripes.png")
para(1024,256,0,stripes=2,stripe_a=0.08,stripe_w=0.15).save("bar_stripes.png")
para(384,128,15).save("tag_mask.png")
print("ok")
