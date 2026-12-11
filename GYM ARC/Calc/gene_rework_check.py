# Gene rework check (10 Dec): per-group multipliers of the new gene list vs today's grades.
import itertools, random
G=["Chest","Back","Shoulders","Arms","Legs","Core"]
def m(all_=1.0, **g): return {k: all_*g.get(k,1.0) for k in G}
genes=[ # name, rarity, chance %, multipliers
("Baseline","Common",30,m()),
("Dense Chest","Common",12.5,m(Chest=1.15)),
("Sturdy Legs","Common",12.5,m(Legs=1.15)),
("Peak Biceps","Uncommon",8.5,m(Arms=1.25)),
("Wide Clavicles","Uncommon",8.5,m(Shoulders=1.25)),
("Washboard","Uncommon",8,m(Core=1.25)),
("Wide Lats","Rare",4.5,m(Back=1.3)),
("Tree Trunks","Rare",4.5,m(Legs=1.3)),
("Barrel Chest","Rare",4,m(Chest=1.3)),
("Fast-Twitch","Epic",2,m(1.1,Arms=1.2/1.1*1.1,Legs=1.2/1.1*1.1)),
("Silverback","Epic",2,m(1.1,Back=1.3,Shoulders=1.3)),
("Mesomorph","Epic",1.5,m(1.2)),
("Titan Frame","Legendary",0.65,m(1.3)),
("Freak Density","Legendary",0.65,m(1.25,Chest=1.2,Arms=1.2)),
("Myostatin Deficiency","Mythic",0.1,m(1.5)),
("Celestial Genome","Mythic",0.1,m(1.5)),
]
tot=sum(g[2] for g in genes); assert abs(tot-100)<1e-9, tot
print("cap check: max per group", {k: round(max(g[3][k] for g in genes),3) for k in G})
ev={k: sum(g[2]/100*g[3][k] for g in genes) for k in G}
print("new EV per group", {k: round(v,3) for k,v in ev.items()}, "avg", round(sum(ev.values())/6,3))
# today: grade per group independent + frame + body
grades=[(0.75,.15),(0.9,.25),(1.0,.30),(1.2,.20),(1.5,.10)]
gev=sum(a*b for a,b in grades)
frames={"Narrow":{"Arms":1.1},"Average":{k:1.05 for k in G},"Wide":{"Back":1.1,"Legs":1.1},"VTaper":{"Shoulders":1.1,"Back":1.1}}
bodies={"Lean":{},"Balanced":{k:1.05 for k in G},"Stocky":{"Legs":1.15,"Back":1.15}}
old={k:0 for k in G}
for f in frames.values():
  for b in bodies.values():
    for k in G: old[k]+=gev*f.get(k,1)*b.get(k,1)/12
print("old EV per group", {k: round(v,3) for k,v in old.items()}, "avg", round(sum(old.values())/6,3))
print("old max per group (all-S, best frame/body)", round(1.5*1.1*1.15,3), " old all-S floor", 1.5)
for r in ["Common","Uncommon","Rare","Epic","Legendary","Mythic"]:
  p=sum(g[2] for g in genes if g[1]==r); print(f"{r:10} {p:5.2f}%  expected rolls to hit ~{100/p:6.1f}")
# pity: rolls to Legendary+ with pity 60, Mythic pity 200 (sim)
random.seed(1); N=20000; legs=[]; myths=[]
for _ in range(N):
  pl=pm=0
  for n in range(1,400):
    pl+=1; pm+=1
    if pm>=200: r="Mythic"
    elif pl>=60: r="Legendary"
    else:
      x=random.random()*100; c=0
      for g in genes:
        c+=g[2]
        if x<c: r=g[1]; break
    if r in("Legendary","Mythic") and not legs.__len__()>N*2:
      pass
    if r=="Mythic": myths.append(n); break
    if r in("Legendary",) : pl=0
  # simple: n of first mythic
import statistics
print("first Mythic roll: median", statistics.median(myths), "p10", sorted(myths)[N//10], "max", max(myths))
