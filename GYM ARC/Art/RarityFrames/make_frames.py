# GYM ARC rarity card frames + LIMITED / rarity badges (7 Dec 2026, owner: "LIMITED, rarity frames, fonts look so basic").
# Painted 9-slice overlays drawn ON TOP of a card (the centre is see-through so the card art shows).
# 9-slice rule: highlights only in corners / edge slices; nothing changes along the stretched direction except smooth gradients.
import numpy as np
from PIL import Image, ImageFilter, ImageDraw
S = 2  # art px per point

def hexc(h): h=h.lstrip('#'); return np.array([int(h[i:i+2],16) for i in (0,2,4)],float)

def rr_mask(w,h,r,inset=0):
    m=Image.new('L',(w,h),0); ImageDraw.Draw(m).rounded_rectangle([inset,inset,w-1-inset,h-1-inset],r-inset if r>inset else 1,fill=255)
    return np.asarray(m,float)/255

def frame(name, top, mid, bot, neon, holo=False, W=200, H=260, R=26):
    W*=S; H*=S; R*=S
    out=np.zeros((H,W,4))
    yy=np.linspace(0,1,H)[:,None]*np.ones((1,W))
    xx=np.ones((H,1))*np.linspace(0,1,W)[None,:]
    o_out=rr_mask(W,H,R,0); o_rim=rr_mask(W,H,R,int(3*S)); o_in=rr_mask(W,H,R,int(9*S)); o_neon_in=rr_mask(W,H,R,int(10.5*S))
    # metal rim colour: vertical gradient, holo = diagonal ice->gold
    t=yy
    if holo:
        d=np.clip((xx*0.45+yy*0.55),0,1)
        c=np.where(d[...,None]<0.5, hexc(top)*(1-d[...,None]*2)+hexc(mid)*(d[...,None]*2), hexc(mid)*(1-(d[...,None]-0.5)*2)+hexc(bot)*((d[...,None]-0.5)*2))
    else:
        c=np.where(t[...,None]<0.45, hexc(top)*(1-t[...,None]/0.45)+hexc(mid)*(t[...,None]/0.45), hexc(mid)*(1-(t[...,None]-0.45)/0.55)+hexc(bot)*((t[...,None]-0.45)/0.55))
    ink=hexc('#0A0C16')
    # layers: ink outline ring (o_out - o_rim), metal (o_rim - o_in), dark inner lip (o_in - o_neon_in), neon line, inner glow
    ring_ink=o_out-o_rim; ring_metal=o_rim-o_in; ring_lip=o_in-o_neon_in
    rgb=ink[None,None,:]*ring_ink[...,None]+c*ring_metal[...,None]+ (ink*0.6+hexc(bot)*0.4)[None,None,:]*ring_lip[...,None]
    a=ring_ink+ring_metal+ring_lip
    # bevel: top highlight band on the metal (bright inner top edge), bottom shade
    hl=rr_mask(W,H,R,int(3*S))-rr_mask(W,H,R,int(4.5*S))
    shade=np.clip((yy-0.6)/0.4,0,1)
    rgb=rgb*(1-0.35*shade[...,None]*ring_metal[...,None]) + 255*0.55*hl[...,None]*np.clip(1-yy*1.6,0,1)[...,None]
    # neon line just inside + soft inward glow
    neon_line=o_neon_in-rr_mask(W,H,R,int(12*S))
    glow=Image.fromarray((o_neon_in*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0))
    inner=np.asarray(Image.fromarray(((o_neon_in-rr_mask(W,H,R,int(13*S)))*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(7*S)),float)/255
    inner=inner*o_neon_in*0.55
    nc=hexc(neon)
    rgb=rgb*(1-neon_line[...,None])+nc*neon_line[...,None]
    a=np.clip(a+neon_line,0,1)
    # glow: composite under (where a small)
    ga=inner*(1-a)
    rgb=(rgb*a[...,None]+nc*ga[...,None])/np.maximum(a+ga,1e-6)[...,None]
    a=a+ga
    img=Image.fromarray(np.dstack([np.clip(rgb,0,255),np.clip(a*255,0,255)]).astype(np.uint8),'RGBA')
    # corner gems (inside corner slices)
    d=ImageDraw.Draw(img)
    g=int(9*S)
    for cx,cy in [(int(10*S),int(10*S)),(W-int(10*S),int(10*S)),(int(10*S),H-int(10*S)),(W-int(10*S),H-int(10*S))]:
        d.polygon([(cx,cy-g),(cx+g,cy),(cx,cy+g),(cx-g,cy)],fill=tuple(ink.astype(int))+(255,))
        g2=g-int(2*S)
        d.polygon([(cx,cy-g2),(cx+g2,cy),(cx,cy+g2),(cx-g2,cy)],fill=tuple(hexc(top).astype(int))+(255,))
        d.polygon([(cx,cy-g2),(cx+g2,cy),(cx,cy)],fill=(255,255,255,235))
        d.polygon([(cx-g2,cy),(cx,cy+g2),(cx,cy)],fill=tuple((hexc(bot)).astype(int))+(255,))
    img.save(f'out/frame_{name}.png')
    return img

FR={
 'epic':     ('#E7B8FF','#A64DFF','#4A1696','#D79BFF',False),
 'legendary':('#FFF1A8','#FFC530','#9A5208','#FFE27A',False),
 'limited':  ('#8FE6FF','#E2B8FF','#FFC530','#BFF3FF',True),
 'limited_xmas': ('#FFE58A','#E8202F','#1F7A3A','#FFF4D6',True),
}
for k,v in FR.items(): frame(k,*v)

def badge(name, top, mid, bot, holo=False, W=120, H=30, slant=10):
    W*=S;H*=S;sl=slant*S
    img=Image.new('RGBA',(W,H),(0,0,0,0))
    m=Image.new('L',(W,H),0); ImageDraw.Draw(m).polygon([(sl,0),(W-1,0),(W-1-sl,H-1),(0,H-1)],fill=255)
    mi=Image.new('L',(W,H),0); i=int(2.5*S); ImageDraw.Draw(mi).polygon([(sl+i,i),(W-1-i,i),(W-1-sl-i,H-1-i),(i,H-1-i)],fill=255)
    M=np.asarray(m,float)/255; MI=np.asarray(mi,float)/255
    yy=np.linspace(0,1,H)[:,None]*np.ones((1,W)); xx=np.ones((H,1))*np.linspace(0,1,W)[None,:]
    if holo:
        d=xx
        c=np.where(d[...,None]<0.5, hexc(top)*(1-d[...,None]*2)+hexc(mid)*(d[...,None]*2), hexc(mid)*(1-(d[...,None]-0.5)*2)+hexc(bot)*((d[...,None]-0.5)*2))
        c=c*(1-0.25*yy[...,None])
    else:
        t=yy
        c=np.where(t[...,None]<0.5, hexc(top)*(1-t[...,None]*2)+hexc(mid)*(t[...,None]*2), hexc(mid)*(1-(t[...,None]-0.5)*2)+hexc(bot)*((t[...,None]-0.5)*2))
    ink=hexc('#0A0C16')
    band=(yy<0.42)*MI*0.28  # gloss band top
    lip=(yy>0.78)*MI*0.25
    rgb=ink*(M-MI)[...,None]+c*MI[...,None]
    rgb=rgb+255*band[...,None]-rgb*lip[...,None]
    a=M
    out=Image.fromarray(np.dstack([np.clip(rgb,0,255),a*255]).astype(np.uint8),'RGBA')
    out.save(f'out/badge_{name}.png')
BD={'limited':('#FF5A6E','#E0153A','#8A0A22',False),'limited_holo':('#8FE6FF','#E2B8FF','#FFC530',True),'limited_xmas':('#FFE58A','#E8202F','#1F7A3A',True),
    'epic':('#D58BFF','#9B3DF5','#4E1699',False),'legendary':('#FFE88A','#FFB21E','#A65A06',False),'owned':('#8CF27A','#2FBF3A','#16721F',False)}
for k,v in BD.items(): badge(k,*v)
print('done')
