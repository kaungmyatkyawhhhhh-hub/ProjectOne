# All small sounds in one file (one upload). Prints the Luau table of start and end times. Our own, no samples.
import numpy as np, wave
R=44100; rng=np.random.default_rng(5)
T=lambda d:np.arange(int(R*d))/R
def sw(f0,f1,d,k=6,h=(1,)): t=T(d); f=f1+(f0-f1)*np.exp(-t*k/d); p=2*np.pi*np.cumsum(f)/R; return sum(a*np.sin(p*(i+1)) for i,a in enumerate(h))
def env(x,a=.004,k=8): t=np.arange(len(x))/R; return x*np.minimum(1,t/a)*np.exp(-t*k)*np.minimum(1,(len(x)/R-t)/.01)
def ns(d,lo,hi): n=int(R*d); f=np.fft.rfft(rng.normal(size=n)); q=np.fft.rfftfreq(n,1/R); f[(q<lo)|(q>hi)]=0; x=np.fft.irfft(f,n); return x/np.abs(x).max()
def pl(f,d,b=.996):
    n=int(R/f); buf=np.convolve(rng.uniform(-1,1,n),[.25,.5,.25],"same"); o=np.zeros(int(R*d))
    for i in range(len(o)): v=buf[i%n]; o[i]=v; buf[i%n]=b*.5*(v+buf[(i+1)%n])
    return o/np.abs(o).max()
def mix(*p):
    n=max(int(R*a)+len(x) for a,x,g in p); o=np.zeros(n)
    for a,x,g in p: i=int(R*a); o[i:i+len(x)]+=x*g
    return o/np.abs(o).max()
N=lambda s:440*2**(s/12)
S=dict(
 click=(env(sw(1500,900,.06,5,(1,.3)),.001,60),.35), place=(mix((0,env(sw(190,70,.28,9),.002,14),1),(0,env(ns(.12,300,2600),.001,40),.5)),.8),
 upgrade=(mix(*[(i*.07,env(pl(N(s),.5),.002,5),1) for i,s in enumerate((0,4,7,12))]),.7), sell=(mix(*[(i*.06,env(sw(N(s)*2,N(s)*2,.3,1,(1,.4,.2)),.001,14),1) for i,s in enumerate((12,7,16))]),.5),
 deny=(mix((0,env(sw(210,180,.12,3,(1,.5,.3)),.003,12),1),(.12,env(sw(165,140,.18,3,(1,.5,.3)),.003,12),1)),.5), pop=(env(sw(420,900,.08,4),.002,30),.4), poof=(mix((0,env(ns(.22,200,3000),.004,18),1),(0,env(sw(500,160,.14,5),.002,20),.7)),.45),
 twang=(mix((0,env(pl(330,.22,.98),.001,16),1),(0,env(sw(700,1500,.07,4),.002,30),.25)),.45), slap=(mix((0,env(ns(.09,900,7000),.0005,45),1),(0,env(sw(260,120,.09,6),.001,30),.7)),.6), splat=(mix((0,env(ns(.16,250,1800),.002,24),1),(.0,env(sw(340,110,.14,5),.002,22),.9)),.5),
 caw=(mix(*[(a,env(np.tanh(3*sw(900,620,.2,2,(1,.8,.7,.5)))*(1+.5*np.sin(2*np.pi*74*T(.2))),.01,7),1) for a in(0,.21)]),.4), bite=(mix((0,env(ns(.05,1500,8000),.0005,70),1),(.045,env(ns(.05,900,5000),.0005,70),1)),.5), leak=(mix((0,env(sw(150,48,.5,7),.002,7),1),(0,env(ns(.2,100,900),.002,18),.6)),.9),
 wave=(mix(*[(a,env(np.tanh(1.6*sw(f,f,d,1,(1,.6,.45,.3,.2))),.03,2.2),1) for a,f,d in((0,196,.32),(.3,294,.9))]),.6), clear=(mix(*[(i*.09,env(pl(N(s),.7),.002,4),1) for i,s in enumerate((3,7,10,15))]),.6),
 win=(mix(*[(a,env(np.tanh(1.4*sw(N(s),N(s),d,1,(1,.6,.4,.25))),.015,2),1) for a,d,ss in((0,.22,(-5,-1,2)),(.2,.22,(-5,-1,2)),(.4,1.5,(0,4,7,12))) for s in ss]),.75), lose=(mix(*[(i*.28,env(sw(N(s),N(s)*.97,.6,2,(1,.5,.3)),.02,3),1) for i,s in enumerate((-5,-8,-12))]),.6),
 creak=(env(np.tanh(4*np.sin(2*np.pi*np.cumsum(60+50*T(.5)+20*np.sin(2*np.pi*9*T(.5)))/R))*ns(.5,300,2500),.02,3),.4), prize=(mix(*[(i*.055,env(pl(N(s)*2,.9),.002,3.5),1) for i,s in enumerate((0,4,7,12,16,19,24))]),.7))
o=[];at=0;L=[]
for k,(x,g) in S.items():
    x=np.concatenate([x/np.abs(x).max()*g,np.zeros(int(R*.12))]); d=(len(x)/R)-.1; L.append(f"{k} = {{ {at:.3f}, {at+d:.3f} }}"); o.append(x); at+=len(x)/R
x=np.concatenate(o); w=wave.open("sound/sfx.wav","wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767*.9).astype("<i2").tobytes()); w.close(); print("{ "+", ".join(L)+" }")
