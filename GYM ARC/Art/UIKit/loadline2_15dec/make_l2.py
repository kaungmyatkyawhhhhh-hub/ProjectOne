# LOADLINE 2.0 pieces (15 Dec 2026): radial rarity glow (tint with ImageColor3) and a soft 9-slice drop shadow.
import numpy as np
from PIL import Image
# 1. radial glow 256: white, alpha = smooth falloff, peak 1 at centre, 0 at the edge
n=256; y,x=np.mgrid[0:n,0:n]; r=np.hypot(x-(n-1)/2,y-(n-1)/2)/(n/2)
a=np.clip(1-r,0,1)**2.2
img=np.zeros((n,n,4),np.uint8); img[...,:3]=255; img[...,3]=(a*255).astype(np.uint8)
Image.fromarray(img).save("radial_glow.png")
# 2. soft shadow 128, 9-slice centre Rect(48,48,80,80): a rounded rect 32..96 blurred by ~16 px
from PIL import ImageFilter, ImageDraw
s=Image.new("L",(128,128),0); d=ImageDraw.Draw(s); d.rounded_rectangle([32,32,95,95],radius=6,fill=255)
s=s.filter(ImageFilter.GaussianBlur(14))
sh=Image.new("RGBA",(128,128),(0,0,0,0)); sh.putalpha(s)
sh.save("soft_shadow.png")
# 3. inner shade for wells 128, 9-slice Rect(24,24,104,104): dark at the edges, clear inside (light from the top: top edge darker)
m=np.zeros((128,128),np.float32)
yy,xx=np.mgrid[0:128,0:128]
dist=np.minimum.reduce([xx,127-xx,yy*0.75,127-yy])  # top edge reaches further
m=np.clip(1-dist/18,0,1)**1.6
w=np.zeros((128,128,4),np.uint8); w[...,3]=(m*255).astype(np.uint8)
Image.fromarray(w).save("inner_shade.png")
print("ok")
