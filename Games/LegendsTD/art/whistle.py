# Our own sounds for the entrance: whistle = the seven rising notes of the legend; hit = low drum. No samples used.
import numpy as np, wave
R=44100; rng=np.random.default_rng(3)
def save(n,x):
    x=x/np.abs(x).max()*.82; w=wave.open(f"sound/{n}.wav","wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x*32767).astype("<i2").tobytes()); w.close(); print(n,len(x)/R)
def room(x,s,mix):
    n=int(R*s); ir=rng.normal(size=n)*np.exp(-np.arange(n)/R*5.5/s); ir[:300]=0; L=len(x)+n; y=np.fft.irfft(np.fft.rfft(x,L)*np.fft.rfft(ir,L),L); y/=np.abs(y).max(); d=np.zeros(L); d[:len(x)]=x; return d*(1-mix)+y*mix
f0=587.3*2; semi=[0,2,4,5,7,9,11]; dur=[.17]*6+[.75]; f=[];a=[]
for i,(s,d) in enumerate(zip(semi,dur)):
    n=int(R*d); t=np.arange(n)/R; g=np.full(n,f0*2**(s/12)); k=int(R*.035); g[:k]*=1-.05*(1-np.arange(k)/k)
    if i==6: g*=1+.011*np.sin(2*np.pi*5.6*t)*np.clip(t*4,0,1); g*=1-.10*np.clip((t-.5)/.25,0,1)**2
    e=np.minimum(1,t/.02)*np.minimum(1,(d-t)/.045)*(.55+.06*i); f.append(g);a.append(e)
f=np.concatenate(f);a=np.concatenate(a); ph=2*np.pi*np.cumsum(f)/R
x=a*(np.sin(ph)+.09*np.sin(2*ph)+.03*np.sin(3*ph)); br=rng.normal(size=len(x)); br=br-np.convolve(br,np.ones(9)/9,"same"); x+=a*br*.05
save("whistle",room(x,1.9,.34))
t=np.arange(int(R*1.6))/R; b=np.sin(2*np.pi*(46*t+34*(1-np.exp(-t*18))/18*2))*np.exp(-t*3.2)+.35*np.convolve(rng.normal(size=len(t)),np.ones(60)/60,"same")*np.exp(-t*14)*6
save("hit",room(np.tanh(b*1.6),1.2,.2))
