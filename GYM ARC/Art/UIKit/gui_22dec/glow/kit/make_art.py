# look E kit art for Roblox: every piece at 2x, transparent, max 1024 px. python make_art.py
import subprocess,os,json
from concurrent.futures import ThreadPoolExecutor
from PIL import Image,ImageFilter,ImageDraw
import numpy as np
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/");os.chdir(D)
CH='C:/Program Files/Google/Chrome/Application/chrome.exe'
P=30 # room for shadow / glow round a slice piece (design px)
BTN=lambda a,b,c,g='#0000':f'background:linear-gradient({a},{b});box-shadow:inset 0 2px 0 #ffffff70,inset 0 -4px 0 {c},0 0 26px {g},0 8px 18px #0009'
def box(css,w=140,h=100,r=16): return (w+2*P,h+2*P,f'<div style="position:absolute;left:{P}px;top:{P}px;width:{w}px;height:{h}px;border-radius:{r}px;{css}"></div>')
ticks=''.join(f'<i style="position:absolute;right:0;top:{t}px;width:{22 if n%4==0 else 11}px;height:2px;background:#ffffff{"b0" if n%4==0 else "50"}"></i>' for n,t in enumerate(range(0,481,20)))
J={
 'panel':box('background:linear-gradient(160deg,#23262ee0,#101216f0);box-shadow:inset 0 1px 0 2px #ffffff10,0 8px 20px #0007'),
 'ring':box('border:2px solid #fff'),
 'halo':box('box-shadow:0 0 24px #ffffffaa'),
 'green':box(BTN('#45e08a','#17ab5c','#0b7a3f','#2fd47a55')),
 'red':box(BTN('#ff6a62','#d92c3e','#97172a')),
 'ember':box(BTN('#ffa75c','#f0701c','#a8450a')),
 'solid':(80,80,'<div style="position:absolute;inset:0;border-radius:16px;background:#fff"></div>'),
 'pill':(64,64,'<div style="position:absolute;inset:0;border-radius:32px;background:#fff"></div>'),
 'soft':(256,256,'<div style="position:absolute;inset:0;background:radial-gradient(circle closest-side,#fff,#ffffff00)"></div>'),
 'ruler':(24,482,f'<div style="position:absolute;inset:0;border-right:2px solid #ffffff60">{ticks}</div>'),
 'x':(20,20,'<svg width=20 height=20><path d="M3 3L17 17M17 3L3 17" stroke="#fff" stroke-width=4 stroke-linecap=round /></svg>'),
 'plate':(512,512,'''<svg width=512 height=512 viewBox="-260 -260 520 520"><defs><linearGradient id=p x1=0 y1=0 x2=1 y2=1><stop stop-color="#4b505b"/><stop offset=.45 stop-color="#1b1d23"/><stop offset=1 stop-color="#33363f"/></linearGradient></defs>
<circle r=232 fill="url(#p)"/><circle r=232 fill=none stroke="#ff9a52" stroke-width=3 /><circle r=206 fill="#14161a"/><circle r=206 fill=none stroke="#ffffff18" stroke-width=2 /><circle r=140 fill="url(#p)"/><circle r=136 fill="#17191e"/></svg>'''),
 'plateglow':(512,512,'''<svg width=512 height=512 viewBox="-300 -300 600 600"><defs><filter id=g x=-20% y=-20% width=140% height=140%><feGaussianBlur stdDeviation=9 /></filter></defs><circle r=236 fill=none stroke="#ff7a2e" stroke-width=14 filter="url(#g)"/></svg>'''),
}
def shot(n):
    w,h,b=J[n];f=f'{D}/_{n}.html'
    open(f,'w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>*{{box-sizing:border-box;margin:0}}body{{width:{w}px;height:{h}px;overflow:hidden;position:relative;background:transparent}}</style>{b}')
    pr=os.environ["TEMP"]+'/mg_kit_'+n
    subprocess.run([CH,'--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000','--force-device-scale-factor=2',f'--window-size={max(w,500)},{max(h,400)}',f'--screenshot={D}/{n}.png',f'--user-data-dir={pr}',f'file:///{f}'],capture_output=True,timeout=60)
    os.remove(f);i=Image.open(n+'.png').convert('RGBA').crop((0,0,w*2,h*2));bleed(i).save(n+'.png')
def bleed(i): # colour under fully clear pixels, so scaling never drags in black
    a=np.array(i);m=a[:,:,3]==0
    if m.all() or not m.any(): return i
    from scipy.ndimage import distance_transform_edt as edt
    k=edt(m,return_distances=False,return_indices=True);a[:,:,:3]=a[k[0],k[1],:3];return Image.fromarray(a)
with ThreadPoolExecutor(3) as e: list(e.map(shot,J))
# halo: only outside the card
h=np.array(Image.open('halo.png'));m=Image.new('L',(h.shape[1],h.shape[0]),0);ImageDraw.Draw(m).rounded_rectangle([P*2,P*2,(P+140)*2-1,(P+100)*2-1],32,fill=255)
h[:,:,3]=(h[:,:,3]*(1-np.array(m)/255.)).astype(np.uint8);h[:,:,:3]=255;Image.fromarray(h).save('halo.png')
# muscle pictures: own shape, soft edges
asp={}
for k in('chest','legs','back','core','shoulders','arms'):
    i=Image.open(f'../m_{k}.png').convert('RGBA');bb=i.getchannel('A').getbbox();i=i.crop(bb);a=np.array(i).astype(np.float32);H,W=a.shape[:2]
    x=np.linspace(0,1,W);y=np.linspace(0,1,H);s=lambda t:np.clip(t,0,1)
    fx=s(x/.14)*s((1-x)/.12) if k!='legs' else np.ones(W);fy=s(y/.09)*s((1-y)/.14)
    a[:,:,3]*=fx[None,:]*fy[:,None];o=bleed(Image.fromarray(a.astype(np.uint8)));o.thumbnail((512,512),Image.LANCZOS);o.save(f'm_{k}.png');asp[k]=round(o.width/o.height,4)
i=bleed(Image.open('../m_body_v.png').convert('RGBA'));i.save('i_body.png');asp['body']=round(i.width/i.height,4)
for k in('coin','exp','flame','gift','items','more','shop','timer','zap'):
    i=Image.open(f'../../modern/icons/{k}.png').convert('RGBA');bleed(i.resize((256,256),Image.LANCZOS)).save(f'i_{k}.png')
# vignette: laid over the real, blurred gym
yy,xx=np.mgrid[0:312,0:512];d=np.hypot((xx-256)/362,(yy-140)/243);v=np.zeros((312,512,4),np.uint8);v[:,:,3]=(np.clip((d-.35)/.65,0,1)*.8*255);Image.fromarray(v).save('vignette.png')
json.dump(asp,open('aspect.json','w'));print(asp)
# check sheet
fs=sorted(f for f in os.listdir('.') if f.endswith('.png') and f!='sheet.png');S=Image.new('RGB',(1600,1200),(40,60,80));d=ImageDraw.Draw(S)
for n,f in enumerate(fs):
    i=Image.open(f).convert('RGBA');i.thumbnail((180,170));x,y=10+n%8*198,10+n//8*230;S.paste(i,(x,y),i);d.text((x,y+180),f'{f} {Image.open(f).size}',fill='white')
S.save('sheet.jpg')
