# card pictures of the two Legendaries from their own models. python legendary_icon.py forged|gemstone
import sys,numpy as np
from PIL import Image,ImageFilter,ImageEnhance
import os; A=r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\AuraPortraits"; os.chdir(A); sys.path.insert(0,A)
import compose_v6 as v
T=r"C:\Users\kaung\AppData\Local\Temp\claude\s\366977622355\scratchpad\\"; W_=sys.argv[1]; ID=dict(forged="AlterMetal",gemstone="AlterGem")[W_]; L="../VFX/"+W_+"/"
S=1024
C=v.ld("raw6/body_b.jpg"); b=v.BODY; rgb=np.where((b[...,None]>.02),np.clip((C-(1-b)[...,None]*v.PB)/np.maximum(b,.02)[...,None],0,255),C)
lum=rgb.mean(axis=2,keepdims=True); rgb=np.clip((rgb*.82+lum*.18)*1.16+14,0,255)
fig=Image.fromarray(np.dstack([rgb,b*255]).astype(np.uint8),"RGBA")
cx,top,size=677,75,730
fig=fig.crop((cx-size//2,top,cx+size//2,top+size)).resize((S,S),Image.LANCZOS)
out=Image.new("RGBA",(S,S))
def put(im,w,h,x,y,g=1):
    global out
    im=im.convert("RGBA").resize((w,h),Image.LANCZOS)
    if g!=1: a=np.asarray(im).astype(np.float32); a[...,3]*=g; im=Image.fromarray(a.astype(np.uint8),"RGBA")
    lay=Image.new("RGBA",(S,S)); lay.paste(im,(x-w//2,y-h//2)); out=Image.alpha_composite(out,lay)
X,Y=512,455
a,c=Image.open(L+"corona_a.png"),Image.open(L+"corona_b.png")
put(a,1150,1150,X,Y); put(a,1150,1150,X,Y,.5)
p_=Image.open(L+"prev_plate.png").convert("RGBA"); al=p_.getchannel("A")
if W_=="forged":
    q=np.asarray(p_).astype(np.float32); m=q[...,:3].max(-1); n=q[...,:3].min(-1); hot=((m-n)/np.maximum(m,1)>.40)[...,None]
    q[...,:3]=np.where(hot,q[...,:3]*np.array([1,.72,.45]),np.clip(q[...,:3]*1.12,0,255)); p_=Image.fromarray(q.astype(np.uint8),"RGBA")   # dark iron must still read at 40 px
put(p_,1265,1265,X,Y+10)
sh=Image.fromarray((np.asarray(fig)[...,3]*.7).astype(np.uint8)).filter(ImageFilter.GaussianBlur(16)); k=Image.new("RGBA",(S,S),(20,10,0,255)); k.putalpha(sh)
out=Image.alpha_composite(out,k); out=Image.alpha_composite(out,fig)
z=np.asarray(out).astype(np.float32); yy=np.arange(S)[:,None]; xx=np.arange(S)[None]
z[...,3]*=np.clip((960-yy)/190,0,1); z[...,3]*=np.clip((520-np.hypot(xx-512,yy-500))/70,0,1)
out=Image.fromarray(z.astype(np.uint8),"RGBA").resize((512,512),Image.LANCZOS); out.save("out6/"+ID+"_back.png")
old=Image.open("out6/"+ID+".png").convert("RGBA").resize((512,512)); W=Image.new("RGB",(1300,512),(38,44,50))
W.paste(old,(0,0),old); W.paste(out,(520,0),out)
for i,(s) in enumerate((86,40)):
    for j,im in enumerate((old,out)): t=im.resize((s,s),Image.LANCZOS); W.paste(t,(1060+j*110,60+i*150),t)
W.save(T+"icon_"+W_+".png")
