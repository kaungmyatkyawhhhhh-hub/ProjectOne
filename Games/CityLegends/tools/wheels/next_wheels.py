"""next_wheels.py <n> [list]: every wheel that is new or changed since it was last packed (kit3_packed.json) -> imports/sync/wheels3_m<n>a.glb, b, c ... (shapes, four
designs each) and wheels3_p<n>.glb (pictures, new tyre kinds too). "list": only say which, write nothing"""
import hashlib, json, os, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); W = os.path.join(R, 'imports', 'sync', 'wheels3')
ids = json.load(open(os.path.join(R, 'tools', 'wheels', 'kit3_ids.json'))); n = sys.argv[1]
P = os.path.join(R, 'tools', 'wheels', 'kit3_packed.json'); packed = json.load(open(P)) if os.path.exists(P) else {}
files = sorted(os.listdir(W))
mine = lambda x: [f for f in files if f == x + '.glb' or f.endswith('.png') and any(f.startswith((p + x + '_', p + x + '.')) for p in ('ao_', 'mtl_', 'blur_'))]
def md5(x):
    h = hashlib.md5()
    for f in mine(x): h.update(f.encode() + open(os.path.join(W, f), 'rb').read())
    return h.hexdigest()
now = {f[:-5]: md5(f[:-5]) for f in files if f.endswith('.json') and f[:-5] + '.glb' in files}
new = sorted(x for x in now if packed.get(x) != now[x])
tyres = [f for f in files if f.startswith('tyre3_') and f.endswith('.png') and f[:-4] not in ids]
print('new or changed:', ' '.join(new) or '-', '| again:', ' '.join(x for x in new if 'ao_' + x + '_face' in ids) or '-', '| tyres:', ' '.join(tyres) or '-')
if 'list' in sys.argv or not new + tyres: raise SystemExit()
pics = [os.path.join(W, f) for x in new for f in mine(x) if f.endswith('.png')] + [os.path.join(W, f) for f in tyres]
S = os.path.join(R, 'imports', 'sync')
for k in range(0, len(new), 4):  # (four designs a file: Roblox refused 72 shapes / 4 MB in one upload on 27 Dec)
    subprocess.run([sys.executable, os.path.join(R, 'tools', 'glb_join.py'), os.path.join(S, 'wheels3_m%s%s.glb' % (n, 'abcdefghijkl'[k // 4]))] + [os.path.join(W, x + '.glb') for x in new[k:k + 4]], check=True)
packs, size = [[]], 0  # (the pictures in files of at most 4.5 MB: one file of 163 came to 19.97 MB, Roblox takes 20)
for p in pics:
    if packs[-1] and size + os.path.getsize(p) > 4.5e6: packs.append([]); size = 0
    packs[-1].append(p); size += os.path.getsize(p)
for k, q in enumerate(packs):
    subprocess.run([sys.executable, os.path.join(R, 'tools', 'pics_glb.py'), os.path.join(S, 'wheels3_p%s%s.glb' % (n, 'abcdefghijkl'[k]))] + q, check=True)
json.dump(now, open(P, 'w'), indent=1)
print(len(new), 'designs,', len(pics), 'pictures')
