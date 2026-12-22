# look E "GLOW": calm dark glass, one soft glow per card, 3D muscles, character in the middle. python gen.py
import subprocess,os
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/");os.chdir(D)
C=dict(chest='#ff5a4a',legs='#4aa3ff',back='#a878ff',core='#ffc23d',shoulders='#ff8a3a',arms='#3ddc97')
def card(x,y,k,v,w=302,h=166):
    c=C[k];hot=k=='chest'
    return f'''<div class=c style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;border-color:{c}{'ff' if hot else '4d'};{f'box-shadow:0 0 26px {c}66,inset 0 1px 0 #ffffff26' if hot else ''}">
<div class=a style="inset:0;border-radius:15px;overflow:hidden"><div class=a style="right:-30px;top:-46px;width:236px;height:236px;background:radial-gradient(circle,{c}{'70' if hot else '3c'},#0000 68%)"></div>
<img class=a src=m_{k}.png style="right:0;bottom:30px;height:{h-36}px;width:{206 if k!='legs' else 186}px;object-fit:contain;object-position:right bottom;-webkit-mask:linear-gradient(90deg,#0000,#000 14%,#000 88%,#0000),linear-gradient(#0000,#000 9%,#000 86%,#0000);-webkit-mask-composite:source-in"></div>
<div class=a style="left:18px;top:15px;font-size:19px">{k.capitalize()}</div><div class=a style="left:17px;top:38px;font-size:44px;line-height:1;letter-spacing:-1.5px">{v}</div>
{f'<div class=a style="left:18px;top:91px;font-size:14px;color:#fff;background:{c};border-radius:6px;padding:4px 9px">Train next</div>' if hot else ''}
<div class=a style="left:18px;right:18px;bottom:15px;height:9px;border-radius:9px;background:#000a"><div style="width:{v}%;height:100%;border-radius:9px;background:{c}"></div></div></div>'''
b=''.join(card(34,118+i*182,k,v) for i,(k,v) in enumerate((('chest',38),('core',71),('arms',89))))+''.join(card(884,118+i*182,k,v) for i,(k,v) in enumerate((('back',66),('shoulders',80),('legs',52))))
ticks=''.join(f'<i class=a style="right:0;top:{t}px;width:{22 if n%4==0 else 11}px;height:2px;background:#ffffff{"b0" if n%4==0 else "50"}"></i>' for n,t in enumerate(range(0,481,20)))
html=f'''<!doctype html><meta charset=utf-8><style>@font-face{{font-family:M;font-weight:900;src:url(../ironhouse/Montserrat-Black.ttf)}}@font-face{{font-family:M;font-weight:700;src:url(../ironhouse/Montserrat-Bold.ttf)}}
*{{box-sizing:border-box;margin:0}}body{{width:1220px;height:745px;overflow:hidden;font-family:M;font-weight:900;color:#fff;position:relative;background:#0a0b0e}}.a{{position:absolute}}
.c{{position:absolute;border-radius:16px;border:2px solid;background:linear-gradient(160deg,#23262edb,#101216ee);box-shadow:inset 0 1px 0 #ffffff1c,0 8px 20px #0007}}</style><body>
<div class=a style="inset:-24px;background:url(../ironhouse/walk.jpg) center/cover;filter:blur(8px) brightness(.42) saturate(.8)"></div>
<div class=a style="inset:0;background:radial-gradient(ellipse 420px 460px at 50% 46%,#ff8a3a38,#0000 75%),radial-gradient(ellipse at 50% 45%,#0000 35%,#000b)"></div>
<svg class=a style="left:350px;top:70px" width=520 height=520 viewBox="-260 -260 520 520"><defs><linearGradient id=p x1=0 y1=0 x2=1 y2=1><stop stop-color="#4b505b"/><stop offset=.45 stop-color="#1b1d23"/><stop offset=1 stop-color="#33363f"/></linearGradient><filter id=g x=-20% y=-20% width=140% height=140%><feGaussianBlur stdDeviation=9 /></filter><path id=t d="M-168 0A168 168 0 0 1 168 0"/><path id=u d="M-190 0A190 190 0 0 0 190 0"/></defs>
<circle r=236 fill=none stroke="#ff7a2e" stroke-width=12 filter="url(#g)" opacity=.9 /><circle r=232 fill="url(#p)"/><circle r=232 fill=none stroke="#ff9a52" stroke-width=3 /><circle r=206 fill="#14161a"/><circle r=206 fill=none stroke="#ffffff18" stroke-width=2 /><circle r=140 fill="url(#p)"/><circle r=136 fill="#17191e"/>
</svg>
<div class=a style="left:400px;top:606px;width:420px;height:64px;border-radius:50%;background:radial-gradient(ellipse,#ff8a3a90,#ff8a3a22 55%,#0000 72%)"></div>
<div class=a style="left:474px;top:622px;width:272px;height:30px;border-radius:50%;background:#000b;filter:blur(7px)"></div>
<img class=a src=hero.png style="left:383px;top:76px;height:564px;filter:drop-shadow(0 12px 14px #000a)">
<div class=a style="left:350px;top:150px;width:24px;height:482px;border-right:2px solid #ffffff60">{ticks}</div>
<div class=a style="left:344px;top:92px;font-size:34px;letter-spacing:-1px;text-shadow:0 2px 8px #000">5&prime;7.2&Prime;</div>
<div class=a style="left:34px;top:32px;font-size:40px;letter-spacing:-1px">My Body</div>
<div class="a c" style="right:98px;top:32px;height:50px;border-color:#ffffff24;border-radius:13px;display:flex;align-items:center;padding:5px;font-size:16px;gap:2px"><span style="background:#fff;color:#14161a;border-radius:9px;padding:9px 17px">Muscles</span><span style="padding:9px 15px;color:#c3c8d2">Glow</span><span style="padding:9px 15px;color:#c3c8d2">Lifts</span></div>
<div class=a style="right:34px;top:32px;width:50px;height:50px;border-radius:13px;background:linear-gradient(#ff5a5a,#d92c3e);box-shadow:inset 0 1px 0 #fff6,0 6px 14px #0008;display:grid;place-items:center"><svg width=20 height=20><path d="M3 3L17 17M17 3L3 17" stroke="#fff" stroke-width=4 stroke-linecap=round /></svg></div>
{b}
<div class=a style="left:430px;top:658px;width:360px;height:66px;border-radius:16px;background:linear-gradient(#45e08a,#17ab5c);box-shadow:inset 0 2px 0 #ffffff70,inset 0 -4px 0 #0b7a3f,0 0 26px #2fd47a55,0 8px 18px #0009;display:grid;place-items:center;font-size:29px;text-shadow:0 2px 3px #0006">Train chest</div>'''
open('E.html','w',encoding='utf-8').write(html)
subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files','--force-device-scale-factor=1.5','--window-size=1220,745',f'--screenshot={D}/E_phys_pc.png',f'--user-data-dir={os.environ["TEMP"]}/mg_E',f'file:///{D}/E.html'],capture_output=True,timeout=40);os.remove('E.html')
