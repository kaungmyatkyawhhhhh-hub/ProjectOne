# Three modern GUI looks. python gen.py [names]
import subprocess,os,sys
from concurrent.futures import ThreadPoolExecutor
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/");os.chdir(D);S='../ironhouse/'
if not os.path.exists('me_ok.png'):
    import cv2,numpy as np
    i=cv2.imread('me.png',-1);a=i[:,:,3].copy()
    for p in ([(60,505),(100,505),(104,535),(112,552),(60,560)],[(499,280),(620,280),(620,498),(520,482),(490,476),(490,430),(500,390)],[(660,480),(714,480),(714,830),(645,830),(640,700),(655,640),(660,600)],[(238,668),(246,690),(268,740),(276,768),(240,800),(222,840),(208,810),(215,770)],[(490,745),(512,700),(530,690),(552,800),(535,815),(515,800)],[(60,650),(104,650),(110,720),(134,785),(128,818),(60,830)],[(60,890),(110,900),(220,896),(212,960),(60,960)],[(378,985),(396,960),(402,1050),(425,1105),(440,1150),(375,1210),(376,1236),(290,1236),(330,1205),(392,1165),(385,1140),(356,1125),(362,1080),(380,1030)],[(230,1085),(262,1080),(286,1140),(255,1160),(230,1160)],[(640,300),(714,300),(714,520),(650,500)],[(492,430),(640,430),(640,494),(560,497),(512,480)],[(60,495),(160,495),(124,528),(106,552),(60,575)],[(476,270),(505,270),(505,340),(490,318)],[(415,100),(452,100),(452,135),(415,135)],[(480,100),(520,100),(520,130),(480,120)]):
        cv2.fillPoly(a,[np.array(p,np.int32)],0)
    # recolour the red outline to a soft rim
    b,g,r=[i[:,:,k].astype(int) for k in range(3)];yy=np.arange(i.shape[0])[:,None]
    red=((r-g>70)&(r-b>60)&(yy>478)).astype(np.uint8)*255;red=cv2.dilate(red,np.ones((5,5),np.uint8))
    i[:,:,:3]=cv2.inpaint(i[:,:,:3],red,7,cv2.INPAINT_TELEA);i[:,:,3]=cv2.GaussianBlur(a,(5,5),0)
    h=i.shape[0];t=np.linspace(0,1,h)[:,None]
    al=i[:,:,3].astype(float)/255;al=cv2.GaussianBlur(al,(0,0),2.2);al=np.clip((al-.5)*5+.5,0,1)
    sh=al-np.roll(np.roll(al,-7,1),6,0);rim=np.clip(cv2.GaussianBlur(np.clip(sh,0,1),(0,0),1.6),0,1)
    base=np.dstack([(44-22*t)*np.ones_like(al),(36-18*t)*np.ones_like(al),(32-16*t)*np.ones_like(al)])
    i=np.dstack([np.clip(base+rim[:,:,None]*120,0,255),al*255]).astype(np.uint8)
    ys,xs=np.where(i[:,:,3]>30);cv2.imwrite('me_ok.png',i[ys.min():ys.max()+1,xs.min():xs.max()+1])
CSS='''@font-face{font-family:M;font-weight:900;src:url(../ironhouse/Montserrat-Black.ttf)}@font-face{font-family:M;font-weight:700;src:url(../ironhouse/Montserrat-Bold.ttf)}@font-face{font-family:M;font-weight:500;src:url(../ironhouse/Montserrat-Medium.ttf)}
*{box-sizing:border-box;margin:0}body{width:1220px;height:745px;overflow:hidden;font-family:M;font-weight:900;color:#fff;position:relative;background:#111}
.a{position:absolute}.r{display:flex;align-items:center}.i{font-style:italic}.sh{text-shadow:0 2px 6px #000b,0 0 2px #000}
.bg{position:absolute;inset:-20px;background-size:cover}'''
RB=''.join(f'<div class=a style="left:{14+k*52}px;top:8px;width:44px;height:44px;border-radius:50%;background:#101114c0"></div>' for k in range(2))
def im(f,s,x='',o=1): return f'<img src={S if o else ""}{f}.png style="width:{s}px;height:{s}px;object-fit:contain;{x}">'
def me(h,x,y,st=''): return f'<img class=a src=me_ok.png style="height:{h}px;left:{x}px;top:{y}px;{st}">'
SP=dict(CHEST=[(.5,.375,.24,.05)],ARMS=[(.1,.46,.13,.11),(.9,.46,.13,.11)],LEGS=[(.36,.72,.17,.19),(.66,.72,.17,.19)],BACK=[(.5,.41,.33,.10)],SHOULDERS=[(.13,.36,.13,.05),(.87,.36,.13,.05)],CORE=[(.5,.475,.16,.075)])
def zoom(m,w,h,st='',c='#ff6a1f',f=.80,cy=None):
    # stand-in body with the muscle lit up
    iw=w*f;ih=iw*2.07;cy=cy or (.74 if m=='LEGS' else .42);x=(w-iw)/2;y=h/2-ih*cy
    sp=','.join(f'radial-gradient(ellipse {a*iw}px {b*ih}px at {u*iw}px {v*ih}px,{c} 55%,#0000 100%)' for u,v,a,b in SP[m])
    return f'<div style="width:{w}px;height:{h}px;overflow:hidden;position:relative;{st}"><img class=a src=me_ok.png style="width:{iw}px;left:{x}px;top:{y}px"><div class=a style="left:{x}px;top:{y}px;width:{iw}px;height:{ih}px;background:{sp};-webkit-mask:url(me_ok.png) 0 0/100% 100%"></div></div>'
NB=lambda x,y,c='#ffffff90':f'<div class="a" style="left:{x-70}px;top:{y}px;width:140px;text-align:center;font-size:15px;line-height:1.2;color:{c}">NEW BODY<br>GOES HERE</div>'
ML=[('CHEST',38),('LEGS',52),('BACK',66),('CORE',71),('SHOULDERS',80),('ARMS',89)]
def dot(s,st='right:-6px;top:-6px'): return f'<div class=a style="{st};min-width:{s}px;height:{s}px;border-radius:{s}px;background:#ff2d3d;font:900 {s*.66}px/{s}px M;text-align:center;font-style:normal">1</div>'
# ---------- A: HYPE (sports-game broadcast): slanted, huge italic numbers, one hot colour
HOT='linear-gradient(100deg,#ff3d1f,#ff8a1f)'
sk=lambda w,h,c,inner,st='',k=-12:f'<div class=a style="{st};width:{w}px;height:{h}px"><div class=a style="inset:0;background:{c};transform:skewX({k}deg)"></div><div class="r i" style="position:relative;width:100%;height:100%;padding:0 {h*.42}px">{inner}</div></div>'
def seg(w,h,p,n=20,on='#ff6a1f'): return f'<div class=r style="gap:3px;transform:skewX(-20deg);width:{w}px;height:{h}px">'+''.join(f'<i style="flex:1;height:100%;background:{on if k<p*n/100 else "#ffffff2e"}"></i>' for k in range(n))+'</div>'
def A_walk():
    b=RB+f'<div class=a style="inset:0;background:linear-gradient(90deg,#000b,#0000 20%),linear-gradient(200deg,#000d,#0000 32%)"></div>'+RB
    b+=f'<div class="a r i sh" style="left:134px;top:8px;gap:8px;font-size:32px">{im("coin",38)}251,200<span style="font-size:18px;color:#ffffffb0;margin:8px 0 0 14px">93K EXP</span></div>'
    for k,(ic,t) in enumerate((('shop','SHOP'),('muscles_alt','BODY'),('inventory','LOCKER'),('menu','MORE'))):
        hot=k==0; b+=sk(198,62,HOT if hot else 'linear-gradient(90deg,#000000d0,#0000)',f'{im(ic,58,"margin:-8px 10px 0 -2px;filter:drop-shadow(0 4px 4px #000a)")}<span class=sh style="font-size:26px">{t}</span>',f'left:-8px;top:{212+k*72}px')
        if k==3: b+=f'<div class=a style="left:168px;top:{212+k*72+8}px;width:20px;height:20px">{dot(22,"left:0;top:0")}</div>'
    b+=f'<div class="a i sh" style="right:22px;top:2px;text-align:right"><div style="font-size:20px;color:#ffffffc8;margin-bottom:-14px;margin-right:6px">NEXT SPURT</div><div style="font-size:88px;line-height:1;letter-spacing:-5px;padding-right:8px;background:linear-gradient(#fff 40%,#ffb37a);-webkit-background-clip:text;color:transparent;text-shadow:none;filter:drop-shadow(0 3px 5px #000c)">89%</div>{seg(300,14,89)}</div>'
    b+=f'<div class="a r i sh" style="right:26px;top:122px;gap:16px;font-size:18px">{im("coin",24,"margin-right:-10px")}x2.25{im("o_zap",26,"margin-right:-12px")}x1.12<span style="color:#ff9a4a">LEGS x2</span></div>'
    b+=f'<div class=a style="right:356px;top:14px">{im("gift",74,"filter:drop-shadow(0 4px 5px #000b)")}{dot(24)}</div>'
    return b
def A_lift():
    b='<div class=a style="inset:0;background:linear-gradient(0deg,#000d,#0000 34%)"></div>'+RB
    b+=f'<div class="a i sh" style="right:30px;bottom:14px;text-align:right"><div class=r style="justify-content:flex-end;gap:10px"><span style="font-size:190px;line-height:.8;letter-spacing:-8px;background:linear-gradient(#fff 35%,#ff7a2a);-webkit-background-clip:text;color:transparent;text-shadow:none;padding:0 14px 6px 0;filter:drop-shadow(0 5px 6px #000c)">2</span><span style="font-size:40px;align-self:flex-end;margin-bottom:8px">REPS</span></div><div style="height:56px"></div></div>'+sk(290,48,'#fff','<span style="color:#111;font-size:30px">315 LB</span><span style="color:#ff4a1f;font-size:19px;margin-left:auto">CHANGE</span>','right:26px;bottom:18px')
    b+=f'<div class="a i sh" style="left:28px;bottom:16px"><div class=r style="font-size:20px;gap:8px;margin-bottom:4px">{im("o_flame",30)}PUMP <span style="color:#ff9a4a">21%</span></div><div class=r style="align-items:flex-end;gap:10px"><span style="font-size:72px;line-height:.9;letter-spacing:-3px">82</span><span style="font-size:22px;margin-bottom:6px;color:#8fd0ff">STAMINA</span></div>{seg(320,18,76,16,"#3fa9ff")}</div>'
    b+=f'<div class=a style="left:50%;margin-left:-215px;bottom:26px;width:430px"><div class="i sh" style="text-align:center;font-size:30px;margin-bottom:8px">PUSH ON GREEN</div><div class=a style="inset:auto 0 0 0;height:24px;transform:skewX(-20deg);background:#000a"><i class=a style="left:50%;width:30%;height:100%;background:#ffb02e"></i><i class=a style="left:58%;width:14%;height:100%;background:#2dff8e;box-shadow:0 0 18px #2dff8e90"></i><i class=a style="left:26%;width:7px;top:-7px;bottom:-7px;background:#fff"></i></div><div style="height:24px"></div></div>'
    b+=f'<div class="a i sh" style="left:58%;top:27%;font-size:44px;color:#ffd23f;transform:rotate(-5deg)">+$1,240</div>'+sk(126,46,HOT,'<span style="font-size:23px;margin:auto">STOP</span>','right:28px;top:14px')+sk(166,42,'#000b',f'{im("o_timer",30,"margin-right:8px")}<span style="font-size:20px">AUTO</span>','left:28px;bottom:172px')
    return b
def A_phys():
    b='<div class=a style="inset:0;background:linear-gradient(100deg,#ff3d1f 0,#ff8a1f 40%,#0000 40.2%),linear-gradient(#0d0e11f2,#0d0e11fa)"></div>'
    b+='<div class="a i" style="left:-14px;top:56px;font-size:236px;line-height:.86;letter-spacing:-16px;color:#ffffff38;width:640px">5&prime;7<br>.2</div>'
    b+=f'<div class=a style="left:398px;top:-40px;width:26px;height:860px;background:#fff;transform:skewX(-10deg)"></div>'
    b+=me(690,46,40,'filter:drop-shadow(18px 14px 0 #0003)')+NB(212,350)
    b+=f'<div class="a i sh" style="left:24px;bottom:20px"><div style="font-size:66px;line-height:.9;letter-spacing:-3px">5&prime;7.2&Prime;</div><div style="font-size:24px">SPURT 10</div></div>'
    b+='<div class="a i" style="left:500px;top:34px;font-size:60px;letter-spacing:-2px;line-height:1">YOUR BODY</div><div class="a r i" style="left:504px;top:104px;gap:26px;font-size:21px;color:#ffffff80"><span style="color:#fff;border-bottom:5px solid #ff5a1f;padding-bottom:4px">MUSCLES</span><span style="padding-bottom:9px">GLOW</span><span style="padding-bottom:9px">LIFTS</span></div><div class=a style="right:34px;top:34px;font-size:40px">✕</div>'
    for k,(m,p) in enumerate(ML):
        hot=k==0;y=164+k*72+(18 if k else 0);h=82 if hot else 62;x=486-k*11
        z=zoom(m,150,h,'transform:skewX(12deg)',c='#fff' if hot else '#ff6a1f',f=.72)
        b+=f'<div class=a style="left:{x}px;top:{y}px;width:{670 if hot else 630}px;height:{h}px;transform:skewX(-12deg);background:{HOT if hot else "#1d2026"};overflow:hidden"><div class=a style="left:0;top:0;width:150px;height:{h}px;overflow:hidden;background:{"#ff9a5c" if hot else "#4a525f"}">{z}</div><div class="a r i" style="left:176px;right:26px;top:0;bottom:0;transform:skewX(12deg);gap:18px"><span style="font-size:{34 if hot else 26}px;width:210px">{m}</span><div style="flex:1;height:{14 if hot else 10}px;transform:skewX(-20deg);background:#0005"><div style="width:{p}%;height:100%;background:{"#fff" if hot else "#ff6a1f"}"></div></div><span style="font-size:{34 if hot else 26}px;width:64px;text-align:right">{p}</span></div></div>'
    b+=sk(650,74,'#fff','<span style="color:#111;font-size:40px;margin:auto;letter-spacing:-1px">TRAIN CHEST <span style="color:#ff4a1f">&raquo;</span></span>','left:436px;bottom:26px')
    return b
# ---------- B: POP CARDS: bright gradient cards, art breaks out of the frame
G=dict(CHEST=('#ff5a4f','#b3173f'),LEGS=('#36a8ff','#1a49c9'),BACK=('#a66bff','#5a22c4'),CORE=('#ffc53a','#e0780f'),SHOULDERS=('#ff8c3a','#d1430f'),ARMS=('#38d989','#0c8a63'))
g=lambda c:f'linear-gradient(160deg,{c[0]},{c[1]})'
def rays(o=.16): return f'<div class=a style="inset:0;background:repeating-conic-gradient(from 0deg at 50% 60%,#fff 0 8deg,#0000 8deg 20deg);opacity:{o};-webkit-mask:radial-gradient(circle at 50% 60%,#000,#0000 72%)"></div>'
def tileB(ic,t,c,s=92,d=0): return f'<div style="position:relative;width:{s}px;height:{s}px"><div class=a style="inset:{s*.16}px 0 0 0;border-radius:14px;background:{g(c)};box-shadow:0 5px 12px #0009,inset 0 0 0 2px #ffffff38;overflow:hidden">{rays(.13)}</div>{im(ic,s*.76,f"position:absolute;left:{s*.12}px;top:{-s*.06}px;filter:drop-shadow(0 5px 4px #0007)")}<div class="a sh" style="left:0;right:0;bottom:5px;text-align:center;font-size:{s*.185}px">{t}</div>{dot(24,"right:-7px;top:4px") if d else ""}</div>'
def pillB(w,h,inner,st): return f'<div class="a r" style="{st};width:{w}px;height:{h}px;border-radius:{h*.3}px;background:#12141be0;box-shadow:inset 0 0 0 2px #ffffff1f;padding:0 {h*.3}px;gap:{h*.18}px">{inner}</div>'
def barB(w,h,p,c): return f'<div style="width:{w};height:{h}px;border-radius:{h}px;background:#0007;overflow:hidden"><div style="width:{p}%;height:100%;border-radius:{h}px;background:{c}"></div></div>'
def B_walk():
    b=RB+pillB(196,46,f'{im("coin",48,"margin-left:-24px")}<span style="font-size:25px">251,200</span>','left:142px;top:8px')+pillB(136,46,f'{im("o_dumbbell",46,"margin-left:-22px")}<span style="font-size:23px">93K</span>','left:366px;top:8px')
    b+='<div class=a style="left:20px;top:168px;display:grid;gap:14px">'+tileB('shop','SHOP',G['CHEST'])+tileB('muscles_alt','BODY',G['BACK'])+tileB('inventory','ITEMS',G['LEGS'])+tileB('menu','MORE',('#4c5568','#242b3a'),d=1)+'</div>'
    b+=f'<div class=a style="right:18px;top:16px;width:350px;height:92px;border-radius:18px;background:{g(G["ARMS"])};box-shadow:0 6px 16px #0009,inset 0 0 0 2px #ffffff40;overflow:hidden">{rays()}</div><div class=a style="right:264px;top:-4px;width:104px;height:112px;overflow:hidden;border-radius:0 0 0 18px"><img class=a src=me_ok.png style="width:118px;left:-7px;top:2px"></div><div class="a sh" style="right:36px;top:25px;width:222px"><div class=r style="justify-content:space-between"><span style="font-size:24px">SPURT 11</span><span style="font-size:30px">89%</span></div><div style="height:6px"></div>{barB("222px",20,89,"#fff")}</div>'
    b+=f'<div class=a style="right:386px;top:4px">{tileB("gift","XMAS",G["CHEST"],100,1)}</div>'
    for k,(ic,t,w) in enumerate((('coin','2.25x',108),('o_zap','1.12x',104),('o_dumbbell','LEGS 2x',138))): b+=pillB(w,34,f'{im(ic,32,"margin-left:-14px")}<span style="font-size:17px">{t}</span>',f'right:{18+[260,144,0][k]}px;top:120px')
    return b
def B_lift():
    b=RB+f'<div class=a style="left:20px;bottom:20px;width:380px;height:106px;border-radius:18px;background:#12141be8;box-shadow:inset 0 0 0 2px #ffffff1f"></div>{im("o_zap",92,"position:absolute;left:12px;bottom:42px;filter:drop-shadow(0 5px 4px #0008)")}<div class="a sh" style="left:112px;bottom:32px;width:270px"><div class=r style="justify-content:space-between;font-size:22px"><span>STAMINA</span><span style="font-size:28px">82</span></div>{barB("270px",22,76,"linear-gradient(90deg,#1f7bff,#4fd0ff)")}<div class=r style="gap:8px;margin-top:8px;font-size:16px">{im("o_flame",22)}PUMP{barB("150px",12,21,"linear-gradient(90deg,#ff5a1f,#ffc53a)")}21%</div></div>'
    b+=f'<div class=a style="right:20px;bottom:20px;width:300px;height:146px;border-radius:20px;background:{g(G["SHOULDERS"])};box-shadow:0 6px 16px #0009,inset 0 0 0 2px #ffffff40;overflow:hidden">{rays()}</div><div class="a sh" style="right:44px;bottom:66px;font-size:150px;line-height:.8;-webkit-text-stroke:0">2</div><div class="a sh" style="right:170px;bottom:94px;font-size:38px">REPS</div><div class="a r" style="right:32px;bottom:32px;width:276px;height:44px;border-radius:12px;background:#0006;padding:0 6px 0 14px;font-size:24px;justify-content:space-between">315 LB<span style="background:#fff;color:#c8400f;border-radius:9px;padding:6px 12px;font-size:16px">CHANGE</span></div>'
    b+=f'<div class=a style="left:50%;margin-left:-190px;bottom:28px;width:380px"><div class=sh style="text-align:center;font-size:26px;margin-bottom:8px">TAP ON GREEN!</div><div style="position:relative;height:30px;border-radius:12px;background:#12141be8;box-shadow:inset 0 0 0 2px #ffffff30"><i class=a style="left:48%;width:36%;top:4px;bottom:4px;border-radius:8px;background:#ffb52e"></i><i class=a style="left:57%;width:18%;top:4px;bottom:4px;border-radius:8px;background:#35e58b"></i><i class=a style="left:25%;width:10px;top:-7px;bottom:-7px;border-radius:5px;background:#fff;box-shadow:0 2px 6px #000"></i></div></div>'
    b+='<div class="a sh" style="left:58%;top:26%;font-size:44px;color:#ffd84a;-webkit-text-stroke:1px #7a4a00">+$1,240</div>'+f'<div class="a r" style="right:20px;top:14px;height:48px;padding:0 22px;border-radius:14px;background:{g(G["CHEST"])};font-size:22px;box-shadow:inset 0 0 0 2px #ffffff40">STOP</div>'+pillB(170,46,f'{im("o_timer",44,"margin-left:-22px")}<span style="font-size:19px">AUTO REP</span>','left:36px;bottom:142px')
    return b
def B_phys():
    b='<div class=a style="inset:0;background:#0b0d14b8"></div>'
    b+=f'<div class=a style="left:70px;top:96px;width:390px;height:594px;border-radius:26px;background:linear-gradient(170deg,#38d989,#0a6f6a);box-shadow:0 14px 34px #000b,inset 0 0 0 3px #ffffff40;overflow:hidden">{rays(.18)}</div>'+me(640,112,30,'filter:drop-shadow(0 10px 10px #0007)')+NB(268,316)
    b+='<div class=a style="left:70px;top:566px;width:390px;height:124px;border-radius:0 0 26px 26px;background:linear-gradient(#0000,#032a28e6 60%)"></div><div class="a sh" style="left:96px;top:606px;font-size:58px;line-height:1">5&prime;7.2&Prime;</div><div class="a" style="left:310px;top:626px;background:#fff;color:#0a6f6a;border-radius:10px;padding:6px 14px;font-size:20px">SPURT 10</div>'
    b+='<div class="a sh" style="left:496px;top:50px;font-size:46px">MY BODY</div><div class="a r" style="right:132px;top:56px;gap:8px;font-size:18px"><span style="background:#fff;color:#111;border-radius:12px;padding:11px 16px">MUSCLES</span><span style="background:#ffffff1f;border-radius:12px;padding:11px 16px">GLOW</span><span style="background:#ffffff1f;border-radius:12px;padding:11px 16px">LIFTS</span></div><div class="a r" style="right:66px;top:54px;width:50px;height:50px;border-radius:14px;background:#ff3b4a;justify-content:center;font-size:26px">✕</div>'
    for k,(m,p) in enumerate(ML):
        W,H=212,206;x=496+(k%3)*224;y=134+(k//3)*222;c=G[m]
        b+=f'<div class=a style="left:{x}px;top:{y}px;width:{W}px;height:{H}px;border-radius:20px;background:{g(c)};box-shadow:0 8px 16px #0009,inset 0 0 0 {5 if k==0 else 2}px {"#fff" if k==0 else "#ffffff40"};overflow:hidden">{rays(.17)}<div class=a style="left:10px;top:6px">{zoom(m,W-20,H-72,"-webkit-mask:linear-gradient(#000 78%,#0000)",c="#fff",f=.70)}</div><div class="a sh r" style="left:16px;right:16px;bottom:34px;justify-content:space-between;font-size:{21 if len(m)<9 else 18}px">{m}<span style="font-size:22px">{p}%</span></div><div class=a style="left:16px;bottom:15px">{barB("180px",13,p,"#fff")}</div></div>'
        if k==0: b+=f'<div class=a style="left:{x+14}px;top:{y-13}px;background:#fff;color:#b3173f;border-radius:9px;padding:4px 12px;font-size:16px">TRAIN NEXT</div>'
    b+=f'<div class="a r sh" style="left:496px;top:596px;width:660px;height:84px;border-radius:22px;background:linear-gradient(#5cf09c,#17b265);box-shadow:0 8px 18px #0009,inset 0 0 0 3px #ffffff50;justify-content:center;font-size:38px">TRAIN CHEST</div>'
    return b
# ---------- C: PULSE: no boxes; your body is the menu; glowing rings and lines
CY='#19f0c8'
def ring(s,p,c1,c2,w,inner='',idn='r',bg='#ffffff26'):
    R=50-w/2;L=2*3.14159*R;return f'<div style="position:relative;width:{s}px;height:{s}px"><svg width={s} height={s} viewBox="0 0 100 100" style="transform:rotate(-90deg);filter:drop-shadow(0 0 7px {c1}aa)"><defs><linearGradient id={idn}><stop stop-color="{c1}"/><stop offset=1 stop-color="{c2}"/></linearGradient></defs><circle cx=50 cy=50 r={R} fill="#07090d99" stroke="{bg}" stroke-width={w} /><circle cx=50 cy=50 r={R} fill=none stroke="url(#{idn})" stroke-width={w} stroke-linecap=round stroke-dasharray="{L*p/100} {L}"/></svg><div class="a r" style="inset:0;justify-content:center;flex-direction:column">{inner}</div></div>'
def C_walk():
    b='<div class=a style="inset:0;background:linear-gradient(200deg,#000c,#0000 30%),linear-gradient(90deg,#000a,#0000 16%)"></div>'+RB
    b+=f'<div class="a r sh" style="left:140px;top:12px;font-size:28px;gap:8px">{im("coin",34)}251,200<span style="color:{CY};margin-left:20px">93K</span><span style="font-size:15px;color:#ffffffa0">EXP</span></div>'
    for k,(ic,t) in enumerate((('shop','Shop'),('muscles_alt','Body'),('inventory','Items'),('menu','More'))): b+=f'<div class=a style="left:22px;top:{186+k*100}px;width:78px;text-align:center">{ring(78,100,CY if k else "#ff5a3c","#22a7ff" if k else "#ffb13c",4,im(ic,50),f"n{k}")}<div class=sh style="font-size:17px;margin-top:2px">{t}</div>{dot(22,"right:-2px;top:0") if k==3 else ""}</div>'
    b+=f'<div class=a style="right:22px;top:12px">{ring(138,89,CY,"#22a7ff",10,"<span style=font-size:36px;line-height:1>89%</span><span style=font-size:13px;color:#ffffffb0>SPURT_11</span>".replace("_"," "),"g1")}</div>'
    b+=f'<div class="a sh" style="right:176px;top:18px;text-align:right;font-size:19px;line-height:1.75"><div class=r style="justify-content:flex-end;gap:6px">2.25x{im("coin",26)}</div><div class=r style="justify-content:flex-end;gap:6px">1.12x{im("o_zap",26)}</div><div class=r style="justify-content:flex-end;gap:6px;color:#ff9a4a">2x legs{im("o_flame",26)}</div></div><div class=a style="right:310px;top:16px">{ring(84,100,"#ff3d5a","#ff9a3c",4,im("gift",54),"g2")}{dot(22,"right:-2px;top:0")}</div>'
    return b
def C_lift():
    b='<div class=a style="inset:0;background:linear-gradient(0deg,#000d,#0000 34%)"></div>'+RB
    b+=f'<div class=a style="left:26px;bottom:20px">{ring(150,76,"#22a7ff",CY,11,"<span style=font-size:46px;line-height:1>82</span><span style=font-size:14px;color:#ffffffb0>STAMINA</span>","l1")}</div><div class=a style="left:192px;bottom:20px">{ring(96,21,"#ff5a3c","#ffc53a",9,im("o_flame",34)+"<span style=font-size:18px;line-height:1>21%</span>","l2")}</div>'
    b+=f'<div class="a sh" style="right:34px;bottom:12px;text-align:right"><div style="font-size:170px;line-height:.86">2</div><div style="font-size:26px;color:#ffffffc0;margin-bottom:6px">reps</div><div style="font-size:38px">315 lb <span style="color:{CY};font-size:20px;margin-left:8px">Change</span></div></div>'
    # timing arc under the bar
    b+=f'<svg class=a style="left:400px;bottom:14px" width=420 height=150 viewBox="0 0 420 150"><g fill=none stroke-linecap=round><path id=ar d="M20 40Q210 190 400 40" stroke="#0009" stroke-width=26 /><path d="M20 40Q210 190 400 40" pathLength=100 stroke="#ffffff33" stroke-width=14 /><path d="M20 40Q210 190 400 40" pathLength=100 stroke="#ffb52e" stroke-width=14 stroke-dasharray="0 52 32 100" stroke-linecap=butt /><path d="M20 40Q210 190 400 40" pathLength=100 stroke="{CY}" stroke-width=18 stroke-dasharray="0 61 14 100" stroke-linecap=butt style="filter:drop-shadow(0 0 9px {CY})"/></g><circle cx=132 cy=99 r=15 fill="#fff" style="filter:drop-shadow(0 0 8px #fff)"/></svg><div class="a sh" style="left:0;right:0;bottom:92px;text-align:center;font-size:26px">Tap on green</div>'
    b+=f'<div class="a sh" style="left:58%;top:26%;font-size:42px;color:#ffd84a">+$1,240</div><div class="a r" style="right:24px;top:14px;height:46px;padding:0 24px;border-radius:23px;background:#ff3d5a;font-size:20px">Stop</div><div class="a r sh" style="left:30px;bottom:184px;gap:8px;font-size:19px">{im("o_timer",32)}Auto rep</div>'
    return b
def C_phys():
    b=f'<div class=a style="inset:0;background:radial-gradient(520px 520px at 50% 48%,#0c6f7a,#0a1526 70%,#070a12)"></div>'
    b+=f'<div class=a style="left:320px;top:70px;opacity:.95">{ring(580,89,CY,"#22a7ff",2.6,"","p1","#ffffff1c")}</div>'+me(560,474,66,f'filter:drop-shadow(0 0 22px {CY}90)')+NB(610,370)
    b+='<div class="a" style="left:44px;top:30px;font-size:44px">Your body</div><div class="a r" style="right:110px;top:42px;gap:28px;font-size:20px;color:#ffffff80"><span style="color:#fff">Muscles</span><span>Glow</span><span>Lifts</span></div><div class=a style="right:44px;top:32px;font-size:34px">✕</div>'
    pts=dict(CHEST=(44,150,580,285,0),CORE=(44,330,590,338,0),LEGS=(44,510,565,480,0),SHOULDERS=(926,150,715,262,1),ARMS=(926,330,724,340,1),BACK=(926,510,662,300,1))
    pv=dict(ML)
    for m,(x,y,tx,ty,R) in pts.items():
        hot=m=='CHEST';c=('#ff5a3c','#ffb13c') if hot else (CY,'#22a7ff');ex=x if R else x+250
        b+=f'<svg class=a style="inset:0" width=1220 height=745><path d="M{ex} {y+46}H{ex+(-40 if R else 40)}L{tx} {ty}" fill=none stroke="{c[0]}" stroke-width=2.5 opacity=.85 /><circle cx={tx} cy={ty} r=8 fill="{c[0]}" stroke="#fff" stroke-width=3 /></svg>'
        b+=f'<div class="a r" style="left:{x}px;top:{y}px;gap:14px;width:250px">{ring(92,pv[m],c[0],c[1],10,f"<span style=font-size:27px>{pv[m]}</span>","q"+m)}<div><div style="font-size:{25 if len(m)<9 else 21}px">{m.title()}</div>{"<div style=font-size:16px;color:#ff9a4a>Train next</div>" if hot else ""}</div></div>'
    b+=f'<div class="a" style="left:0;right:0;bottom:88px;text-align:center"><span class=sh style="font-size:50px">5&prime;7.2&Prime;</span></div><div class="a r" style="left:440px;bottom:22px;width:340px;height:64px;border-radius:32px;background:linear-gradient(90deg,#ff5a3c,#ffb13c);justify-content:center;font-size:28px;box-shadow:0 0 30px #ff5a3c80">Train chest</div>'
    return b
def page(n):
    k,s=n.split('_');bg=dict(walk='walk',lift='lift',phys='phys')[s];bl='filter:blur(9px);' if s=='phys' else 'inset:0;'
    open(n+'.html','w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>{CSS}</style><body><div class=bg style="background-image:url({S}{bg}.jpg);{bl}"></div>{globals()[n]()}')
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files','--window-size=1220,745',f'--screenshot={D}/{n}.png',f'--user-data-dir={os.environ["TEMP"]}/mg_{n}',f'file:///{D}/{n}.html'],capture_output=True,timeout=40);os.remove(n+'.html')
N=sys.argv[1:] or [f'{a}_{b}' for a in 'ABC' for b in ('walk','lift','phys')]
with ThreadPoolExecutor(2) as ex: list(ex.map(page,N))
from PIL import Image
for a in 'ABC':
    I=[Image.open(f'{a}_{b}.png').convert('RGB') for b in ('phys','walk','lift')];Z=Image.new('RGB',(1220,745*3+20))
    for j,i in enumerate(I): Z.paste(i,(0,j*755))
    Z.save(f'look_{a}.jpg',quality=88)
