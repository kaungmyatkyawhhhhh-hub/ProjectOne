from cine import *
def sky(x, fg, roof, top=(.30,.44,.80), low=(1.18,.66,.28), build=1.0):
    """evening sky: deep blue above, orange at the roofs; `roof` = y where the sky ends; the buildings below get `build` times the light"""
    h,w=x.shape[:2]; f=x/255; L=(f*[.114,.587,.299]).sum(2); Y=np.arange(h)[:,None]/roof
    k=np.clip((L-.50)/.16,0,1)*np.clip((roof-np.arange(h)[:,None])/25,0,1)*(1-fg); k=cv2.GaussianBlur(k.astype(np.float32),(0,0),1.5)[...,None]
    t=np.clip(Y,0,1)[...,None]**1.1; c=np.array(top[::-1])*(1-t)+np.array(low[::-1])*t; c=c+.10*np.sin(np.pi*t)*np.array([.9,.35,1.0])
    sk=np.clip(c*(.62+.55*L[...,None]),0,1); f=f*(1-k*.86)+sk*k*.86
    dn=np.clip((np.arange(h)[:,None]-roof)/30,0,1)*(1-fg); f=f*(1-dn[...,None]*(1-build)); return f*255
# ---------- icon
A=rd('icA'); fg=cv2.imread('m_ic.png',0)
A=heal(A,[(388,596,420,624),(311,738,402,750)],4)
B=A.copy(); A=heal(A,[(584,192,604,218),(629,192,646,218),(1110,632,1354,646)],4)
f=blurbg(A,fg,640,4.2); f=sky(f,fg/255.,368,build=.62); x0=168; f=f[:,x0:x0+810]; g=fg[:,x0:x0+810].astype(np.float32)/255
x=grade(f,g,con=1.42,dark=.93,vig=.62,c=(.5,.66),sat=1.18)
x=bloom(x); x=glow(x,[(524-0,0,1,0)][:0]+[(700-x0,572,64,.95),(308-x0,574,48,.85)])
x=cv2.resize(x.astype(np.float32),(1620,1620),interpolation=cv2.INTER_CUBIC); g2=np.clip(cv2.resize(g,(1620,1620),interpolation=cv2.INTER_CUBIC),0,1)
x=crisp(x,.6,2.2)
for n,(cy,w) in dict(a=(690,1440),b=(640,1300)).items():
    y=logo(x,810,cy,w,over=g2); save(y,f'ICON_{n}.png',(1024,1024))
save(x,'ICON_plain.png',(1024,1024))
# ---------- thumbnail 1, Sule
S=rd('sule8'); fg=cv2.imread('m_s8.png',0)
S=heal(S,[[(1146,576),(1160,577),(1173,582),(1184,599),(1172,598),(1157,591)],(1253,602,1354,616),(578,176,598,202),(622,176,642,202),(1206,722,1272,736)],4)
f=blurbg(S,fg,600,2.6); f=sky(f,fg/255.,350,build=.80); f=f[24:786]; 
x=grade(f,None,con=1.38,dark=.95,vig=.55,c=(.6,.66),sat=1.15); x=bloom(x); x=glow(x,[(888,545-24,62,.9)])
x=crisp(cv2.resize(x.astype(np.float32),(1920,1080),interpolation=cv2.INTER_CUBIC),.6,1.6)
save(x,'T1_plain.png',(1920,1080)); save(logo(x,330,190,520),'T1_sule.png',(1920,1080))
# ---------- thumbnail 2, chase
C=rd('ch3'); fg=cv2.imread('m_ch3.png',0); C=heal(C,[(690,560,716,582),(672,673,752,682)],4)
f=blurbg(C,fg,560,1.5); f=f[40:802]
x=grade(f,None,con=1.3,dark=1.22,vig=.42,c=(.5,.66),warm=(1.08,1.0,.88),cool=(.72,.95,1.32),sat=1.2)
x=bloom(x); x=glow(x,[(514,500,64,.95),(852,498,64,.95),(400,462,26,.7),(935,479,22,.6),(1060,479,22,.6)])
x=1-(1-np.clip(x,0,1))*(1-np.clip(glow(np.zeros_like(x),[(522,390,60,.8),(965,410,60,.8)],(.12,.08,1.0))+glow(np.zeros_like(x),[(462,391,60,.9),(905,412,60,.9)],(1.0,.25,.05)),0,1))
x=crisp(cv2.resize(x.astype(np.float32),(1920,1080),interpolation=cv2.INTER_CUBIC),.6,1.6)
save(logo(x,330,190,520),'T2_chase.png',(1920,1080))
v=[np.asarray(Image.open(n).convert('RGB').resize(s)) for n,s in (('ICON_a.png',(540,540)),('ICON_b.png',(540,540)))]
Image.fromarray(np.hstack(v)).save('v_icon.png')
