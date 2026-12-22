# same five buttons, four styles, on the real gym picture. python sheet.py
import os,subprocess,re
from PIL import Image,ImageDraw,ImageFont
D=os.path.dirname(os.path.abspath(__file__)).replace('\\','/');os.chdir(D);T=open('../ten/ten.py',encoding='utf-8').read();exec(T[T.index("OUT="):T.index("N=[")]);CSS=next(l for l in T.splitlines() if l.startswith('CSS='))[5:-1]
GL='background:linear-gradient(160deg,#23262ef0,#101216f7);box-shadow:inset 0 1px 0 #ffffff24,0 8px 20px #0008'
K=[('Shop','shop','#ff4a5c'),('Body','back','#9a5cff'),('Auras','aura','#27b8ff'),('Gifts','gift','#2fd673'),('More','more','#ffa02e')]
OLD=[('../modern/icons/shop.svg','#ff6167','#d8253f'),('../glow/m_body_v.png','#a974ff','#6b31e4'),('../glow/kit/i_flame.png','#3cc3e8','#0f7fae'),('../modern/icons/gift.svg','#4fe08a','#169a55'),('../modern/icons/more.svg','#ffb63d','#ef7d0c')]
def im(s,x,y,w,e=''): return f'<img class=a src={s} style="left:{x}px;top:{y}px;width:{w}px;height:{w}px;object-fit:contain;{e}">'
def tx(t,x,y,w,fs,st=SH): return f'<div class=a style="left:{x}px;top:{y}px;width:{w}px;text-align:center;font-size:{fs}px;{st}">{t}</div>'
def bd(x,y): return f'<div class=a style="left:{x}px;top:{y}px;width:28px;height:28px;border-radius:50%;background:#ff2f45;border:2px solid #fff;font-size:16px;line-height:24px;text-align:center">1</div>'
def bx(x,y,w,h,c,i=''): return f'<div class=a style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;{c}">{i}</div>'
SHD='filter:drop-shadow(0 5px 5px #000a)'
def now(): return ''.join(bx(26,150+i*102,92,92,f'border-radius:16px;background:linear-gradient(165deg,{a},{z});box-shadow:inset 0 2px 0 #ffffff55,0 6px 14px #0008')+im(s,50,158+i*102,44)+tx(K[i][0],26,214+i*102,92,18) for i,(s,a,z) in enumerate(OLD))+bd(102,449)
def glass(): return ''.join(bx(26,150+i*106,96,90,f'border-radius:18px;border:2px solid {c}88;overflow:hidden;{GL}',f'<div class=a style="left:-10px;right:-10px;top:-18px;height:88px;background:radial-gradient(closest-side,{c}aa,{c}00)"></div>')+im(k+'.png',36,132+i*106,76,SHD)+tx(n,20,208+i*106,108,19,OUT) for i,(n,k,c) in enumerate(K))+bd(106,459)
def free(): return ''.join(im(k+'.png',30,138+i*108,84,'filter:drop-shadow(0 0 1.5px #0b0d12) drop-shadow(0 0 1.5px #0b0d12) drop-shadow(0 6px 6px #000b)')+tx(n,16,214+i*108,112,20,OUT) for i,(n,k,c) in enumerate(K))+bd(100,454)
def pops(): return ''.join(bx(26,158+i*106,96,80,f'border-radius:20px;background:linear-gradient({c},color-mix(in srgb,{c} 62%,#000));border:3px solid #12151c;box-shadow:inset 0 2px 0 #ffffff66,0 5px 0 #12151c')+im(k+'.png',35,128+i*106,78,'filter:drop-shadow(0 0 1.5px #0b0d12) drop-shadow(0 4px 3px #0008)')+tx(n,18,205+i*106,112,20,OUT) for i,(n,k,c) in enumerate(K))+bd(106,457)
TOP=bx(268,12,230,50,f'border-radius:16px;border:2px solid #ffffff24;{GL}','<div class=r style="height:100%;padding:0 14px;gap:9px;font-size:22px"><img src=../modern/icons/coin.svg width=30>251,200</div>')+bx(508,12,258,50,f'border-radius:16px;border:2px solid #4aa3ff66;{GL}','<div class=r style="height:100%;padding:0 12px 0 6px;gap:10px"><img src=../glow/m_legs.png style="width:44px;height:40px;object-fit:contain"><div style="flex:1"><div style="font-size:18px">Squat Rack</div><div style="font-size:12px;color:#c9d2df">Do 3 reps</div></div></div>')
V=[('now','NOW',now),('a','A  Dark glass, 3D icon',glass),('b','B  3D icon, no box',free),('c','C  Colour, 3D icon',pops)]
for k,_,f in V:
    open(k+'.html','w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>{CSS}</style><body><div class=a style="inset:0;background:url(../round3/hall_real_v4719.png) center/cover"></div>{TOP}{f()}')
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files','--window-size=1220,745',f'--screenshot={D}/{k}_full.png',f'--user-data-dir={os.environ["TEMP"]}/mg_btn',f'file:///{D}/{k}.html'],capture_output=True,timeout=40);os.remove(k+'.html')
ft=ImageFont.truetype('../ironhouse/Montserrat-Black.ttf',26);W=430;S=Image.new('RGB',(4*(W+20)+20,1130),(16,19,24));d=ImageDraw.Draw(S)
for i,(k,n,_) in enumerate(V): S.paste(Image.open(k+'_full.png').convert('RGB').crop((0,110,258,735)).resize((W,1042)),(20+i*(W+20),68));d.text((24+i*(W+20),20),n,font=ft,fill='#fff')
S.save('sheet.jpg',quality=92)
