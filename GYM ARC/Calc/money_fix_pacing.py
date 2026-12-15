"""Money fix pacing (15 Dec 2026). Free player, base coins (no passes/boosts), 25-spurt ladder (Config.GrowthSpurts.Targets,
minutes per spurt). Base coin rate grows ~x1.155 a spurt: 55/min at GS0 (Config.PumpShop GS0) -> ~2,000/min at GS25
(top tier coins ~15-52 a rep x ~45 reps a minute). Checks: (1) StageCoins(gs, base) = base x 1.15^gs stays ~the same
minutes of income at every stage; (2) when a saver reaches each big buy (plates, bars, gear Elite / Champion) if they
buy everything in price order; (3) the longest wait with nothing new to buy."""
TARGETS = [2,5,5,5,5,5,20,25,30,35,40,40,60,65,70,75,80,90,120,130,140,150,160,170,180]
def rate(gs): return 55 * 1.155 ** gs
def stage(gs, base): return base * 1.15 ** gs
# spurt start minutes
starts=[0]
for t in TARGETS: starts.append(starts[-1]+t)
def gs_at(m):
    g=0
    while g<25 and starts[g+1]<=m: g+=1
    return g
print("GS  start_min  rate/min  dailyQuest(600)  min-of-income  bonus(2500) min")
for g in (0,3,6,10,15,20,25):
    q=stage(g,600); b=stage(g,2500)
    print(f"{g:2d} {starts[g]:9.0f} {rate(g):9.0f} {q:12.0f} {q/rate(g):10.1f} {b:10.0f} {b/rate(g):6.1f}")
BUYS=[("bar POWER",3600),("bar BLACK IRON",44000),("plate 120",100000),("bar TITAN",110000),("plate 140",150000),
      ("plate 160",225000),("bar JUGGERNAUT",320000),("plate 180",340000),("gear ELITE belt",400000),("gear ELITE wraps",400000),
      ("plate 200",510000),("plate 220",760000),("plate 240",1140000),("gear CHAMPION belt",1600000),("gear CHAMPION wraps",1600000)]
for label,daily in (("no dailies",0),("+ daily quests 4+bonus each 2h of play",1)):
    m=0.0; coins=0.0; out=[]; i=0; last=0; gaps=[]
    while i<len(BUYS) and m<6000:
        g=gs_at(m); coins+=rate(g)*0.5
        if daily and int(m*2)%240==0 and m>0: coins+=stage(g,600)*4+stage(g,2500)
        while i<len(BUYS) and coins>=BUYS[i][1]:
            coins-=BUYS[i][1]; out.append((m,BUYS[i][0])); gaps.append(m-last); last=m; i+=1
        m+=0.5
    print("\n"+label+":")
    for t,n in out: print(f"  {t/60:5.1f} h (GS{gs_at(t)})  {n}")
    print("  longest gap between buys: %.1f h" % (max(gaps)/60))
