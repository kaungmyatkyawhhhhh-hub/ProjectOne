"""Living screens, clocks and mirror pictures of the cars with a new inside: takes their rows from imports/sync/cabins27/<id>.json (c.screen, c.mirror in the design)
into tools/moves/screens_cabins.json and lets tools/moves/screens_data.py write src/client/CarScreensData.lua. A later run of screens_data.py keeps them.
  python tools/cabins/screens.py [<car id> ...]           no id = every car that has a model id in ids.json (uploaded)
  python tools/cabins/screens.py --check [<car id> ...]   only says what it would write
  python tools/cabins/screens.py --out <car id>           takes the car out again (back to the old measured places)
Put a car's rows in together with its new inside: with only one of them the screens float beside the dash. Test after it: python tools/moves/screens_test.py"""
import json, os, sys, glob, subprocess
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE+'/../..'); MOVES = ROOT+'/tools/moves/'; F = MOVES+'screens_cabins.json'
load = lambda p, d=None: json.load(open(p, encoding='utf8')) if os.path.exists(p) else d
def row(j, old):
    """One car: displays as built; the door mirrors keep their measured place on the car, told from the new wheel."""
    v = j['living']; d = [a-b for a, b in zip(v['old_wheel'], v['hub'])]; M = {}
    for s in 'LR': m = old['M'][j['id']].get(s); M.update({s: {**m, 'at': [round(a+b, 5) for a, b in zip(m['at'], d)]}} if m else {})
    if v['inside']: M['I'] = v['inside']
    elif 'I' in old['M'][j['id']]: print('  !', j['id'], 'has no c.mirror(): the old inside mirror row is only moved'); m = old['M'][j['id']]['I']; M['I'] = {**m, 'at': [round(a+b, 5) for a, b in zip(m['at'], d)]}
    return dict(looks=v['looks'], panels=v['panels'], mirrors=M, eye=v['eye'], **({} if v['panels'] else dict(why='the new inside has no living display (tools/cabins)')))
def main(a):
    check, out = '--check' in a, '--out' in a; ids = [x for x in a if not x.startswith('--')]; old = load(MOVES+'screens_measured.json'); now = load(F, {}); up = load(HERE+'/ids.json', {}); new = dict(now)
    if out: [new.pop(i, None) for i in ids]
    else:
        for i in ids or [k for k, v in up.items() if isinstance(v, dict) and v.get('model') and k != 'nisun_gtr_nismo']:
            j = load(ROOT+'/imports/sync/cabins27/%s.json' % i); assert j and j.get('living'), i+': build it again with --export (no living rows in its json yet)'; assert i in old['M'], i+' has no row in screens_measured.json'; assert j['living']['old_wheel'], i+": the old steering wheel is not in the Studio list, give c.info['old_wheel']"; new[i] = row(j, old)
            print(i, '| displays:', ', '.join('%s %s at %s' % (p['id'], p['look'], p['at']) for p in new[i]['panels']) or 'none', '| mirrors:', ' '.join('%s %s' % (s, m['at']) for s, m in sorted(new[i]['mirrors'].items())))
    if check: return print('checked only, nothing written')
    before = open(F, encoding='utf8').read() if os.path.exists(F) else None; open(F, 'w', encoding='utf8', newline='\n').write(json.dumps(new, indent=1, sort_keys=True)+'\n'); r = subprocess.run([sys.executable, MOVES+'screens_data.py'], capture_output=True, text=True); print(r.stdout.strip())
    if r.returncode:
        os.remove(F) if before is None else open(F, 'w', encoding='utf8', newline='\n').write(before); raise SystemExit('screens_data.py refused, nothing changed:\n'+r.stderr[-600:])
if __name__ == '__main__': main(sys.argv[1:])
