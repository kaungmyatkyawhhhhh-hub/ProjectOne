# A warm summer rain for the Kappa's river: soft noise, thousands of small drops, now and then one on the water. Our own, no samples. Tools from sfx_wind.py.   python sfx_rain.py
import re
c_=open("sfx_wind.py").read(); exec(c_[:c_.index("lv,g=leaves(1500)")])
def drops(n,lo,hi,d,seed): # short falling notes, laid on the circle so the loop has no seam
    r=np.random.default_rng(seed); x=np.zeros(N)
    for i in r.integers(0,N,n):
        L=int(R*d*r.uniform(.6,1.3)); k=np.arange(L)/R; q=r.uniform(lo,hi); x[(i+np.arange(L))%N]+=np.sin(2*np.pi*q*(k+.6*k*k/d))*np.exp(-k*5/d)*np.minimum(1,k/.0006)*r.uniform(.15,1)**2
    return x/x.std()
g=slow(1,2,5); rain=band(3400,.9)*(.55+.2*g)+band(900,.8)*.3+drops(5200,2600,6200,.007,3)*.5+drops(70,700,1500,.06,5)*.2
x=rain/np.abs(rain).max()*.8; m=int(R*.4); y=np.concatenate([x[-m:],x,x[:m]]); y[:m]*=np.linspace(0,1,m); y[-m:]*=np.linspace(1,0,m)
print("Kappa = { 0.4, 12.4 }  jump",abs(x[0]-x[-1]).round(4),"step",np.abs(np.diff(x)).max().round(3),"loudness",20*np.log10(x.std()).round(1))
w=wave.open("sound/rain.wav","wb"); w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((y*32767).astype("<i2").tobytes()); w.close()
