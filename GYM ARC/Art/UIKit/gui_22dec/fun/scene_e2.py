# look E (approved) + life: full-colour tiles, one goal pill, light path to a spotlight. Nothing else changes.
import os,sys,subprocess
D=os.path.dirname(os.path.abspath(__file__)).replace('\\','/');sys.path.insert(0,D+'/../glow');import screens as S
os.chdir(D);I='../modern/icons/';g0=S.glass
def glass(x,y,w,h,inner='',c=None,hot=0,r=16,al='4d',**k):
    if al=='66' and c:
        d={'#ff5a4a':'#ff6167,#d8253f','#a878ff':'#a974ff,#6b31e4','#4aa3ff':'#46a5ff,#1a66e0','#9aa4b5':'#66728a,#3a4356'}[c]
        return g0(x,y,w,h,inner,None,0,r,al,**k).replace('<div class=c style="',f'<div class=c style="border:0;',1).replace('border-radius:16px;',f'border-radius:18px;background:linear-gradient(165deg,{d});box-shadow:inset 0 2px 0 #ffffff66,inset 0 -4px 0 #0000002e,0 8px 18px #0008;',1)
    return g0(x,y,w,h,inner,c,hot,r,al,**k)
S.glass=glass;h=S.walk(True).replace('src=hero.png','src=../glow/hero.png').replace('src=m_body_v.png','src=../glow/m_body_v.png').replace('Next<br>spurt','Next<br>growth')
i=h.index('<div class=r style="position:absolute;left:0;right:0;bottom:0;height:36px');j=h.index('</div>',h.index('Legs 2x'));h=h[:i]+h[j+6:]   # boosts go behind a tap: less on screen
h=h.replace('width:330px;height:132px','width:330px;height:98px').replace('bottom:40px;width:88','bottom:0;width:88').replace('width:88px;height:88px;right','width:88px;height:98px;right')
goal=S.glass(442,12,308,62,'<div class=r style="height:100%;padding:0 18px 0 8px;gap:12px"><img src=../glow/m_legs.png style="width:44px;height:50px;object-fit:contain"><div style="flex:1"><div style="font-size:20px;line-height:1.1">Squat Rack</div><div style="font-size:14px;color:#c9d2df;margin-top:2px">Do 3 reps</div></div><div class=r style="gap:5px">'+''.join(f'<i style="width:22px;height:12px;border-radius:6px;background:{"#45e08a" if k<1 else "#ffffff2e"}"></i>' for k in range(3))+'</div></div>',S.C['legs'],r=18)
name='<div class=a style="left:500px;top:112px;width:250px;height:88px;background:#0b0c10;border-radius:40px;filter:blur(12px)"></div><div class="a sh" style="left:490px;top:120px;width:250px;text-align:center;font-size:16px;color:#8fd0ff">Beginner</div><div class="a sh" style="left:490px;top:141px;width:250px;text-align:center;font-size:23px">rongstrix</div>'
import cv2,numpy as np
A=cv2.imread('../own/hall.jpg').astype(np.float32);m=np.zeros(A.shape[:2],np.float32)
for a,b,w in(((742,640),(812,566),11),((830,548),(882,506),8),((896,496),(934,474),6),((946,468),(974,456),4)): cv2.line(m,a,b,1,w,cv2.LINE_AA)   # dashes of light on the floor
g=cv2.GaussianBlur(m,(0,0),9);g/=g.max();A=A+np.array([70,150,255],np.float32)*(g*.55+m*.75)[:,:,None];cv2.imwrite('hall_e2.jpg',np.clip(A,0,255).astype(np.uint8),[1,94])
open('f.html','w',encoding='utf-8').write(f'<!doctype html><meta charset=utf-8><style>{S.CSS}</style><body style="--W:1220px;--H:745px"><div class=a style="inset:0;background:url(hall_e2.jpg) center/cover"></div>{name}{h}{goal}')
subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files','--force-device-scale-factor=1.5','--window-size=1220,745',f'--screenshot={D}/e2.png',f'--user-data-dir={os.environ["TEMP"]}/mg_fun',f'file:///{D}/f.html'],capture_output=True,timeout=40);os.remove('f.html')
