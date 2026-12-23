# widths.py : finished front widths (muscles included) of the built stages next to row D, the body the owner picked (its in-game width tables). Share of sole-to-neck.
import os, json, numpy as np
H = os.path.dirname(os.path.abspath(__file__)); U = 5.3; D = {8: dict(UpperTorso=.541, LowerTorso=.396, UpperArm=.209, LowerArm=.209, UpperLeg=.237, LowerLeg=.212, span=.898), 16: dict(UpperTorso=.583, LowerTorso=.451, UpperArm=.267, LowerArm=.264, UpperLeg=.281, LowerLeg=.252, span=1.036), 25: dict(UpperTorso=.640, LowerTorso=.519, UpperArm=.335, LowerArm=.328, UpperLeg=.333, LowerLeg=.290, span=1.194)}
for l, G in (('h', 8), ('p', 16), ('y', 25)):
    if not os.path.exists(f'{H}/body_{l}.npz'): continue
    B = np.load(f'{H}/body_{l}.npz'); J = json.loads(str(B['J'])); o = {}
    for k in ('UpperTorso', 'LowerTorso', 'UpperArm', 'LowerArm', 'UpperLeg', 'LowerLeg'):
        V = B[(k if 'Torso' in k else 'Left' + k) + '_V']; o[k] = float(np.ptp(V[:, 0])) / U
        if k == 'LowerTorso': y = V[:, 1]; o[k] = float(np.ptp(V[y > y.max() - .12, 0])) / U
        if k == 'UpperArm': o['span'] = 2 * float(V[:, 0].max()) / U
        if k == 'UpperLeg': o['legs/chest'] = 2 * float(V[:, 0].max()) / U
    c = o['UpperTorso']; o['legs/chest'] /= c; print('stage', G, ' '.join('%s %.3f%s' % (k, v, ' (D %.3f)' % D[G][k] if k in D[G] else '') for k, v in o.items()), '| span/chest %.2f band/chest %.2f' % (o['span'] / c, o['LowerTorso'] / c))
