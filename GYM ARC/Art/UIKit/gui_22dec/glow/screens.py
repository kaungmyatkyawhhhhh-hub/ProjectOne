# look E on every screen, PC (1220x745) + phone (844x390). python screens.py [names]
import subprocess,os,sys
from concurrent.futures import ThreadPoolExecutor
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/");os.chdir(D);I='../modern/icons/'
C=dict(chest='#ff5a4a',legs='#4aa3ff',back='#a878ff',core='#ffc23d',shoulders='#ff8a3a',arms='#3ddc97',ember='#ff8a3a',grey='#9aa4b5')
CSS='''@font-face{font-family:M;font-weight:900;src:url(../ironhouse/Montserrat-Black.ttf)}@font-face{font-family:M;font-weight:700;src:url(../ironhouse/Montserrat-Bold.ttf)}
*{box-sizing:border-box;margin:0}body{width:var(--W);height:var(--H);overflow:hidden;font-family:M;font-weight:900;color:#fff;position:relative;background:#0a0b0e}.a{position:absolute}.r{display:flex;align-items:center}
.c{position:absolute;border:2px solid #ffffff24;background:linear-gradient(160deg,#23262ee6,#101216f2);box-shadow:inset 0 1px 0 #ffffff1c,0 8px 20px #0007}.sh{text-shadow:0 2px 6px #000,0 0 2px #000a}'''
def pos(x,y,w,h,right=0,bottom=0): return f'{"right" if right else "left"}:{x}px;{"bottom" if bottom else "top"}:{y}px;width:{w}px;height:{h}px'
def glass(x,y,w,h,inner='',c=None,hot=0,r=16,al='4d',**k):
    glow=f'<div class=a style="inset:0;border-radius:{r-2}px;overflow:hidden"><div class=a style="right:-10%;top:-40%;width:75%;height:170%;background:radial-gradient(circle,{c}{"70" if hot else "38"},#0000 68%)"></div></div>' if c else ''
    return f'<div class=c style="{pos(x,y,w,h,**k)};border-radius:{r}px;{f"border-color:{c}{chr(102)*2 if hot else al}" if c else ""}{f";box-shadow:0 0 24px {c}66,inset 0 1px 0 #ffffff26" if hot else ""}">{glow}{inner}</div>'
def bar(w,h,p,c,x=''): return f'<div style="width:{w};height:{h}px;border-radius:{h}px;background:#000a;{x}"><div style="width:{p}%;height:100%;border-radius:{h}px;background:{c}"></div></div>'
def ic(n,s,x=''): return f'<img src={I}{n}.svg style="width:{s}px;height:{s}px;{x}">'
def btn(x,y,w,h,t,fs,c=('#45e08a','#17ab5c','#0b7a3f'),**k): return f'<div class=a style="{pos(x,y,w,h,**k)};border-radius:{min(16,h*.26)}px;background:linear-gradient({c[0]},{c[1]});box-shadow:inset 0 2px 0 #ffffff70,inset 0 -4px 0 {c[2]},0 8px 18px #0009;display:grid;place-items:center;font-size:{fs}px;text-shadow:0 2px 3px #0006">{t}</div>'
RED=('#ff6a62','#d92c3e','#97172a')
RB=''.join(f'<div class=a style="left:{14+k*52}px;top:8px;width:44px;height:44px;border-radius:50%;background:#101114c0"></div>' for k in range(2))
def tile(x,y,s,n,t,c,d=0,**k):
    pic=f'<img class=a src=m_body_v.png style="left:50%;transform:translateX(-50%);top:{s*.10}px;height:{s*.56}px">' if n=='body' else ic(n,s*.5,f'position:absolute;left:{s*.25-2}px;top:{s*.11}px')
    return glass(x,y,s,s,pic+f'<div class="a" style="left:0;right:0;bottom:{s*.07}px;text-align:center;font-size:{max(13,s*.185)}px">{t}</div>'+(f'<div class=a style="right:-9px;top:-9px;min-width:25px;height:25px;border-radius:25px;background:#ff3d4f;font-size:15px;line-height:25px;text-align:center;box-shadow:0 2px 5px #000a">1</div>' if d else ''),c,r=16,al='66',**k)
def walk(pc):
    s=1 if pc else .8;b='<div class=a style="inset:0;background:linear-gradient(190deg,#0009,#0000 34%)"></div>'+RB
    b+=glass(130,8 if pc else 9,300 if pc else 236,46 if pc else 42,f'<div class="r" style="height:100%;padding:0 {14*s}px;justify-content:space-between;font-size:{22 if pc else 17.5}px"><span class=r style="gap:7px">{ic("coin",28*s)}251,200</span><span class=r style="gap:7px">{ic("exp",28*s)}93K</span></div>',r=23)
    T=[('shop','Shop',C['chest'],0),('body','Body',C['back'],0),('items','Items',C['legs'],0),('more','More',C['grey'],1)]
    for k,t in enumerate(T): b+=tile(24,196+k*98,88,*t) if pc else tile(22+(k%2)*78,66+(k//2)*78,70,*t)
    w,h=(330,132) if pc else (244,98);y=14 if pc else 9;f=16 if pc else 13
    B=''.join(f'<span class=r style="gap:4px">{ic(i,f*1.3)}{t}</span>' for i,t in (('coin','2.25x'),('zap','1.12x'),('flame','Legs 2x')))
    b+=glass(24 if pc else 16,y,w,h,f'<div class=a style="left:{8*s}px;top:0;bottom:{40*s if pc else 33}px;width:{88*s}px;overflow:hidden"><img src=hero.png style="width:{96*s}px;margin:{7*s}px 0 0 {-3*s}px"></div><div class=a style="left:{104*s}px;right:{18*s}px;top:{12*s}px"><div class=r style="justify-content:space-between"><span style="font-size:{18 if pc else 14}px;line-height:1.05">Next<br>spurt</span><span style="font-size:{46 if pc else 35}px;line-height:1;letter-spacing:-1.5px">89%</span></div>{bar("100%",10*s,89,C["ember"],f"margin-top:{7*s}px")}</div><div class=r style="position:absolute;left:0;right:0;bottom:0;height:{36*s if pc else 30}px;border-radius:0 0 14px 14px;background:#0006;justify-content:space-around;padding:0 {8*s}px;font-size:{f}px">{B}</div>',C['ember'],right=1)
    b+=tile((24+w+14) if pc else (16+w+10),y,88 if pc else 70,'gift','Xmas',C['chest'],1,right=1)
    if not pc: b+='<div class=a style="left:48px;bottom:22px;width:104px;height:104px;border-radius:50%;border:3px solid #fff5;background:#0002"><i class=a style="left:29px;top:29px;width:40px;height:40px;border-radius:50%;background:#fff6"></i></div><div class=a style="right:34px;bottom:28px;width:78px;height:78px;border-radius:50%;border:3px solid #fff5;background:#0003"></div>'
    return b
def lift(pc):
    s=1 if pc else .76;b='<div class=a style="inset:0;background:linear-gradient(0deg,#000b,#0000 34%)"></div>'+RB
    m=24 if pc else 16
    b+=glass(m,m if pc else 12,310*s,108*s,f'{ic("zap",58*s,f"position:absolute;left:{12*s}px;top:{12*s}px")}<div class=a style="left:{80*s}px;right:{18*s}px;top:{10*s}px"><div class=r style="justify-content:space-between"><span style="font-size:{max(15,19*s)}px">Stamina</span><span style="font-size:{38*s}px;line-height:1;letter-spacing:-1px">82</span></div>{bar("100%",11*s,82,C["legs"],f"margin-top:{5*s}px")}</div><div class=r style="position:absolute;left:{18*s}px;right:{18*s}px;bottom:{9*s}px;gap:{8*s}px;font-size:{max(12.5,15*s)}px">{ic("flame",20*s)}Pump<div style="flex:1">{bar("100%",7*s,21,C["ember"])}</div>21%</div>',C['legs'],bottom=1)
    b+=glass(m,(m+108+12) if pc else 102,136 if pc else 112,46 if pc else 44,f'<div class=r style="height:100%;padding:0 12px;gap:8px;font-size:{18 if pc else 15}px">{ic("timer",26 if pc else 22)}Auto</div>',r=14,bottom=1)
    w=330 if pc else 226
    b+=f'<div class=a style="left:{"51%" if pc else "52.4%"};margin-left:{-w/2}px;bottom:{(m+8) if pc else 18}px;width:{w}px"><div class=sh style="text-align:center;font-size:{27 if pc else 20}px;margin-bottom:{11*s}px">Tap on <span style="color:#45e08a">green</span></div><div style="position:relative;height:{30*s}px;border-radius:{15*s}px;background:#101216f0;border:2px solid #ffffff50;box-shadow:0 6px 16px #000a"><i class=a style="left:46%;width:40%;top:0;bottom:0;background:#ffc23d;border-radius:4px"></i><i class=a style="left:56%;width:20%;top:0;bottom:0;background:#45e08a;box-shadow:0 0 18px #45e08a"></i><i class=a style="left:22%;width:{10*s}px;top:{-10*s}px;bottom:{-10*s}px;border-radius:6px;background:#fff;box-shadow:0 0 0 3px #101216"></i></div></div>'
    b+=f'<div class="a r sh" style="right:{m+6}px;bottom:{(m+70) if pc else 66}px;align-items:flex-end;gap:{9*s}px"><span style="font-size:{170*s}px;line-height:.8;letter-spacing:-4px">2</span><span style="font-size:{30*s}px">reps</span></div>'
    b+=glass(m,m if pc else 12,290*s,58*s if pc else 46,f'<div class=a style="left:{20*s}px;top:0;bottom:0;display:grid;place-items:center;font-size:{28 if pc else 20}px">315 lb</div>'+btn(5,5,116*s,(58*s if pc else 46)-14,'Change',18 if pc else 15,('#ffa75c','#f0701c','#a8450a'),right=1),C['ember'],right=1,bottom=1)
    b+=f'<div class="a sh" style="left:58%;top:{25 if pc else 21}%;font-size:{42*s}px;color:#ffd257">+$1,240</div>'+btn(m,14 if pc else 10,116 if pc else 96,48 if pc else 44,'Stop',22 if pc else 18,RED,right=1)
    return b
def phys(pc):   # phone only; PC is gen.py
    b='''<div class=a style="inset:0;background:radial-gradient(ellipse 230px 250px at 50% 46%,#ff8a3a38,#0000 75%),radial-gradient(ellipse at 50% 45%,#0000 35%,#000b)"></div>'''
    b+='<div class=a style="left:291px;top:58px;width:262px;height:262px;border-radius:50%;border:2.500px solid #ff9a52;background:radial-gradient(circle,#17191e 58%,#26282f 59%,#1b1d23 86%,#3a3d46 88%,#22242a);box-shadow:0 0 26px #ff7a2ecc"></div><img class=a src=hero.png style="left:304px;top:42px;height:294px;filter:drop-shadow(0 8px 9px #000a)">'
    b+='<div class="a sh" style="left:24px;top:13px;font-size:26px">My Body <span style="font-size:19px;color:#ffb37a;margin-left:8px">5&prime;7.2&Prime;</span></div>'
    b+=glass(76,8,262,44,'<div class=r style="height:100%;padding:3px;font-size:14px;justify-content:space-between"><span style="background:#fff;color:#14161a;border-radius:9px;padding:9px 14px">Muscles</span><span style="padding:0 13px;color:#c3c8d2">Glow</span><span style="padding:0 15px;color:#c3c8d2">Lifts</span></div>',r=13,right=1)
    b+=btn(20,8,44,44,'<svg width=18 height=18><path d="M3 3L15 15M15 3L3 15" stroke="#fff" stroke-width=3.600 stroke-linecap=round /></svg>',18,RED,right=1)
    for i,(k,v) in enumerate((('chest',38),('core',71),('arms',89),('back',66),('shoulders',80),('legs',52))):
        hot=k=='chest';h=98;w=236
        b+=glass(24 if i<3 else 20,64+i%3*106,w,h,f'<img class=a src=m_{k}.png style="right:0;bottom:22px;height:{h-28}px;width:{118 if k=='shoulders' else 142}px;object-fit:contain;object-position:right bottom;-webkit-mask:linear-gradient(90deg,#0000,#000 14%,#000 88%,#0000),linear-gradient(#0000,#000 9%,#000 86%,#0000);-webkit-mask-composite:source-in"><div class=a style="left:13px;top:9px;font-size:15.500px">{k.capitalize()}</div><div class=a style="left:12px;top:27px;font-size:31px;line-height:1;letter-spacing:-1px">{v}</div>'+(f'<div class=a style="left:12px;top:56px;font-size:11.500px;line-height:1;background:{C[k]};border-radius:5px;padding:2px 6px">Train next</div>' if hot else '')+f'<div class=a style="left:13px;right:13px;bottom:9px">{bar("100%",7,v,C[k])}</div>',C[k],hot,r=14,right=i>2)
    return b+btn(302,10,240,50,'Train chest',22,bottom=1)
def page(n):
    k,dv=n[2:].split('_');pc=dv=='pc';W,H=(1220,745) if pc else (844,390)
    f=dict(walk='walk' if pc else 'walkph',lift='lift',phys='walkph')[k];st='inset:-20px;filter:blur(7px) brightness(.42) saturate(.8)' if k=='phys' else 'inset:0'
    open(n+'.html','w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>{CSS}</style><body style="--W:{W}px;--H:{H}px"><div class=a style="background:url(../ironhouse/{f}.jpg) {"center" if pc else "top"}/cover;{st}"></div>{globals()[k](pc)}')
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--force-device-scale-factor={1.5 if pc else 2}',f'--window-size={W},{H}',f'--screenshot={D}/{n}.png',f'--user-data-dir={os.environ["TEMP"]}/mg_{n}',f'file:///{D}/{n}.html'],capture_output=True,timeout=40);os.remove(n+'.html')
if __name__=='__main__':
    from PIL import Image,ImageDraw,ImageFont
    i=Image.open('m_back.png');i.crop((84,22,i.width-84,276)).save('m_body_v.png')
    with ThreadPoolExecutor(2) as ex: list(ex.map(page,sys.argv[1:] or ['E_walk_pc','E_lift_pc','E_phys_ph','E_walk_ph','E_lift_ph']))
    if os.path.exists('E_phys.png'): os.replace('E_phys.png','E_phys_pc.png')
    F=ImageFont.truetype('../ironhouse/Montserrat-Black.ttf',34);w=960;S=Image.new('RGB',(1980,1870),(14,15,18));d=ImageDraw.Draw(S)
    for k,(dv,t) in enumerate((('pc','PC'),('ph','PHONE'))):
        d.text((20+k*980,16),t,font=F,fill='#fff');y=66
        for a in('phys','walk','lift'):
            i=Image.open(f'E_{a}_{dv}.png').convert('RGB');i=i.resize((w,i.height*w//i.width),Image.LANCZOS);S.paste(i,(20+k*980,y));y+=i.height+12
    S.save('../../../../Progress/2026-12-23 GUI look E - full set, PC and phone.jpg',quality=91)
