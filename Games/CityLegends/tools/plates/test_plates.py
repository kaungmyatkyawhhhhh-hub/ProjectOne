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
        if not (0.03 < up < 0.21 and -0.001 <= inn < (0.07 if car == 'bentz_g63' and end == 'rear' else 0.05) and abs(tilt) < 26 and 0.05 < w < 0.1 and 0.02 < h < 0.045): bad.append(f'{car} {end}: strange numbers {r}')
print(f'{len(need)} cars, {len(rows)} with rows')

# the plate itself (tools/plates/kit): the game, the mesh and the pictures use the same numbers; nothing overlaps, nothing is left open
sys.path[:0] = ['tools/plates/kit', 'tools/plates']
import layout as L
lua = open('src/shared/Plates.lua', encoding='utf-8').read(); place = open('tools/plates/kit/PlatePlace.luau', encoding='utf-8').read()
def same(what, a, b):
    if len(a) != len(b) or any(abs(p - q) > 1e-6 for p, q in zip(a, b)): bad.append(f'{what}: the game has {a}, layout.py {b}')
mm = lambda line: [float(x) for x in re.findall(r'(-?[\d.]+) \* MM', re.search(rf'^local {line}.*$', lua, re.M)[0])]
same('big letters', mm('BIG_X'), [*L.BIG_X, L.BIG_Y]); same('small digits', mm('SMALL_X'), [*L.SMALL_X, L.REGION_Y]); same('tiles', mm('TILE'), [*L.TILE, *L.SMALL_TILE, L.SMALL_DOWN]); same('event row', mm('ROW'), [L.ROW_W])
same('third line', [float(x) for x in re.search(r'NAME_MAX = (.*?) --', lua)[1].split(',')], [L.NAME_Y, L.NAME_STEP, L.NAME_MAX])
def covers(what, R, area):
    """rectangles x0, y0, x1, y1: none lies over another and together they fill the area"""
    for i, a in enumerate(R):
        for b in R[:i]:
            if min(a[2], b[2]) - max(a[0], b[0]) > 1e-6 and min(a[3], b[3]) - max(a[1], b[1]) > 1e-6: bad.append(f'{what}: {a} lies over {b}')
    full = sum((a[2] - a[0]) * (a[3] - a[1]) for a in R)
    if area and abs(full - area) > 1e-3: bad.append(f'{what}: {full} instead of {area}')
(w, h), (sw, sh), (y0, y1) = L.TILE, L.SMALL_TILE, L.ROW
for v in '12':
    R = [q[4:8] for n, q in L.PATCH.items() if n[-1] not in '12' or n[-1] == v] + [(x - w / 2, L.BIG_Y - h / 2, x + w / 2, L.BIG_Y + h / 2) for x in L.BIG_X]
    R += [(x - sw / 2, L.REGION_Y - L.SMALL_DOWN - sh / 2, x + sw / 2, L.REGION_Y - L.SMALL_DOWN + sh / 2) for x in L.SMALL_X] + [(-L.SIDE, y0, L.BIG_X[0] - w / 2, y1), (L.BIG_X[-1] + w / 2, y0, L.SIDE, y1)]
    covers('the sheet with screws ' + v, R, L.W * L.H)
for s in range(3):
    P = [q[1:] for q in L.CELLS.values() if q[0] == s] + ([q[:4] for q in L.PATCH.values()] + [L.PAINTED, L.DARK] if s == 2 else [])
    covers(f'picture {s + 1}', [(x, y, x + cw, y + ch) for x, y, cw, ch in P], 0)
    if any(x < 0 or y < 0 or x + cw > L.N or y + ch > L.N for x, y, cw, ch in P): bad.append(f'picture {s + 1}: something hangs over the edge')
for n, (_, _, _, cw, ch) in L.CELLS.items():
    t = L.TILE if n[0] == 'B' else L.SMALL_TILE
    if min(cw - t[0] * L.K, ch - t[1] * L.K) / 2 < L.BLEED - .1: bad.append(f'{n}: less than {L.BLEED} pixels round its tile')
names = lambda key: set(re.findall(r'(\w+) = ', re.search(rf'^local {key} = \{{(.*?)\}} --', place, re.M)[1]))
if names('AT') != {'Body', 'Body2', 'Blank', 'Plain', 'PlainTaxi', 'Fill', *L.CELLS}: bad.append('PlatePlace.luau: AT does not list every piece, run build.py')
if names('SET') != set(L.CELLS): bad.append('PlatePlace.luau: SET does not list every letter, run build.py')
letters = re.search(r'^(?:local LETTERS|Plates\.LETTERS) = "(\w+)"', lua, re.M)
if letters and any('Big_' + c not in L.CELLS for c in letters[1] + '0123456789'): bad.append('a letter of Plates.LETTERS has no tile')

# no code square in any picture of the plate (tools/plates/no_code.py). The search has to find the made-up one and the old pictures first
import no_code
SYNC = 'imports/sync/plates/'                                   # (not in git: on another PC only the made-up one is searched)
if not no_code.codes(no_code.fake()): bad.append('the search does not find a made-up code: it proves nothing')
OLD = 'build/plate5/never_upload/'                               # (moved out of the upload folder on 27 Dec)
for n in ('plate_color3.png', 'plate5_color3.png'):
    if os.path.exists(OLD + n) and not no_code.codes(no_code.pictures(OLD + n)[0][1]): bad.append(f'the search does not find the square in the old {n}')
new = []
for f in ('plate5_pics.glb', 'PlatePieces5.glb', 'plate_names3.png'):
    if os.path.exists(SYNC + f): new += no_code.pictures(SYNC + f)
for n, img in new:
    if no_code.codes(img): bad.append(f'{n}: a code square, never upload it')
if new and sorted(n.split(' > ')[1] for n, _ in new if ' > ' in n) != sorted(f'plate5b_{k}{i}' for k in ('color', 'normal', 'rough') for i in (1, 2, 3)): bad.append('plate5_pics.glb does not hold the nine plate5b pictures')
draw = open('tools/plates/kit/paint.py', encoding='utf-8').read() + open('tools/plates/kit/layout.py', encoding='utf-8').read()
if re.search(r"'RTAD?'|^QR\b|default_rng\(\d+\)\.integers", draw, re.M): bad.append('paint.py or layout.py draws a code or small lettering again')
print(f'{len(new)} pictures searched for a code square')
print('\n'.join(bad) if bad else 'ALL GOOD'); sys.exit(bool(bad))
