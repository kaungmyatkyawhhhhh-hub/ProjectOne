# 14 Dec 2026 aura-roll: impatient-kid + overstimulated-kid check of the AURA ROLL flow (model, not proof).
# A kid opens AURA ROLL with F free rolls (welcome 3 + up to 10 spurt rolls for veterans) and keeps rolling while
# the boredom meter stays under its patience. Reveal lengths by tier; habituation on repeats (dupes bore faster).
# Overstim: counts screen layers that pile up at once (reveal card + toast + equip popup + HUD pop).
import random, math, statistics as st
ODDS = [("Common",.60),("Rare",.26),("Epic",.11),("Legendary",.025),("Mythic",.005)]
POOL = {"Common":2,"Rare":2,"Epic":2,"Legendary":2,"Mythic":2}
def pick(r, pity):
    if pity["L"]+1>=50: return "Legendary" if r.random()>.5/3 else "Mythic"
    x=r.random(); a=0
    for n,p in ODDS:
        a+=p
        if x<a: return n
    return "Common"
def run(v, kids=3000, free=13, seed=1):
    r=random.Random(seed); stay=[]; rolls=[]; stacks=[]; dead=[]
    for k in range(kids):
        patience=math.exp(r.gauss(math.log(11 if v.get("pat") is None else v["pat"]),.45))
        bored=0; owned=set(); n=0; pity={"L":0}; t=0; maxdead=0; seen=0
        fr=free
        while fr>0:
            batch=v["batch"] if fr>=v["batch"] else 1
            res=[pick(r,pity) for _ in range(batch)]
            for x in res: pity["L"]=0 if x in("Legendary","Mythic") else pity["L"]+1
            best=max(res,key=lambda x:[o[0] for o in ODDS].index(x))
            L=v["len"][best]*(v["skip"] if n>=3 else 1)+v["tap"]
            if batch>1: L+=0.25*batch
            new=0
            for x in res:
                key=(x,r.randrange(POOL[x]))
                if key not in owned: owned.add(key); new+=1
            # boredom: waiting time grows it, new things cut it; dupes habituate
            bored+=L*(1.0 if new==0 else 0.6)*(1+0.08*seen)
            bored-= new*4.0/(1+0.15*len(owned)) + {"Common":0,"Rare":1,"Epic":3,"Legendary":8,"Mythic":12}[best]
            bored=max(bored,0); seen+=1; n+=batch; fr-=batch; t+=L
            maxdead=max(maxdead, L if new==0 else 0)
            layers=1+(1 if v["toast"] else 0)+(1 if v["equipPopup"] and new else 0)+(1 if v["hudPop"] else 0)
            stacks.append(layers)
            if bored>patience: break
        stay.append(fr==0); rolls.append(n); dead.append(maxdead)
    return dict(finish=sum(stay)/kids, rolls=st.median(rolls), dead=st.median(dead), over3=sum(1 for s in stacks if s>=3)/len(stacks))
LEN={"Common":2.4,"Rare":2.8,"Epic":3.2,"Legendary":4.2,"Mythic":5.5}
A=dict(batch=1,len=LEN,skip=1,tap=0.8,toast=True,equipPopup=True,hudPop=True)     # naive: old AuraUnlocked toast + equip popup
B=dict(A,toast=False,equipPopup=False)                                             # reveal IS the moment, auto-equip silently
C=dict(B,len={k:v*0.6 for k,v in LEN.items()},skip=1)                              # shorter commons (1.4 s) ...
D=dict(C,skip=0.5)                                                                  # + quick mode after 3 rolls (tap anywhere halves)
E=dict(D,batch=5)                                                                   # + ROLL x5 (one roller, 5 cards)
print("version | finish all free rolls % | median rolls | longest no-new reveal s | rolls with 3+ layers %")
for name,v in [("A naive",A),("B no toast/popup",B),("C short commons",C),("D +quick after 3",D),("E +ROLL x5",E)]:
    for pat in (7,11,16):
        res=run(dict(v,pat=pat))
        print(f"{name:18} pat {pat:2}s | {res['finish']*100:5.1f} | {res['rolls']:4} | {res['dead']:4.1f} | {res['over3']*100:5.1f}")
