import sys,os,json,math,collections
os.environ['YANGON_SCALE']='1to1'; sys.path.insert(0,'tools/yangon/city')
import geo
from shapely.geometry import LineString,Point
from shapely import STRtree
roads=json.load(open('build/osm_ygn/roads.json',encoding='utf-8'))['roads']
BIG='primary secondary tertiary trunk residential unclassified living_street primary_link secondary_link trunk_link tertiary_link'.split()
big=[LineString([geo.world(*q) for q in r['p']]) for r in roads if r['t'].get('highway') in BIG and len(r['p'])>1]
BT=STRtree(big); cnt=collections.Counter(); out=[]
for r in roads:
    t=r['t']
    if t.get('highway')!='service' or t.get('service')=='alley' or len(r['p'])<2: continue
    p=[geo.world(*q) for q in r['p']]
    for e,f in ((p[0],p[1]),(p[-1],p[-2])):
        i=BT.nearest(Point(e)); d=big[i].distance(Point(e))
        if d<3: cnt[t.get('service','-')]+=1; out.append((round(e[0]),round(e[1]),t.get('service','-')))
print(cnt,len(set(out)))
for o in out:
    if math.hypot(o[0]-34755,o[1]-26720)<420: print(o)
# one every 70 studs at most
keep=[]; g={}
for x,z,_ in sorted(set(out)):
    k=(x//70,z//70)
    if any(math.hypot(x-a,z-b)<70 for i in(-1,0,1) for j in(-1,0,1) for a,b in g.get((k[0]+i,k[1]+j),())): continue
    g.setdefault(k,[]).append((x,z)); keep.append((x,z))
print('kept',len(keep))
import re
f='src/shared/GateMouths.lua'; ours=''
if os.path.exists(f): ours=re.search(r'Ours = "([^"]*)"',open(f).read()).group(1)
open(f,'w',newline='\n').write('-- Where driveways meet a road, x,z in studs (shared/Gates). Osm: tools/road_surface/gate_mouths.py; Ours: GateFind34.luau\nreturn {\n\tOurs = "%s",\n\tOsm = "%s",\n}\n'%(ours,' '.join('%d,%d'%p for p in keep)))
