# plate + light + body, as the game would layer them (corona behind the plate, falls behind the legs)
from PIL import Image, ImageChops
import numpy as np
S=1000; PX=S/9; bgc=(70,60,54)
def lay(base,im,gain=1.0):   # LightEmission ~0.6: part add, part cover
    b=np.asarray(base).astype(float); i=np.asarray(im).astype(float); a=i[...,3:]/255*gain; e=.55
    return Image.fromarray(np.clip(b*(1-a*(1-e))+i[...,:3]*a,0,255).astype("uint8"))
out=Image.new("RGB",(S*2,S))
for k,view in enumerate(("front","back")):
    body=Image.open(f"prev_{view}.png").convert("RGBA").resize((S,S)); base=Image.new("RGB",(S,S),bgc)
    cx,cy=S/2,S/2-.35*PX                 # arc centre on screen
    only=Image.open("prev_body.png").convert("RGBA").resize((S,S))
    def put(im,w,h,x,y,g):
        global base
        im=im.resize((int(w*PX),int(h*PX))); L=Image.new("RGBA",(S,S)); L.paste(im,(int(x-im.width/2),int(y-im.height/2))); base=lay(base,L,g)
    A,B,F,P=[Image.open(n) for n in("corona_a.png","corona_b.png","fall.png","pool.png")]
    floor=cy+3.85*PX
    put(P,6.4,1.6,cx,floor-.1*PX,1)
    for q in(-1,1):
        f=F.resize((512,1024)); put(f.rotate(q*-9 if view=="front" else q*-9,expand=False,resample=3),1.25,2.7,cx+q*1.75*PX,cy+2.75*PX,.95)
    if view=="front":
        put(A,10,10,cx,cy,.8); put(B,10,10,cx,cy,.6); plate=Image.open("prev_plate.png").convert("RGBA").resize((S,S)); base.paste(plate,(0,0),plate); put(A,10,10,cx,cy,.55); put(B,10,10,cx,cy,.25); base.paste(only,(0,0),only)
    else:
        put(A,10,10,cx,cy,.8); put(B,10,10,cx,cy,.6); base.paste(body,(0,0),body); put(A,10,10,cx,cy,.55); put(B,10,10,cx,cy,.25)
    out.paste(base,(k*S,0))
out.resize((1400,700)).save("preview.jpg",quality=90)
