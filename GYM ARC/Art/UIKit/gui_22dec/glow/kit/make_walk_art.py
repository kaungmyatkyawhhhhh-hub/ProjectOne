# walking screen pieces (23 Dec, fun walk): "bright" = a full-colour button, tinted in game with a UIGradient; "marker" = the one goal marker
import subprocess,os
from PIL import Image
import numpy as np
from scipy.ndimage import distance_transform_edt as edt
D=os.path.dirname(os.path.abspath(__file__)).replace('\\','/');os.chdir(D)
CH='C:/Program Files/Google/Chrome/Application/chrome.exe';P=30
J={'bright':(200,160,f'<div style="position:absolute;left:{P}px;top:{P}px;width:140px;height:100px;border-radius:16px;background:#fff;border:3px solid #14171f;box-shadow:inset 0 -5px 0 #0004,0 5px 12px #0008"></div>'),
'gloss':(200,160,f'<div style="position:absolute;left:{P+3}px;top:{P+3}px;width:134px;height:94px;border-radius:13px;box-shadow:inset 0 2px 0 #ffffffa0,inset 0 14px 12px -10px #ffffff60"></div>'),
'marker':(128,128,'''<svg width=128 height=128 viewBox="-8 -4 144 144"><defs><filter id=g x=-50% y=-50% width=200% height=200%><feGaussianBlur stdDeviation=9 /></filter><linearGradient id=c x1=0 y1=0 x2=0 y2=1><stop stop-color="#8dffc4"/><stop offset=1 stop-color="#1fc777"/></linearGradient></defs>
<path id=p d="M64 108 L30 66 A40 40 0 1 1 98 66 Z" transform="translate(0,-2)" fill="#2dff96" opacity=.75 filter="url(#g)"/>
<path d="M64 106 C58 96 34 78 34 52 A30 30 0 1 1 94 52 C94 78 70 96 64 106 Z" fill="url(#c)" stroke="#fff" stroke-width=5 stroke-linejoin=round />
<g fill="#0f3d28"><rect x=48 y=48 width=32 height=7 rx=2 /><rect x=44 y=39 width=8 height=25 rx=3 /><rect x=76 y=39 width=8 height=25 rx=3 /><rect x=39 y=44 width=5 height=15 rx=2 /><rect x=84 y=44 width=5 height=15 rx=2 /></g></svg>''')}
for n,(w,h,b) in J.items():
    f=f'{D}/_{n}.html';open(f,'w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>*{{box-sizing:border-box;margin:0}}body{{width:{w}px;height:{h}px;overflow:hidden;position:relative;background:transparent}}</style>{b}')
    subprocess.run([CH,'--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000','--force-device-scale-factor=2','--window-size=500,400',f'--screenshot={D}/{n}.png',f'--user-data-dir={os.environ["TEMP"]}/mg_walk',f'file:///{f}'],capture_output=True,timeout=60)
    os.remove(f);a=np.array(Image.open(n+'.png').convert('RGBA').crop((0,0,w*2,h*2)));m=a[:,:,3]==0;k=edt(m,return_distances=False,return_indices=True);a[:,:,:3]=a[k[0],k[1],:3];Image.fromarray(a).save(n+'.png')
s=Image.new('RGB',(1100,330),(60,70,90));x=5
for n in J:
    i=Image.open(n+'.png');s.paste(i,(x,5),i);x+=i.width+10
s.save(os.environ['TEMP']+'/walkart.png')
