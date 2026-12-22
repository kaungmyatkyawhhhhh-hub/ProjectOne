# Sounds for Baba Yaga's map, one file: goose honk, hen cluck, the hut's stomp, crouch and jump, door bang, snow, wood creaking up. Tools from sfx.py.
c_=open("sfx.py").read(); exec(c_[:c_.index("S=dict(")])
def voice(f0,f1,d,h,wob=0,k=5): t=T(d); f=f1+(f0-f1)*np.exp(-t*k/d); p=2*np.pi*np.cumsum(f*(1+wob*np.sin(2*np.pi*31*t)))/R; x=sum(a*np.sin(p*(i+1)) for i,a in enumerate(h)); return np.tanh(2.2*x)
def crack(d,a,b): t=T(d); f=a+(b-a)*t/d; return np.tanh(5*np.sin(2*np.pi*np.cumsum(f*(1+.25*np.sin(2*np.pi*7*t)))/R))*ns(d,250,2200)
S=dict(
 honk=(mix((0,env(voice(430,520,.16,(.5,1,.9,.7,.5,.35),.03),.012,9),1),(.15,env(voice(520,400,.2,(.5,1,.9,.7,.5,.3),.03),.01,9),.9)),.4),
 cluck=(mix(*[(a,env(voice(f,f*.7,.09,(1,.9,.5,.4,.2)),.004,26),.7) for a,f in((0,520),(.13,540),(.26,560))],(.4,env(voice(620,900,.42,(1,.9,.7,.4,.25),.02,2),.02,3.4),1)),.45),
 stomp=(mix((0,env(sw(130,38,.6,7),.002,6),1),(0,env(ns(.3,60,700),.001,14),.8),(.02,env(ns(.45,1500,6000),.01,9),.22)),.95),
 jump=(mix((0,env(crack(.22,60,130),.01,8),.5),(.1,env(ns(.4,300,2400)*np.linspace(.3,1,int(R*.4)),.12,4),.8)),.5),
 door=(mix((0,env(sw(240,80,.2,8,(1,.5)),.001,16),1),(0,env(ns(.1,500,5000),.0005,40),.8),(.09,env(sw(190,70,.2,8,(1,.4)),.001,18),.5)),.7),
 snow=(mix(*[(a,env(ns(.14,900,5200),.012,22),g) for a,g in((0,1),(.07,.7),(.15,.5))]),.35), rise=(mix((0,env(crack(1.5,42,120),.1,1.1),1),(.0,env(ns(1.6,60,420),.25,1.2),.7)),.6))
exec(c_[c_.index("o=[];at=0"):].replace("sound/sfx.wav","sound/sfx_yaga.wav"))
