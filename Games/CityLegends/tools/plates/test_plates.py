"""Every imported car model has a measured place for both number plates (owner, 27 Dec 2026: the Lamborghini's plate floated in
front of its nose, because a car without a row is measured against its collision boxes). python tools/plates/test_plates.py"""
import os, re, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
rows = {}
for m in re.finditer(r'^\t(\w+) = \{ (.*) \},\s*$', open('src/shared/PlateSpots.lua', encoding='utf-8').read(), re.M):
    rows[m[1]] = {e: [float(x) for x in v.split(',')] for e, v in re.findall(r'(rear|front) = \{ ([^}]*) \}', m[2])}
skin = open('src/client/CarSkin.lua', encoding='utf-8').read()
finish = open('src/client/CarFinish.lua', encoding='utf-8').read()
need = set(re.findall(r'^\t(\w+) = true,', finish, re.M)) | set(re.findall(r'"(\w+)"', finish[finish.index('for _, id in { "lambrini_svj"'):].split('}')[0]))
bad = []
for car in sorted(need):
    for end in ('front', 'rear'):
        r = rows.get(car, {}).get(end)
        if not r: bad.append(f'{car}: no {end} row'); continue
        up, inn, tilt, w, h = r
        if not (0.03 < up < 0.21 and -0.001 <= inn < 0.05 and abs(tilt) < 26 and 0.05 < w < 0.1 and 0.02 < h < 0.045): bad.append(f'{car} {end}: strange numbers {r}')
print(f'{len(need)} cars, {len(rows)} with rows')
print('\n'.join(bad) if bad else 'ALL GOOD'); sys.exit(bool(bad))
