# The gamemode cards: the legend in front, his helpers round him, his map behind. python make_cards.py <renders folder> <plains photo> <forest photo> <out folder>
# Renders: RES=1024 SILBON=1 ZOOM=1.42 blender -b -P cast.py -- n   |  the same with LOOK=gala -> g  |  ONLY=full_ ZOOM=1.05 cast.py -> c  |  ONLY=f ZOOM=1.12 yaga.py -> y
import sys; from PIL import Image,ImageFilter,ImageChops,ImageEnhance,ImageDraw
import numpy as np
S,PL,FO,OUT=sys.argv[1:5]; W,H=824,976; INK=(18,13,30)
def cut(p):
    im=Image.open(p).convert("RGBA"); return im.crop(im.getbbox())
def ink(im,r=7):
    a=Image.new("L",(im.width+4*r,im.height+4*r)); a.paste(im.getchannel("A"),(2*r,2*r)); big=a.filter(ImageFilter.MaxFilter(2*r+1)).filter(ImageFilter.GaussianBlur(1.4))
    o=Image.new("RGBA",a.size,INK+(0,)); o.putalpha(big); f=Image.new("RGBA",a.size); f.paste(im,(2*r,2*r)); return Image.alpha_composite(o,f)
def rim(im,col,dx=-9,dy=9,k=.85): # light from behind on the right edge
    a=im.getchannel("A"); e=ImageChops.subtract(a,ImageChops.offset(a,dx,dy)).filter(ImageFilter.GaussianBlur(3)); l=Image.new("RGBA",im.size,col+(0,)); l.putalpha(ImageChops.multiply(e.point(lambda v:int(v*k)),a)); return Image.alpha_composite(im,l)
def put(c,im,x,y,h,rot=0,flip=False,col=(255,220,150),blur=0,r=7):
    im=im.resize((round(im.width*h/im.height),h),Image.LANCZOS)
    if flip: im=im.transpose(Image.FLIP_LEFT_RIGHT)
    if rot: im=im.rotate(rot,Image.BICUBIC,expand=True)
    im=ink(rim(im,col),r)
    q=Image.new('RGBA',(im.width+120,im.height+120)); q.paste(im,(60,60)); im=q # room for the soft shadow
    if blur: im=im.filter(ImageFilter.GaussianBlur(blur))
    sh=Image.new("RGBA",im.size,(10,6,20,0)); sh.putalpha(im.getchannel("A").point(lambda v:v*120//255).filter(ImageFilter.GaussianBlur(16)))
    p=(round(x-im.width/2),round(y-im.height/2)); L=Image.new("RGBA",(W,H)); L.paste(sh,(p[0]+10,p[1]+18)); c.alpha_composite(L); L=Image.new("RGBA",(W,H)); L.paste(im,p); c.alpha_composite(L)
def back(photo,box,tint,top,low):
    im=Image.open(photo).convert("RGB").crop(box).resize((W,H),Image.LANCZOS).filter(ImageFilter.GaussianBlur(3.2)); im=ImageEnhance.Color(im).enhance(1.1)
    a=np.asarray(im).astype(float)/255; y=np.linspace(0,1,H)[:,None,None]; t=np.array(top)/255*(1-y)+np.array(low)/255*y
    a=a*(1-tint)+(a*t*1.5)*tint; g=np.hypot((np.arange(W)[None]-W/2)/W,(np.arange(H)[:,None]-H*.36)/H)[...,None]; a=a*(1.12-.55*np.clip(g,0,1)); return Image.fromarray((np.clip(a,0,1)*255).astype("uint8")).convert("RGBA")
def halo(c,x,y,r,col,k):
    Y,X=np.mgrid[0:H,0:W]; d=np.hypot(X-x,Y-y)/r; a=(np.clip(1-d,0,1)**1.7*255*k).astype("uint8"); L=Image.new("RGBA",(W,H),col+(0,)); L.putalpha(Image.fromarray(a)); c.alpha_composite(L)
n,g,sack,hat,big=[cut(S+q) for q in("/n/face_Silbon.png","/g/face_Silbon.png","/c/full_Sack.png","/c/full_Hat.png","/c/full_Big.png")]
hut,broom,goose,mortar=[cut(S+f"/y/{q}.png") for q in("face_Yaga","full_Broom","full_Goose","full_Mortar")]
c=back(PL,(420,60,900,628),.35,(255,214,150),(150,220,120)); halo(c,410,330,430,(255,226,140),.6)
put(c,hat,112,420,190,-12); put(c,sack,722,430,200,8,True); put(c,n,412,590,860); put(c,sack,120,690,240,10); put(c,hat,706,700,210,10,True); c.convert("RGB").save(OUT+"/Silbon.png")
c=back(FO,(500,40,980,608),.4,(120,170,255),(190,215,255)); halo(c,410,360,440,(150,210,255),.6)
put(c,broom,104,230,260,24,col=(190,225,255)); put(c,hut,412,430,790,col=(190,225,255)); put(c,goose,136,690,260,0,col=(190,225,255)); put(c,mortar,704,680,280,-7,col=(190,225,255)); c.convert("RGB").save(OUT+"/Yaga.png")
c=back(PL,(420,60,900,628),.8,(150,20,60),(255,120,40)); halo(c,410,330,470,(255,120,50),.75)
put(c,big,124,430,320,6,col=(255,170,90)); put(c,big,716,440,310,-6,True,col=(255,170,90)); put(c,g,412,590,880,col=(255,190,90)); put(c,sack,108,710,220,12,col=(255,170,90)); put(c,hat,716,714,205,8,True,col=(255,170,90)); c.convert("RGB").save(OUT+"/SilbonHard.png")
# ENDLESS: the legend far behind, row after row of his helpers walks at you, the front ones huge
import random
def crowd(kinds,photo,box,tint,top,low,glow,lead,name,rimcol):
    c=back(photo,box,tint,top,low); halo(c,412,250,400,glow,.85); put(c,lead,412,330,560,col=rimcol,blur=1.2,r=5); R=random.Random(4)
    for y,h,n,b in((560,150,6,1.4),(660,205,5,.7),(780,285,4,0)):
        for i in range(n):
            k=kinds[(i*2+int(y)//100)%len(kinds)]; x=W*(i+.5)/n+R.uniform(-16,16); put(c,k,x,y+R.uniform(-22,22),round(h*R.uniform(.9,1.1)),R.uniform(-9,9),x>W/2,col=rimcol,blur=b,r=5 if h<200 else 7)
    c.convert("RGB").save(OUT+"/"+name+".png")
crowd([sack,hat,sack,big],PL,(420,60,900,628),.8,(96,50,190),(210,120,255),(206,140,255),n,"EndlessSilbon",(225,180,255))
crowd([broom,goose,broom,mortar],FO,(500,40,980,608),.8,(80,50,200),(190,140,255),(190,150,255),hut,"EndlessYaga",(225,190,255))
