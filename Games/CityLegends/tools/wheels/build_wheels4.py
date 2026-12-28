"""The four dealership cars' wheels (28 Dec 2026).   sh tools/swarm/slot.sh python tools/wheels/build_wheels4.py <Name> [..] [--quick] [--plain]
Like build_wheels.py (same maker, see README_v3.md) but writes build/wheels4/<car>/ only: nothing goes to imports/sync. --plain also writes
<Name>_plain.glb without pictures, the file the upload step of kit v3 takes (the gate's "no baked shadows" on it is expected)."""
import os, sys, json, subprocess, importlib, cv2, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.abspath(HERE + '/../..'); OUT = ROOT + '/build/wheels4'; sys.path.insert(0, HERE)
GATE = os.path.abspath(ROOT + '/../../Roblox Playbook/Tools/model_gate.py'); BL = 'C:/Program Files/Blender Foundation/Blender 3.6/blender.exe'
def sheet(info):
    n, car = info['name'], info['cars'][0]; d, ref = f'{OUT}/{car}', f'{OUT}/ref/{info["photo"]}'; s = 640
    def pic(p, half=None):
        im = cv2.imread(p)
        if im is None: return np.full((s, s, 3), 60, np.uint8)
        if half: k = int(im.shape[0] * (1 - half / 1.5) / 2); im = im[k:im.shape[0] - k, k:im.shape[0] - k]
        return cv2.resize(im, (s, s), interpolation=cv2.INTER_AREA)
    def bar(*T):
        b = np.full((30, s * 3, 3), 25, np.uint8)
        for i, t in enumerate(T): cv2.putText(b, t, (s * i + 8, 21), 0, .6, (255, 255, 255), 1, cv2.LINE_AA)
        return b
    def nocap(im, c, r):  # the real badge is blurred out of every picture we keep
        m = np.zeros(im.shape[:2], np.float32); cv2.circle(m, c, r, 1, -1); m = cv2.GaussianBlur(m, (0, 0), 3)[:, :, None]; return (im * (1 - m) + cv2.GaussianBlur(im, (0, 0), 14) * m).astype(np.uint8)
    P = json.load(open(ref + '/pose.json')); R = np.array(P['R']); c = np.array([-P['recess'], 0, 0]) @ R.T; k = P['D'] / (P['D'] - c[2]) * s / 3; o = (int(s / 2 + c[0] * k), int(s / 2 - c[1] * k))
    rc = info.get('badge', .13); a = nocap(pic(ref + '/photo.jpg'), o, int(rc * s / 3)); b = pic(f'{d}/{n}_asphoto.jpg'); c_ = nocap(pic(ref + '/photo_front_plain.jpg'), (s // 2, s // 2), int(rc * s / 2.2)); e = pic(f'{d}/{n}_front.jpg', 1.1)
    rows = [bar('the real wheel', 'ours, same camera', 'both on top of each other'), np.hstack([a, b, cv2.addWeighted(a, .5, b, .5, 0)]), bar('real, straightened', 'ours, straight on', 'ours, front wheel'), np.hstack([c_, e, pic(f'{d}/{n}_wheel_threequarter.jpg' if os.path.exists(f'{d}/{n}_wheel_threequarter.jpg') else f'{d}/{n}_threequarter.jpg')])]
    [cv2.imwrite(f'{d}/{n}{q}_sheet.jpg', np.vstack(rows), [1, 92]) for q in ('', '_wheel')]; print('SHEET', f'{d}/{n}_sheet.jpg')
names = [a for a in sys.argv[1:] if not a.startswith('--')]; quick = '--quick' in sys.argv; os.makedirs(OUT, exist_ok=True)
infos = [importlib.import_module('designs.' + n.lower()).INFO for n in names]
r = subprocess.run([BL, '-b', '-t', '2', '--factory-startup', '--python-exit-code', '1', '--python', HERE + '/wheel_library_v4.py', '--', OUT, ','.join(names)] + (['quick'] if quick else []) + (['plain'] if '--plain' in sys.argv else []), capture_output=True, text=True, errors='replace', creationflags=getattr(subprocess, 'BELOW_NORMAL_PRIORITY_CLASS', 0))
log = r.stdout + r.stderr; open(OUT + '/last_log.txt', 'w', encoding='utf8').write(log)
print('\n'.join(l for l in log.splitlines() if l.startswith(('[', 'FAILED')) or 'Error' in l or 'File "' in l))
if r.returncode or 'Traceback' in log: sys.exit('BUILD FAILED: no sheet, no gate, the files on disk are old. See last_log.txt')  # never a sheet of old pictures
for i in infos:
    d = f"{OUT}/{i['cars'][0]}"
    if os.path.exists(f"{d}/{i['name']}_front.jpg"): sheet(i)
    if not quick and not r.returncode:
        k = json.load(open(f"{d}/{i['name']}.json")); print(k['tris'], k['wheel_tris'], 'OVER BUDGET' if max(k['wheel_tris'].values()) > 10000 or k['tris']['Face'] > 6000 else 'budget OK')
        subprocess.run([sys.executable, GATE] + [f"{d}/{i['name']}{q}.glb" for q in ('', '_wheel')])
sys.exit(r.returncode)
