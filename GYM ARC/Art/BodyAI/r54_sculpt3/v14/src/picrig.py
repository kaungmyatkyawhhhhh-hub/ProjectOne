# picrig.py : refresh the size + joint table (local D=...) in Scripts/BodyPicture_23dec.luau from the built bodies, and set the import name. Usage: picrig.py <import name>
import sys, os, json, re, numpy as np
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H); import rig30; U = 5.3; f = lambda v: '{' + ','.join('%.4f' % x for x in v) + '}'
S = os.path.join(H, '../../../../../Scripts/BodyPicture_23dec.luau'); s = open(S, encoding='utf-8').read(); R = []
for l, G in (('y', 25), ('h', 8)):
    B = np.load(f'{H}/body_{l}.npz'); J = json.loads(str(B['J'])); j = lambda q: np.array([J[q][0], J[q][1], -J[q][2]]); t = []
    for k in ('UpperTorso', 'LowerTorso', 'Head', 'UpperArm', 'LowerArm', 'Hand', 'UpperLeg', 'LowerLeg', 'Foot'):
        if k == 'Head': q = U / 4.264 * rig30.hdk(G); z = np.array([1.159, 1.182, 1.161]) * q; c = np.array([0, U * rig30.nk(G) - .05 * q + z[1] / 2, 0])
        elif k in ('Hand', 'Foot'): q = (rig30.hs(G) if k == 'Hand' else rig30.fs(G)) / 4.264 * U; z0, w = rig30.STOCK[k]; z = np.array(z0) * q; c = j('Wrist' if k == 'Hand' else 'Ankle') - np.array([w[0], w[1], w[2]]) * q
        else: V = B[(k if 'Torso' in k else 'Right' + k) + '_V']; z = np.ptp(V, axis=0); m = (V.max(0) + V.min(0)) / 2; c = np.array([abs(m[0]) if 'Torso' not in k else 0, m[1], -m[2]])
        t.append(f'{k}={f([*z, *c])}')
    J2 = {k: np.abs(j(k)) * [1, 1, 0] + [0, 0, j(k)[2]] for k in ('Shoulder', 'Elbow', 'Wrist', 'Hip', 'Knee', 'Ankle', 'Neck', 'Waist')}; J2['Root'] = np.array([0, J2['Hip'][1], 0]); R.append(f'[{G}]={{' + ','.join(t) + ',J={' + ','.join(f'{k}={f(v)}' for k, v in J2.items()) + '}}')
new = 'local D={' + ',\n'.join(R) + '}'; a = s.index('local D={'); b = s.index('\n', s.index('[8]={', a)); old = s[a:b]
num = lambda q: np.array([float(x) for x in re.findall(r'-?\d*\.\d+|(?<=[{,])-?\d+(?=[,}])', q)])
o, n = num(old), num(new); print('numbers', len(o), len(n), 'largest change', round(float(np.abs(o - n).max()), 3) if len(o) == len(n) else 'LENGTHS DIFFER')
if '--check' not in sys.argv: s = s[:a] + new + s[b:]; s = re.sub(r'local NAME="\w+"', f'local NAME="{sys.argv[1]}"', s, count=1); open(S, 'w', encoding='utf-8', newline='\n').write(s); print('written')
