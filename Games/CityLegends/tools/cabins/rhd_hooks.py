"""Puts a car's driver on the right (as in Japan), lets its own needles move and lights its warning lamps. Shared files: src/shared/CarBuilder.lua, src/server/OnFoot.lua, src/client/CarSkin.lua, src/client/OwnDialsArt.lua.
  (the lamps go into tools/moves/own_dials_cabins.json; tools/moves/own_dials.py puts them into OwnDialsArt.lua, at every later run too)
  no car id = every car that has a model id in ids.json (uploaded); or name them: rhd_hooks.py ronin_ct9a
  python tools/cabins/rhd_hooks.py --check   changes nothing, says whether every old text is there exactly once
  python tools/cabins/rhd_hooks.py           puts them in (a second run says "already in"; a car added since, or new numbers, are brought up to date)
Run it when the car's new cabin is placed, not before: without it the seat of a passenger and the driver's door are on the wrong side, with it and the old cabin too.
The camera needs nothing: CarSkin takes the driver's eye from the steering wheel part. The lines for CarSkin come from imports/sync/cabins27/<id>.json (build.py --export)."""
import os, sys, json, re, subprocess
ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..')); BUILD, FOOT, SKIN = 'src/shared/CarBuilder.lua', 'src/server/OnFoot.lua', 'src/client/CarSkin.lua'
ids = [a for a in sys.argv[1:] if not a.startswith('--')] or [k for k, v in json.load(open(ROOT+'/tools/cabins/ids.json')).items() if isinstance(v, dict) and v.get('model') and k != 'nisun_gtr_nismo']
CARS = [json.load(open(ROOT+'/imports/sync/cabins27/%s.json' % i)) for i in sorted(ids)]; right = [c['id'] for c in CARS if c['side'] == 'right']; v3 = lambda q: 'Vector3.new(%s)' % ', '.join('%.4f' % x for x in q)
HOOKS = [
    # the list, and the sign: the passenger's seat, the chauffeur and the damage view follow the driver's eye by themselves
    (BUILD, 'function CarBuilder.build(spec: Cars.CarSpec, options: BuildOptions?): Model\n', '-- (27 Dec 2026) cars with the steering wheel on the right, like the real ones from Japan\nCarBuilder.RIGHT_HAND = { %s } :: { [string]: boolean }\n\nfunction CarBuilder.build(spec: Cars.CarSpec, options: BuildOptions?): Model\n' % ', '.join(i+' = true' for i in right), 'CarBuilder.RIGHT_HAND = {'),
    (BUILD, '\tlocal driverX = -W * 0.21\n', '\tlocal driverX = (if CarBuilder.RIGHT_HAND[spec.Id] then W else -W) * 0.21\n', 'local driverX = (if CarBuilder.RIGHT_HAND'),
    # getting in and out: the driver's door is on the side of the driver's eye
    (FOOT, "-- beside the driver's door (left side), feet on whatever is below;", "-- (27 Dec 2026) the driver's side: -1 left, 1 right (cars from Japan)\nlocal function driverSide(car: Model): number\n\tlocal eye = car:GetAttribute(\"Eye\")\n\treturn if typeof(eye) == \"Vector3\" and eye.X > 0 then 1 else -1\nend\n\n-- beside the driver's door, feet on whatever is below;", 'local function driverSide(car: Model): number'),
    (FOOT, 'CFrame.new((sx or -1) * (size.X / 2 + 2.6)', 'CFrame.new((sx or driverSide(car)) * (size.X / 2 + 2.6)', '(sx or driverSide(car))'),
    (FOOT, 'Doors.open(car, "L", 1.6)', 'Doors.open(car, if driverSide(car) > 0 then "R" else "L", 1.6)', 'then "R" else "L", 1.6)'),
    (FOOT, 'Doors.open(car, "L", 1.1)', 'Doors.open(car, if driverSide(car) > 0 then "R" else "L", 1.1)', 'then "R" else "L", 1.1)'),
]
for c in CARS:                                                                              # its own needles: then the drawn dials (CLUSTER_STYLE) stay off by themselves
    if c['needles']:
        rows = ''.join('\t\t{ kind = "%s", unit = "%s", at = %s, face = %s, length = %.4f, scale = "%s", rest = %g },\n' % (n['kind'], n['unit'], v3(n['at']), v3(n['face']), n['length'], n['scale'], n['rest']) for n in c['needles'])
        HOOKS.append((SKIN, 'CarSkin.OWN_NEEDLES = {\n', 'CarSkin.OWN_NEEDLES = {\n\t%s = { -- (27 Dec 2026) its new cabin, tools/cabins\n%s\t},\n' % (c['id'], rows), '\t%s = { -- (27 Dec 2026) its new cabin' % c['id']))
if any(c['id'] == 'nisun_r34' for c in CARS):                                               # its small screen on the dash (client/R34Mfd): the new pod's glass, 12.8 x 7.2 cm, from the design's c.info['mfd'] and the new wheel
    w = '\tnisun_r34 = { at = Vector3.new(%s), face = Vector3.new(0, 0.087, 0.996), w = 0.128, h = 0.072 },'
    HOOKS.append((SKIN, '\tnisun_r34 = { at = Vector3.new(-0.335, 0.1273, -0.2081), face = Vector3.new(0, 0.087, 0.996), w = 0.150, h = 0.052 },', w % '-0.3496, 0.1309, -0.2107', w % '-0.3496, 0.1309, -0.2107'))
check, bad, files = '--check' in sys.argv, 0, {}
LAMPS = ROOT+'/tools/moves/own_dials_cabins.json'; had = json.load(open(LAMPS, encoding='utf8')) if os.path.exists(LAMPS) else {}; lamps = dict(had)
for c in CARS:                                                                              # a car with its own needles leaves the drawn dials, and with them their warning lamps
    if c['needles']:
        row = c.get('living', {}).get('lamps')
        if not row: print('FAIL', c['id'], 'has its own needles but no warning lamps: c.lamps(...) in its design, then build.py --export'); bad += 1; continue
        lamps[c['id']] = dict(panels=[row]); print('already in:' if had.get(c['id']) == lamps[c['id']] else 'ok', 'warning lamps |', c['id'], '|', ' '.join(row['lamps']))
for f, old, new, done in HOOKS:
    p = os.path.join(ROOT, f); s = files.setdefault(p, open(p, encoding='utf-8', newline='').read())
    nl = '\r\n' if '\r\n' in s else '\n'; old, new = old.replace('\n', nl), new.replace('\n', nl)
    if done in s:
        fresh = s
        if done.startswith('CarBuilder.RIGHT_HAND'):                                        # the list: the cars in it now and those built since
            m = re.search(r'CarBuilder\.RIGHT_HAND = \{ (.*?) \}', s); ids = sorted(set(re.findall(r'(\w+) = true', m.group(1))) | set(right)); fresh = s.replace(m.group(0), 'CarBuilder.RIGHT_HAND = { %s }' % ', '.join(i+' = true' for i in ids))
        elif f == SKIN and 'its new cabin' in done: m = re.search(re.escape(done)+r'.*?\n\t\},\r?\n', s, re.S); fresh = s.replace(m.group(0), new[len(old):])
        print('already in:' if fresh == s else 'brought up to date:', f, '|', done.strip()); files[p] = fresh; continue
    n = s.count(old); print('ok' if n == 1 else 'FAIL (%d times)' % n, f, '|', old.strip()[:80]); bad += n != 1
    if n == 1: files[p] = s.replace(old, new)
assert not bad, 'nothing was written'
if not check:
    for p, s in files.items(): open(p, 'w', encoding='utf-8', newline='').write(s)
    if lamps != had or any(i not in open(ROOT+'/src/client/OwnDialsArt.lua', encoding='utf8').read() for i in lamps):
        open(LAMPS, 'w', encoding='utf8', newline='\n').write(json.dumps(lamps, indent=1, sort_keys=True)+'\n'); subprocess.run([sys.executable, ROOT+'/tools/moves/own_dials.py'], check=True, stdout=subprocess.DEVNULL)
    print('written')
