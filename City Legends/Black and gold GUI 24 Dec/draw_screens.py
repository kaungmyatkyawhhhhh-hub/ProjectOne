import subprocess,sys,os,math
from concurrent.futures import ThreadPoolExecutor
R=os.getcwd().replace('\\','/')
CSS=open('base.css',encoding='utf-8').read()+'''
@font-face{font-family:M;src:url(NotoSansMyanmarUI-Regular.ttf)}.scr{position:absolute;inset:0;background:center/cover}
.sh{text-shadow:0 2px 5px #000d}.photo{position:absolute!important;left:0;right:0;top:0;background-size:cover}.photo:after{content:"";position:absolute;inset:0;background:linear-gradient(180deg,transparent 62%,#11141d 99%)}
.grid{flex:1.55;display:grid;grid-template-columns:1fr 1fr;grid-template-rows:1fr 1fr;gap:var(--g);min-width:0;min-height:0}.card .in{margin-top:auto}.bar2{display:flex;align-items:flex-end;gap:var(--g)}.bar2>div:first-child{flex:1;min-width:0}.bar2 .b{flex:none;width:var(--bw);height:var(--bh)}
.x2{position:absolute!important;left:var(--p);top:calc(var(--p)*.7);font-size:var(--x2);line-height:1;font-weight:800;color:#ffc24a;text-shadow:0 3px 10px #000c,0 0 2px #000}
.li{display:flex;align-items:center;height:var(--lh);width:var(--lw);background:rgba(12,14,21,.88);clip-path:polygon(0 0,100% 0,calc(100% - var(--lh)*.42) 100%,0 100%);padding:0 calc(var(--lh)*.7) 0 calc(var(--lh)*.36);font-weight:800;font-size:calc(var(--lh)*.42);border-left:4px solid #ffc24a}.li.on{background:linear-gradient(180deg,#ffe39a,#ffc24a 45%,#f59f1c);color:#1c1404;width:calc(var(--lw)*1.08)}.li i{margin-left:auto;font-style:normal;background:#f0444e;color:#fff;border-radius:99px;font-size:.62em;padding:.12em .6em}
.pn{position:absolute;background:rgba(12,14,21,.88);border:1.5px solid #333a4d;border-radius:var(--r2)}
.bt{background:rgba(12,14,21,.88);border:1.5px solid #333a4d;border-radius:var(--r2);display:flex;flex-direction:column;align-items:center;justify-content:center;position:relative;font-weight:800}.bt svg{display:block;fill:#fff}.bt em{position:absolute;right:-6px;top:-6px;background:#f0444e;border-radius:99px;font-style:normal;padding:.1em .5em}
'''
I={'Cars':'M5 11l2-5.200A2.800 2.800 0 0 1 9.600 4h4.800A2.800 2.800 0 0 1 17 5.800L19 11a2.500 2.500 0 0 1 2 2.500V20h-4v-2H7v2H3v-6.500A2.500 2.500 0 0 1 5 11zm2.300 0h9.400l-1.500-4.200a.9.9 0 0 0-.8-.6H9.600a.9.9 0 0 0-.8.600zM5.500 13.500v2h3v-2zm10 0v2h3v-2z','Jobs':'M8 6V4.500A1.500 1.500 0 0 1 9.500 3h5A1.500 1.500 0 0 1 16 4.500V6h4a1 1 0 0 1 1 1v5.500l-7 1.500v-1h-4v1l-7-1.500V7a1 1 0 0 1 1-1zm2 0h4V5h-4zM3 14.500l7 1.500v1h4v-1l7-1.500V20a1 1 0 0 1-1 1H4a1 1 0 0 1-1-1z','Shop':'M2 3h3.500l.8 3H22l-2.500 9H8l-3-10H2zM9 17.500a2 2 0 1 1 0 4 2 2 0 0 1 0-4zm9 0a2 2 0 1 1 0 4 2 2 0 0 1 0-4z','Menu':'M3 5h18v3H3zm0 5.500h18v3H3zM3 16h18v3H3z'}
ch='<div class=ch><i></i><i></i><i></i></div>'
def page(b,css=''):return f'<body style="{css}">{b}'
def shop(ph):
    V='--x2:46px;--bw:84px;--bh:36px;--fn:15.5px;--fs:11.5px;--fb:16px;' if ph else '--x2:104px;--bw:150px;--bh:60px;--fn:26px;--fs:18px;--fb:27px;'
    PL=f'<div style="position:absolute;left:var(--p);top:var(--p);background:#0b0b0c;border:{2 if ph else 4}px solid #f2f2ee;border-radius:{5 if ph else 10}px;padding:{"4px 10px 3px" if ph else "9px 22px 6px"};text-align:center;line-height:1"><div style="font-size:{8.5 if ph else 17}px">YGN-6</div><div style="font-family:X;font-size:{23 if ph else 52}px">VIP</div></div>'
    def c(pic,pos,big,n,d,p,size='cover'):
        return f'<div class=card style="{V}"><div class=photo style="height:{80 if ph else 78}%;background:url({pic}) {pos}/{size}"></div>{big if big[0]=='<' else '<div class=x2>'+big+'</div>'}<div class="in bar2"><div><div class=nm style="white-space:nowrap">{n}</div><div class=sub>{d}</div></div><div class="b b1" style="flex:none">R$ {p}</div></div></div>'
    st=f'<div class="card best" style="flex:1;box-shadow:none;{V.replace("--fn:15.5px","--fn:19px").replace("--fn:26px","--fn:35px")}"><div class=photo style="height:66%;background:url(ae.jpg) 38% 50%/cover"></div><div class=in><div class=gold style="font-size:var(--fs);font-weight:800">ONCE PER PLAYER</div><div class=nm style="font-size:calc(var(--fn)*1.25);margin-top:.12em">Starter Pack</div><div class=sub>$50,000 and a starter car you pick</div><div class="b b1" style="margin-top:calc(var(--p)*.8);height:calc(var(--bh)*1.1)">R$ 49</div></div></div>'
    g=c('s_cash.jpg','50% 100%','2X','2x Cash','Driving, cut-ups, jobs','499')+c('s_taxi.jpg','50% 40%','2X','Double Pay','From every job','499')+c('hotel.jpg','70% 45%',PL,'VIP',('+10% cut-up cash' if ph else 'VIP bays, tag, +10% cut-up cash'),'399')+c('s_park.jpg','60% 60%','+1','Garage Space','At your house','49')
    return page(f'<div class=scr style="background-image:url(night.jpg);filter:blur({5 if ph else 9}px) brightness(.75);inset:-20px"></div><div class="win {"ph" if ph else "pc"}"><div class=top><div class=ttl>SHOP</div>{ch}<div class=sp></div><div class="pill cash">$50,011,100</div><div class=x>✕</div></div><div class=row>{st}<div class=grid>{g}</div></div></div>')
def menu(ph):
    v='--lh:46px;--lw:210px' if ph else '--lh:78px;--lw:400px'
    m=(22,14) if ph else (84,64)
    li=''.join(f'<div class="li{" on" if i==0 else ""}">{n}{"<i>1</i>" if n=="JOBS" else ""}</div>' for i,n in enumerate(('DRIVE','CARS','JOBS','HOUSES','SHOP')))
    logo=f'<div class=sh style="font-family:X;font-size:{26 if ph else 62}px;line-height:.98">CITY <span class=gold>LEGENDS</span></div>'
    car=f'<div class=sh style="position:absolute;right:{m[0]}px;bottom:{16 if ph else 44}px;text-align:right"><div class=gold style="font-size:{12 if ph else 22}px">YOUR CAR</div><div style="font-size:{19 if ph else 33}px;font-weight:800;line-height:1.1">Enfurecido LB834</div><div style="margin-top:6px"><span class=cls style="--fs:{12 if ph else 21}px;margin:0"><u style="background:#4a63ff;color:#fff">R</u><u>841</u></span></div></div>'
    tp=f'<div style="position:absolute;right:{m[0]}px;top:{m[1]}px;display:flex;gap:{8 if ph else 14}px;height:{36 if ph else 58}px;--th:{36 if ph else 58}px"><div class=pill>LV 61</div><div class="pill cash">$50,011,100</div></div>'
    ft=f'<div class=sh style="display:flex;gap:{20 if ph else 38}px;font-size:{14 if ph else 24}px;margin-top:{8 if ph else 34}px;line-height:{34 if ph else 40}px"><span>Map</span><span>Goals</span><span>Settings</span></div>'
    return page(f'<div class=scr style="background-image:linear-gradient(90deg,#07080dcc,#07080d00 52%),url(night.jpg);background-size:cover,110%;background-position:0 0,0% 92%;filter:brightness(1.35)"></div><div style="position:absolute;left:{m[0]}px;top:{m[1]}px">{logo}<div style="display:flex;flex-direction:column;gap:{6 if ph else 10}px;margin-top:{12 if ph else 50}px">{li}</div>{ft}</div>{tp}{car}',v)
def gauge(D,sp,rev):
    o=[f'<svg width={D} height={D} viewBox="0 0 200 200" style="display:block"><circle cx=100 cy=100 r=97 fill="#0b0d14" fill-opacity=".72" stroke="#333a4d" stroke-width=2 />']
    pt=lambda a,r:(100+r*math.cos(math.radians(a)),100+r*math.sin(math.radians(a)))
    arc=lambda a,b,c,w:f'<path d="M{pt(a,84)[0]:.1f} {pt(a,84)[1]:.1f}A84 84 0 {int(b-a>180)} 1 {pt(b,84)[0]:.1f} {pt(b,84)[1]:.1f}" fill=none stroke="{c}" stroke-width={w} />'
    A=lambda k:140+260*k/9
    o+=[arc(140,A(7.6),'#3a4258',9),arc(A(7.6),400,'#7c2430',9),arc(140,A(rev),'#ffc24a',9)]
    for k in range(10):
        x,y=pt(A(k),66);o.append(f'<text x={x:.1f} y={y+5:.1f} text-anchor=middle font-family=B font-weight=800 font-size=15 fill="{"#ff6b75" if k>7 else "#cfd5e3"}">{k}</text>')
    o.append(f'<text x=100 y=117 text-anchor=middle font-family=X font-size=50 fill="#fff">{sp}</text><text x=100 y=138 text-anchor=middle font-family=B font-weight=700 font-size=16 fill="#aeb5c6">MPH</text><text x=100 y=176 text-anchor=middle font-family=X font-size=27 fill="#ffc24a">4</text></svg>')
    return ''.join(o)
def hud(ph):
    m=14 if ph else 34;bz=50 if ph else 82
    v=f'--r2:{10 if ph else 16}px'
    b=''.join(f'<div class=bt style="width:{bz}px;height:{bz}px;font-size:{11 if ph else 17}px"><svg width={24 if ph else 40} viewBox="0 0 24 24"><path fill-rule=evenodd d="{I[n]}"/></svg>{n}{"<em>1</em>" if n=="Jobs" else ""}</div>' for n in I)
    left=f'<div style="position:absolute;left:{m}px;top:{m}px;display:flex;flex-direction:{"row" if ph else "column"};gap:{8 if ph else 12}px">{b}</div>'
    D=94 if ph else 210
    mp=f'<div style="position:absolute;right:{m}px;top:{m}px;width:{D}px;height:{D}px;border-radius:50%;border:{2.5 if ph else 4}px solid #0c0e15;outline:1.5px solid #4a536b;background:url(map.svg) center/cover"></div>'
    goal=f'<div class=pn style="right:{m}px;top:{m+D+(8 if ph else 16)}px;padding:{"6px 10px" if ph else "12px 18px"};font-size:{12.5 if ph else 21}px;line-height:1.25">Get a medal at a speed trap<div class=cash>+$1,200</div></div>'
    lv=f'<div class=pn style="{"left:14px;top:72px" if ph else "left:34px;bottom:34px"};padding:{"6px 11px 8px" if ph else "14px 20px 16px"};width:{190 if ph else 330}px"><div class=cash style="font-size:{19 if ph else 36}px;line-height:1.1">$50,011,100</div><div style="display:flex;align-items:center;gap:8px;font-size:{12 if ph else 19}px;margin-top:{3 if ph else 7}px">LV 61<div class=bar><i style="width:61%"></i></div></div></div>'
    ga=f'<div style="position:absolute;{"right:196px;bottom:10px" if ph else "right:34px;bottom:30px"}">{gauge(112 if ph else 270,72,4.6)}</div>'
    pd=''
    if ph:
        q=lambda s,t,c='#333a4d':f'<div class=bt style="position:absolute;{s};font-size:16px;border-color:{c}">{t}</div>'
        ar=lambda d:f'<svg width=34 viewBox="0 0 24 24"><path d="{d}"/></svg>'
        pd=q('left:16px;bottom:16px;width:80px;height:76px',ar('M16 4v16L6 12z'))+q('left:106px;bottom:16px;width:80px;height:76px',ar('M8 4v16l10-8z'))+q('right:102px;bottom:16px;width:82px;height:76px','BRAKE','#8f3540')+q('right:16px;bottom:16px;width:76px;height:108px','GAS','#2f8a57')
    return page(f'<div class=scr style="background-image:url(road.jpg);background-position:50% 100%"></div>{left}{mp}{goal}{lv}{ga}{pd}',v)
J=[(n+('_ph' if p else ''),f(p),*((844,390,2) if p else (1600,900,1.25))) for n,f in(('hud',hud),('menu',menu),('shop',shop)) for p in(0,1)]
def go(j):
    n,h,w,ht,s=j;open(n+'.html','w',encoding='utf-8').write('<!doctype html><meta charset=utf-8><style>'+CSS+f'body{{width:{w}px;height:{ht}px}}</style>'+h)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--user-data-dir={R}/prof_{n}',f'--force-device-scale-factor={s}',f'--window-size={w},{ht}','--virtual-time-budget=2500',f'--screenshot={R}/{n}.png',f'file:///{R}/{n}.html'],capture_output=True,timeout=40)
A=sys.argv[1:]
with ThreadPoolExecutor(3) as e:list(e.map(go,[j for j in J if not A or j[0] in A]))
from PIL import Image
o=Image.new('RGB',(1085,1520),'#444')
for i,n in enumerate(('hud_ph','menu_ph','shop_ph')):o.paste(Image.open(n+'.png').convert('RGB').resize((1085,501)),(0,i*509))
o.save('ph.jpg',quality=90)
