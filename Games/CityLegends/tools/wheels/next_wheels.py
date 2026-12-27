"""next_wheels.py <n>: every finished wheel that has no picture ids yet -> imports/sync/wheels3_m<n>.glb (shapes) and wheels3_p<n>.glb (pictures)"""
import json, os, subprocess, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); W = os.path.join(R, 'imports', 'sync', 'wheels3')
ids = json.load(open(os.path.join(R, 'tools', 'wheels', 'kit3_ids.json'))); n = sys.argv[1]
new = sorted(f[:-5] for f in os.listdir(W) if f.endswith('.json') and 'ao_' + f[:-5] + '_face' not in ids and os.path.exists(os.path.join(W, f[:-5] + '.glb')))
if not new: raise SystemExit('nothing new')
pics = [os.path.join(W, f) for f in sorted(os.listdir(W)) if f.endswith('.png') and any(f.startswith((p + x + '_', p + x + '.')) for x in new for p in ('ao_', 'mtl_', 'blur_'))]
S = os.path.join(R, 'imports', 'sync')
subprocess.run([sys.executable, os.path.join(R, 'tools', 'glb_join.py'), os.path.join(S, 'wheels3_m%s.glb' % n)] + [os.path.join(W, x + '.glb') for x in new], check=True)
subprocess.run([sys.executable, os.path.join(R, 'tools', 'pics_glb.py'), os.path.join(S, 'wheels3_p%s.glb' % n)] + pics, check=True)
print('new:', ' '.join(new), '|', len(pics), 'pictures')
