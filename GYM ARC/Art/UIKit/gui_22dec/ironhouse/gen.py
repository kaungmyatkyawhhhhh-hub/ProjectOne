# IRON HOUSE mock: the gym objects ARE the GUI (tape, plates, chalk, clipboard). python gen.py [names]
import subprocess,os,sys,random
from concurrent.futures import ThreadPoolExecutor
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/")
CSS='''@font-face{font-family:M;font-weight:900;src:url(Montserrat-Black.ttf)}@font-face{font-family:M;font-weight:700;src:url(Montserrat-Bold.ttf)}@font-face{font-family:K;src:url(PermanentMarker-Regular.ttf)}
*{box-sizing:border-box;margin:0}body{width:var(--W);height:var(--H);overflow:hidden;font-family:M;font-weight:900;color:#F6F3EA;position:relative;background:#111}
.a{position:absolute}.row{display:flex;align-items:center}.k{font-family:K;font-weight:400}
.sh{filter:drop-shadow(0 3px 3px #000b)}.chalk{color:#F6F3EA;text-shadow:0 0 1px #fff,0 3px 0 #000c,0 0 8px #000c}
.bg{position:absolute;inset:0;background-size:cover}'''
def tape(w,h,col,inner,seed=1,ink='#17181a',rot=0,st=''):
    r=random.Random(seed); n=7
    L=[(r.uniform(0,h*.16),i*h/n) for i in range(n+1)]; R=[(w-r.uniform(0,h*.16),i*h/n) for i in range(n+1)]
    L[0]=(L[0][0],0);R[0]=(R[0][0],0)
    cp=','.join(f'{x:.1f}px {y:.1f}px' for x,y in R+L[::-1])
    return f'''<div class="sh" style="width:{w}px;height:{h}px;transform:rotate({rot}deg);{st}"><div class=row style="width:100%;height:100%;justify-content:center;color:{ink};clip-path:polygon({cp});background:repeating-linear-gradient(90deg,#0000 0 2px,#0000000d 2px 3px),repeating-linear-gradient(0deg,#0000 0 2px,#ffffff14 2px 3px),linear-gradient(#ffffff40,#0000 18% 76%,#0000003d),{col}">{inner}</div></div>'''
def im(f,s,x=''): return f'<img src={f}.png style="width:{s}px;height:{s}px;object-fit:contain;{x}">'
RED,BLU,YEL,GRN,WHT,EMB='#c8323a','#2f6fc4','#e0a92c','#2f9a5c','#ece6d6','#f17852'
def dot(s): return f'<div class="a" style="right:{-s*.02}px;top:{-s*.02}px;width:{s*.3}px;height:{s*.3}px;border-radius:50%;background:#fff;color:#c8202a;font:900 {s*.23}px/{s*.3}px M;text-align:center;box-shadow:0 2px 3px #000a;transform:rotate(10deg)">!</div>'
def plate(ic,label,col,s,d=0,rot=-4,seed=1):
    tw=s*(.98 if len(label)<6 else 1.16); fs=s*.205
    return f'''<div style="width:{s}px;height:{s*1.1}px;position:relative"><svg class=sh width={s} height={s} viewBox="0 0 100 100" style="position:absolute"><circle cx=50 cy=52.5 r=47 fill="#0b0c0d"/><circle cx=50 cy=50 r=47.5 fill="{col}"/><circle cx=50 cy=50 r=47.5 fill="none" stroke="#0007" stroke-width=3 /><path d="M8 34A45 45 0 0 1 92 34" fill="none" stroke="#fff7" stroke-width=1.6 /><circle cx=50 cy=50 r=38 fill="#17191b"/><circle cx=50 cy=50 r=38 fill="none" stroke="#fff3" stroke-width=1.2 />{"".join(f'<rect x=47 y=3.6 width=6 height=6 rx=1 fill="#fffb" transform="rotate({a} 50 50)"/>' for a in (45,135,225,315))}</svg>{im(ic,s*.66,f"position:absolute;left:{s*.17}px;top:{s*.08}px;filter:drop-shadow(0 3px 2px #000a)")}<div class=a style="left:{(s-tw)/2}px;top:{s*.70}px">{tape(tw,s*.31,WHT,f'<span class=k style="font-size:{fs}px;line-height:1">{label}</span>',seed,rot=rot)}</div>{dot(s) if d else ""}</div>'''
import re
def digits(b):
    f=lambda t:re.sub(r'(?<![\w&#])([+x]?\$?\d[\d,.\'"]*K?)',r'<b style="font-family:M;font-weight:900;font-size:.94em">\1</b>',t)
    out=[];svg=0
    for p in re.split(r'(<[^>]+>)',b):
        if p.startswith('<svg'): svg+=1
        if p.startswith('</svg'): svg-=1
        out.append(p if p.startswith('<') or svg else f(p))
    return ''.join(out)
SIDE=[RED,RED,BLU,BLU,YEL,YEL,GRN,GRN,WHT,WHT]
def barbell(w,h,n,tot=10):
    """progress = plates loaded on the bar; the missing ones are chalk outlines"""
    pw=w*.80/tot; x0=w*.12; o=f'<svg width={w} height={h} viewBox="0 0 {w} {h}" style="display:block;overflow:visible" class=sh>'
    o+=f'<defs><linearGradient id=st x1=0 y1=0 x2=0 y2=1><stop offset=0 stop-color="#5b636b"/><stop offset=.35 stop-color="#eef1f3"/><stop offset=1 stop-color="#4a5158"/></linearGradient><linearGradient id=sd x1=0 y1=0 x2=1 y2=0><stop offset=0 stop-color="#fff" stop-opacity=.42 /><stop offset=.25 stop-color="#fff" stop-opacity=0 /><stop offset=1 stop-color="#000" stop-opacity=.5 /></linearGradient></defs>'
    o+=f'<rect x=0 y={h*.42} width={w} height={h*.16} rx={h*.05} fill="url(#st)"/><rect x={w*.075} y={h*.24} width={w*.032} height={h*.52} rx=2 fill="url(#st)" stroke="#0008"/>'
    for i in range(tot):
        ph=h*(1-.045*i); x=x0+i*pw; y=(h-ph)/2
        if i<n: o+=f'<rect x={x:.1f} y={y:.1f} width={pw*.9:.1f} height={ph:.1f} rx={pw*.2:.1f} fill="{SIDE[i]}" stroke="#0b0c0d" stroke-width=1.5 /><rect x={x:.1f} y={y:.1f} width={pw*.9:.1f} height={ph:.1f} rx={pw*.2:.1f} fill="url(#sd)"/>'
        else: o+=f'<rect x={x+1:.1f} y={y:.1f} width={pw*.86:.1f} height={ph:.1f} rx={pw*.2:.1f} fill="#0006" stroke="#F6F3EA" stroke-width=2 stroke-dasharray="4 3"/>' if h>34 else f'<rect x={x+1:.1f} y={y+h*.1:.1f} width={pw*.78:.1f} height={ph*.8:.1f} rx={pw*.2:.1f} fill="#cfc8b6"/>'
    return o+'</svg>'
def rbx(): return ''.join(f'<div class=a style="left:{14+i*52}px;top:8px;width:44px;height:44px;border-radius:50%;background:#101114c0"></div>' for i in range(2))
def money(pc,cash):
    h=42 if pc else 36; fs=h*.62
    return f'<div class="a row" style="left:122px;top:{10 if pc else 11}px">'+tape(h*4.7,h,WHT,f'{im("coin",h*.86,"margin-right:6px")}<span class=k style="font-size:{fs}px">{cash}</span>',3,rot=-1.5)+f'<div style="margin-left:-8px;margin-top:{h*.16}px">'+tape(h*3.6,h*.86,BLU,f'<span class=k style="font-size:{fs*.86}px">93K EXP</span>',5,ink='#fff',rot=1.2)+'</div></div>'
def grow(pc):
    w,h=(330,60) if pc else (232,42); f=25 if pc else 19
    return f'<div class=a style="right:16px;top:10px;width:{w}px"><div class="row k chalk" style="justify-content:space-between;font-size:{f}px;line-height:1;margin-bottom:7px;white-space:nowrap"><span>SPURT 11</span><span style="color:#ffd35a">1 PLATE TO GO</span></div>{barbell(w,h,9)}</div>'.replace('SPURT 11</span>',f'SPURT 11</span>') if pc else f'<div class=a style="right:14px;top:8px;width:{w}px"><div class="row k chalk" style="justify-content:space-between;font-size:{f}px;line-height:1;margin-bottom:5px;white-space:nowrap"><span>SPURT 11</span><span style="color:#ffd35a">1 TO GO</span></div>{barbell(w,h,9)}</div>'
def walk(n,pc):
    W,H=(1220,745) if pc else (844,390); s=86 if pc else 66; b=rbx()+money(pc,'251,200')
    b+=f'<div class=a style="left:{20 if pc else 16}px;top:{190 if pc else 92}px;display:grid;grid-template-columns:{"auto" if pc else "auto auto"};gap:{12 if pc else 8}px {14}px">'+plate('shop','SHOP',RED,s,rot=-5,seed=1)+plate('muscles','MUSCLES',YEL,s,rot=3,seed=2)+plate('inventory','ITEMS',BLU,s,rot=-2,seed=7)+plate('menu','MORE',GRN,s,1,rot=4,seed=9)+'</div>'
    b+=grow(pc)+f'<div class=a style="right:{366 if pc else 262}px;top:8px">{plate("gift","XMAS",RED,84 if pc else 62,1,rot=-4,seed=4)}</div>'
    h=32 if pc else 26; y=116 if pc else 82
    b+=f'<div class="a row" style="right:14px;top:{y}px;gap:2px">'+''.join(tape(h*wf,h,c,f'{im(i,h*.8,"margin-right:3px")}<span class=k style="font-size:{h*.6}px">{t}</span>',sd,ink=ink,rot=r) for i,t,c,ink,sd,r,wf in (('coin','x2.25',WHT,'#17181a',11,-2,2.9),('o_zap','x1.12',WHT,'#17181a',12,1.5,2.9),('o_dumbbell','LEGS x2',EMB,'#fff',13,-1.5,3.9)))+'</div>'
    page(n,W,H,'walk.jpg' if pc else 'walkph.jpg','center' if pc else 'top',b)
def shaker(h,p):
    return f'''<svg class=sh width={h*.62} height={h} viewBox="0 0 62 100"><defs><clipPath id=cu><path d="M7 26H55L49 97H13Z"/></clipPath></defs><path d="M5 25H57L50 99H12Z" fill="#dfe9f01f" stroke="#0b0c0d" stroke-width=3 /><g clip-path="url(#cu)"><rect x=0 y={97-71*p:.0f} width=62 height=100 fill="#3f97ec"/><path d="M0 {97-71*p:.0f}q8 -6 16 0t16 0t16 0t16 0v7H0Z" fill="#9fd2ff"/><rect x=13 y=26 width=6 height=70 fill="#fff5"/></g>{"".join(f'<path d="M44 {y}h8" stroke="#fffc" stroke-width=2 />' for y in (44,58,72,86))}<rect x=2 y=12 width=58 height=15 rx=3 fill="#c8323a" stroke="#0b0c0d" stroke-width=2.5 /><rect x=30 y=2 width=20 height=12 rx=3 fill="#24272a" stroke="#0b0c0d" stroke-width=2.5 /></svg>'''
def lift(n,pc):
    W,H=(1220,745) if pc else (844,390); s=1 if pc else .74; b=rbx()
    b+=f'<div class="a row" style="left:18px;bottom:14px;gap:{12*s}px;align-items:flex-end">{shaker(150*s,.76)}<div><div class="k chalk" style="font-size:{44*s}px;line-height:1">82</div><div class="k chalk" style="font-size:{22*s}px;line-height:1.1">STAMINA</div></div><div style="text-align:center;margin-left:{12*s}px;position:relative">{im("muscles_alt",96*s,"filter:drop-shadow(0 0 10px #f1785299) drop-shadow(0 4px 3px #000a)")}<div style="margin-top:{-20*s}px">{tape(116*s,31*s,EMB,f"<span class=k style=font-size:{20*s}px>PUMP 21</span>",21,ink="#fff",rot=-3)}</div></div></div>'
    b+=f'<div class=a style="left:18px;bottom:{182*s}px">'+tape(172*s,38*s,WHT,f'<span class=k style="font-size:{22*s}px">AUTO REP</span>',22,rot=-2)+'</div>'
    tally=f'<svg width={86*s} height={76*s} viewBox="0 0 86 76" style="overflow:visible">'+''.join(f'<path d="M{12+i*17} {8+i%2*3}Q{9+i*17} 38 {13+i*17} 70" stroke="#F6F3EA" stroke-width=8 stroke-linecap=round fill=none opacity={1 if i<2 else .22} />' for i in range(4))+'<path d="M0 58L76 16" stroke="#F6F3EA" stroke-width=8 stroke-linecap=round opacity=.22 /></svg>'
    b+=f'<div class=a style="right:20px;bottom:16px;text-align:right"><div class="row chalk" style="justify-content:flex-end;gap:{16*s}px;margin-bottom:{4*s}px">{tally}<div class=k style="font-size:{104*s}px;line-height:.9">2</div><div class=k style="font-size:{34*s}px;align-self:flex-end">REPS</div></div><div class=row style="justify-content:flex-end">'+tape(150*s,48*s,WHT,f'<span class=k style="font-size:{31*s}px">315 LB</span>',24,rot=-1.5)+f'<div style="margin-left:-6px">'+tape(130*s,42*s,BLU,f'<span class=k style="font-size:{22*s}px">CHANGE</span>',25,ink='#fff',rot=2)+'</div></div></div>'
    w=420*s if pc else 270; h=34 if pc else 26
    b+=f'<div class=a style="left:{50 if pc else 51.5}%;margin-left:{-w/2}px;bottom:{26 if pc else 14}px;width:{w}px;height:{h}px"><svg class=sh width={w} height={h} style="overflow:visible"><rect x=0 y={h*.36} width={w} height={h*.28} rx=3 fill="url(#st2)" stroke="#0b0c0d" stroke-width=2 /><defs><linearGradient id=st2 x1=0 y1=0 x2=0 y2=1><stop offset=0 stop-color="#6b737b"/><stop offset=.4 stop-color="#eef1f3"/><stop offset=1 stop-color="#565d64"/></linearGradient></defs></svg><div class=a style="left:54%;top:0">{tape(w*.22,h,GRN,f"<span class=k style=font-size:{h*.62}px>PUSH!</span>",31,ink="#fff")}</div><svg class="a sh" style="left:24%;top:{-h*.35}px" width={h*.5} height={h*1.7} viewBox="0 0 20 68"><rect x=2 y=2 width=16 height=64 rx=4 fill="{RED}" stroke="#fff" stroke-width=3 /></svg></div>'
    b+=f'<div class="a k chalk" style="left:{"59%" if pc else "57%"};top:{"25%" if pc else "24%"};font-size:{34*s}px;color:#ffd35a;transform:rotate(-7deg)">+$1,240</div>'
    b+=f'<div class=a style="right:16px;top:12px">'+tape(118*s if pc else 96,42*s if pc else 36,RED,f'<span class=k style="font-size:{24*s if pc else 20}px">STOP</span>',27,ink='#fff',rot=2)+'</div>'
    page(n,W,H,'lift.jpg','center' if pc else 'top',b)
def phys(n,pc):
    W,H=(1220,745) if pc else (844,390); s=1 if pc else .6
    size,pos=('1586px auto','-211px -110px') if pc else ('980px auto','-126px -125px')
    b='<div class=a style="inset:0;background:linear-gradient(90deg,#0a0b0c30,#0a0b0c10 38%,#0a0b0ccc 60%)"></div>'
    # height chart: you against the wall
    X,Y,HH=(96,92,590) if pc else (62,40,330)
    t=f'<svg class="a sh" style="left:{X-52*s}px;top:{Y}px" width={64*s} height={HH} viewBox="0 0 {64*s} {HH}"><rect width={56*s} height={HH} rx=3 fill="{YEL}" stroke="#0b0c0d" stroke-width=2 />'
    for i in range(19): y=8+i*(HH-16)/18; t+=f'<path d="M{56*s} {y:.1f}h{-(30 if i%6==0 else 14)*s:.1f}" stroke="#17181a" stroke-width={3 if i%6==0 else 2} />'
    b+=t+'</svg>'
    py=Y+HH*(.218 if pc else .20)
    b+=f'<div class=a style="left:{X}px;top:{py}px;width:{(330 if pc else 214)}px;height:0;border-top:{max(3,4*s)}px dashed #F6F3EA;filter:drop-shadow(0 2px 2px #000)"></div><div class=a style="left:{X+4}px;top:{py-52*s if pc else py-34}px">{tape(150*s if pc else 104,46*s if pc else 32,WHT,f"<span class=k style=font-size:{30*s if pc else 21}px>5&prime;7.2&Prime;</span>",41,rot=-3)}</div>'
    b+=f'<div class="a k chalk" style="left:{X+8}px;top:{Y+4}px;font-size:{24*s if pc else 16}px;color:#ffd35a">NEXT: SPURT 11</div>' if pc else ''
    # clipboard
    cw,ch=(620,650) if pc else (440,368); cx,cy=W-cw-(54 if pc else 24),(62 if pc else 16)
    b+=f'<div class="a" style="left:{cx}px;top:{cy}px;width:{cw}px;height:{ch}px;transform:rotate(.7deg);filter:drop-shadow(0 12px 16px #000c)"><div class=a style="inset:0;border-radius:{14*s}px;background:repeating-linear-gradient(92deg,#0000 0 9px,#0000000f 9px 11px),linear-gradient(#8a5a33,#6d4325);box-shadow:inset 0 2px 0 #ffffff30,inset 0 -4px 0 #0005"></div><div class=a style="left:{16*s}px;right:{16*s}px;top:{30*s}px;bottom:{16*s}px;background:repeating-linear-gradient(#0000 0 {33*s}px,#3a70b01c {33*s}px {34.5*s}px),linear-gradient(#f4eedd,#e9e0c9);box-shadow:0 2px 4px #0008"></div><svg class="a sh" style="left:{cw/2-80*s}px;top:{-20*s}px" width={160*s} height={62*s} viewBox="0 0 160 62"><path d="M56 22a24 20 0 0 1 48 0h40q10 0 10 10v18q0 8-8 8H14q-8 0-8-8V32q0-10 10-10Z" fill="#aab2b9" stroke="#0b0c0d" stroke-width=3 /><path d="M16 27h128" stroke="#fff" stroke-width=3 opacity=.8 /><circle cx=80 cy=20 r=8 fill="#33383d"/></svg></div>'
    px=cx+34*s; pw=cw-68*s; ink='#1b1c1f'
    b+=f'<div class="a k" style="left:{px}px;top:{cy+(50 if pc else 26)}px;font-size:{44 if pc else 27}px;color:{ink};line-height:1">MY BODY</div>'
    tb=''.join(f'<div style="margin-left:-4px">{tape((98 if pc else 72),(36 if pc else 30),c,f"<span class=k style=font-size:{19 if pc else 15}px>{q}</span>",50+i,ink=k,rot=r)}</div>' for i,(q,c,k,r) in enumerate((('GLOW',WHT,ink,-2),('LIFTS',WHT,ink,1.5))))
    b+=f'<div class="a row" style="right:{W-cx-cw+(78 if pc else 54)}px;top:{cy+(54 if pc else 26)}px">{tb}</div>'
    b+=f'<div class=a style="right:{W-cx-cw+(6 if pc else 6)}px;top:{cy+(30 if pc else 14)}px">'+f'<svg width={62 if pc else 44} height={62 if pc else 44} viewBox="0 0 60 60"><path d="M14 14Q30 32 48 47M47 12Q30 28 13 48" stroke="{RED}" stroke-width=9 stroke-linecap=round fill=none /></svg></div>'
    G=pw/3; top=cy+(112 if pc else 60); ih=(212 if pc else 113)
    M=[('Chest',4),('Legs',5),('Back',7),('Core',7),('Shoulders',8),('Arms',9)]
    for i,(m,v) in enumerate(M):
        x=px+(i%3)*G+4; y=top+(i//3)*ih; r=[-2,1.4,-1,1.8,-1.5,1][i]; pw2=G-14*s-2; a=ih*(.585)
        b+=f'<div class=a style="left:{x}px;top:{y}px;width:{pw2}px;height:{ih-(16 if pc else 8)}px;background:#fffdf6;padding:{5 if pc else 3}px;transform:rotate({r}deg);box-shadow:0 3px 6px #0007"><div style="height:{a}px;overflow:hidden;display:flex;align-items:center;justify-content:center;background:#111"><img src=art_{m}.png style="width:{pw2*1.12}px"></div><div class=k style="color:{ink};font-size:{23 if pc else 15}px;line-height:1.15;text-align:center;margin-top:{2 if pc else 0}px">{m.upper()}</div><div style="padding:0 {5*s}px">{barbell(pw2-26*s,26 if pc else 15,v).replace("class=sh","")}</div></div>'
    b+=f'<svg class=a style="left:{px-10*s}px;top:{top-14*s}px;overflow:visible" width={G+8*s} height={ih} viewBox="0 0 200 190" preserveAspectRatio="none"><path d="M30 20C90 -8 190 4 194 88C198 176 110 190 60 184C6 176 -6 60 46 14" stroke="{RED}" stroke-width=6 fill=none stroke-linecap=round /></svg>'
    by=top+2*ih+(8 if pc else 2)
    b+=f'<div class="a k" style="left:{px}px;top:{by}px;width:{pw*.4}px;font-size:{25 if pc else 16}px;color:{RED};line-height:1.05;transform:rotate(-3deg)">CHEST IS<br>SLACKING!</div>'
    b+=f'<div class=a style="left:{px+pw*.36}px;top:{by-(2 if pc else 4)}px">{tape(pw*.64,64 if pc else 42,EMB,f"<span class=k style=font-size:{34 if pc else 23}px>TRAIN CHEST</span>",61,ink="#fff",rot=-1)}</div>'
    page(n,W,H,'phys.jpg',f'{pos};background-size:{size}',b)
def page(name,W,H,bg,pos,body):
    open(name+'.html','w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>{CSS}</style><body style="--W:{W}px;--H:{H}px"><div class=bg style="background-image:url({bg});background-position:{pos}"></div>{digits(body)}')
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars',f'--force-device-scale-factor={1.3 if W>900 else 1.7}','--allow-file-access-from-files',f'--window-size={W},{H}',f'--screenshot={D}/{name}.png',f'--user-data-dir={os.environ["TEMP"]}/ih_{name}',f'file:///{D}/{name}.html'],capture_output=True,timeout=40)
J=dict(walk_pc=lambda n:walk(n,1),walk_ph=lambda n:walk(n,0),lift_pc=lambda n:lift(n,1),lift_ph=lambda n:lift(n,0),phys_pc=lambda n:phys(n,1),phys_ph=lambda n:phys(n,0))
os.chdir(D)
with ThreadPoolExecutor(2) as ex: list(ex.map(lambda n:J[n](n),sys.argv[1:] or J))
