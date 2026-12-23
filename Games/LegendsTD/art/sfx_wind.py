# Two winds in one file: dry wind with leaves (El Silbon) and a cold howl (Baba Yaga). Our own, no samples.   python sfx_wind.py
# Each loop is 12 s of noise that repeats by itself (built from whole waves), so the loop point cannot click.
import numpy as np, wave
R=44100; D=12; N=R*D; rng=np.random.default_rng(8); t=np.arange(N)/R; f=np.fft.rfftfreq(N,1/R)
def band(c,w): # noise round c Hz, w octaves wide, repeats after 12 s
    g=np.exp(-.5*(np.log2(np.maximum(f,1)/c)/w)**2); x=np.fft.irfft(g*np.exp(1j*rng.uniform(0,2*np.pi,len(f)))*np.maximum(f,20)**-.5,N); return x/x.std()
def slow(*k): # a gust line 0..1 from whole waves
    x=sum(np.sin(2*np.pi*n*t/D+rng.uniform(0,6.28))/n**.5 for n in k); return (x-x.min())/(x.max()-x.min())
def leaves(n): # many tiny dry ticks, more of them in a gust
    x=np.zeros(N); g=slow(1,2,3); p=g/g.sum()
    for i in rng.choice(N,n,p=p):
        d=int(R*rng.uniform(.004,.018)); q=rng.normal(size=d)*np.exp(-np.arange(d)/(d*.22)); x[(i+np.arange(d))%N]+=q*rng.uniform(.2,1)
    X=np.fft.rfft(x); X[(f<1800)|(f>8500)]=0; x=np.fft.irfft(X,N); return x/x.std(),g
lv,g=leaves(1500); dry=band(210,.8)*(.35+.65*g)+band(620,.55)*.5*g**1.5+lv*.28
g2=slow(1,2,5); a,b,c=slow(1,3),slow(2,3),slow(1,4); cold=band(160,.7)*(.4+.5*g2)+band(420,.07)*1.1*a**2+band(560,.06)*.9*b**2+band(700,.05)*.6*c**3+band(3200,.6)*.2*g2
o=[]; at=0; L=[]
for k,x in(("Silbon",dry),("Yaga",cold)):
    x=x/np.abs(x).max()*.8; m=int(R*.4); y=np.concatenate([x[-m:],x,x[:m]]); y[:m]*=np.linspace(0,1,m); y[-m:]*=np.linspace(1,0,m)
    L.append(f"{k} = {{ {at+.4:.4f}, {at+.4+D:.4f} }}"); o+=[y,np.zeros(int(R*.2))]; at+=len(y)/R+.2
    print(k,"jump at the loop point",abs(x[0]-x[-1]).round(4),"biggest normal step",np.abs(np.diff(x)).max().round(4),"loudness",20*np.log10(x.std()).round(1),"dB")
x=np.concatenate(o); w=wave.open("sound/wind.wav","wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype("<i2").tobytes()); w.close(); print(", ".join(L))
