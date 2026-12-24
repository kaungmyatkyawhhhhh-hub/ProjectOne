import subprocess,sys,os,math
from concurrent.futures import ThreadPoolExecutor
R=os.getcwd().replace('\\','/')
SV='svj2_c.png' if os.path.exists('svj2_c.png') else 'svj_c.png'
F=''.join(f'@font-face{{font-family:B;font-weight:{w};src:url(BuilderSans-{n}.otf)}}' for w,n in((500,'Medium'),(700,'Bold'),(800,'ExtraBold')))
rays=lambda c,n=18:'repeating-conic-gradient(from 0deg at 50% 46%,'+c+f' 0 {180/n}deg,transparent {180/n}deg {360/n}deg)'
CSS=F+'''@font-face{font-family:X;src:url(BuilderExtended-Bold.otf)}
*{box-sizing:border-box;margin:0}body{font-family:B;font-weight:800;color:#fff;position:relative;overflow:hidden;background:#0a0c12}
.a{position:absolute}.scr{position:absolute;inset:0;background:center/cover}
.o{paint-order:stroke fill;-webkit-text-stroke:var(--s) #07080c;line-height:1}.g{color:#ffc93f}.c{color:#62e892}
.win{position:absolute;filter:drop-shadow(0 calc(var(--k)*3) 0 #0007)}
.body{position:absolute;inset:0;background:#07080c;clip-path:polygon(0 0,100% 0,98.6% 100%,1.4% 100%)}
.body:before{content:"";position:absolute;inset:var(--k);background:radial-gradient(circle at 50% 50%,#ffffff14 0 28%,transparent 30%) 0 0/calc(var(--k)*5) calc(var(--k)*5),linear-gradient(180deg,#262b3a,#161922 55%,#0e1017);clip-path:polygon(0 0,100% 0,98.6% 100%,1.4% 100%)}
.body:after{content:"";position:absolute;inset:var(--k);background:linear-gradient(115deg,transparent 58%,#ffffff0d 58% 66%,transparent 66% 69%,#ffffff0d 69% 71%,transparent 71%)}
.band{position:absolute;background:#07080c;clip-path:polygon(0 0,100% 0,calc(100% - var(--sk)) 100%,var(--si) 100%)}
.band>div{position:absolute;inset:var(--k);background:linear-gradient(105deg,transparent 60%,#fff5 60% 66%,transparent 66% 69%,#fff5 69% 71%,transparent 71%),linear-gradient(180deg,#ffe58c,#ffc12e 52%,#f0930f);clip-path:polygon(0 0,100% 0,calc(100% - var(--sk)) 100%,var(--si) 100%);display:flex;align-items:center;color:#17120a}
.x{position:absolute;background:linear-gradient(180deg,#ff6b6b,#e02a35 55%,#a81420);border:var(--k) solid #07080c;display:flex;align-items:center;justify-content:center;transform:rotate(4deg)}
.cd{position:absolute;border:var(--k) solid #07080c;box-shadow:inset 0 0 0 calc(var(--k)*.55) #ffffff2b;overflow:visible}
.cd .bg{position:absolute;inset:0;overflow:hidden}.cd .bg:before{content:"";position:absolute;inset:-40%;background:var(--r);-webkit-mask:radial-gradient(closest-side,#000 20%,transparent 92%)}
.car{position:absolute;filter:drop-shadow(0 0 1px #07080c) drop-shadow(0 calc(var(--k)*2.5) calc(var(--k)*1.5) #000a)}
.bt{display:flex;align-items:center;justify-content:center;border:var(--k) solid #07080c;background:linear-gradient(180deg,#ffe58c,#ffc12e 50%,#ee8f0c);box-shadow:inset 0 calc(var(--k)*.6) 0 #fff8,inset 0 calc(var(--k)*-1.1) 0 #a85a00aa;color:#17120a;line-height:1}
.dk{background:linear-gradient(180deg,#3a4054,#1c202c 50%,#0f1118);color:#ffc93f;box-shadow:inset 0 calc(var(--k)*.6) 0 #ffffff40,inset 0 calc(var(--k)*-1.1) 0 #0008}
.rb{position:absolute;transform:rotate(-6deg);background:linear-gradient(180deg,#ff6b6b,#e02a35 55%,#b81824);border:calc(var(--k)*.8) solid #07080c;white-space:nowrap;line-height:1}
.plate{background:linear-gradient(180deg,#24262c,#0c0d10);border:calc(var(--k)*1.1) solid #f3f3ef;outline:calc(var(--k)*.8) solid #07080c;border-radius:calc(var(--k)*2.4);text-align:center;line-height:1;display:flex;flex-direction:column;align-items:center;justify-content:center}
.tile{position:relative;border:var(--k) solid #07080c;background:linear-gradient(180deg,#3a4054,#1c202c 55%,#0f1118);box-shadow:inset 0 0 0 calc(var(--k)*.55) #ffffff2b}
.bar{border:calc(var(--k)*.8) solid #07080c;background:#1b1f2b;overflow:hidden}.bar i{display:block;height:100%;background:linear-gradient(180deg,#ffe58c,#ffc12e 50%,#ee8f0c)}
'''
I={'Cars':'M5 11l2-5.200A2.800 2.800 0 0 1 9.600 4h4.800A2.800 2.800 0 0 1 17 5.800L19 11a2.500 2.500 0 0 1 2 2.500V20h-4v-2H7v2H3v-6.500A2.500 2.500 0 0 1 5 11zm2.300 0h9.400l-1.500-4.200a.9.9 0 0 0-.8-.6H9.600a.9.9 0 0 0-.8.600zM5.500 13.500v2h3v-2zm10 0v2h3v-2z','Jobs':'M8 6V4.500A1.500 1.500 0 0 1 9.500 3h5A1.500 1.500 0 0 1 16 4.500V6h4a1 1 0 0 1 1 1v5.500l-7 1.500v-1h-4v1l-7-1.500V7a1 1 0 0 1 1-1zm2 0h4V5h-4zM3 14.500l7 1.500v1h4v-1l7-1.500V20a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z','Shop':'M2 3h3.500l.8 3H22l-2.500 9H8l-3-10H2zM9 17.500a2 2 0 1 1 0 4 2 2 0 0 1 0-4zm9 0a2 2 0 1 1 0 4 2 2 0 0 1 0-4z','Menu':'M3 5h18v3.200H3zm0 5.400h18v3.200H3zM3 15.800h18V19H3z'}
def shop(p):
    k=2.5 if p else 5; W,H=(792,352) if p else (1400,770)
    q=lambda a,b:b if p else a
    pad=q(34,16);top=q(104,48);bh=q(286,132);gy=q(44,20);cy=top+bh+gy;ch=H-cy-q(30,13);g=q(16,8);iw=W-2*pad-q(10,6);cw=(iw-3*g)/4;x0=pad+q(5,3)
    T=lambda s,f,cl='',st=None:f'<div class="o {cl}" style="--s:{st or q(9,5)}px;font-size:{f}px">{s}</div>'
    ban=f'''<div class=cd style="left:{x0}px;top:{top}px;width:{iw}px;height:{bh}px;background:linear-gradient(180deg,#ffd75e,#f7a51b 60%,#d9780a)"><div class=bg style="--r:{rays('#fff3',16)};"></div>
<img class=car src=ae_c.png style="height:{bh*1.2:.0f}px;right:{q(252,146)}px;bottom:{q(-22,-10)}px">
<div class=a style="left:{q(30,14)}px;top:{q(30,13)}px">{T('Starter Pack',q(60,31),'',q(11,6))}<div style="height:{q(16,7)}px"></div>{T('$50,000 + a car',q(42,20),'c',q(10,6))}<div style="height:{q(14,6)}px"></div>{T('Pick 1 of 3 starter cars',q(25,13),'',q(5.5,3))}</div>
<div class="bt dk a" style="right:{q(26,12)}px;bottom:{q(26,12)}px;width:{q(230,128)}px;height:{q(88,46)}px;font-size:{q(42,22)}px">R$ 49</div>
<div class="rb o" style="--s:0;right:{q(20,8)}px;top:{q(26,10)}px;font-size:{q(25,12.5)}px;padding:{q('9px 16px 7px','4px 8px 3px')}">ONLY ONCE</div></div>'''
    def cd(i,col,img,big,n,d,pr,r):
        return f'''<div class=cd style="left:{x0+i*(cw+g):.1f}px;top:{cy}px;width:{cw:.1f}px;height:{ch}px;background:linear-gradient(180deg,{col})"><div class=bg style="--r:{rays(r,14)}"></div>{img}{f'<div class="a o g" style="--s:{q(12,7)}px;left:{q(14,7)}px;top:{q(-22,-10)}px;font-size:{q(78,38)}px">{big}</div>' if big else ''}
<div class=a style="left:0;right:0;bottom:{q(78,50)}px;text-align:center">{T(n,q(33,17.5),'',q(9,5))}<div style="height:{q(5,2)}px"></div>{T(d,q(19,11.5),'',q(4.5,2.6))}</div>
<div class="bt a" style="left:{q(12,6)}px;right:{q(12,6)}px;bottom:{q(12,6)}px;height:{q(58,40)}px;font-size:{q(32,19)}px">R$ {pr}</div></div>'''
    im=lambda f,w,b,x=0:f'<img class=car src={f} style="width:{w}%;left:{(100-w)/2+x}%;bottom:{b}%">'
    pl=f'<div class="plate a" style="left:14%;width:72%;top:{q(-24,-10)}px;height:{q(120,54)}px"><div style="font-size:{q(22,10)}px">YGN-6</div><div style="font-family:X;font-size:{q(68,30)}px">VIP</div></div>'
    cs=cd(0,'#4b3a1d,#17130d',im(SV,96,q(47,51),4),'2X','2x Cash','Driving, cut-ups, jobs','499','#ffc93f2e')+cd(1,'#5a1f26,#180c10',im('taxi_c.png',q(66,50),q(47,56),q(13,20)),'2X','Double Pay','From every job','499','#ff8a8a2b')+cd(2,'#3d4252,#12141b',pl,'','VIP','VIP parking, +10% cut-ups','399','#ffffff24')+cd(3,'#1d3c72,#0c1322',im('r34.png',96,q(47,51),4),'+1','Garage Space','At your house','49','#86b8ff2e')
    tb=f'<div class=band style="--sk:{q(38,18)}px;--si:{q(14,7)}px;left:{q(-22,-8)}px;top:{q(-22,-8)}px;width:{q(560,270)}px;height:{q(98,46)}px"><div style="padding-left:{q(44,20)}px;font-size:{q(56,27)}px;line-height:1">SHOP</div></div>'
    cash=f'<div class="a o c" style="--s:{q(9,5)}px;right:{q(112,60)}px;top:{q(32,13)}px;font-size:{q(42,21)}px">$50,011,100</div>'
    x=f'<div class=x style="right:{q(-20,-8)}px;top:{q(-20,-8)}px;width:{q(86,46)}px;height:{q(86,46)}px;font-size:{q(48,25)}px">✕</div>'
    tilt='' if p else 'transform:perspective(2300px) rotateY(-4deg) rotateX(1.5deg)'
    return f'<body style="--k:{k}px"><div class=scr style="background-image:url(night.jpg);filter:blur({q(7,4)}px) brightness(.9);inset:-20px"></div><div class=win style="left:{q(100,26)}px;top:{q(74,22)}px;width:{W}px;height:{H}px;{tilt}"><div class=body></div>{tb}{cash}{ban}{cs}{x}</div>'
import finals;LOGO=[finals.WIN()[0],finals.words_only()[0]]
LOGO=[l.replace('<svg ','<svg style="display:block" ') for l in LOGO]
def menu(p):
    k=2.5 if p else 5;q=lambda a,b:b if p else a
    li='';h=q(74,43);w=q(420,218)
    for i,n in enumerate(('DRIVE','CARS','JOBS','HOUSES','SHOP')):
        on=i==0;W=w*(1.14 if on else 1);HH=h*(1.12 if on else 1)
        inn=f'<div style="padding-left:{q(34,17)}px;font-size:{HH*.5:.0f}px;line-height:1;{"" if on else "background:linear-gradient(105deg,transparent 60%,#ffffff12 60% 66%,transparent 66% 69%,#ffffff12 69% 71%,transparent 71%),linear-gradient(180deg,#3a4054,#1c202c 55%,#0f1118);color:#fff"}">{n}</div>'
        li+=f'<div style="position:relative;height:{HH:.0f}px;margin-bottom:{q(9,5)}px"><div class=band style="--sk:{q(34,18)}px;--si:0px;left:0;top:0;width:{W:.0f}px;height:{HH:.0f}px">{inn}</div>'+(f'<div class="rb" style="left:{W-q(60,32):.0f}px;top:{q(-10,-5)}px;font-size:{q(26,14)}px;padding:{q("6px 13px 4px","3px 7px 2px")}">1</div>' if n=='JOBS' else '')+'</div>'
    ft=''.join(f'<span class=o style="--s:{q(7,4)}px;line-height:{q(40,30)}px">{x}</span>' for x in('Map','Goals','Settings'))
    m=q(80,22)
    return f'''<body style="--k:{k}px"><div class=scr style="background-image:linear-gradient(90deg,#07080dbb,#07080d00 50%),url(night.jpg);background-size:cover,110%;background-position:0 0,0% 92%;filter:brightness(1.4)"></div>
<div class=a style="left:{m}px;top:{q(48,10)}px;{"" if p else "transform:perspective(1500px) rotateY(7deg);transform-origin:0 50%"}"><div style="width:{q(420,206)}px;margin:{q(-34,-4)}px 0 {q(8,4)}px {q(-6,-4)}px">{LOGO[1 if p else 0]}</div>{li}<div style="display:flex;gap:{q(36,20)}px;font-size:{q(28,15)}px;margin-top:{q(18,2)}px">{ft}</div></div>
<div class="a o" style="--s:{q(9,5)}px;right:{m}px;top:{q(52,14)}px;text-align:right;font-size:{q(46,23)}px"><span class=c>$50,011,100</span><div style="font-size:{q(27,14)}px;margin-top:{q(10,5)}px">Level 61</div></div>
<div class=a style="right:{m}px;bottom:{q(46,16)}px;text-align:right"><div class=o style="--s:{q(9,5)}px;font-size:{q(38,20)}px">Enfurecido LB834</div><div style="display:inline-flex;margin-top:{q(12,6)}px;border:{k*.8}px solid #07080c;font-size:{q(26,14)}px;line-height:1.35"><b style="background:linear-gradient(180deg,#7d8dff,#3b4ce0);padding:0 .5em">R</b><b style="background:#14161e;padding:0 .5em">841</b></div></div>'''
def gauge(D,sp,rev):
    pt=lambda a,r:(100+r*math.cos(math.radians(a)),100+r*math.sin(math.radians(a)));A=lambda k:140+260*k/9
    arc=lambda a,b,c,w:f'<path d="M{pt(a,82)[0]:.1f} {pt(a,82)[1]:.1f}A82 82 0 {int(b-a>180)} 1 {pt(b,82)[0]:.1f} {pt(b,82)[1]:.1f}" fill=none stroke="{c}" stroke-width={w} />'
    o=[f'<svg width={D} height={D} viewBox="-4 -4 208 208" style="display:block"><defs><linearGradient id=d x2=0 y2=1><stop stop-color="#3a4054"/><stop offset=.55 stop-color="#1c202c"/><stop offset=1 stop-color="#0f1118"/></linearGradient><linearGradient id=y x2=0 y2=1><stop stop-color="#ffe58c"/><stop offset=1 stop-color="#ee8f0c"/></linearGradient></defs><circle cx=100 cy=100 r=99 fill="url(#d)" stroke="#07080c" stroke-width=5 />',arc(138,402,'#07080c',17),arc(140,A(7.6),'#454d63',11),arc(A(7.6),400,'#c42633',11),arc(140,A(rev),'url(#y)',11)]
    for k in range(10):
        x,y=pt(A(k),62);o.append(f'<text x={x:.1f} y={y+5:.1f} text-anchor=middle font-family=B font-weight=800 font-size=16 fill="{"#ff7078" if k>7 else "#e4e8f2"}">{k}</text>')
    tx=lambda y,s,f,t,c:f'<text x=100 y={y} text-anchor=middle font-family={f} font-weight=800 font-size={s} fill="{c}" stroke="#07080c" stroke-width=7 paint-order=stroke stroke-linejoin=round>{t}</text>'
    return ''.join(o)+tx(117,54,'X',sp,'#fff')+tx(138,17,'B','MPH','#e4e8f2')+tx(182,34,'X','4','#ffc93f')+'</svg>'
def hud(p):
    k=2.5 if p else 5;q=lambda a,b:b if p else a;m=q(36,14);z=q(92,52)
    tl=''.join(f'<div class=tile style="width:{z}px;height:{z}px"><svg class=a style="left:50%;top:{q(-10,-5) if n!='Menu' else q(2,1)}px;transform:translateX(-50%);overflow:visible" width={q(66,36) if n!='Menu' else q(56,30)} height={q(66,36) if n!='Menu' else q(56,30)} viewBox="0 0 24 24"><defs><linearGradient id=i x2=0 y2=1><stop stop-color="#fff"/><stop offset=1 stop-color="#ffc12e"/></linearGradient></defs><path d="{I[n]}" fill="#07080c" stroke="#07080c" stroke-width=2.600 stroke-linejoin=round /><path fill-rule=evenodd fill="url(#i)" d="{I[n]}"/></svg><div class="o a" style="--s:{q(7,4.5)}px;left:-10px;right:-10px;text-align:center;bottom:{q(5,3)}px;font-size:{q(23,14)}px">{n}</div>{f"""<div class=rb style="right:{q(-14,-7)}px;top:{q(-12,-6)}px;font-size:{q(22,12)}px;padding:{q("5px 10px 3px","2px 6px 1px")}">1</div>""" if n=="Jobs" else ""}</div>' for n in I)
    left=f'<div class=a style="left:{m}px;top:{m+q(6,3)}px;display:flex;flex-direction:{q("column","row")};gap:{q(24,9)}px">{tl}</div>'
    D=q(218,96)
    mp=f'<div class=a style="right:{m}px;top:{m}px;width:{D}px;height:{D}px;border-radius:50%;border:{k}px solid #07080c;box-shadow:inset 0 0 0 {k*.6}px #ffffff55;background:url(map.svg) center/cover"></div>'
    goal=f'<div class=a style="right:{m}px;top:{m+D+q(16,7)}px;text-align:right"><div class=o style="--s:{q(6,3.6)}px;font-size:{q(26,14)}px">Get a medal at a speed trap</div><div class="o c" style="--s:{q(7,4.5)}px;font-size:{q(30,16)}px;margin-top:{q(7,3)}px">+$1,200</div></div>'
    cash=f'<div class=a style="left:{m}px;{q("bottom:38px","top:80px")}"><div class="o c" style="--s:{q(10,5.5)}px;font-size:{q(50,24)}px">$50,011,100</div><div style="display:flex;align-items:center;gap:{q(12,6)}px;margin-top:{q(12,5)}px"><div class=o style="--s:{q(7,4.5)}px;font-size:{q(26,14)}px">Level 61</div><div class=bar style="width:{q(230,96)}px;height:{q(26,13)}px"><i style="width:61%"></i></div></div></div>'
    ga=f'<div class=a style="{q("right:32px;bottom:28px","right:198px;bottom:8px")}">{gauge(q(290,118),72,4.6)}</div>'
    pd=''
    if p:
        t=lambda s,c,b='':f'<div class="tile" style="position:absolute;{s};display:flex;align-items:center;justify-content:center;font-size:17px;{b}">{c}</div>'
        ar=lambda d:f'<svg width=40 viewBox="0 0 24 24"><path d="{d}" fill="#fff" stroke="#07080c" stroke-width=2.500 paint-order=stroke /></svg>'
        w=lambda s:f'<span class=o style="--s:4.5px">{s}</span>'
        pd=t('left:16px;bottom:14px;width:82px;height:78px',ar('M16 4v16L6 12z'))+t('left:106px;bottom:14px;width:82px;height:78px',ar('M8 4v16l10-8z'))+t('right:102px;bottom:14px;width:84px;height:78px',w('BRAKE'),'background:linear-gradient(180deg,#ff6b6b,#d32833 55%,#8e1019)')+t('right:16px;bottom:14px;width:78px;height:112px',w('GAS'),'background:linear-gradient(180deg,#7df0a6,#2bb765 55%,#12703a)')
    return f'<body style="--k:{k}px"><div class=scr style="background-image:url(road.jpg);background-position:50% 100%"></div>{left}{mp}{goal}{cash}{ga}{pd}'
J=[(n+('_ph' if p else ''),f(p),*((844,390,2) if p else (1600,900,1.25))) for n,f in(('hud',hud),('menu',menu),('shop',shop)) for p in(0,1)]
def go(j):
    n,h,w,ht,s=j;open(n+'.html','w',encoding='utf-8').write('<!doctype html><meta charset=utf-8><style>'+CSS+f'body{{width:{w}px;height:{ht}px}}</style>'+h)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--user-data-dir={R}/prof_{n}',f'--force-device-scale-factor={s}',f'--window-size={w},{ht}','--virtual-time-budget=2500',f'--screenshot={R}/{n}.png',f'file:///{R}/{n}.html'],capture_output=True,timeout=40)
A=sys.argv[1:]
with ThreadPoolExecutor(3) as e:list(e.map(go,[j for j in J if not A or j[0] in A]))
from PIL import Image
o=Image.new('RGB',(1085,1520),'#444')
for i,n in enumerate(('hud_ph','menu_ph','shop_ph')):
    if os.path.exists(n+'.png'):o.paste(Image.open(n+'.png').convert('RGB').resize((1085,501)),(0,i*509))
o.save('ph.jpg',quality=90)
