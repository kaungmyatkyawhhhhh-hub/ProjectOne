# our menus with the bought icons: HUD, shop, items, daily reward, Christmas calendar; phone 844x390 + PC 1220x745. python gen.py [names]
import subprocess,os,sys
from concurrent.futures import ThreadPoolExecutor
D=os.path.dirname(os.path.abspath(__file__)).replace("\\","/");os.chdir(D);G='../gui_22dec/'
PK=lambda n:('pack/' if os.path.exists(f'pack/{n}.png') else 'own/')+n+'.png'
RED,BLU,PUR,GOL,ORA,GRN='#ff5a4a','#4aa3ff','#a878ff','#ffc23d','#ff8a3a','#3ddc97'
O=lambda w:'text-shadow:'+','.join(f'{x*w:.1f}px {y*w:.1f}px 0 #0b0d12' for x,y in((-1,-1),(1,-1),(-1,1),(1,1),(0,-1.3),(0,1.3),(-1.3,0),(1.3,0)))+f',0 {w*2.2:.1f}px 0 #0009'
CSS='''<!doctype html><meta charset=utf-8><style>@font-face{font-family:M;src:url(../gui_22dec/ironhouse/Montserrat-Black.ttf)}*{box-sizing:border-box;margin:0}body{overflow:hidden;font-family:M;font-weight:900;color:#fff;position:relative;background:#0a0b0e}.a{position:absolute}.r{display:flex;align-items:center}.c{position:absolute;border:2px solid;box-shadow:inset 0 1px 0 #ffffff26,0 6px 14px #0008}</style>'''
def ic(n,s,x=''): return f'<img src={PK(n)} style="width:{s}px;height:{s}px;flex:none;{x}">'
def pic(n,x,y,s,e=''): return f'<img class=a src={PK(n)} style="left:{x}px;top:{y}px;width:{s}px;height:{s}px;filter:drop-shadow(0 4px 4px #0009);{e}">'
def T(x,y,w,t,fs,c='#fff',al='center',e=''): return f'<div class=a style="left:{x}px;top:{y}px;width:{w}px;text-align:{al};font-size:{fs}px;line-height:1.05;color:{c};{O(max(1.3,fs*.075))};letter-spacing:-.2px;white-space:nowrap;{e}">{t}</div>'
def card(x,y,w,h,c,inner='',r=16,hot=0,e=''):
    return f'<div class=c style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;border-radius:{r}px;border-color:{c}{"ff" if hot else "77"};background:radial-gradient(ellipse 75% 70% at 50% 42%,{c}{"80" if hot else "4d"},#0000 75%),linear-gradient(#23262eee,#101216f4);{f"box-shadow:0 0 22px {c}88,inset 0 1px 0 #ffffff40;" if hot else ""}{e}">{inner}</div>'
def btn(x,y,w,h,t,fs,c='g'):
    g=dict(g=('#5bf09c','#16a957','#0a6e35'),r=('#ff7a70','#dc2f40','#8c1322'),d=('#4a5060','#262a35','#0e1016'),w=('#fff','#dfe4ee','#a9b1c2'))[c]
    return f'<div class="a r" style="left:{x}px;top:{y}px;width:{w}px;height:{h}px;border-radius:{min(h*.32,15):.0f}px;background:linear-gradient({g[0]},{g[1]});border:2.500px solid #0b0d12;box-shadow:inset 0 2px 0 #ffffff80,inset 0 -4px 0 {g[2]},0 4px 0 #0007;justify-content:center;gap:5px;font-size:{fs}px;padding-bottom:3px;{O(fs*.075)}">{t}</div>'
RBX=lambda s:f'<svg width={s} height={s} viewBox="0 0 24 24" style="flex:none;overflow:visible"><path d="M12 1.500L21.200 6.800V17.200L12 22.500L2.800 17.200V6.800Z" fill="#fff" stroke="#0b0d12" stroke-width="5" stroke-linejoin="round" paint-order="stroke"/><path d="M12 5.500L17.800 8.800V15.200L12 18.500L6.200 15.200V8.800Z" fill="none" stroke="#12894a" stroke-width="2"/><rect x="9.600" y="9.600" width="4.800" height="4.800" fill="#12894a"/></svg>'
def dot(x,y,t='1',s=22): return f'<div class=a style="left:{x}px;top:{y}px;min-width:{s}px;height:{s}px;border-radius:{s}px;background:#ff3d4f;border:2px solid #0b0d12;font-size:{s*.6}px;line-height:{s-4}px;text-align:center">{t}</div>'
def head(x,y,s,c,crown=0):
    k=f'<img class=a src={PK("crown")} style="left:{s*.12}px;top:{-s*.56}px;width:{s*.76}px;height:{s*.76}px;filter:drop-shadow(0 4px 3px #000a)">' if crown else ''
    return f'<div class=a style="left:{x}px;top:{y}px;width:{s}px;height:{s}px"><div class=a style="inset:0;border-radius:50%;overflow:hidden;border:{max(3,s*.045):.1f}px solid {c};background:#20242e;box-shadow:0 0 0 3px #0b0d12,0 0 20px {c}88"><img src=head.png style="width:100%;height:100%"></div>{k}</div>'
RB=''.join(f'<div class=a style="left:{14+k*50}px;top:9px;width:42px;height:42px;border-radius:50%;background:#101114c0"></div>' for k in range(2))
def tile(x,y,s,n,t,c,d=0): return card(x,y,s,s,c,'',r=s*.22,e=f'border-color:{c};background:linear-gradient(160deg,#ffffff3d,#fff0 45%),linear-gradient({c}d9,{c}66 55%,#12151ce6);')+pic(n,x+s*.03,y-s*.21,s*.94)+T(x-12,y+s*.71,s+24,t,s*.25)+(dot(x+s-13,y-12) if d else '')
def hud(pc):
    b='<div class=a style="inset:0;background:linear-gradient(190deg,#0008,#0000 32%)"></div>'+RB
    m=1.2 if pc else 1
    s=92 if pc else 68
    for k,t in enumerate((('bag','Shop',RED),('dumbbell','Body',PUR),('gymbag','Items',BLU),('more','More',GRN,1))): b+=tile(24,182+k*116,s,*t) if pc else tile(22+k%2*84,82+k//2*90,s,*t)
    x=128;y=10
    b+=pic('coins',x,y-5,46*m)+T(x+50*m,y+7*m,150,'251,200',25*m,'#ffd84a','left')+pic('star_blue',x+178*m,y-4,44*m)+T(x+226*m,y+7*m,110,'93K',25*m,'#8fd0ff','left')
    w,h=(328,118) if pc else (256,92);W=1220 if pc else 844;X=W-w-(24 if pc else 14);Y=14 if pc else 10;f=w/256
    b+=card(X,Y,w,h,ORA)+head(X-14*f,Y+6*f,68*f,ORA)+T(X+64*f,Y+9*f,90*f,'Grow!',19*f,'#fff','left')+T(X+150*f,Y+4*f,98*f,'89%',33*f,'#ffb35c','right')
    b+=f'<div class=a style="left:{X+64*f}px;top:{Y+41*f}px;width:{184*f}px;height:{15*f}px;border-radius:9px;background:#0b0d12;border:2px solid #0b0d12"><div style="width:89%;height:100%;border-radius:8px;background:linear-gradient(#ffc06a,#ff7a1a)"></div></div>'
    for k,(i,t) in enumerate((('coins','2.25x'),('bolt','1.12x'),('treadmill','2x'))): b+=pic(i,X+(60+k*67)*f,Y+61*f,24*f)+T(X+(85+k*67)*f,Y+67*f,40*f,t,13.5*f,'#fff','left')
    b+=tile(X-s-(38 if pc else 30),Y+(12 if pc else 9),s,'calendar','Xmas',RED,1)
    q,cx,by=(76,610,745) if pc else (54,422,390)
    for k,(i,n,c) in enumerate((('shaker',7,BLU),('meal',5,RED),('serum',1,GOL))):
        hx=cx+(k-1.5)*(q+8)+4;hy=by-q-(18 if pc else 10);b+=card(hx,hy,q,q,c,r=q*.24)+pic(i,hx+q*.1,hy-q*.06,q*.8)+T(hx+q*.3,hy+q*.7,q*.72,f'x{n}',q*.28,'#fff','right')
    b+=tile(1090 if pc else 648,(745-116) if pc else 312,s*.95,'skate','Skate',ORA)
    if not pc: b+='<div class=a style="left:48px;bottom:18px;width:98px;height:98px;border-radius:50%;border:3px solid #fff5;background:#0002"><i class=a style="left:26px;top:26px;width:40px;height:40px;border-radius:50%;background:#fff6"></i></div><div class=a style="right:34px;bottom:28px;width:78px;height:78px;border-radius:50%;border:3px solid #fff5;background:#0003"></div>'
    return b
def top(icon,title,tabs,on,right=''):
    b=pic(icon,122,2,54)+T(180,12,200,title,32,al='left');x=300 if tabs else 0
    for k,(i,t) in enumerate(tabs):
        w=92 if len(t)<7 else 116
        b+=(f'<div class=a style="left:{x}px;top:8px;width:{w}px;height:42px;border-radius:13px;background:#fff;border:2.500px solid #0b0d12;box-shadow:inset 0 -4px 0 #c5ccda,0 3px 0 #0007"></div>' if k==on else '')+pic(i,x+3,12,32)+(f'<div class=a style="left:{x+36}px;top:21px;font-size:14.500px;color:#12151c">{t}</div>' if k==on else T(x+36,21,60,t,14.5,al='left'))
        x+=w+4
    return b+right+btn(784,8,44,42,'<svg width=18 height=18 style="overflow:visible"><path d="M3 3L15 15M15 3L3 15" stroke="#0b0d12" stroke-width=8 stroke-linecap=round /><path d="M3 3L15 15M15 3L3 15" stroke="#fff" stroke-width=4 stroke-linecap=round /></svg>',18,'r')
def shop():
    b=top('bag','Shop',(('crown','Best'),('star_fire','Auras'),('bolt','Boosts'),('chest_open','Packs')),0,pic('coins',684,13,32)+T(717,21,64,'251K',15.5,'#ffd84a','left'))
    b+=card(24,66,306,308,GOL,hot=1)+head(107,132,140,GOL,1)+T(24,276,306,'VIP',46,'#ffd84a',e='transform:rotate(-4deg)')
    b+=pic('coins',250,84,60,'transform:rotate(10deg)')+T(228,140,104,'+25%',24,'#ffd84a')+btn(44,322,266,44,RBX(25)+'299',25)
    for k,(n,t,s,p,c,big) in enumerate((('flame','Pumped','+15% EXP',39,ORA,''),('star_blue','EXP','',249,BLU,'2x'),('coins','Coins','',149,GRN,'2x'),('dumbbell','Auto lift','',249,RED,''))):
        x,y=344+k%2*246,66+k//2*157
        b+=card(x,y,236,150,c)+pic(n,x+4,y-2 if k else y+2,106)+(pic('auto',x+66,y+46,56) if k==3 else '')
        b+=(T(x+108,y+12,124,big,46,'#fff')+T(x+108,y+60,124,t,24,c if c!=BLU else '#8fd0ff') if big else T(x+106,y+(24 if s else 36),128,t,25 if k<3 else 24)+T(x+106,y+54,128,s,17,'#ffb35c'))+btn(x+12,y+104,212,38,RBX(21)+str(p),21)
    return b
IT=(('shaker','Shake',7,BLU),('meal','Meal',5,RED),('serum','Titan',1,GOL),('mix','Monster',1,PUR),('beast','Beast',1,RED),('tub','Recover',2,GRN))
def items():
    b=top('gymbag','Items',(('shaker','Food'),('star_fire','Auras'),('barbell','Bars'),('trophy','Ranks')),0)
    for k,(n,t,q,c) in enumerate(IT):
        x,y=24+k%3*174,66+k//3*157
        b+=card(x,y,164,150,c,hot=k==0)+pic(n,x+30,y+6,104)+T(x,y+116,164,t,23)+T(x+100,y+8,56,f'x{q}',22,'#fff','right')
    b+=card(552,66,276,307,BLU)+pic('shaker',620,58,140)+T(552,196,276,'Shake',30)
    for k,(i,t) in enumerate((('bolt','Full'),('star_blue','+50%'),('clock','30 sec'))): b+=pic(i,566+k*84,234,42)+T(552+k*84,278,72,t,17)
    return b+btn(566,312,248,50,'Use!',29)
DAY=((1,'coins','100',''),(2,'coins','1K','beast'),(3,'coins','300',''),(4,'coins','400','mix'),(5,'coins','500','tub'),(6,'coins','700',''))
def daily():
    b=top('gifts','Daily',(('coins','Gifts'),('dumbbell','Workout')),0,T(508,20,262,'Miss 2 days = back to day 1!',16,'#ffb35c'))
    b+=card(24,66,206,308,GRN,hot=1)+T(24,78,206,'Today',28)+pic('coins',52,108,150)+T(24,256,206,'100',42,'#ffd84a')+btn(38,312,178,50,'Get!',30)
    for k,(d,n,q,e) in enumerate(DAY[1:]):
        x,y=244+k%3*126,66+k//3*157
        b+=card(x,y,116,150,PUR if e else BLU)+T(x+10,y+9,60,f'{d}',24,al='left')
        b+=(pic(e,x+40,y+18,74)+pic(n,x+2,y+46,64) if e else pic(n,x+18,y+28,80))+T(x,y+116,116,q,24,'#ffd84a')
    x,y=496,223
    b+=card(x,y,116,150,GOL)+T(x,y+22,116,'0',62)+T(x,y+88,116,'days',22)+T(x,y+116,116,'in a row',18,'#ffd84a')
    b+=card(622,66,206,308,GOL,hot=1)+T(634,76,60,'7',38,al='left')+pic('whistle',645,100,160,'transform:rotate(-6deg)')+T(622,258,206,'New trainer!',25,'#ffd84a')+pic('coins',664,290,58)+T(724,306,90,'5K',34,'#ffd84a','left')
    return b
def xmas():
    b=pic('calendar',122,2,54)+T(180,14,100,'Xmas',28,al='left')
    for k,(i,t) in enumerate((('calendar','Days'),('gifts','Prizes'),('trophy','Climb'),('gift_red','Present'),('clock','Saturday'))):
        x=276+k*80
        if k==0: b+=f'<div class=a style="left:{x}px;top:3px;width:76px;height:54px;border-radius:13px;background:#fff;border:2.500px solid #0b0d12;box-shadow:inset 0 -4px 0 #c5ccda"></div>'
        b+=pic(i,x+22,3,33)+(f'<div class=a style="left:{x}px;top:37px;width:76px;text-align:center;font-size:14px;color:#12151c">{t}</div>' if k==0 else T(x-4,37,84,t,14))
    b+=pic('cane',684,10,38)+T(722,19,50,'60',22,al='left')+btn(784,8,44,42,'<svg width=18 height=18 style="overflow:visible"><path d="M3 3L15 15M15 3L3 15" stroke="#0b0d12" stroke-width=8 stroke-linecap=round /><path d="M3 3L15 15M15 3L3 15" stroke="#fff" stroke-width=4 stroke-linecap=round /></svg>',18,'r')
    ready=(9,16,23);g=('gift_red','gift_blue','gift_green','gift_purple')
    for k in range(23):
        x,y=24+k%6*88,66+k//6*78;d=k+1;r=d in ready
        b+=card(x,y,82,72,GRN if r else BLU,hot=r,r=13)+pic(g[k%4],x+16,y+7 if not r else y-3,54,'' if r else 'filter:saturate(.75) brightness(.82)')+T(x+7,y+6,40,d,17,'#fff' if r else '#dfe4ee','left')+(T(x-6,y+49,94,'Open!',18,'#7dffb0') if r else pic('check',x+36,y+28,38))
    x,y=24+5*88,66+3*78
    b+=btn(x,y+4,82,62,'<div style="text-align:center;line-height:1.05">Open<br>all 3</div>',19)
    b+=card(562,66,266,308,RED,hot=1)+T(576,76,90,'24',46,al='left')+btn(782,76,36,34,'?',20,'d')+pic('gifts',620,80,150)+T(562,232,266,'Frost Titan!',29,'#8fd0ff')+btn(578,268,234,50,'Open!',30)
    return b+btn(578,326,234,40,'Invite'+ic('cane',28)+'+25',18,'d')
QU=(('dumbbell','50 arm reps',0,50,'2K','pump'),('trash','Clean 10 trash',0,10,'3K',''),('barbell','Train 4 muscles',1,4,'5K','gains'),('trophy','Win 3 arm wrestles',0,3,'4K','tub'))
def work():
    b=top('gifts','Daily',(('coins','Gifts'),('dumbbell','Workout')),1,T(508,20,262,'New in 8h 45m',16,'#ffb35c'))
    for k,(i,t,a,z,q,e) in enumerate(QU):
        y=66+k*78
        b+=card(24,y,560,72,(BLU,GRN,PUR,GOL)[k])+pic(i,32,y+3,64)+T(108,y+11,260,t,21,al='left')
        b+=f'<div class=a style="left:108px;top:{y+41}px;width:240px;height:19px;border-radius:10px;background:#0b0d12;border:2px solid #0b0d12"><div style="width:{a/z*100}%;height:100%;border-radius:9px;background:linear-gradient(#7dffb0,#16a957)"></div></div>'+T(356,y+41,70,f'{a}/{z}',18,al='left')
        b+=pic('coins',428,y+12,46)+T(474,y+26,50,q,21,'#ffd84a','left')+(pic(e,522,y+9,54) if e else '')
    b+=card(598,66,230,194,GOL,hot=1)+T(598,76,230,'Do all 4!',25)+pic('coins',616,108,82)+pic('dna',724,108,82)+T(606,196,100,'3K',28,'#ffd84a')+T(716,196,100,'x1',28,'#ff9ac0')+T(598,231,230,'0 / 4',19)
    return b+card(598,268,230,46,ORA)+pic('trophy',604,270,40)+T(648,283,176,'Week goal: done!',17,al='left')+btn(598,322,230,50,'New tasks: free',21)
MO=(('gifts','Daily',RED,1),('starwings','Pass',GOL,1),('trophy','Top',ORA,0),('whistle','Trainers',RED,1),('dna','Genes',PUR,0),('flag','Crew',BLU,0),('book','Stats',PUR,0),('screen','Poses',BLU,0),('scroll','Codes',GOL,0),('sound','Sound',GRN,0),('gear','Settings',BLU,0),('coins','Free 1K',GRN,1))
def more():
    b=top('more','More',(),0)
    for k,(i,t,c,d) in enumerate(MO):
        b+=card(28+k%6*133,80+k//6*122,123,108,c,'',e=f'border-color:{c};background:linear-gradient(160deg,#ffffff33,#fff0 45%),linear-gradient({c}c0,{c}55 60%,#12151ce6);')+pic(i,28+k%6*133+20,68+k//6*122,84)+T(22+k%6*133,80+k//6*122+80,135,t,22)+(dot(28+k%6*133+108,72+k//6*122) if d else '')
    return b+btn(262,326,320,48,'Invite a friend +10%',22)
def page(n):
    k,dv=n.split('_');pc=dv=='pc';W,H=(1220,745) if pc else (844,390)
    bg='background:url(%sironhouse/%s.jpg) %s/cover;'%(G,'walk' if pc else 'walkph','center' if pc else 'top')
    if k=='hud': h=hud(pc);st='inset:0'
    else:
        st='inset:-20px;filter:blur(8px) brightness(.4) saturate(.85)';z=1.4;h=globals()[k]()
        h=f'<div class=a style="left:0;top:0;width:844px;height:390px;transform-origin:0 0;{f"transform:translate({(W-844*z)/2}px,{(H-390*z)/2}px) scale({z})" if pc else ""}">{h}</div>'+('' if pc else RB)
    open(n+'.html','w',encoding='utf-8').write(f'{CSS}<body style="width:{W}px;height:{H}px"><div class=a style="{bg}{st}"></div>{h}')
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--force-device-scale-factor={1.5 if pc else 2}',f'--window-size={W},{H}',f'--screenshot={D}/{n}.png',f'--user-data-dir={os.environ["TEMP"]}/mg_{n}',f'file:///{D}/{n}.html'],capture_output=True,timeout=60);os.remove(n+'.html')
if __name__=='__main__':
    with ThreadPoolExecutor(2) as ex: list(ex.map(page,sys.argv[1:] or [f'{a}_{d}' for a in('hud','more','shop','items','daily','work','xmas') for d in('ph','pc')]))
