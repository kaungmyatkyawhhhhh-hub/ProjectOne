# Our own treadmill sounds (synthesised, no third-party audio): belt loop + soft footstep x3. GYM ARC, 8 Dec 2026.
import numpy as np, soundfile as sf, pyloudnorm as pyln
from scipy.signal import butter, sosfilt
SR=44100; rng=np.random.default_rng(8)
def bp(x,lo,hi,o=4): return sosfilt(butter(o,[lo,hi],'band',fs=SR,output='sos'),x)
def lp(x,f,o=4): return sosfilt(butter(o,f,'low',fs=SR,output='sos'),x)
def norm(x,lufs):
    m=pyln.Meter(SR,block_size=0.1); x=x*10**((lufs-m.integrated_loudness(x))/20)
    pk=np.max(np.abs(x)); return x*(0.89/pk) if pk>0.89 else x
# belt loop: 2.4 s, motor whir + belt hiss + slat rhythm, seamless
L=2.4; n=int(SR*L)+int(SR*0.3)+10; t=np.arange(n)/SR
motor=sum(a*np.sin(2*np.pi*f*t) for f,a in [(118,0.5),(236,0.35),(472,0.18),(944,0.06)])*(1+0.08*np.sin(2*np.pi*3*t))
hiss=bp(rng.standard_normal(n),900,4200)*0.35
slat=np.zeros(n); per=int(SR/7.5)
for i in range(0,n,per):
    k=min(600,n-i); slat[i:i+k]+=bp(rng.standard_normal(k),1500,3500)*np.exp(-np.arange(k)/90)*0.6
x=motor*0.5+hiss+slat
m=int(SR*L); fade=int(SR*0.3); w=np.linspace(0,1,fade)
loop=x[:m].copy(); loop[:fade]=x[:fade]*w+x[m:m+fade]*(1-w)
loop=bp(loop,80,8000); loop=norm(loop,-20); sf.write('TreadmillLoop.ogg',loop,SR)
# footsteps: soft rubber thud on a moving belt, 0.22 s, 3 variants
for v in range(3):
    k=int(SR*0.22); tt=np.arange(k)/SR
    body=np.sin(2*np.pi*(95+15*v)*tt*(1-0.3*tt/0.22))*np.exp(-tt/0.045)
    tap=bp(rng.standard_normal(k),1200+300*v,5000)*np.exp(-tt/0.012)*0.5
    scuff=bp(rng.standard_normal(k),600,2500)*np.exp(-((tt-0.05)/0.03)**2)*0.25
    s=body+tap+scuff; s[:int(SR*0.004)]*=np.linspace(0,1,int(SR*0.004)); s[-int(SR*0.04):]*=np.linspace(1,0,int(SR*0.04))
    sf.write(f'TreadmillStep_{v+1}.ogg',norm(s,-18),SR)
print('ok')
