"""the R34's round rear lamps, own drawing: off = the red lens by day, on = lit (tail and brake), for the outer lamp and the inner ring"""
import numpy as np
from PIL import Image
S=3; N=384*S
y,x=np.mgrid[0:N,0:N].astype(np.float32); u=(x-N/2+.5)/(N/2); v=(y-N/2+.5)/(N/2); r=np.hypot(u,v); a=np.arctan2(v,u)
def band(r0,r1,s=.006): return 1/(1+np.exp(-(r-r0)/s))*1/(1+np.exp((r-r1)/s))
def mix(c,d,k): return c*(1-k[...,None])+np.array(d,np.float32)*k[...,None]
# fine optics: rings and spokes, as in a pressed lens
ring=.5+.5*np.cos(r*2*np.pi*26); sp=.5+.5*np.cos(a*72); opt=np.clip(ring*.6+sp*.4,0,1)
hexa=.5+.5*np.cos(u*2*np.pi*20)*np.cos((v)*2*np.pi*20)
def save(c,al,n):
    im=np.dstack([np.clip(c,0,255),np.clip(al,0,1)*255]).astype(np.uint8)
    Image.fromarray(im,'RGBA').resize((N//S,N//S),Image.LANCZOS).save('build/r34lamp/%s.png'%n)
edge=1/(1+np.exp((r-.985)/.004))
def gloss(c,k=1):
    g=np.exp(-(((u+.28)/.42)**2+((v+.46)/.20)**2))*.34*k; return mix(c,(255,235,232),np.clip(g,0,1))
# outer lamp, off
c=np.zeros((N,N,3),np.float32)+np.array((30,4,6),np.float32)
c=mix(c,(122,8,12),band(.44,.93)); c=mix(c,(168,20,20),band(.44,.93)*opt*.55); c=mix(c,(20,3,5),band(.40,.45)); c=mix(c,(142,12,14),band(-1,.40)); c=mix(c,(186,36,30),band(-1,.40)*hexa*.5); c=mix(c,(52,54,58),band(.94,1.2)); c=mix(c,(150,154,160),band(.955,.97)*(.35+.65*np.clip(-v,0,1)))
save(gloss(c),edge,'outer_off')
# outer lamp, lit
c=np.zeros((N,N,3),np.float32)+np.array((70,0,4),np.float32)
core=np.exp(-((r-.68)/.17)**2); c=mix(c,(255,26,14),band(.44,.93)*(.45+.55*core)); c=mix(c,(255,128,92),band(.50,.88)*core*opt*.75)
c=mix(c,(84,0,4),band(.40,.45)); c=mix(c,(255,44,24),band(-1,.40)); c=mix(c,(255,226,196),np.exp(-(r/.22)**2)*.95); c=mix(c,(255,120,84),band(.1,.40)*hexa*.5)
c=mix(c,(46,8,10),band(.94,1.2)); save(c,edge,'outer_on')
# inner ring (its middle is the amber / clear lamp of the model: left open)
hole=1/(1+np.exp(-(r-.60)/.006))
c=np.zeros((N,N,3),np.float32)+np.array((30,4,6),np.float32); c=mix(c,(122,8,12),band(.63,.92)); c=mix(c,(168,20,20),band(.63,.92)*opt*.55); c=mix(c,(52,54,58),band(.93,1.2)); c=mix(c,(150,154,160),band(.95,.968)*(.35+.65*np.clip(-v,0,1)))
save(gloss(c,.8),edge*hole,'inner_off')
c=np.zeros((N,N,3),np.float32)+np.array((70,0,4),np.float32); core=np.exp(-((r-.78)/.10)**2); c=mix(c,(255,24,14),band(.63,.92)*(.4+.6*core)); c=mix(c,(255,120,86),band(.66,.89)*core*opt*.7); c=mix(c,(46,8,10),band(.93,1.2)); save(c,edge*hole,'inner_on')
s=Image.new('RGB',(4*200+4*50,420),(40,70,190)); 
for i,n in enumerate(('outer_off','outer_on','inner_off','inner_on')):
    im=Image.open('build/r34lamp/%s.png'%n); b=im.resize((200,200),Image.LANCZOS); s.paste(b,(i*250,10),b); b=im.resize((36,36),Image.LANCZOS); s.paste(b,(i*250+80,260),b); b=im.resize((90,90),Image.LANCZOS); s.paste(b,(i*250+50,310),b)
s.save('build/r34lamp/look.jpg',quality=92)
# the bumper's reflectors: honeycomb prisms behind a smooth red face
w,h=320*2,192*2
yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
q=24.0; hx=xx/q; hy=yy/(q*.866); row=np.floor(hy); fx=(hx+.5*(row%2))%1-.5; fy=hy%1-.5
hexr=np.maximum(np.abs(fx),np.abs(fx)*.5+np.abs(fy)*.866); f=.5+.5*np.sin(np.arctan2(fy,fx)*3)
c=np.zeros((h,w,3),np.float32)+np.array((118,8,12),np.float32); c=mix(c,(188,26,24),np.clip(f*(.5-hexr)*2.4,0,1)*.8); c=mix(c,(60,3,6),np.clip((hexr-.42)/.06,0,1)*.7)
g=np.exp(-((yy-h*.2)/(h*.13))**2)*.22; c=mix(c,(255,232,228),g)
b=np.minimum.reduce([xx,yy,w-1-xx,h-1-yy]); c=mix(c,(34,4,6),np.clip(1-b/14,0,1)**.5)
Image.fromarray(np.clip(c,0,255).astype(np.uint8)).resize((320,192),Image.LANCZOS).save('build/r34lamp/reflector.png')
