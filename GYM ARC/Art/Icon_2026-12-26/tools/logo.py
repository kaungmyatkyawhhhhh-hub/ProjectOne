# the real brushed steel + red logo (A2_owner_metal), stacked, with a dark edge so it reads on any colour
from PIL import Image,ImageFilter,ImageChops; import numpy as np
L=Image.open("C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/ChromeLogo_16dec/v2/A2_owner_metal.png").convert("RGBA")
def words():
    a=np.asarray(L)[...,3];c=np.where(a.max(0)>40)[0];gaps=np.diff(c);i=int(np.argmax(gaps));x0,x1,x2,x3=c[0],c[i],c[i+1],c[-1];r=np.where(a.max(1)>40)[0];return L.crop((x0,r[0],x1+1,r[-1]+1)),L.crop((x2,r[0],x3+1,r[-1]+1))
def logo(w,stacked=True,edge=.055,ink=(10,10,16),rim=(255,255,255),rimw=.012):
    g,a=words();W=1400
    if stacked:
        g=g.resize((W,round(g.height*W/g.width)),Image.LANCZOS);k=W*.985/a.width;a=a.resize((round(W*.985),round(a.height*k)),Image.LANCZOS);gap=int(W*.035);C=Image.new("RGBA",(W,g.height+gap+a.height));C.alpha_composite(g,(0,0));C.alpha_composite(a,(int(W*.0075),g.height+gap))
    else:C=L.crop(L.getbbox());C=C.resize((W,round(C.height*W/C.width)),Image.LANCZOS)
    p=int(W*(edge+rimw)*1.3);I=Image.new("RGBA",(C.width+2*p,C.height+2*p));I.alpha_composite(C,(p,p));m=I.getchannel("A").point(lambda v:255 if v>90 else 0)
    def grow(m,r):   # round grow by blur steps
        return m.filter(ImageFilter.GaussianBlur(r/1.55)).point(lambda v:255 if v>14 else 0).filter(ImageFilter.GaussianBlur(2))
    from PIL import ImageDraw
    def solid(q):   # no white slivers between the letters
        o=q.copy();ImageDraw.floodfill(o,(0,0),255,thresh=200);return Image.composite(Image.new("L",q.size,255),q,o.point(lambda v:255 if v<128 else 0).filter(ImageFilter.MaxFilter(9)))
    O=Image.new("RGBA",I.size);O.paste(Image.new("RGBA",I.size,rim+(255,)),(0,0),solid(grow(m,W*(edge+rimw))));O.paste(Image.new("RGBA",I.size,ink+(255,)),(0,0),solid(grow(m,W*edge)));O.alpha_composite(I);return O.resize((w,round(O.height*w/O.width)),Image.LANCZOS)
