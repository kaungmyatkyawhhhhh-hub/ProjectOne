"""build.py for a repair round: the same builder, but --export writes imports/sync/cabins27/<id>_cabin_r2.glb and <id>_cabin_r2_c/_r/_m.png next to the old ones, the numbers to imports/sync/cabins27/r2/<id>.json
(not beside the old .json: place.py, moves.py and rhd_hooks.py read every .json there), and leaves CabinPlace27.luau alone.  python build_r2.py <design> [the same options as build.py]"""
import os, sys, shutil
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path[:0] = [HERE, HERE+'/designs']; T = 'r2'
s = open(HERE+'/build.py', encoding='utf8').read()
a, b = "SYNC = ROOT+'/imports/sync/cabins27/'", '; import place; place.run()'
assert s.count(a) == 1 and s.count(b) == 1, 'build.py has changed: look at build_r2.py'
exec(compile(s.replace(a, "SYNC = ROOT+'/imports/sync/cabins27/%s/'" % T).replace(b, ''), HERE+'/build.py', 'exec'))
if '--export' in sys.argv:
    up = SYNC+'../'; shutil.copyfile(SYNC+cid+'_cabin.glb', up+cid+'_cabin_%s.glb' % T)
    for x in 'crm': shutil.copyfile(SYNC+cid+'_cabin_%s.png' % x, up+cid+'_cabin_%s_%s.png' % (T, x))
    print('COPIED to', up+cid+'_cabin_%s*' % T)
