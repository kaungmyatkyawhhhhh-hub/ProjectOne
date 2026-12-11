import random
random.seed(7)
# window starts at the kid's FIRST tap (reading time never counts); a kid who never taps in 6 s just lifts normally
def run(per_tap, drain, window, lo, hi, n=6000):
    ok=0;times=[]
    for _ in range(n):
        age=random.choice([6,7,8,9,10,11,12])
        rate=random.uniform(lo,hi)*(0.7 if age<=7 else 1.0)
        fill=per_tap;t=0;dt=0.05;nxt=random.expovariate(rate)
        while t<window:
            t+=dt; fill=max(0,fill-drain*dt)
            if t>=nxt: fill+=per_tap; nxt+=random.expovariate(rate)
            if fill>=1: ok+=1;times.append(t);break
    times.sort(); return ok/n, times[len(times)//2] if times else None
for per_tap,drain in [(0.15,0.03),(0.18,0.03),(0.2,0.02)]:
    for lo,hi,l in [(1.0,2.0,'lazy'),(2.0,4.0,'normal'),(4.0,7.0,'hype')]:
        s,m=run(per_tap,drain,5.0,lo,hi); print(f"+{per_tap}/tap drain {drain}/s {l:6s} {s*100:5.1f}%  median {round(m,1)}s")
# overload: sustained (>=0.5 s) weights only; flashes/punch 0.3 s excluded per method
import itertools
N=20000; res={2:[0,0],3:[0,0],3.5:[0,0]}
for _ in range(N):
    slots=random.choice([2,3,3,3.5])
    w=1+0.5  # banner + NEW PR word (existing on every PR)
    if random.random()<0.35: w+=0.5   # NEW WEIGHT UNLOCKED toast same rep
    if random.random()<0.5: w+=0.5    # level flash
    if random.random()<0.05: w+=0.5   # someone else's alert toast
    res[slots][0]+=1; res[slots][1]+= w>slots
print({k:f"{v[1]/v[0]*100:.1f}% overloaded" for k,v in res.items()})
