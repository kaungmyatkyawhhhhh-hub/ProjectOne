import subprocess,os,sys
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/")
CSS='''@font-face{font-family:M;font-weight:900;src:url(Montserrat-Black.ttf)}@font-face{font-family:M;font-weight:700;src:url(Montserrat-Bold.ttf)}@font-face{font-family:M;font-weight:500;src:url(Montserrat-Medium.ttf)}
*{box-sizing:border-box;margin:0}body{width:var(--W);height:var(--H);overflow:hidden;font-family:M;font-weight:700;color:#F4F5F1;position:relative;background:#111}
.bg{position:absolute;inset:0;background-size:cover}.a{position:absolute}
.p{--c:12px;position:relative;filter:drop-shadow(0 4px 5px #000a)}.a.p{position:absolute}
.p:before{content:"";position:absolute;inset:0;z-index:-2;background:linear-gradient(#59616a,#2b3036 40%,#0a0b0d);clip-path:polygon(0 0,100% 0,100% calc(100% - var(--c)),calc(100% - var(--c)) 100%,0 100%)}
.p:after{content:"";position:absolute;inset:2px;z-index:-1;background:linear-gradient(#3a4047,#272b30 26%,#1a1d21 68%,#121417);clip-path:polygon(0 0,100% 0,100% calc(100% - var(--c)),calc(100% - var(--c)) 100%,0 100%)}
.p{isolation:isolate}.em:before{background:linear-gradient(#ffc4ae,#8c3519)}.em:after{background:linear-gradient(#fd9a78,#f17852 45%,#dc5a35)}
.t{text-shadow:0 2px 0 #000b,0 0 3px #000}.row{display:flex;align-items:center}.k{font-weight:900}.s{color:#BCC3CA}
.tile{display:flex;flex-direction:column;align-items:center;justify-content:center}
.dot{position:absolute;top:-7px;right:-7px;width:22px;height:22px;border-radius:50%;background:#e8343c;border:2px solid #2a0505;font:900 13px/18px M;text-align:center}
.tr{background:linear-gradient(#070809,#14171a);box-shadow:inset 0 2px 4px #000,0 1px 0 #ffffff1c;border-radius:3px;overflow:hidden;position:relative}
.f{height:100%;border-radius:2px;background:linear-gradient(#9cffea 0 8%,#4fe3c4 12% 45%,#25b795 46%,#129d83)}
.st{background:linear-gradient(#a9dcff 0 8%,#5fb4f5 12% 45%,#3a8fdb 46%,#2a72ba)}.pu{background:linear-gradient(#ffe39a 0 8%,#f3bd4a 12% 45%,#d99a26 46%,#b77d18)}'''
def page(name,W,H,bg,pos,body):
    h=f'<style>{CSS}</style><body style="--W:{W}px;--H:{H}px"><div class=bg style="background-image:url({bg});background-position:{pos}"></div>{body}'
    open(name+'.html','w',encoding='utf-8').write(h)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars',f'--force-device-scale-factor={1 if W>900 else 1220/844:.5f}','--allow-file-access-from-files',f'--window-size={W},{H+0}',f'--screenshot={D}/{name}.png',f'--user-data-dir={D}/prof_{os.getpid()}',f'file:///{D}/{name}.html'],capture_output=True,timeout=25)
def im(f,s,x=''): return f'<img src={f}.png style="width:{s}px;height:{s}px;object-fit:contain;{x}">'
def rbx(k): return ''.join(f'<div class=a style="left:{(14+i*52)*k}px;top:{8*k}px;width:{44*k}px;height:{44*k}px;border-radius:50%;background:#101114c0"></div>' for i in range(2))
def gauge(w,h,p):
    cap=lambda f:f'<div style="display:flex;align-items:center;gap:1px;flex-direction:{f}">'+''.join(f'<i style="width:{a*h}px;height:{b*h}px;background:linear-gradient(90deg,#6d757d,#c3cad1 45%,#59616a);border-radius:2px"></i>' for a,b in((.3,.3),(.24,1.05),(.3,1.55)))+'</div>'
    return f'<div class=row style="width:{w}px;gap:2px">{cap("row")}<div class=tr style="flex:1;height:{h}px"><div class=f style="width:{p}%"></div></div>{cap("row-reverse")}</div>'
def tile(ic,l,s,d=0): return f'<div class="p tile" style="width:{s}px;height:{s}px;--c:{s*.17}px">{im(ic,s*.62)}<div class="t k" style="font-size:{max(12.5,s*.185)}px;margin-top:{-s*.02}px">{l}</div>{"<div class=dot>!</div>" if d else ""}</div>'
def walk(n,W,H,k,pos):
    T=78*k if W>900 else 60
    b=rbx(1)
    fs=22 if W>900 else 17
    b+=f'<div class="a p row t" style="left:122px;top:8px;height:{46 if W>900 else 40}px;padding:0 {fs}px 0 10px;gap:8px;font-size:{fs}px">{im("coin",fs*1.45)}<span class=k style="color:#ffd36c">{"251,200" if W>900 else "274,825"}</span><i style="width:2px;height:55%;background:#fff2;margin:0 6px"></i>{im("o_dumbbell",fs*1.5)}<span class=k>93K</span><span class=s style="font-size:{fs*.72}px">EXP</span></div>'
    b+=f'<div class=a style="left:14px;top:50%;transform:translateY(-50%);display:grid;gap:{10*k}px;{"grid-template-columns:auto" if W>900 else "grid-template-columns:auto auto;top:46%"}">'+tile('shop','SHOP',T)+tile('muscles','MUSCLES',T)+tile('inventory','ITEMS',T)+tile('menu','MORE',T,1)+'</div>'
    cw,ch=(330,82) if W>900 else (232,60)
    b+=f'<div class="a p row" style="right:14px;top:8px;width:{cw}px;height:{ch}px;padding:0 {ch*.2}px 0 {ch*.12}px;gap:{ch*.12}px;--c:16px">{im("o_arrowup",ch*.72)}<div style="flex:1"><div class="row t" style="justify-content:space-between"><span class=k style="font-size:{ch*.3}px;white-space:nowrap">SPURT 11</span><span class=k style="font-size:{ch*.33}px;color:#5ff0d0">89%</span></div>{gauge(cw-ch*1.16,ch*.2,89)}</div></div>'
    b+=f'<div class=a style="right:{14+cw+12}px;top:8px">'+tile('gift','XMAS',ch,1)+'</div>'
    q=20 if W>900 else 15
    b+=f'<div class="a p row t k" style="right:14px;top:{ch+20}px;height:{q*1.9}px;padding:0 {q}px 0 {q*.5}px;gap:{q*.35}px;font-size:{q*.9}px;--c:9px">'+f'<i style="width:{q*.4}px"></i>'.join((im(i,q*1.35) if i else '')+t for i,t in(('coin','2.25x'),('o_zap','1.12x'),('','2x LEGS')))+'</div>'
    page(n,W,H,'walk.jpg' if W>900 else 'walkph.jpg',pos,b)
def lift(n,W,H,pos):
    pc=W>900; b=rbx(1); s=1 if pc else .74
    b+=f'<div class="a p" style="left:14px;bottom:14px;width:{340*s}px;height:{132*s}px;padding:{12*s}px {16*s}px;--c:18px"><div class="row t" style="justify-content:space-between"><span class="row k" style="font-size:{20*s}px;gap:6px">{im("o_zap",30*s)}STAMINA</span><span class=k style="font-size:{24*s}px">82<span class=s style="font-size:{16*s}px"> / 108</span></span></div><div class=tr style="height:{24*s}px;margin:{4*s}px 0 {8*s}px"><div class="f st" style="width:76%"></div></div><div class="row t k" style="gap:8px;font-size:{max(14,17*s)}px">{im("o_flame",26*s)}PUMP<div class=tr style="flex:1;height:{16*s}px"><div class="f pu" style="width:21%"></div></div><span style="color:#ffd36c">21%</span></div></div>'
    b+=f'<div class="a p row t k" style="left:14px;bottom:{14+144*s}px;height:{46*s}px;padding:0 {22*s}px 0 {14*s}px;gap:8px;font-size:{max(14,18*s)}px;--c:12px"><svg width={20*s} height={26*s} viewBox="0 0 20 26"><path d="M5 12V8a5 5 0 0 1 10 0v4" fill=none stroke="#e9c25a" stroke-width=3 /><rect x=1 y=11 width=18 height=14 rx=3 fill="#f0b93a"/></svg>AUTO REP</div>'
    b+=f'<div class="a t" style="right:20px;bottom:{(14+62*s)}px;text-align:right"><div class=k style="font-size:{104*s}px;line-height:.86">2<span style="font-size:{34*s}px"> REPS</span></div></div>'
    b+=f'<div class="a p row" style="right:14px;bottom:14px;height:{62*s}px;padding:0 {22*s}px 0 {18*s}px;gap:{14*s}px;--c:14px"><span class="t k" style="font-size:{40*s}px">315<span style="font-size:{22*s}px"> LB</span></span><i style="width:2px;height:55%;background:#fff2"></i><span class=k style="font-size:{max(14,18*s)}px;color:#BCC3CA">CHANGE</span></div>'
    tw=330 if pc else 250
    b+=f'<div class="a tr" style="position:absolute;left:50%;margin-left:{-tw/2}px;bottom:{22 if pc else 16}px;width:{tw}px;height:{20 if pc else 16}px"><div class=a style="left:46%;width:36%;top:0;bottom:0;background:#8c4a35"></div><div class=a style="left:56%;width:18%;top:0;bottom:0;background:linear-gradient(#9cffea,#25b795)"></div><div class=a style="left:24%;width:5px;top:0;bottom:0;background:#fff"></div></div><div class="a t k" style="left:50%;transform:translateX(-50%);bottom:{48 if pc else 36}px;font-size:{18 if pc else 14}px">TAP ON GREEN</div>'
    if not pc: b+=f'<div class="a p row t k" style="right:14px;top:10px;height:40px;padding:0 18px;font-size:17px;--c:10px">STOP</div>'
    page(n,W,H,'lift.jpg',pos,b)
def phys(n,W,H,size,pos):
    pc=W>900; w,h=(1060,580) if pc else (790,366); s=1 if pc else .66; x,y=(W-w)/2,(H-h)/2+(14 if pc else 0); B=w*.40
    C='#5ff0d0'
    cp=f'polygon(evenodd,0 0,{w}px 0,{w}px {h-22}px,{w-22}px {h}px,0 {h}px,0 0,3px 3px,3px {h-3}px,{B}px {h-3}px,{B}px 3px,3px 3px)'
    b=f'<div class=a style="inset:0;background:#06080ab8;clip-path:polygon(evenodd,0 0,100% 0,100% 100%,0 100%,0 0,{x}px {y}px,{x}px {y+h}px,{x+B}px {y+h}px,{x+B}px {y}px,{x}px {y}px)"></div>'
    b+=f'<div class=a style="left:{x}px;top:{y}px;width:{B}px;height:{h}px;background:radial-gradient(60% 55% at 50% 46%,#25b79500 55%,#0b3b3690 85%,#071d1ce0),linear-gradient(#0000 68%,#05100fe8 92%)"></div>'
    b+=f'<div class=a style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;background:linear-gradient(#4a525a,#262b30 14%,#1b1f23 60%,#14171a);clip-path:{cp}"></div>'
    b+=f'<div class="a t" style="left:{x+20*s}px;top:{y+h-104*s}px;width:{B-30*s}px"><div class=s style="font-size:{max(15,17*s)}px">YOU ARE</div><div class="row k" style="font-size:{50*s}px;line-height:1.05;gap:{14*s}px">5\'7.2"<span style="font-size:{max(16,24*s)}px;color:{C};white-space:nowrap">SPURT 10</span></div></div>'
    L=x+B+22*s; R=w-B-44*s
    b+=f'<div class="a row" style="left:{L}px;top:{y+16*s}px;width:{R}px;gap:{10*s}px"><span class="k t" style="font-size:{max(26,32*s)}px;margin-right:auto">PHYSIQUE</span>'
    for i,t in enumerate(('MUSCLES','GLOW','LIFTS')): b+=f'<div class="p row {"em" if i==0 else ""}" style="height:{max(32,44*s)}px;padding:0 {max(11,15*s)}px;font-size:{max(14,16*s)}px;--c:9px;{"" if i==0 else "color:#BCC3CA"}">{t}</div>'
    b+=f'<div class="p row k" style="width:{max(34,46*s)}px;height:{max(34,46*s)}px;justify-content:center;font-size:{max(18,24*s)}px;margin-left:{6*s}px;--c:9px">✕</div></div>'
    y2=y+(84 if pc else 58)
    b+=f'<div class="a" style="left:{L}px;top:{y2}px;width:{R}px"><div class="row t" style="justify-content:space-between;margin-bottom:{8*s}px"><span class=k style="font-size:{max(18,27*s)}px">GROW TO SPURT 11</span><span class=k style="font-size:{max(16,22*s)}px;color:{C}">6 MUSCLES TO GO</span></div>{gauge(R,20*s if pc else 14,89)}</div>'
    y3=y2+(92 if pc else 60); rh=(h-(y3-y)-(96 if pc else 62))/3
    for i,m in enumerate('Chest Arms Legs Back Shoulders Core'.split()):
        cx=L+(i%2)*(R/2+6*s); cy=y3+(i//2)*rh; hot=i==0
        b+=f'<div class="a p row" style="left:{cx}px;top:{cy}px;width:{R/2-6*s}px;height:{rh-10*s}px;padding:0 {14*s}px 0 {8*s}px;gap:{10*s}px;--c:12px;{"filter:drop-shadow(0 0 9px "+C+"90)" if hot else ""}"><div style="width:{rh-24*s}px;height:{rh-24*s}px;overflow:hidden;border-radius:4px;flex:none"><img src=art_{m}.png style="width:150%;margin:-25%;filter:hue-rotate(0deg)"></div><div style="flex:1"><div class="row t" style="justify-content:space-between"><span class=k style="font-size:{max(15,20*s)}px">{m.upper()}</span>{f"<span class=k style=font-size:{max(14,15*s)}px;color:{C}>NEXT</span>" if hot else ""}</div><div class=tr style="height:{max(9,14*s)}px;margin-top:{6*s}px"><div class=f style="width:89%"></div></div></div></div>'
    bh=66 if pc else 46
    b+=f'<div class="a p em row k" style="left:{L}px;top:{y+h-bh-16*s}px;width:{R-8}px;height:{bh}px;justify-content:center;font-size:{28 if pc else 20}px;color:#fff;text-shadow:0 2px 0 #7a2b12;--c:18px">TRAIN CHEST</div>'
    page(n,W,H,'phys.jpg',f'{pos};background-size:{size}',b)
walk('walk_pc',1220,745,1,'center');walk('walk_ph',844,390,.8,'top')
lift('lift_pc',1220,745,'center');lift('lift_ph',844,390,'top')
phys('phys_pc',1220,745,'1586px auto','-211px -110px');phys('phys_ph',844,390,'980px auto','-126px -125px')
