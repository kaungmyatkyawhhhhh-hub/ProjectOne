import math,random
w=1.5*2*math.pi
def run(ramp,tau,fps=60,jit=0.0):
    c=s=m=0; was=None; worst=0; dt=1/fps
    for i in range(int(14*fps)):
        t=i*dt; b=.1145*math.sin(w*t+1.1); y=b+ramp*min(max(0,t-5),4)+random.uniform(-jit,jit)
        if was is None: was=y
        v=(y-was)/dt; was=y; m+=(v-m)*(1-math.exp(-dt/.4)); v=max(-2,min(2,v-m)); k=1-math.exp(-dt/tau); tm=t-dt/2
        c+=(v*math.cos(w*tm)-c)*k; s+=(v*math.sin(w*tm)-s)*k
        ph=math.atan2(-s,c); est=.1145*math.sin(w*t+ph)
        if t>2.5: worst=max(worst,abs(est-b))
    return worst*33
for tau in (.5,1,1.5): print(tau,[round(run(r,tau),1) for r in (0,2,6)],'30fps',round(run(2,tau,30),1),'noise',round(run(0,tau,60,.005),1),'cm')
