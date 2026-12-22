# cut the r54_sculpt3 renders out, light one muscle per card, build the hero. python prep.py
import cv2,numpy as np
B='../../../BodyAI/r54_sculpt3/'
def cut(n):
    i=cv2.imread(B+n+'.png',-1).astype(np.float32)
    if i[:,:,3].min()>250:
        m=np.zeros((902,902),np.uint8);cv2.floodFill(i[:,:,:3].astype(np.uint8).copy(),m,(2,2),0,(6,)*3,(6,)*3,4|cv2.FLOODFILL_MASK_ONLY|(255<<8));a=255-m[1:-1,1:-1]
        a=cv2.GaussianBlur(cv2.erode(a,np.ones((3,3))),(0,0),.8).astype(np.float32)
    else: a=i[:,:,3]
    return i[:,:,:3],a/255
def rim(a,dx,dy,s=5): return np.clip(cv2.GaussianBlur(np.clip(a-np.roll(np.roll(a,dx,1),dy,0),0,1),(0,0),s)*a,0,1)[:,:,None]
f,fa=cut('s8_front');b,ba=cut('s8_back')
COL=dict(chest='#ff5a4a',legs='#4aa3ff',back='#a878ff',core='#ffc23d',shoulders='#ff8a3a',arms='#3ddc97')
PO=dict(shoulders=[[(120,215),(284,215),(284,292),(120,352)],[(606,215),(780,215),(780,352),(606,292)]],arms=[[(120,352),(284,292),(284,470),(262,545),(262,650),(120,650)],[(780,352),(606,292),(606,470),(630,545),(630,650),(780,650)]])
R=dict(chest=[(284,238,606,372)],legs=[(270,470,630,900)],back=[(275,225,620,462)],core=[(284,368,606,462)],shoulders=[(130,225,284,388),(606,225,770,388)],arms=[(130,384,300,640),(600,384,770,640)])
CR=dict(chest=(190,200,702,480),legs=(262,448,628,900),back=(190,200,702,490),core=(210,270,682,528),shoulders=(130,190,762,480),arms=(110,215,782,600))
for k,c in COL.items():
    im,a=(b,ba) if k=='back' else (f,fa);L=im.mean(2)/255;L=np.clip((L-.10)/.42,0,1.25)
    m=np.zeros_like(a)
    if k in PO: cv2.fillPoly(m,[np.array(p) for p in PO[k]],1)
    else:
        for x0,y0,x1,y1 in R[k]: m[y0:y1,x0:x1]=1
    m=cv2.GaussianBlur(m,(0,0),2.2)[:,:,None]
    rgb=np.array([int(c[j:j+2],16) for j in(5,3,1)],np.float32)
    base=L[:,:,None]**1.25*np.array([92,78,70],np.float32)+rim(a,-9,7)*np.array([120,105,95],np.float32)*.6
    hot=np.clip(L[:,:,None],0,1)**1.15*rgb*1.05+np.clip(L[:,:,None]-.62,0,1)*200+rim(a,-9,7)*90
    o=np.dstack([np.clip(base*(1-m)+hot*m,0,255),a*255]).astype(np.uint8);x0,y0,x1,y1=CR[k]
    cv2.imwrite(f'm_{k}.png',o[y0:min(y1,900),x0:x1])
h,a=cut('s8_colour_front');h=h.copy()
def box(x,y,w,hh,r,c):   # simple stock-style hands until the real ones are on the sculpt
    global h,a
    m=np.zeros((900,900),np.uint8);cv2.rectangle(m,(x+r,y),(x+w-r,y+hh),255,-1);cv2.rectangle(m,(x,y+r),(x+w,y+hh-r),255,-1)
    for p in((x+r,y+r),(x+w-r,y+r),(x+r,y+hh-r),(x+w-r,y+hh-r)): cv2.circle(m,p,r,255,-1)
    m=cv2.GaussianBlur(m,(0,0),1).astype(np.float32)/255;g=np.linspace(1.12,.74,900)[None,:]*np.ones((900,1))
    yy=np.clip((np.arange(900)-y)/hh,0,1)[:,None];sh=(1.12-.42*yy)*np.ones((1,900))
    h=h*(1-m[:,:,None])+np.array(c,np.float32)*sh[:,:,None]*m[:,:,None];a=np.maximum(a,m)
sk=(82,130,168);box(158,540,92,92,22,sk);box(650,540,92,92,22,sk)
L=h.mean(2,keepdims=True)/255
h=np.clip((h/255)**1.12*255*1.12,0,255)*(np.linspace(1.06,.80,900)[:,None,None])
fade=np.clip((np.arange(900)-225)/30,.22,1)[:,None,None]
h=h+(rim(a,-6,4,3)*np.array([70,140,250],np.float32)*.8+rim(a,6,4,3)*np.array([110,120,140],np.float32)*.55)*fade
for x in(418,474): cv2.circle(h,(x,136),9,(18,18,22),-1,cv2.LINE_AA)
cv2.ellipse(h,(446,160),(26,17),0,20,160,(18,18,22),6,cv2.LINE_AA)
a=np.clip((cv2.GaussianBlur(a,(0,0),2.2)-.42)/.3,0,1)
cv2.imwrite('hero.png',np.dstack([np.clip(h,0,255),a*255]).astype(np.uint8)[50:870,120:780])
