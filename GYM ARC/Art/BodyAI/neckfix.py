"""python neckfix.py STAGEDIR : (17 Dec, owner: "there is like this thing at the neck it look like a throat") the torso's neck
ring sat IN FRONT of the head's base (head front z = .6, torso up to z = .97 at neck height). Lower everything in front of the
head into one gentle slope from under the chin (neck - .2 at z = .6) down to the upper chest; traps beside the head (|x| > .75)
and the pecs (z > 1.4) untouched. Edits <Part>_hi.obj in place (UpperTorso only); run before lo_bake. Idempotent."""
import sys, os, json, numpy as np
D = sys.argv[1]; n = json.load(open(os.path.join(D, 'joints.json')))['neck']
p = os.path.join(D, 'UpperTorso_hi.obj'); L = open(p).read().split('\n'); moved = 0
def ss(e0, e1, x): t = np.clip((x - e0) / (e1 - e0), 0, 1); return t * t * (3 - 2 * t)
for i, l in enumerate(L):
    if not l.startswith('v '): continue
    x, y, z = map(float, l.split()[1:4])
    if z < .45 or y < n - .6: continue
    cap = n - .2 - max(0, z - .6) * .25
    if y <= cap: continue
    w = (1 - ss(.45, .75, abs(x))) * (1 - ss(1.1, 1.4, z))
    if w <= 0: continue
    y2 = y + (cap - y) * w; moved += 1
    L[i] = 'v %.6f %.6f %.6f' % (x, y2, z) + (' ' + ' '.join(l.split()[4:]) if len(l.split()) > 4 else '')
open(p, 'w').write('\n'.join(L)); print('NECKFIX', D, 'moved', moved)
