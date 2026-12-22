import os,sys,re,subprocess
D=os.path.dirname(os.path.abspath(__file__)).replace('\\','/');sys.path.insert(0,D+'/../glow');import screens as S
os.chdir(D);g0=S.glass
def glass(x,y,w,h,inner='',c=None,hot=0,r=16,al='4d',**k):   # tiles: full bright colour instead of a hint of it
    o=g0(x,y,w,h,inner,c,hot,r,al,**k)
    if al=='66' and c:
        d={'#ff5a4a':'#ff5a5f,#d6213f','#a878ff':'#a56bff,#6a2ee6','#4aa3ff':'#3fa2ff,#1763e0','#9aa4b5':'#59647a,#333b4d'}[c];o=o.replace('<div class=c style="',f'<div class=c style="background:linear-gradient(165deg,{d});border-color:#ffffff66;box-shadow:inset 0 2px 0 #ffffff66,inset 0 -4px 0 #0003,0 8px 16px #0008;',1).replace('38,#0000 68%','00,#0000 68%').replace(f'border-color:{c}66','')
    return o
S.glass=glass;h=S.walk(True).replace('src=hero.png','src=../glow/hero.png').replace('src=m_body_v.png','src=../glow/m_body_v.png').replace('251,200','251,200')
h=h.replace('Next<br>spurt','Next<br>growth!').replace('font-size:18px;line-height:1.05','font-size:17px;line-height:1.05')
def neon(x,y,t,c,fs,rot,sk=0): return f'<div class=a style="left:{x}px;top:{y}px;font-size:{fs}px;letter-spacing:1px;white-space:nowrap;transform:perspective(500px) rotateY({rot}deg) skewY({sk}deg);color:#fff;text-shadow:0 0 5px {c},0 0 14px {c},0 0 30px {c},0 0 50px {c};-webkit-text-stroke:1px {c}">{t}</div>'
b=neon(28,166,'LEG ZONE','#2f8dff',35,22,7)+neon(738,262,'ARM ZONE','#22d68a',25,-14,-5)
b+='<div class=a style="left:793px;top:148px;width:122px;height:122px;transform:rotate(45deg) scale(.78);border-radius:14px;background:linear-gradient(135deg,#35e89a,#0f9e5f);border:5px solid #fff;box-shadow:0 0 28px #22d68a"></div><div class="a sh" style="left:794px;top:176px;width:120px;text-align:center;font-size:19px;line-height:1.1">BICEPS<br><span style="font-size:26px;color:#fff36b">+25</span></div>'
b+='<div class=a style="left:770px;top:352px;background:#fff;color:#1a1f2a;border-radius:18px;padding:11px 17px;font-size:18px;line-height:1.15;box-shadow:0 8px 20px #0009;transform:rotate(-3deg)">Bet you can\'t<br>beat <span style="color:#ff3d4f">MY</span> arms!<div class=a style="right:26px;bottom:-11px;width:24px;height:24px;background:#fff;transform:rotate(45deg) skew(12deg,12deg)"></div></div>'
b+=''.join(f'<div class=a style="left:{x}px;top:{y}px;font-size:{f}px;color:#fff36b;transform:rotate({r}deg);-webkit-text-stroke:5px #1a1f2a;paint-order:stroke fill">{t}</div>' for x,y,f,r,t in((400,430,31,-9,'+12 STRENGTH'),(704,398,0,8,'')))
html=f'<!doctype html><meta charset=utf-8><style>{S.CSS}</style><body style="--W:1220px;--H:745px"><div class=a style="inset:0;background:url(hall_fun.jpg) center/cover"></div>{b}{h}'
open('f.html','w',encoding='utf-8').write(html);subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files','--force-device-scale-factor=1.5','--window-size=1220,745',f'--screenshot={D}/fun.png',f'--user-data-dir={os.environ["TEMP"]}/mg_fun',f'file:///{D}/f.html'],capture_output=True,timeout=40);os.remove('f.html')
from PIL import Image,ImageDraw,ImageFont
a=Image.open('../glow/E_walk_pc.png').convert('RGB');c=Image.open('fun.png').convert('RGB');w=1100;a,c=[i.resize((w,round(i.height*w/i.width)),1) for i in(a,c)];Z=Image.new('RGB',(2*w+60,a.height+80),(14,15,18));d=ImageDraw.Draw(Z);f=ImageFont.truetype('../ironhouse/Montserrat-Black.ttf',30)
d.text((20,18),'NOW',font=f,fill='#fff');d.text((w+40,18),'SAME GYM, MORE FUN',font=f,fill='#fff');Z.paste(a,(20,66));Z.paste(c,(w+40,66));Z.save('../../../../Progress/2026-12-23 More fun, now and new.jpg',quality=92)
