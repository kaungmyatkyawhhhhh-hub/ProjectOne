# D = the mix: B's colour cards + A's slanted shapes and huge numbers. python mix.py [names]
import subprocess,os,sys
from concurrent.futures import ThreadPoolExecutor
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/");os.chdir(D);S='../ironhouse/'
CSS='''@font-face{font-family:M;font-weight:900;src:url(../ironhouse/Montserrat-Black.ttf)}@font-face{font-family:M;font-weight:700;src:url(../ironhouse/Montserrat-Bold.ttf)}
*{box-sizing:border-box;margin:0}body{width:var(--W);height:var(--H);overflow:hidden;font-family:M;font-weight:900;color:#fff;position:relative;background:#111}
.a{position:absolute}.r{display:flex;align-items:center}.i{font-style:italic}.sh{text-shadow:0 2px 5px #000a,0 0 2px #0008}.bg{position:absolute;background-size:cover}'''
C=dict(CHEST=('#ff4d4d','#d11a3c'),LEGS=('#2f9bff','#1656d6'),BACK=('#9a5cff','#6420d8'),CORE=('#ffb81f','#ee8200'),SHOULDERS=('#ff7a29','#e24a00'),ARMS=('#25cf82','#079a5c'),DARK=('#343b49','#1a1f2a'),GO=('#3ee07f','#0db257'))
g=lambda k:f'linear-gradient(165deg,{C[k][0]},{C[k][1]})'
NM=dict(muscles_alt='body',inventory='items',menu='more',o_dumbbell='exp',o_zap='zap',o_flame='flame',o_timer='timer')
def im(f,s,x=''): return f'<img src=icons/{NM.get(f,f)}.svg style="width:{s}px;height:{s}px;object-fit:contain;{x}">'
def slab(x,y,w,h,bg,inner='',k=-8,rad=7,st='',right=0,bottom=0):
    "slanted shape; what is inside stays straight"
    return f'<div class=a style="{"right" if right else "left"}:{x}px;{"bottom" if bottom else "top"}:{y}px;width:{w}px;height:{h}px;{st}"><div class=a style="inset:0;transform:skewX({k}deg);border-radius:{rad}px;background:{bg};box-shadow:0 5px 12px #0008;overflow:hidden"><div class=a style="right:-12%;top:-20%;width:42%;height:150%;background:#ffffff1c;transform:skewX(-14deg)"></div></div>{inner}</div>'
def dot(s,x,y,t='1'): return f'<div class=a style="right:{x}px;top:{y}px;min-width:{s}px;height:{s}px;border-radius:{s}px;background:#fff;color:#e0182f;font:900 {s*.68}px/{s}px M;text-align:center;box-shadow:0 2px 5px #0009">{t}</div>'
# clean stand-in figure, front or back, one muscle lit
P=dict(HEAD='<rect x=76 y=8 width=48 height=48 rx=12 />',NECK='<path d="M84 54h32l14 16H70Z"/>',
 SHOULDERS='<path d="M66 66Q34 62 28 92Q27 106 36 110L62 98Z"/><path d="M134 66Q166 62 172 92Q173 106 164 110L138 98Z"/>',
 CHEST='<path d="M98 72H72Q62 78 64 100Q74 118 98 110Z"/><path d="M102 72H128Q138 78 136 100Q126 118 102 110Z"/>',
 CORE='<path d="M68 114Q84 120 98 114V126H69Z"/><path d="M132 114Q116 120 102 114V126H131Z"/><path d="M70 130H98V143H72Z"/><path d="M130 130H102V143H128Z"/><path d="M73 147H98V161H76Z"/><path d="M127 147H102V161H124Z"/>',
 ARMS='<path d="M34 114L58 104Q66 124 58 142L34 144Q24 128 34 114Z"/><path d="M166 114L142 104Q134 124 142 142L166 144Q176 128 166 114Z"/><path d="M33 149L58 147Q58 166 54 178H36Q29 164 33 149Z"/><path d="M167 149L142 147Q142 166 146 178H164Q171 164 167 149Z"/>',
 HANDS='<rect x=33 y=182 width=24 height=22 rx=7 /><rect x=143 y=182 width=24 height=22 rx=7 />',HIPS='<path d="M74 165H126L132 180H68Z"/>',
 LEGS='<path d="M66 184H98V232H70Q58 206 66 184Z"/><path d="M134 184H102V232H130Q142 206 134 184Z"/><path d="M69 237H98V278H72Q62 256 69 237Z"/><path d="M131 237H102V278H128Q138 256 131 237Z"/>',
 FEET='<path d="M70 282H98V300H62Q60 288 70 282Z"/><path d="M130 282H102V300H138Q140 288 130 282Z"/>')
BACKP='<path d="M98 70H72Q60 80 62 104L98 124Z"/><path d="M102 70H128Q140 80 138 104L102 124Z"/><path d="M62 109L98 129V161H76Q64 132 62 109Z"/><path d="M138 109L102 129V161H124Q136 132 138 109Z"/>'
def body(w,hot,box,dim='#00000059',lit='#fff',st=''):
    back=hot=='BACK';o=''
    for n,p in P.items():
        if back and n in('CHEST','CORE'): continue
        o+=f'<g fill="{lit if n==hot else dim}">{p}</g>'
    if back: o+=f'<g fill="{lit}">{BACKP}</g>'
    elif hot: o+='<g fill="#fff"><circle cx=91 cy=29 r=3.2 /><circle cx=109 cy=29 r=3.2 /></g><path d="M91 39q9 7 18 0" stroke="#fff" stroke-width=3 fill=none stroke-linecap=round />'
    x,y,W,H=box;return f'<svg width={w} height={w*H/W:.1f} viewBox="{x} {y} {W} {H}" style="display:block;overflow:visible;{st}">{o}</svg>'
BX=dict(CHEST=(22,2,156,128),ARMS=(14,52,172,142),LEGS=(30,162,140,142),BACK=(22,2,156,164),SHOULDERS=(18,2,164,128),CORE=(28,58,144,118))
ML=[('CHEST',38),('LEGS',52),('BACK',66),('CORE',71),('SHOULDERS',80),('ARMS',89)]
def hero(w):   # big stand-in with a light rim
    b='';box='0 0 200 306'
    allp=''.join(P.values())
    return f'<svg width={w} height={w*1.53:.0f} viewBox="{box}" style="display:block;overflow:visible"><defs><linearGradient id=hb x1=0 y1=0 x2=1 y2=1><stop stop-color="#4a5468"/><stop offset=1 stop-color="#161a24"/></linearGradient></defs><g fill="#0005" transform="translate(9 7)">{allp}</g><g stroke="#fff" stroke-width=7 stroke-linejoin=round fill="#fff">{allp}</g><g fill="url(#hb)" stroke="#10131b" stroke-width=1>{allp}</g><g fill="#fff"><circle cx=91 cy=29 r=3.4 /><circle cx=109 cy=29 r=3.4 /></g><path d="M91 39q9 7 18 0" stroke="#fff" stroke-width=3 fill=none stroke-linecap=round /></svg>'
def bar(w,h,p,c='#fff',t='#0006',n=0):
    if n: return f'<div class=r style="gap:{max(2,h*.18)}px;width:{w};height:{h}px;transform:skewX(-14deg)">'+''.join(f'<i style="flex:1;height:100%;border-radius:2px;background:{c if k<round(p*n/100) else t}"></i>' for k in range(n))+'</div>'
    return f'<div style="width:{w};height:{h}px;transform:skewX(-14deg);border-radius:3px;background:{t};overflow:hidden"><div style="width:{p}%;height:100%;background:{c}"></div></div>'
RB=''.join(f'<div class=a style="left:{14+k*52}px;top:8px;width:44px;height:44px;border-radius:50%;background:#101114c0"></div>' for k in range(2))
def big(t,fs,c1='#fff',c2='#ffd9b0'): return f'<span class=i style="font-size:{fs}px;line-height:.9;letter-spacing:{-fs*.05}px;padding-right:{fs*.17}px;margin-right:{-fs*.07}px;display:inline-block;background:linear-gradient({c1} 45%,{c2});-webkit-background-clip:text;color:transparent;text-shadow:none;filter:drop-shadow(0 {fs*.04}px {fs*.04}px #000b)">{t}</span>'
def tile(x,y,s,ic,t,k,d=0): return slab(x,y,s,s*.86,g(k),f'{im(ic,s*.8,f"position:absolute;left:{s*.1}px;top:{-s*.2}px;filter:drop-shadow(0 4px 3px #0007)")}<div class="a sh" style="left:-8px;right:-8px;bottom:{s*.05}px;text-align:center;font-size:{s*.2 if len(t)<7 else s*.17}px">{t}</div>{dot(s*.27,-s*.06,-s*.08) if d else ""}')
def walk(pc):
    s=1 if pc else .74;b=f'<div class=a style="inset:0;background:linear-gradient(200deg,#000b,#0000 32%),linear-gradient(90deg,#0008,#0000 18%)"></div>'+RB
    b+=f'<div class="a r i sh" style="left:{136}px;top:{10 if pc else 12}px;font-size:{32*s if pc else 25}px;gap:8px">{im("coin",40*s+(0 if pc else 4))}251,200{im("o_dumbbell",38*s+(0 if pc else 4),f"margin-left:{18*s}px")}<span>93K</span></div>'
    I=[('shop','SHOP','CHEST',0),('muscles_alt','BODY','BACK',0),('inventory','ITEMS','LEGS',0),('menu','MORE','DARK',1)]
    for k,(ic,t,c,d) in enumerate(I):
        b+=tile(26,188+k*106,96,ic,t,c,d) if pc else tile(20+(k%2)*84,84+(k//2)*80,72,ic,t,c,d)
    w,h=(372,98) if pc else (268,70);x,y=(26,14) if pc else (18,8)
    b+=slab(x,y,w,h,g('ARMS'),f'<div class=a style="left:{18*s}px;bottom:0;width:{84*s}px;height:{h+14*s}px;overflow:hidden">{body(84*s,"SHOULDERS",(22,2,156,220),dim="#ffffff",lit="#ffffff")}</div><div class=a style="left:{122*s}px;right:{24*s}px;top:{8*s}px"><div class=r style="justify-content:space-between"><div class=sh style="font-size:{max(15,20*s)}px;line-height:1.05">NEXT<br>SPURT</div>{big("89%",58*s,"#fff","#d9ffe9")}</div><div style="height:{7*s}px"></div>{bar("100%",16*s,89,n=10)}</div>',right=1)
    b+=slab(x+w+22*s,y+14*s,84*s,72*s,g('CHEST'),f'{im("gift",72*s,f"position:absolute;left:{6*s}px;top:{-16*s}px;filter:drop-shadow(0 4px 3px #0007)")}<div class="a sh" style="left:0;right:0;bottom:{3*s}px;text-align:center;font-size:{max(13,16*s)}px">XMAS</div>{dot(24*s+2,-6*s,-8*s)}',right=1)
    f=max(14,18*s);b+=f'<div class="a r sh" style="right:{x+6}px;top:{y+h+10*s}px;gap:{14*s}px;font-size:{f}px;background:#0d1018c0;padding:{4*s}px {12*s}px;border-radius:7px">'+''.join(f'<span class=r style="gap:4px">{im(i,f*1.5)}{t}</span>' for i,t in (('coin','2.25x'),('o_zap','1.12x'),('o_flame','LEGS 2x')))+'</div>'
    if not pc: b+='<div class=a style="left:48px;bottom:22px;width:104px;height:104px;border-radius:50%;border:3px solid #fff5;background:#0002"><i class=a style="left:30px;top:30px;width:40px;height:40px;border-radius:50%;background:#fff6"></i></div><div class=a style="right:34px;bottom:28px;width:78px;height:78px;border-radius:50%;border:3px solid #fff5;background:#0003"></div>'
    return b
def lift(pc):
    s=1 if pc else .72;b='<div class=a style="inset:0;background:linear-gradient(0deg,#000c,#0000 36%)"></div>'+RB
    b+=slab(28,18*s,300*s,96*s,g('LEGS'),f'{im("o_zap",104*s,f"position:absolute;left:{-4*s}px;top:{-22*s}px;filter:drop-shadow(0 4px 3px #0007)")}<div class=a style="left:{98*s}px;right:{22*s}px;top:{8*s}px"><div class=r style="justify-content:space-between"><span class=sh style="font-size:{max(14,20*s)}px">STAMINA</span>{big("82",50*s,"#fff","#cfe6ff")}</div>{bar("100%",17*s,76,n=10)}</div>',bottom=1)
    b+=slab(344*s+(0 if pc else 8),18*s,120*s,68*s,g('CORE'),f'{im("o_flame",60*s,f"position:absolute;left:{-2*s}px;top:{-14*s}px;filter:drop-shadow(0 3px 3px #0007)")}<div class="a sh i" style="right:{12*s}px;top:{8*s}px;font-size:{28*s}px">21%</div><div class="a sh" style="left:0;right:0;bottom:{4*s}px;text-align:center;font-size:{max(13,16*s)}px">PUMP</div>',bottom=1)
    b+=slab(32,(132 if pc else 98),152*s if pc else 120,42*s if pc else 34,g('DARK'),f'{im("o_timer",48*s,f"position:absolute;left:{-6*s}px;top:{-6*s}px")}<div class="a sh" style="left:{48*s}px;right:0;top:0;line-height:{42*s if pc else 34}px;font-size:{18*s if pc else 14}px">AUTO</div>',bottom=1)
    b+=f'<div class="a r sh" style="right:{38*s}px;bottom:{80*s}px;align-items:flex-end;gap:{8*s}px">{big("2",196*s,"#fff","#ff9a4a")}<span class=i style="font-size:{40*s}px;margin-bottom:{12*s}px">REPS</span></div>'
    b+=slab(30*s,18*s,300*s,56*s,'#fff',f'<div class="a i" style="left:{22*s}px;top:0;line-height:{56*s}px;font-size:{34*s}px;color:#161a24">315 LB</div>',right=1,bottom=1)+slab(30*s,18*s,116*s,56*s,g('SHOULDERS'),f'<div class="a sh" style="inset:0;line-height:{56*s}px;text-align:center;font-size:{max(14,18*s)}px">CHANGE</div>',right=1,bottom=1)
    w=330 if pc else 214;l='54.4%' if pc else '56.8%'
    b+=f'<div class=a style="left:{l};margin-left:{-w/2}px;bottom:{24*s}px;width:{w}px"><div class="i sh" style="text-align:center;font-size:{34*s}px;margin-bottom:{8*s}px;white-space:nowrap">TAP ON <span style="color:#4dff9a">GREEN!</span></div><div style="position:relative;height:{32*s}px;transform:skewX(-8deg);border-radius:6px;background:#0d1018e6;border:3px solid #fff"><i class=a style="left:46%;width:40%;top:0;bottom:0;background:#ffb81f"></i><i class=a style="left:56%;width:20%;top:0;bottom:0;background:#25e07f"></i><i class=a style="left:22%;width:{11*s}px;top:{-11*s}px;bottom:{-11*s}px;border-radius:3px;background:#fff;box-shadow:0 0 0 3px #0d1018"></i></div></div>'
    b+=f'<div class="a i sh" style="left:58%;top:{26 if pc else 22}%;font-size:{48*s}px;color:#ffd23f;transform:rotate(-5deg)">+$1,240</div>'+slab(28,16,126*s if pc else 100,50*s if pc else 42,g('CHEST'),f'<div class="a sh" style="inset:0;line-height:{50 if pc else 42}px;text-align:center;font-size:{24 if pc else 19}px">STOP</div>',right=1)
    return b
def phys(pc):
    W,H=(1220,745) if pc else (844,390);s=1 if pc else .58
    HW=400 if pc else 262
    b=f'<div class=a style="inset:0;background:#0c0f18d8"></div><div class=a style="left:{-120*s}px;top:-10px;width:{HW+60*s}px;height:{H+20}px;transform:skewX(-8deg);background:linear-gradient(165deg,#ff8a1f,#ff3d1f);box-shadow:0 0 30px #000a;border-right:{14*s}px solid #fff"></div>'
    b+=f'<div class="a i" style="left:{-6*s}px;top:{18*s}px;font-size:{250*s}px;line-height:.86;letter-spacing:{-16*s}px;color:#ffffff2e">5&prime;7</div>'
    hw=372*s if pc else 188;hx=(18 if pc else 22);hy=(62 if pc else 24);b+=f'<div class=a style="left:{hx}px;top:{hy}px">{hero(hw)}</div><div class=a style="left:{hx}px;top:{hy+hw*.40}px;width:{hw}px;text-align:center;font-size:{max(9.5,14*s)}px"><span style="background:#fff;color:#161a24;border-radius:4px;padding:4px 7px;white-space:nowrap">NEW BODY HERE</span></div>'
    b+=f'<div class="a" style="left:{20*s if pc else 14}px;bottom:{14*s}px">{big("5&prime;7.2&Prime;",84*s if pc else 52)}</div>'
    X=462 if pc else 296;R=W-X-(34 if pc else 20)
    b+=f'<div class="a i sh" style="left:{X}px;top:{20 if pc else 8}px;font-size:{54 if pc else 31}px;letter-spacing:-1px;white-space:nowrap">MY BODY</div><div class="a r" style="right:{100 if pc else 66}px;top:{30 if pc else 12}px;gap:{10*s}px">'+''.join(f'<div style="position:relative;padding:{12*s if pc else 8}px {20*s if pc else 11}px;font-size:{17 if pc else 13}px;color:{"#161a24" if k==0 else "#fff"}"><div class=a style="inset:0;transform:skewX(-8deg);border-radius:5px;background:{"#fff" if k==0 else "#ffffff24"}"></div><span style="position:relative">{t}</span></div>' for k,t in enumerate(('MUSCLES','GLOW','LIFTS')))+'</div>'
    q=50 if pc else 36;b+=slab(34 if pc else 18,28 if pc else 10,q,q,g('CHEST'),f'<div class=a style="inset:0;line-height:{q}px;text-align:center;font-size:{q*.52}px">✕</div>',right=1)
    gp=22 if pc else 14;cw=(R-2*gp)/3;ch=220 if pc else 116;y0=134 if pc else 66;rg=30 if pc else 18
    for k,(m,p) in enumerate(ML):
        x=X+(k%3)*(cw+gp);y=y0+(k//3)*(ch+rg);hot=k==0;fs=(25 if pc else 15) if len(m)<9 else (19 if pc else 12.5)
        bx=BX[m];ih=ch*.64+(18 if pc else 10);iw=min(ih*bx[2]/bx[3],cw*.74);ih=iw*bx[3]/bx[2]
        b+=slab(x,y,cw,ch,g(m),f'<div class=a style="left:{(cw-iw)/2 - (12 if pc else 8)}px;top:{ch*.60-ih}px;height:{ih}px;overflow:hidden;-webkit-mask:linear-gradient(#000 88%,#0000)">{body(iw,m,bx,dim=f"color-mix(in srgb,{C[m][1]},#000 30%)",st="filter:drop-shadow(0 4px 4px #0003)")}</div><div class=a style="left:{12*s if pc else 9}px;right:{22*s if pc else 13}px;bottom:{14*s if pc else 9}px"><div class=r style="justify-content:space-between;align-items:flex-end;margin-bottom:{7*s}px"><span class=sh style="font-size:{fs}px">{m}</span>{big(str(p),46*s if pc else 27)}</div>{bar("100%",14*s if pc else 8,p)}</div>',k=-6,st='z-index:1' if hot else '')
        if hot: b+=f'<div class=a style="left:{x-4}px;top:{y-6}px;width:{cw+8}px;height:{ch+10}px;transform:skewX(-6deg);border-radius:10px;border:{6 if pc else 4}px solid #fff;z-index:2;pointer-events:none"></div>'+slab(x+(4 if pc else 2),y-(20 if pc else 13),112 if pc else 72,30 if pc else 20,'#fff',f'<div class=a style="inset:0;line-height:{30 if pc else 20}px;text-align:center;font-size:{17 if pc else 12}px;color:#d11a3c">DO NEXT</div>',st='z-index:3')
    bh=80 if pc else 48;b+=slab(X-(18 if pc else 10),16 if pc else 10,R+4,bh,g('GO'),f'<div class="a i sh" style="inset:0;line-height:{bh}px;text-align:center;font-size:{44 if pc else 27}px">TRAIN CHEST &raquo;</div>',bottom=1)
    return b
def page(n):
    k,dv=n[2:].split('_');pc=dv=='pc';W,H=(1220,745) if pc else (844,390)
    f=dict(walk='walk' if pc else 'walkph',lift='lift',phys='phys')[k];st='inset:-20px;filter:blur(9px)' if k=='phys' else 'inset:0;background-position:'+('center' if pc else 'top')
    open(n+'.html','w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>{CSS}</style><body style="--W:{W}px;--H:{H}px"><div class=bg style="background-image:url({S}{f}.jpg);{st}"></div>{globals()[k](pc)}')
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--force-device-scale-factor={1 if pc else 1220/844:.4f}',f'--window-size={W},{H}',f'--screenshot={D}/{n}.png',f'--user-data-dir={os.environ["TEMP"]}/mg_{n}',f'file:///{D}/{n}.html'],capture_output=True,timeout=40);os.remove(n+'.html')
with ThreadPoolExecutor(2) as ex: list(ex.map(page,sys.argv[1:] or [f'D_{a}_{b}' for a in('phys','walk','lift') for b in('pc','ph')]))
from PIL import Image
for dv in('pc','ph'):
    I=[Image.open(f'D_{a}_{dv}.png').convert('RGB') for a in('phys','walk','lift')];h=I[0].height
    Z=Image.new('RGB',(I[0].width,h*3+20))
    for j,i in enumerate(I): Z.paste(i,(0,j*(h+10)))
    Z.save(f'mix_{dv}.jpg',quality=90)
