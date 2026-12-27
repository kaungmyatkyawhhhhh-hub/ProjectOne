"""add_ids.py <list.txt>: lines name=id (printed in Studio after an upload of pictures) into kit3_ids.json, then fills rims3.luau"""
import json, os, subprocess, sys
H = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(H, 'kit3_ids.json'); d = json.load(open(P))
new = dict((a.strip(), int(b)) for a, b in (l.split('=') for l in open(sys.argv[1]) if '=' in l)); d.update(new)
json.dump(d, open(P, 'w'), indent=1); print(len(new), 'ids added,', len(d), 'in all')
subprocess.run([sys.executable, os.path.join(H, 'rims3_fill.py')], check=True)
