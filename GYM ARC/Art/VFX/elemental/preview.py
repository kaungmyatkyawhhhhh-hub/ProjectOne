from PIL import Image
import numpy as np
S=1000; PX=S/11
def lay(b,i,g):
    b=np.asarray(b).astype(float); i=np.asarray(i).astype(float); a=i[...,3:]/255*g; return Image.fromarray(np.clip(b*(1-a*.45)+i[...,:3]*a,0,255).astype("uint8"))
out=Image.new("RGB",(S*2,S)); L=lambda n:Image.open(n).convert("RGBA")
A,B,FF,FI,P=map(L,("corona_a.png","corona_b.png","fall_fire.png","fall_ice.png","pool.png"))
for k,bg in enumerate(((120,112,104),(26,24,24))):
    base=Image.new("RGB",(S,S),bg); cx,cy=S/2,S/2+.2*PX
    def put(im,w,h,x,y,g):
        global base
        im=im.resize((int(w*PX),int(h*PX))); q=Image.new("RGBA",(S,S)); q.paste(im,(int(x-im.width/2),int(y-im.height/2))); base=lay(base,q,g)
    put(P,6.6,1.7,cx,cy+3.75*PX,.9)
    for s,f in((-1,FF),(1,FI)): put(f,1.2,2.4,cx+s*1.75*PX,cy+2.7*PX,.9)
    put(A,10,10,cx,cy,.85); put(B,10,10,cx,cy,.6)
    pl=L("prev_plate.png").resize((S,S)); base.paste(pl,(0,0),pl); put(A,10,10,cx,cy,.3); bo=L("prev_body.png").resize((S,S)); base.paste(bo,(0,0),bo); out.paste(base,(k*S,0))
out.resize((1500,750)).save("preview.jpg",quality=90)
