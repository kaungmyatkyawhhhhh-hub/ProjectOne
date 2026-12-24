import subprocess,sys,os
from concurrent.futures import ThreadPoolExecutor
R=os.getcwd().replace('\\','/')
CSS='''@font-face{font-family:H;src:url(HWYGOTH.ttf)}@font-face{font-family:B;src:url(BuilderSans-Bold.otf);font-weight:700}@font-face{font-family:B;src:url(BuilderSans-Medium.otf);font-weight:500}@font-face{font-family:M;src:url(NotoSansMyanmarUI-Regular.ttf)}
*{box-sizing:border-box;margin:0}body{width:100vw;height:100vh;overflow:hidden;position:relative;font-family:H,M;color:#fff}
.bg{position:absolute;inset:0;background-size:cover}.my{font-family:M,B}.b{font-family:B,M}
.sign{position:absolute;background:#0b6b45;border-radius:10px;padding:5px}.sign>div{border:3px solid #fff;border-radius:7px;height:100%;display:flex;flex-direction:column}
.row{flex:1;display:flex;align-items:center;gap:var(--g);padding:0 var(--g);border-top:2px solid #ffffff66}.row:first-child{border:0}.row svg{width:var(--a);height:var(--a);flex:none}
.row .e{font-size:var(--e);line-height:1}.row .my{font-size:var(--m);line-height:1.5}.row.on{background:#fff;color:#0b6b45}.row i{margin-left:auto;font-style:normal;background:#c8202c;color:#fff;font-size:var(--m);padding:3px 9px 1px;border-radius:4px}
.kerb{display:flex;height:var(--k);width:var(--kw)}.kerb b{flex:1;background:#d9d6cf}.kerb b.r{background:#b3202a}.kerb b.o{background:#00000070}.sh{text-shadow:0 2px 3px #000c}
.plate{background:#0d0d0e;border:3px solid #e9e9e6;border-radius:7px;text-align:center;line-height:1}
.bd{position:absolute;padding:var(--p);display:flex;flex-direction:column;justify-content:space-between;overflow:hidden}.bd .d{font-family:B,M;font-weight:500;font-size:var(--d);line-height:1.25}.bd .n{font-size:var(--n);line-height:1}.bd .big{line-height:.8}
.pr{font-size:var(--pr);line-height:1;padding:.42em .6em .3em;align-self:flex-start;white-space:nowrap}.ft{display:flex;justify-content:space-between;align-items:flex-end;gap:12px}
'''
A={'u':'M12 21V6M5 12l7-8 7 8','l':'M21 12H6M12 5l-8 7 8 7','r':'M3 12h15M12 5l8 7-8 7','ul':'M19 20V13H7M12 7l-6 6 6 6'}
ar=lambda k:f'<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3.6"><path d="{A[k]}"/></svg>'
def kerb(n,f):return '<div class=kerb>'+''.join(f'<b class="{"o" if i>=f else "r" if i%2==0 else ""}"></b>' for i in range(n))+'</div>'
def top(ph,one=0):
    s=(20,15,19) if ph else (34,22,30)
    if one: return f'<div class=sh style="position:absolute;right:16px;top:16px;display:flex;align-items:center;gap:12px"><span style="font-size:15px">Level 61</span>{kerb(12,7)}<span style="font-size:26px;line-height:1">$50,011,100</span></div>'
    return f'<div class=sh style="position:absolute;right:{16 if ph else 34}px;top:{10 if ph else 24}px;text-align:right"><div style="font-size:{s[0]+6}px;line-height:1">$50,011,100</div><div style="font-size:{s[1]}px;margin:5px 0 5px">Level 61</div><div style="display:flex;justify-content:flex-end">{kerb(12,7)}</div></div>'
def menu(ph):
    v='--g:10px;--a:20px;--e:20px;--m:11px;--k:9px;--kw:150px' if ph else '--g:20px;--a:38px;--e:36px;--m:18px;--k:14px;--kw:264px'
    rows=[('u','Drive','ကစားမည်',1,''),('r','Cars','ကားများ',0,''),('r','Jobs','အလုပ်များ',0,'1'),('r','Houses','အိမ်များ',0,''),('r','Shop','ဆိုင်',0,'')]
    r=''.join(f'<div class="row{" on" if o else ""}">{ar(a)}<div><div class=my>{m}</div><div class=e>{e}</div></div>{f"<i>{n}</i>" if n else ""}</div>' for a,e,m,o,n in rows)
    box='left:16px;top:12px;width:208px;height:300px' if ph else 'left:36px;top:34px;width:392px;height:560px'
    car=f'<div class=sh style="position:absolute;right:{16 if ph else 34}px;bottom:{14 if ph else 30}px;text-align:right"><div style="font-size:{20 if ph else 34}px;line-height:1.1">Apex AE86</div><div class=my style="font-size:{12 if ph else 18}px">သင့်ကား</div></div>'
    bt=f'<div class=sh style="position:absolute;left:{16 if ph else 40}px;bottom:{12 if ph else 34}px;font-size:{15 if ph else 22}px;display:flex;gap:{18 if ph else 34}px">'+''.join(f'<span style="padding:{8 if ph else 0}px 0">{x}</span>' for x in('Map','Goals','Settings'))+'</div>'
    return f'<body style="{v}"><div class=bg style="background-image:url(meet.jpg);background-position:50% 70%"></div><div class=sign style="{box}"><div>{r}</div></div>{top(ph)}{car}{bt}'
def shop(ph):
    v='--p:9px 12px;--d:11.5px;--n:19px;--pr:17px;--k:9px;--kw:150px' if ph else '--p:20px 24px;--d:19px;--n:34px;--pr:30px;--k:14px;--kw:264px'
    W,H=(812,375) if ph else (1354,762)
    m,t,g=(16,58,6) if ph else (36,118,10); w=W-2*m; h=H-t-m; a=int(w*.42); c=(w-a-2*g)//2; h1=int(h*.56); h2=h-h1-g
    bg=(74,150) ;B=bg[0] if ph else bg[1]
    def bd(x,y,ww,hh,col,ink,inner,ex=''):return f'<div class=bd style="left:{x}px;top:{y}px;width:{ww}px;height:{hh}px;background:{col};color:{ink};{ex}">{inner}</div>'
    pr=lambda p,b,i:f'<div class=pr style="background:{b};color:{i}">{p}</div>'
    x2=m+a+g;x3=x2+c+g;y2=t+h1+g;ph_h=int(h*(.5 if ph else .55))
    s=bd(m,t,a,h,'#f4f1e8','#b3202a',f'<div style="position:absolute;left:0;right:0;top:0;height:{ph_h}px;background:url(ae.jpg) 40% 60%/cover"></div><div style="margin-top:{ph_h}px"><div class=n style="font-size:{24 if ph else 46}px">Starter Pack</div></div><div style="font-size:{22 if ph else 44}px;line-height:1.05;color:#141414">$50,000 + a car</div><div class=d style="color:#141414">Pick 1 of 3 starter cars. Once per player.</div><div class=ft>{pr("R$ 49","#b3202a","#fff")}</div>')
    s+=bd(x2,t,c,h1,'#f5c21b','#141414',f'<div class=big style="font-size:{B}px;letter-spacing:-.03em">2x</div><div><div class=n>Cash</div><div class=my style="font-size:{12 if ph else 20}px">ငွေ 2 ဆ</div></div>{"" if ph else "<div class=d>Driving, cut-ups and jobs. For good.</div>"}<div class=ft>{pr("R$ 499","#141414","#fff")}</div>')
    s+=bd(x3,t,c,h1,'#1d4f9c','#fff',f'<div class=big style="font-size:{B}px;letter-spacing:-.03em">2x</div><div><div class=n>Job pay</div><div class=my style="font-size:{12 if ph else 20}px">လစာ 2 ဆ</div></div>{"" if ph else "<div class=d>From every job. For good.</div>"}<div class=ft>{pr("R$ 499","#fff","#1d4f9c")}</div>')
    s+=bd(x2,y2,c,h2,'#0d0d0e','#fff',f'<div class=big style="font-size:{int(B*.62)}px;padding-top:.08em">VIP</div><div class=d>{'Free VIP parking, +10% cut-up cash' if ph else 'Free VIP parking, a VIP tag, +10% cut-up cash.'}</div><div class=ft>{pr("R$ 399","#fff","#0d0d0e")}</div>',f'border:{3 if ph else 5}px solid #e9e9e6;border-radius:{8 if ph else 14}px')
    s+=bd(x3,y2,c,h2,'#0b6b45','#fff',f'<div style="display:flex;align-items:flex-end;gap:{8 if ph else 14}px"><div class=big style="font-size:{int(B*.62)}px">+1</div><div class=n style="font-size:{17 if ph else 29}px">Garage<br>space</div></div><div class=d>At the house you live in.</div><div class=ft>{pr("R$ 49","#fff","#0b6b45")}</div>')
    hd=f'<div class=sh style="position:absolute;left:{m}px;top:{8 if ph else 24}px;display:flex;align-items:center;gap:{12 if ph else 22}px"><svg width={30 if ph else 50} height={44 if ph else 64} viewBox="0 0 24 24" fill="none" stroke="#fff" stroke-width=3.4><path d="{A["l"]}"/></svg><div><div style="font-size:{28 if ph else 52}px;line-height:1">Shop</div><div class=my style="font-size:{13 if ph else 20}px;line-height:1.3">ဆိုင်</div></div></div>'
    return f'<body style="{v}"><div class=bg style="background-image:url(bus.jpg);filter:brightness(.5) saturate(.8)"></div>{hd}{top(ph,ph)}{s}'

def hud(ph):
    v='--k:8px;--kw:120px' if ph else '--k:12px;--kw:220px'
    m=14 if ph else 30; f=16 if ph else 24; H=44 if ph else 54; W=78 if ph else 128
    pl=''.join(f'<div style="position:relative;width:{W}px;height:{H}px;background:#1d4f9c;border:{2 if ph else 3}px solid #fff;border-radius:5px;display:flex;align-items:center;justify-content:center;font-size:{f}px;line-height:1">{t}{"<i style=\'position:absolute;right:-7px;top:-7px;background:#c8202c;font-style:normal;font-size:"+str(12 if ph else 17)+"px;padding:3px 6px 1px;border-radius:4px\'>1</i>" if t=="Jobs" else ""}</div>' for t in('Cars','Jobs','Shop','Menu'))
    left=f'<div style="position:absolute;left:{m}px;top:{m}px;display:flex;flex-direction:{"row" if ph else "column"};gap:{8 if ph else 10}px">{pl}</div>'
    D=92 if ph else 190
    mp=f'<div style="position:absolute;right:{m}px;top:{m}px;width:{D}px;height:{D}px;border-radius:50%;border:{3 if ph else 4}px solid #fff;background:url(map.svg) center/cover"></div><div style="position:absolute;right:{m}px;top:{m+D+(7 if ph else 14)}px;text-align:right;background:#f5c21b;color:#141414;border-radius:5px;padding:{"5px 9px 3px" if ph else "10px 14px 7px"}"><div style="font-size:{13 if ph else 22}px;line-height:1.2">Get a medal at a speed trap</div><div style="font-size:{13 if ph else 22}px;line-height:1.2">+$1,200</div></div>'
    cash=f'<div style="position:absolute;left:{m}px;{"top:66px" if ph else "bottom:28px"};background:#0d0d0e;border-radius:5px;padding:{"7px 10px 6px" if ph else "14px 18px 12px"}"><div style="font-size:{22 if ph else 38}px;line-height:1">$50,011,100</div><div style="display:flex;align-items:center;gap:10px;margin-top:6px"><span style="font-size:{13 if ph else 20}px">Level 61</span>{kerb(12,7)}</div></div>'
    sp=f'<div class=sh style="position:absolute;{"right:200px;bottom:18px;text-align:right" if ph else "right:30px;bottom:22px;text-align:right"}"><div style="font-size:{46 if ph else 112}px;line-height:.85">72<span style="font-size:{15 if ph else 30}px;margin-left:8px">mph</span></div><div style="display:flex;height:{6 if ph else 10}px;width:{104 if ph else 250}px;gap:3px;margin-top:{4 if ph else 8}px">'+''.join(f'<b style="flex:1;background:{"#c8202c" if i>9 else "#fff"};opacity:{1 if i<7 else .35}"></b>' for i in range(12))+'</div></div>'
    pd=''
    if ph:
        c='position:absolute;bottom:18px;height:72px;border:3px solid #fff;border-radius:8px;background:#0007;display:flex;align-items:center;justify-content:center;font-size:18px;'
        pd=f'<div style="{c}left:16px;width:76px"><svg width=36 viewBox="0 0 24 24" fill=none stroke=#fff stroke-width=3.4><path d="{A["l"]}"/></svg></div><div style="{c}left:104px;width:76px"><svg width=36 viewBox="0 0 24 24" fill=none stroke=#fff stroke-width=3.4><path d="{A["r"]}"/></svg></div><div style="{c}right:104px;width:80px">Brake</div><div style="{c}right:16px;width:76px;height:98px;">Gas</div>'
    return f'<body style="{v}"><div class=bg style="background-image:url(road.jpg);background-position:50% 100%"></div>{left}{mp}{cash}{sp}{pd}'
J=[('hud',hud(0),1354,762,1.5),('hud_phone',hud(1),812,375,2),('menu',menu(0),1354,762,1.5),('menu_phone',menu(1),812,375,2),('shop',shop(0),1354,762,1.5),('shop_phone',shop(1),812,375,2)]
def go(j):
    n,h,w,ht,s=j;open(n+'.html','w',encoding='utf-8').write('<!doctype html><meta charset=utf-8><style>'+CSS+'</style>'+h)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--user-data-dir={R}/prof_{n}',f'--force-device-scale-factor={s}',f'--window-size={w},{ht}','--virtual-time-budget=2500',f'--screenshot={R}/{n}.png',f'file:///{R}/{n}.html'],capture_output=True,timeout=40)
with ThreadPoolExecutor(3) as e:list(e.map(go,[j for j in J if len(sys.argv)<2 or j[0].startswith(sys.argv[1])]))
