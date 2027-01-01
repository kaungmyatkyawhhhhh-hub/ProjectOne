"""The flicker corrections (build/swarm31/cabins) of a car whose cabin comes from resurface.py: only the parts that are still the old ones.  python lift_rest.py bentz_s680 -> build/swarm33/cabins/Lift_<id>.luau"""
import json, os, sys
R = os.path.abspath(os.path.dirname(os.path.abspath(__file__))+'/../../..')+'/'; sys.path[:0] = [R+'build/swarm31/cabins', R+'tools/cabins', R+'tools/cars']
import numpy as np, pack
c = sys.argv[1]; old = json.load(open(R+'imports/sync/cabins33/%s.json' % c))['old']; Z = np.load(R+'build/swarm31/cabins/lifts/%s.npz' % c); P, skip, n = [], [], 0
for i in np.unique(Z['layer']):
    src, door, name, f = str(Z['names'][i]).split('|'); k = Z['layer'] == i
    if name in old: skip.append((name, int(k.sum()))); continue
    n += int(k.sum()); P.append(dict(n=name, d=door, c=int(src == 'cabin'), b=[[round(float(x), 5) for x in v] for v in Z['boxes'][i]], w=pack.text(Z['at'][k], Z['move'][k])))
t = json.dumps({c: dict(refs=[r for r in pack.refs(c) if r[0] not in old], parts=P)}, separators=(',', ':')); assert ']==]' not in t and len(t) < 190000
open(R+'build/swarm33/cabins/Lift_%s.luau' % c, 'w', newline='\n').write('return [==['+t+']==]\n'); print(c, n, 'corners in', len(P), 'parts; already inside the new cabin:', skip)
