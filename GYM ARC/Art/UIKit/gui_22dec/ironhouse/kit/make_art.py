# IRON HOUSE kit art: transparent PNGs for Roblox (white/grey pieces are tinted with ImageColor3). python make_art.py
# Every piece is drawn at 2x and has PAD css px of room for its soft shadow. Sizes and slices: pieces.json
import os,random,subprocess,json,math
from PIL import Image
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/"); os.chdir(D)
P={}
def add(n,w,h,body,sl=None,pad=6): P[n]=(w,h,body,sl,pad)
def svg(w,h,b,vb=None,x=''): return f'<svg width={w} height={h} viewBox="{vb or f"0 0 {w} {h}"}" style="display:block;overflow:visible" {x}>{b}</svg>'
OUT='#0b0c0d'
# athletic tape: torn ends, woven cotton, three different tears. White: tint it
for v,seed in ((1,3),(2,7),(3,11)):
    w,h=256,48; r=random.Random(seed); n=9
    L=[(r.uniform(0,9),i*h/n) for i in range(n+1)]; R=[(w-r.uniform(0,9),i*h/n) for i in range(n+1)]
    cp=','.join(f'{x:.1f}px {y:.1f}px' for x,y in R+L[::-1])
    fr=''.join(f'<path d="M{x:.1f} {y+h/n/2:.1f}h{-r.uniform(2,5):.1f}" stroke="#ddd" stroke-width=.7 />' for x,y in L[1:-1])
    add(f'tape{v}',w,h,f'<div style="position:relative;filter:drop-shadow(0 2px 2px #0009);width:{w}px;height:{h}px"><div style="width:100%;height:100%;clip-path:polygon({cp});background:repeating-linear-gradient(90deg,#0000 0 2px,#0000001c 2px 3px),repeating-linear-gradient(0deg,#0000 0 2px,#ffffff30 2px 3px),linear-gradient(#fff,#ededed 18% 74%,#c2c2c2)"></div></div>',[34,20,34,20])
# competition plates (button bodies), 4 colours
for n,c in dict(red='#c8323a',blue='#2f6fc4',yellow='#e0a92c',green='#2f9a5c').items():
    b=f'<circle cx=50 cy=53 r=47 fill="{OUT}"/><circle cx=50 cy=50 r=47.5 fill="{c}"/><circle cx=50 cy=50 r=47 fill="none" stroke="#0009" stroke-width=2.6 /><path d="M8 34A45 45 0 0 1 92 34" fill="none" stroke="#fff8" stroke-width=1.6 /><circle cx=50 cy=50 r=38 fill="#17191b"/><circle cx=50 cy=50 r=33 fill="none" stroke="#ffffff0d" stroke-width=5 /><circle cx=50 cy=50 r=38 fill="none" stroke="#fff4" stroke-width=1.2 />'
    b+=''.join(f'<rect x=47 y=3.6 width=6 height=6 rx=1 fill="#fffd" transform="rotate({a} 50 50)"/>' for a in (45,135,225,315))
    add('plate_'+n,128,128,f'<div style="filter:drop-shadow(0 3px 3px #000a)">{svg(128,128,b,"0 0 100 100")}</div>')
ST='<linearGradient id=st x1=0 y1=0 x2=0 y2=1><stop offset=0 stop-color="#5b636b"/><stop offset=.35 stop-color="#eef1f3"/><stop offset=1 stop-color="#4a5158"/></linearGradient>'
SD='<linearGradient id=sd x1=0 y1=0 x2=1 y2=0><stop offset=0 stop-color="#fff" stop-opacity=.0 /><stop offset=.3 stop-color="#000" stop-opacity=.16 /><stop offset=1 stop-color="#000" stop-opacity=.5 /></linearGradient>'
add('shaft',64,16,svg(64,16,f'<defs>{ST}</defs><rect x=1 y=1 width=62 height=14 rx=3 fill="url(#st)" stroke="{OUT}" stroke-width=1.4 />'),[8,6,8,6],2)
add('collar',16,48,svg(16,48,f'<defs>{ST}</defs><rect x=1.5 y=1.5 width=13 height=45 rx=3 fill="url(#st)" stroke="{OUT}" stroke-width=2 />'),[6,8,6,8],2)
add('disc',32,80,svg(32,80,f'<defs>{SD}</defs><rect x=1.5 y=1.5 width=29 height=77 rx=6 fill="#fff"/><rect x=1.5 y=1.5 width=29 height=77 rx=6 fill="url(#sd)"/><path d="M8 7V73" stroke="#fff" stroke-width=2.4 stroke-linecap=round opacity=.75 /><rect x=1.5 y=1.5 width=29 height=77 rx=6 fill="none" stroke="{OUT}" stroke-width=3 />'),[12,12,12,12],2)
def rough(w,s): return f'<filter id=ch filterUnits="userSpaceOnUse" x="-20" y="-20" width="320" height="260"><feTurbulence type="fractalNoise" baseFrequency="{w}" numOctaves=2 seed={s} result=n /><feDisplacementMap in=SourceGraphic in2=n scale=3 /></filter>'
add('ghost',32,80,svg(32,80,f'<defs>{rough(.12,4)}</defs><rect x=3 y=3 width=26 height=74 rx=6 fill="#0008"/><rect x=3 y=3 width=26 height=74 rx=6 fill="none" stroke="#F6F3EA" stroke-width=3 stroke-dasharray="8 6" filter="url(#ch)"/>'),None,2)
# shaker bottle: back, water (cut by a clipping frame), wave, front
cup="M7 26H55L49 97H13Z"
add('shaker_back',93,150,svg(93,150,'<path d="M5 25H57L50 99H12Z" fill="#101a22" fill-opacity=.62 />',"0 0 62 100"))
add('shaker_water',93,150,svg(93,150,f'<defs><linearGradient id=w x1=0 x2=1 y1=0 y2=0><stop offset=0 stop-color="#5aa9f2"/><stop offset=.3 stop-color="#4a9ff0"/><stop offset=1 stop-color="#2c7fd6"/></linearGradient></defs><path d="{cup}" fill="url(#w)"/>',"0 0 62 100"))
add('shaker_wave',80,12,svg(80,12,'<path d="M0 5q10 -7 20 0t20 0t20 0t20 0v7H0Z" fill="#a8d8ff"/>'),None,0)
add('shaker_front',93,150,svg(93,150,f'<path d="M13 27H20L23 95H18Z" fill="#fff" opacity=.32 /><path d="M5 25H57L50 99H12Z" fill="none" stroke="{OUT}" stroke-width=3.4 stroke-linejoin=round />'+''.join(f'<path d="M{43-i*.6} {y}h8" stroke="#fff" stroke-opacity=.85 stroke-width=2 />' for i,y in enumerate((44,58,72,86)))+f'<rect x=2 y=12 width=58 height=15 rx=3 fill="#c8323a" stroke="{OUT}" stroke-width=2.8 /><path d="M6 16H56" stroke="#fff" stroke-opacity=.45 stroke-width=2 /><path d="M12 19v5M18 19v5M24 19v5M30 19v5M36 19v5M42 19v5M48 19v5" stroke="#0005" stroke-width=1.6 /><rect x=30 y=2 width=20 height=11 rx=3 fill="#2b2f33" stroke="{OUT}" stroke-width=2.8 />',"0 0 62 100"))
# chalk
for i,p in enumerate(("M8 5Q5 34 9 67","M8 5Q12 36 7 67")):
    add(f'tally{i+1}',16,72,svg(16,72,f'<defs>{rough(.18,i+2)}</defs><path d="{p}" stroke="#fff" stroke-width=7.5 stroke-linecap=round fill=none filter="url(#ch)"/>'),None,3)
add('tally_cross',92,56,svg(92,56,f'<defs>{rough(.16,8)}</defs><path d="M6 49Q44 32 86 7" stroke="#fff" stroke-width=7.5 stroke-linecap=round fill=none filter="url(#ch)"/>'),None,3)
add('dashes',256,8,svg(256,8,f'<defs>{rough(.15,5)}</defs><path d="M4 4H254" stroke="#F6F3EA" stroke-width=5 stroke-dasharray="14 9" filter="url(#ch)"/>'),None,3)
r=random.Random(5)
add('puff',96,96,svg(96,96,f'<defs><filter id=b><feGaussianBlur stdDeviation=5 /></filter>{rough(.06,3)}</defs><g filter="url(#b)" fill="#fff" opacity=.8>'+''.join(f'<circle cx={48+math.cos(a)*q:.0f} cy={48+math.sin(a)*q:.0f} r={r.uniform(7,14):.0f} />' for a,q in ((i*.62,r.uniform(6,28)) for i in range(11)))+'</g>'),None,0)
# height chart
t='<rect x=1 y=1 width=58 height=598 rx=4 fill="#E0A92C" stroke="#0b0c0d" stroke-width=2.4 /><path d="M4 3V597" stroke="#fff" stroke-opacity=.4 stroke-width=2 />'
for i in range(25): y=12+i*24; t+=f'<path d="M58 {y}h{-(34 if i%6==0 else 22 if i%3==0 else 14)}" stroke="#17181a" stroke-width={3.4 if i%6==0 else 2.2} />'
add('ruler',60,600,f'<div style="filter:drop-shadow(0 3px 3px #000a)">{svg(60,600,t)}</div>')
# coach's clipboard: wood, paper, ruled lines (tiled), the metal clip
add('board',160,160,'<div style="width:160px;height:160px;filter:drop-shadow(0 7px 8px #000b)"><div style="width:100%;height:100%;border-radius:13px;background:repeating-linear-gradient(92deg,#0000 0 9px,#00000012 9px 11px,#0000 11px 17px,#ffffff0a 17px 18px),linear-gradient(#8f5f37,#6d4325);border:2px solid #2a190d;box-shadow:inset 0 2px 0 #ffffff48,inset 0 -5px 0 #0005"></div></div>',[40,40,40,40],20)
add('paper',160,160,'<div style="width:160px;height:160px;background:linear-gradient(#f6f1e2,#ebe2cc);box-shadow:0 2px 4px #0009"></div>',[20,20,20,20],8)
add('lines',64,34,'<div style="width:64px;height:34px;background:linear-gradient(#0000 32.6px,#3a70b04a 32.6px)"></div>',None,0)
add('clip',160,62,f'<div style="filter:drop-shadow(0 3px 3px #000b)">{svg(160,62,chr(60)+"defs"+chr(62)+"<linearGradient id=m x1=0 x2=0 y1=0 y2=1><stop offset=0 stop-color=#d3d9de /><stop offset=.5 stop-color=#a4adb5 /><stop offset=1 stop-color=#78828b /></linearGradient></defs><path d=\"M56 22a24 20 0 0 1 48 0h40q10 0 10 10v18q0 8-8 8H14q-8 0-8-8V32q0-10 10-10Z\" fill=\"url(#m)\" stroke=\"#0b0c0d\" stroke-width=3 /><path d=\"M16 28h128\" stroke=\"#fff\" stroke-width=2.6 opacity=.75 /><path d=\"M16 52h128\" stroke=\"#0004\" stroke-width=3 /><circle cx=80 cy=19 r=8 fill=\"#33383d\" stroke=\"#0b0c0d\" stroke-width=2 />")}</div>')
add('photo',96,96,'<div style="width:96px;height:96px;background:linear-gradient(#fffef9,#f6f2e6);box-shadow:0 3px 5px #0009,inset 0 0 0 1px #0002"></div>',[16,16,16,16],10)
# marker
add('cross',60,60,svg(60,60,f'<defs>{rough(.08,6)}</defs><path d="M13 13Q30 31 49 48M48 11Q30 28 12 49" stroke="#C8323A" stroke-width=9.5 stroke-linecap=round fill=none filter="url(#ch)"/>'),None,2)
add('circle',200,190,svg(200,190,f'<defs>{rough(.03,9)}</defs><path d="M30 22C92 -6 188 6 193 88C197 176 110 187 60 182C6 174 -4 60 48 14" stroke="#C8323A" stroke-width=6.5 fill=none stroke-linecap=round filter="url(#ch)"/>'),None,4)
add('dot',44,44,svg(44,44,f'<circle cx=22 cy=23.5 r=20 fill="#0008"/><circle cx=22 cy=22 r=20 fill="#fff" stroke="{OUT}" stroke-width=2.4 /><path d="M23.5 9L22.4 25" stroke="#C8202A" stroke-width=6.4 stroke-linecap=round /><circle cx=21.6 cy=33.4 r=3.7 fill="#C8202A"/>'),None,2)
add('peg',20,68,svg(20,68,f'<rect x=2 y=2 width=16 height=64 rx=4 fill="{OUT}"/><rect x=3 y=3 width=14 height=62 rx=3.4 fill="#C8323A" stroke="#fff" stroke-width=3 />'),None,2)
# ---- one page, one shot, cut into files
W=1400; x=y=rowh=10; pos={}; html=''
for n,(w,h,b,sl,pad) in P.items():
    bw,bh=w+2*pad,h+2*pad
    if x+bw+10>W: x=10; y+=rowh+10; rowh=0
    pos[n]=(x,y,bw,bh); html+=f'<div style="position:absolute;left:{x+pad}px;top:{y+pad}px">{b}</div>'.replace('id=ch',f'id=ch{n}').replace('#ch)',f'#ch{n})').replace('id=st ',f'id=st{n} ').replace('#st)',f'#st{n})').replace('id=sd ',f'id=sd{n} ').replace('#sd)',f'#sd{n})')
    x+=bw+10; rowh=max(rowh,bh)
H=y+rowh+10
open('_a.html','w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><body style="margin:0;background:transparent">{html}')
subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--default-background-color=00000000','--force-device-scale-factor=2',f'--window-size={W},{H}',f'--screenshot={D}/_a.png',f'--user-data-dir={os.environ["TEMP"]}/ih_kit',f'file:///{D.replace("+","%2B").replace(" ","%20")}/_a.html'],capture_output=True,timeout=50)
A=Image.open('_a.png').convert('RGBA'); info={}
for n,(X,Y,bw,bh) in pos.items():
    c=A.crop((X*2,Y*2,(X+bw)*2,(Y+bh)*2))
    if max(c.size)>1024: k=1024/max(c.size); c=c.resize((round(c.width*k),round(c.height*k)),Image.LANCZOS)
    c.save(n+'.png'); w,h,_,sl,pad=P[n]; info[n]=dict(w=w,h=h,pad=pad,px=c.size,slice=sl)
json.dump(info,open('pieces.json','w'),indent=1)
bg=Image.new('RGBA',A.size,(92,86,80,255)); bg.alpha_composite(A); bg.convert('RGB').resize((A.width//2,A.height//2)).save('preview.jpg',quality=88)
os.remove('_a.html'); os.remove('_a.png'); print(len(P),A.size)
