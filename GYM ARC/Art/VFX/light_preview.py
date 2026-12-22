"""worn preview, light + dark ground, plus the raw sheets. python light_preview.py forged gemstone"""
import sys,numpy as np
from PIL import Image
def lay(b,i,g):
    b=np.asarray(b).astype(float); i=np.asarray(i).astype(float); q=i[...,3:]/255*g; return Image.fromarray(np.clip(b*(1-q*.45)+i[...,:3]*q,0,255).astype("uint8"))
Z=800; PX=Z/11
for w in sys.argv[1:]:
    L=lambda n:Image.open(f"{w}/{n}").convert("RGBA"); out=Image.new("RGB",(Z*3,Z))
    for j,bg in enumerate(((112,104,98),(26,24,24))):
        base=Image.new("RGB",(Z,Z),bg); cx,cy=Z/2,Z/2+.2*PX
        def put(im,ww,h,X,Y,g):
            global base
            im=im.resize((int(ww*PX),int(h*PX))); q=Image.new("RGBA",(Z,Z)); q.paste(im,(int(X-im.width/2),int(Y-im.height/2))); base=lay(base,q,g)
        put(L("pool.png"),6.6,1.7,cx,cy+3.75*PX,.9); [put(L("fall.png"),1.2,2.4,cx+s*1.75*PX,cy+2.7*PX,.9) for s in(-1,1)]
        put(L("corona_a.png"),10,10,cx,cy,.8); put(L("corona_b.png"),10,10,cx,cy,.5); f=L("prev_"+("front" if j else "back")+".png"); base.paste(f,(0,0),f); out.paste(base,(j*Z,0))
    k=Image.new("RGB",(Z,Z),(18,18,20)); a=L("corona_a.png").resize((500,500)); k.paste(a,(0,0),a); p=L("pool.png").resize((300,300)); k.paste(p,(0,500),p); f=L("fall.png").resize((250,500)); k.paste(f,(520,0),f); k.paste(f,(520,500),f); out.paste(k,(Z*2,0)); out.save(f"{w}/preview.jpg",quality=90)
