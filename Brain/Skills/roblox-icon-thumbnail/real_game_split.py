import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
import cv2
F="C:/ObsidianOne/Claude+Obsidian/Roblox Playbook/Tools/fonts/Montserrat-Italic.ttf"
W,H=1920,1080; S=H/745
w=cv2.imread('weakw.jpg'); m=np.zeros(w.shape[:2],'uint8'); cv2.ellipse(m,(779,305),(25,16),8,0,360,255,-1); w=cv2.inpaint(w,m,5,cv2.INPAINT_TELEA)
w=Image.fromarray(w[...,::-1]); b=Image.new('L',(w.width*4,w.height*4)); ImageDraw.Draw(b).arc((766*4,301*4,793*4,322*4),208,336,fill=255,width=9); w.paste((28,22,20),(0,0),b.resize(w.size,Image.LANCZOS))
s=Image.open('strong.jpg').convert('RGB')
def film(im,gain,sat,shadow,light,spot,dark):
    a=np.asarray(im).astype(float)/255; a=a*gain
    l=(a@[.3,.59,.11])[...,None]; a=l+(a-l)*sat
    a=np.where(a>.72,.72+(1-np.exp(-(a-.72)/.28))*.28,a)          # soft shoulder: no burnt skin
    a=a+(1-l.clip(0,1))**3*np.array(shadow)+l.clip(0,1)**2*np.array(light)
    y,x=np.mgrid[0:a.shape[0],0:a.shape[1]]; d=np.sqrt(((x-spot[0])/spot[2])**2+((y-spot[1])/spot[3])**2)
    k=dark+(1-dark)*(1-np.clip((d-.55)/.75,0,1)**1.3); a=a*k[...,None]
    return Image.fromarray((a.clip(0,1)*255).astype('uint8'))
w=film(w,.86,.62,(.0,.012,.028),(-.02,.0,.02),(780,400,420,420),.28)
s=film(s,1.28,.74,(.008,.012,.012),(.02,.02,-.03),(790,440,760,520),.45)
def star(im,pts):
    a=np.zeros((im.height,im.width),float); y,x=np.mgrid[0:im.height,0:im.width]
    for px,py,r in pts:
        dx,dy=x-px,y-py; rr=np.hypot(dx,dy)
        a+=.5*np.exp(-(rr/(r*.45))**2)
        for an in (0,60,120): t=np.radians(an+15); u=dx*np.cos(t)+dy*np.sin(t); v=-dx*np.sin(t)+dy*np.cos(t); a+=.75*np.exp(-np.abs(u)/(r*.5))*np.exp(-(v/1.3)**2)
    q=np.asarray(im).astype(float)/255; q=1-(1-q)*(1-a.clip(0,1)[...,None]*np.array([1,.93,.72])); return Image.fromarray((q*255).clip(0,255).astype('uint8'))
s=star(s,[(275,246,60),(1124,221,60),(1534,134,60),(477,368,34)])
def big(im): return im.resize((round(1559*S),H),Image.LANCZOS).filter(ImageFilter.UnsharpMask(1.6,35,2))
out=Image.new('RGB',(W,H)); out.paste(big(s),(1275-round(795*S),0)); L=Image.new('RGB',(W,H)); L.paste(big(w),(300-round(778*S),0))
TT,BB=640,500; pm=Image.new('L',(W*2,H*2)); ImageDraw.Draw(pm).polygon([(0,0),(TT*2,0),(BB*2,H*2),(0,H*2)],fill=255); out.paste(L,(0,0),pm.resize((W,H),Image.LANCZOS))
ln=Image.new('L',(W*2,H*2)); ImageDraw.Draw(ln).line([(TT*2,-10),(BB*2,H*2+10)],fill=255,width=14); out.paste((238,236,230),(0,0),ln.resize((W,H),Image.LANCZOS))
n=np.random.default_rng(3).normal(0,2.2,(H,W,1)); out=Image.fromarray((np.asarray(out).astype(float)+n).clip(0,255).astype('uint8'))
def text(t,size,cx,y,col):
    f=ImageFont.truetype(F,size); f.set_variation_by_axes([900]); bb=f.getbbox(t); x=cx-(bb[2]-bb[0])//2-bb[0]; y-=bb[1]
    sh=Image.new('L',(W,H)); ImageDraw.Draw(sh).text((x+4,y+9),t,font=f,fill=255,stroke_width=9,stroke_fill=255); out.paste((0,0,0),(0,0),sh.filter(ImageFilter.GaussianBlur(10)).point(lambda v:int(v*.8)))
    ImageDraw.Draw(out).text((x,y),t,font=f,fill=col,stroke_width=7,stroke_fill=(12,12,13))
text('0 REPS',112,300,66,(244,244,240)); text('999 REPS',182,1275,58,(250,196,62))
out.save('real_B.png')
sh=Image.new('RGB',(1290,1010),(22,22,26)); d=ImageDraw.Draw(sh); f=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',22); sh.paste(out.resize((1250,703),1),(20,20)); d.text((20,730),'At the size kids see it:',font=f,fill=(170,170,178))
for i,(p,t) in enumerate([('real_B.png','NEW: our real game'),('feed_s2.png','AI one'),('../feed/our_121540791174765.png','Live now')]): sh.paste(Image.open(p).convert('RGB').resize((340,191),1),(20+i*455,768)); d.text((20+i*455,965),t,font=f,fill=(240,240,245))
sh.save('GYM ARC real game picture.png')
