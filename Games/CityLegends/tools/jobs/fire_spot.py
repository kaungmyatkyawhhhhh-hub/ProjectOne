import glob,re,math
best=[]
for f in glob.glob('src/shared/YangonLanes1to1_*.lua'):
    t=open(f,encoding='utf8').read()
    for m in re.finditer(r'\{ road = "([^"]*)", way = (-?\d+), lane = (\d+), kind = "([^"]*)"([^}]*?)pts = \{ ([^}]*)\}',t):
        v=[float(x) for x in m[6].replace(' ','').split(',') if x]; P=[v[i:i+3] for i in range(0,len(v),3)]
        for a,b in zip(P,P[1:]):
            d=math.hypot(a[0]-35925.3,a[2]-44576.9)
            if d<140: L=math.dist(a,b); best.append((round(d),m[1],m[3],m[4],'outer' in m[5],[round(q,1) for q in a],[round((b[0]-a[0])/L,3),round((b[2]-a[2])/L,3)]))
for b in sorted(best)[:40]: print(b)
