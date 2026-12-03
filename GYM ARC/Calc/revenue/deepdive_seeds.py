# re-run the what-ifs over 4 seeds (runs=100 each) and report the mean of the p50s, to separate effect from RNG noise
import sys, copy, statistics, importlib.util
sys.argv=[sys.argv[0]]
spec=importlib.util.spec_from_file_location("w","whatifs.py")
src=open("whatifs.py",encoding="utf-8").read().split("only=sys.argv")[0]
g={}; exec(src,g)
rs,base,W=g["rs"],g["base"],g["W"]
pick=[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,22,23,24,25]
res={}
for i in pick:
    label,fn=W[i]; meds=[]; pays=[]
    for seed in (11,22,33,44):
        m=copy.deepcopy(base); fn(m); m["seed"]=seed; m["runs"]=100
        r=rs.runs(m); meds.append(rs.pct([x["earned_robux"] for x in r],.5)); pays.append(rs.pct([x["payer_rate"] for x in r],.5))
    res[i]=statistics.mean(meds)
    d=(res[i]/res[0]-1)*100 if 0 in res else 0
    print(f"{i:2} {label:62} mean p50 {res[i]:>9,.0f}  ({d:+.1f}% vs base)  seed spread {min(meds):,.0f}-{max(meds):,.0f}  payers {statistics.mean(pays):.2%}",flush=True)
