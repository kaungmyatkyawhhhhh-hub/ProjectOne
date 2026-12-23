# mk.py <out folder> <ua1|ua2> : the merged body = shape sil2 + legs shorts, calf + chest ch1 + forearm fa1 + upper arm + skin, then the lead's own fixes. Repeatable: run again when a sculptor's folder changes.
import subprocess, sys, os, shutil, re
O, UA = sys.argv[1:3]; os.makedirs(O, exist_ok=True); P = sys.executable
for f in os.listdir('sw_base'):
    if f.endswith(('.py', '.json')) and not re.search(r'_(v|r|pre)\d+[a-z]?\.py$', f): shutil.copy(f'sw_base/{f}', O)
for f in ('rig30.py', 'views54.py', 'pic54.py', 'soft.py', 'stock_Hand.npz', 'stock_Foot.npz', 'skin54.py'): shutil.copy(f'r54/{f}', O)
import tempfile, difflib
def minus(d, **keys):      # a copy of a sculptor's folder in which the lines that belong to someone else are put back to the baseline
    t = f'sw_tmp/{O}_{d}'; os.makedirs(t, exist_ok=True); [shutil.copy(f'{d}/{f}', t) for f in os.listdir(d) if f.endswith('.py')]
    for f, ks in keys.items():
        A, B = (open(f'{x}/{f}.py', encoding='utf-8').read().replace('\r\n', '\n').split('\n') for x in ('sw_base', d)); assert len(A) == len(B), (d, f, len(A), len(B)); n = 0
        for i, (x, y) in enumerate(zip(A, B)):
            if x != y and any(k in x for k in ks): B[i] = x; n += 1
        open(f'{t}/{f}.py', 'w', encoding='utf-8', newline='\n').write('\n'.join(B)); print(d, f, 'lines given back', n)
    return t
sil = minus('sw_sil2', blocks=('UpperLeg=[side', 'LowerLeg=[['), chart=('UPPERLEG = dict', 'LOWERLEG = dict')); ua = minus('sw_ua1', blocks=('UpperArm=[[',)) if UA == 'ua1' else 'sw_ua2'
r = subprocess.run([P, '-I', 'r54/merge3.py', 'sw_base', O, 'sw_shorts', 'sw_calf', sil, 'sw_ch1', 'sw_fa1', ua, 'sw_skin:micro54.py'], capture_output=True, text=True, encoding='utf-8'); print(r.stdout[-6000:], r.stderr[-800:]); assert not r.returncode
def ed(f, *prs):
    s = open(f'{O}/{f}', encoding='utf-8').read()
    for a, b in prs: assert s.count(a) == 1, (f, s.count(a), a[:90]); s = s.replace(a, b)
    compile(s, f, 'exec'); open(f'{O}/{f}', 'w', encoding='utf-8', newline='\n').write(s)
def rx(f, a, b):
    s = open(f'{O}/{f}', encoding='utf-8').read(); s, n = re.subn(a, b, s); assert n == 1, (f, n, a[:90]); compile(s, f, 'exec'); open(f'{O}/{f}', 'w', encoding='utf-8', newline='\n').write(s)
ed('chart.py', ("trap=(.03, [(.905, 4.80, .36, 7, .80, .46, -.50, 2.3), (.77, 5.14, .35, 76, .74, .38, -.10, 2.6)])", "trap=(.035, [(.905, 4.80, .36, 7, .80, .46, -.50, 2.3), (.77, 5.14, .35, 76, .74, .38, -.10, 2.6), (.44, 5.25, .36, 80, .92, .38, -.14, 2.1, -.10)])"),
   ("(.300, 4.24, .47, 127,", "(.300, 4.30, .47, 127,"))      # front trap roll (sil1); the chest's lower lip sits a little higher, so more belly shows
ed('curve.py', ("- .063 * max(0, (g - 8) / 17)", "- .033 * max(0, (g - 8) / 17)"))      # the chest no longer hides the mouth
assert 'y0 = rig30.nk(G) * U' in open(f'{O}/soft.py', encoding='utf-8').read()      # soft.py already draws the head on the stage's own neck
rx('blocks.py', r"put\(25, \.524, \.392, \.292, \.250, [.\d]+, [.\d]+, \.226, [.\d]+,", "put(25, .524, .392, .286, .268, .222, .214, .224, .142,")
ed('blocks.py', ("fa * .43, fa * .405, 2.8]", "fa * .43, fa * .445, 2.8]"), ("fa * .475, fa * .450, 2.8]", "fa * .475, fa * .495, 2.8]"), ("fa * .50, fa * .490, 2.8]]", "fa * .50, fa * .545, 2.8]]"), ("wz + (fa * .505 - wz) * k", "wz + (fa * .560 - wz) * k"))      # a deeper forearm
s = open(f'{O}/sculpt54.py', encoding='utf-8').read(); i = s.index("    if n == 'LowerArm': cx, _, rx, rf, _ = B.at(np.full_like(y, B.y0 + .09))"); j = s.index('\n', i) + 1
s = s[:i] + """    if n == 'LowerArm':      # the skin takes the stock hand's OWN outline at the wrist (its real section, not a rounded square): just inside it at the joint, just outside it above
        x, z = (q[..., 0] - HC[0]) / HK, (q[..., 2] - HC[1]) / HK; d = np.full(x.shape, -9.)
        for a, b, c in HAND: d = np.maximum(d, a * x + b * z + c)
        h = y - B.y0; t = np.clip(1 - (h - .05) / .50, 0, 1); t = t * t * (3 - 2 * t); e = e * (1 - t) + (d * HK - np.interp(h, (0, .07, .25, .60), (-.025, .014, .05, .10))) * t
""" + s[j:]
a = "def smin(a, b, k)"; assert s.count(a) == 1
s = s.replace(a, """def hand_section():      # convex outline of the stock right hand cut at the wrist joint, stock units from the joint, (outward, front)
    from scipy.spatial import ConvexHull; z = np.load(f'{H}/stock_Hand.npz'); V = z['V'] * (.7508, .9878, .7687) - (-.055, .1289, 0); F = z['F']; E = np.unique(np.sort(np.r_[F[:, :2], F[:, 1:], F[:, ::2]], 1), axis=0); P = []
    for y in (0, .03): a, b = V[E[:, 0]], V[E[:, 1]]; m = (a[:, 1] - y) * (b[:, 1] - y) < 0; p = a[m] + (b[m] - a[m]) * ((y - a[m, 1]) / (b[m, 1] - a[m, 1]))[:, None]; P.append(np.c_[p[:, 0], -p[:, 2]])
    return np.unique(np.round(ConvexHull(np.concatenate(P)).equations, 5), axis=0)
sys.path.insert(0, H); import curve; HAND = hand_section(); HK = curve.hs(25) / 4.264 * U; HC = np.array(BJ['25']['UpperArm'][-1][1:3]) * U
""" + a)
def sub(a, b):
    global s; assert s.count(a) == 1, (s.count(a), a[:90]); s = s.replace(a, b)
if UA == 'ua2':
    sub(".14 * np.clip(.5 + (np.minimum(d_[0], d_[2]) - d_[1]) / .03, 0, 1) * np.clip((1.02 - h) / .30, 0, 1)", ".14 * np.clip(.5 + (np.minimum(d_[0], d_[2]) - d_[1]) / .06, 0, 1) * np.clip((.84 - h) / .40, 0, 1)")
    s, n = re.subn(r"\(rx \+ \.50\)\) \*\* 2\.15 \+ (np\.abs\(\(q\[\.\.\., 2\] - cf\) / \(rf \+ \.50\)\)) \*\* 2\.15 \+ h \*\* 2\.0\) \*\* \(1 / 2\.1\)", r"(rx + .50)) ** 2.6 + \1 ** 2.6 + h ** 2.4) ** (1 / 2.5)", s); assert n == 1, n      # a full round cap: low powers gave the shoulder a point at the side
    sub("- 1) * .58 + .12; e = np.where(y > .868 * U, smin(e, co, .08), e)", "- 1) * .58 + .15; e = np.where(y > .868 * U, smin(e, co, .20), e)")
def tiles(sec, **kv):      # replace whole tile groups in chart.py by name
    c = open(f'{O}/chart.py', encoding='utf-8').read(); i0 = c.index(sec + ' = dict('); 
    for k, v in kv.items():
        i = min(x for x in (c.find(q + k + '=(', i0) for q in ('(', ' ')) if x > 0) + 1 + len(k) + 1; d = 0
        for j in range(i, len(c)):
            d += (c[j] == '(') - (c[j] == ')')
            if d == 0: break
        c = c[:i] + repr(v) + c[j + 1:]
    compile(c, 'chart', 'exec'); open(f'{O}/chart.py', 'w', encoding='utf-8', newline='\n').write(c)
if len(sys.argv) > 3 and sys.argv[3] == 'v4':      # the judges' exact fixes, taken together
    tiles('TORSO', pec=(.026, [(.186, 4.56, .54, 100, .76, .535, -.34, 2.45, -.16), (.180, 4.97, .49, 63, .80, .270, -.10, 2.6, -.18), (.306, 4.34, .45, 127, .60, .27, -.08, 2.6, -.26), (0, 4.38, .24, 0, .74, .18, 0, 2.5, .08)]),
      ab1=(.014, [(.083, 3.87, .28, 95, .37, .150, 0, 3.0, -.36), (-.083, 3.87, .28, -95, .37, .150, 0, 3.0, -.36)]), ab2=(.014, [(.083, 3.605, .28, 98, .36, .148, 0, 3.0, -.36), (-.083, 3.605, .28, -98, .36, .148, 0, 3.0, -.36), (0, 3.61, .13, 0, .46, .14, 0, 2.4)]), ab3=(.014, [(.083, 3.350, .21, 95, .33, .150, 0, 2.7, .10), (-.083, 3.350, .21, -95, .33, .150, 0, 2.7, .10)]),
      ob1=(.014, [(.350, 3.92, .18, 117, .88, .175, .06, 2.5, -.20)]), ob2=(.014, [(.348, 3.65, .172, 117, .88, .172, .10, 2.5, -.18)]), ob3=(.014, [(.340, 3.385, .12, 114, .76, .155, .14, 2.4, .10)]),
      ser1=(.012, [(.475, 4.44, .23, 115, .40, .130, 0, 2.7, -.25)]), ser2=(.012, [(.475, 4.20, .22, 115, .40, .130, 0, 2.7, -.25)]),
      trap=(.035, [(.905, 4.80, .36, 7, .80, .46, -.50, 2.3), (.77, 5.14, .41, 76, .74, .38, -.10, 2.6), (.44, 5.25, .36, 80, .92, .38, -.14, 2.1, -.10)]))
    tiles('UPPERARM', delt=(.014, [(.13, 4.90, .42, 40, .95, .52, -.36, 2.2, -.10), (.50, 4.93, .44, 0, .84, .62, -.42, 2.5, -.10), (.93, 5.02, .34, -50, .97, .52, -.32, 2.4, -.16)]),
      biceps=(.02, [(-.22, 4.22, .51, 9, .62, .41, -.24, 2.1, -.10), (.065, 4.24, .65, 16, .64, .47, -.34, 2.1, -.14)]), brach=(.02, [(.38, 4.17, .42, 0, .64, .34, -.16, 2.2, -.02)]),
      triceps=(.012, [(.60, 4.22, .42, 8, .70, .60, -.52, 2.5, -.24), (1.10, 4.20, .37, 4, .70, .72, -.50, 2.5, -.26)]), tend=(.03, [(.85, 4.00, .28, 0, .58, .50, .30, 2.6)]))
    tiles('LOWERARM', exr=(.02, [(.48, 3.58, .31, -14, 1.28, .48, -.70, 2.3, .17)]), exd=(.02, [(.715, 3.52, .27, -5, 1.18, .46, -.62, 2.3, .09)]), exu=(.02, [(.945, 3.50, .22, 5, .96, .47, -.64, 2.3, .15)]), flr=(.03, [(-.265, 3.62, .34, 17, 1.30, .53, -.94, 2.3, .21), (-.045, 3.36, .06, 5, .92, .36, -.55, 2.2)]), flu=(.02, [(-.79, 3.50, .21, 3, .96, .49, -.64, 2.3, .15)]))
    tiles('UPPERLEG', outer=(.02, [(.275, 2.42, .20, -10, .80, .60, -.18, 2.0, -.10)]), mid=(.02, [(.0, 2.46, .27, -8, .74, .38, -.20, 2.1, -.10)]), tear=(.02, [(-.17, 2.02, .23, -18, .50, .36, .50, 2.1, -.10)]), glute=(.05, [(1.02, 2.62, .17, 83, 1.42, .52, 0, 2.1, -.07)]), side=(.05, [(.60, 2.08, .11, 0, .90, .46, 0, 2.2)]), ham=(.03, [(.80, 2.14, .18, 3, .78, .56, .06, 2.2), (-.82, 2.12, .17, -3, .78, .54, .06, 2.2)]))
    tiles('LOWERLEG', calf=(.014, [(-.70, 1.18, .18, -5, .56, .74, -.32, 2.4, -.06), (.77, 1.22, .17, 5, .54, .64, -.32, 2.4, -.06)]))
    tiles('LOWERLEG', shin=(.03, [(-.19, 1.08, .09, 0, .84, .60, -.08, 2.6)]), knee=(.05, [(.02, 1.54, .14, 0, .34, .40, -.22, 2.2)]), soleus=(.03, [(1.0, .90, .08, 0, .42, .82, -.12, 2.3)]))
    rx('chart.py', r"(KOP = dict\(.*LowerLeg=)\.024", r"\g<1>.030"); rx('micro54.py', r"ro = np\.full\(\(R, R\), \.60, np\.float32\)", "ro = np.full((R, R), .88 if n in SKIN else .80, np.float32)"); shutil.copy('r54/cuff_new.py', f'{O}/cuff.py')
    rx('blocks.py', r"shin = lambda y, o, i, mf, mb, p: \[y, \(o \+ i\) / 2, -\.010 \+ az_ \* \(mf - mb\) / 2, \(o - i\) / 2, az_ \* \(mf \+ mb\) / 2, p\]", "shin = lambda y, o, i, mf, mb, p, d=None: [y, (o + i) / 2, -.010 + (d or az_) * (mf - mb) / 2, (o - i) / 2, (d or az_) * (mf + mb) / 2, p]")
    ed('blocks.py', ("mf, mb, 3.5 - .4 * t) for t, ko, ki, mf, mb in ((.75, .92, .85, .97, .98), (.52, .56, .40, .96, .96), (.30, .14, -.10, .95, .925), (.12, -.10, -.10, .98, .94), (0, 0, 0, 1.13, 1.045))", "mf, mb, 3.5 - .4 * t, az_ + (ca * .535 - az_) * kd) for t, ko, ki, mf, mb, kd in ((.75, .92, .85, .97, .98, .84), (.52, .62, .40, .96, .97, .60), (.30, .26, -.10, .96, .96, .32), (.12, .04, -.10, 1.00, .98, .08), (0, 0, 0, 1.06, 1.03, 0))"))
    ed('chart.py', ("KOP = dict(UpperTorso=.018, UpperArm=.012, LowerArm=.016,", "KOP = dict(UpperTorso=.024, UpperArm=.020, LowerArm=.022,"))
    ed('blocks.py', ("[hip - .02, 0, -.002, w * .70, w * .40, 3.0], [hip + .03, 0, -w * .02, w * .90, w * .54, 3.2], [wa - .036, 0, 0, w * .985, w * .615, 3.4], [wa - .026, 0, 0, w * 1.02, w * .625, 3.4], [wa + .014, 0, 0, w * 1.025, w * .630, 3.4]", "[hip - .02, 0, -.002, w * .70, w * .50, 3.0], [hip + .03, 0, 0, w * .90, w * .62, 3.2], [wa - .036, 0, 0, w * .985, w * .655, 3.4], [wa - .026, 0, 0, w * 1.02, w * .670, 3.4], [wa + .014, 0, 0, w * 1.025, w * .670, 3.4]"),
       ("(hf - ST * .8) * gb, 3.1], [knee - .002, hr + ig0, -.004, hr, hf * (1 + (gb - 1) * .6), 2.9]", "(hf * 1.05 - ST * .8) * gb, 3.6], [knee - .002, hr + ig0, -.004, hr, hf * 1.06 * (1 + (gb - 1) * .6), 3.7]"),
       ("(.085 * k_ - (.03 + .03 * k_) * s)", "(.085 * k_ - (.03 + .06 * k_) * s)"), ("put(16, .476, .408, .230, .222, .210, .194, .242, .136,", "put(16, .476, .388, .230, .216, .212, .200, .234, .138,"), ("put(25, .524, .392, .286, .268, .222,", "put(25, .524, .392, .286, .272, .216,"), ("put(25, .524, .392, .286, .272, .216, .214, .224, .142,", "put(25, .524, .392, .286, .272, .236, .226, .219, .148,"))
    ed('blocks.py', ("[knee + .045, hr - ST", "[knee + .058, hr - ST"), ("[knee - .002, hr + ig0", "[knee + .011, hr + ig0"))      # the hem a little higher: longer legs
    sub("np.clip((y - B.y0 - .10) / .40, 0, 1); t = t * t * (3 - 2 * t); e = smin(e, B(q, .999) + .08 * t", "np.clip((y - B.y0 - .16) / .46, 0, 1); t = t * t * (3 - 2 * t); e = smin(e, B(q, .999) + .08 * t")
    sub("- .25 * np.clip((y - .868 * U) / .45, 0, 1)", "- .32 * np.clip((y - .868 * U) / .36, 0, 1)"); sub("smin(e, co, .08)", "smin(e, co, .12)")
    sub("e = e * (1 - t) + smin(e, B(q, .995), .03) * t", "e = e * (1 - t) + smin(e, B(q, .995), .03) * t; t = np.clip((y - B.y1 + .34) / .34, 0, 1); t = .60 * t * t * (3 - 2 * t); e = e * (1 - t) + B(q, .999) * t")      # the thigh tops sink in under the belt
    sub("    if n == 'LowerArm':      # the skin takes the stock", '''    if n == 'LowerLeg':      # the same at the ankle: the shin ends on the stock foot's own top outline, then dives inside it at a clear angle
        x, z = (q[..., 0] - FC[0]) / FK, (q[..., 2] - FC[1]) / FK; d = np.full(x.shape, -9.)
        for a, b, c in FOOT: d = np.maximum(d, a * x + b * z + c)
        h = y - FT; t = np.clip(1 - (h - .04) / .46, 0, 1); t = t * t * (3 - 2 * t); e = e * (1 - t) + (d * FK - np.interp(h, (-.12, -.05, 0, .06, .20, .50), (-.07, -.035, .012, .024, .05, .11))) * t
    if n == 'LowerArm':      # the skin takes the stock''')
    sub("def smin(a, b, k)", '''def foot_section():      # convex outline of the stock right foot at its top rim, stock units from the ankle joint, (outward, front)
    from scipy.spatial import ConvexHull; V = np.load(f'{H}/stock_Foot.npz')['V']; V = V[V[:, 1] > .46] * (.7983, .4665, 1.1959) - (0, .0018, .0960); return np.unique(np.round(ConvexHull(np.c_[V[:, 0], -V[:, 2]]).equations, 5), axis=0)
FOOT = foot_section(); FK = curve.fs(25) / 4.264 * U; FC = np.array(BJ['25']['LowerLeg'][-1][1:3]) * U; FT = BJ['25']['LowerLeg'][-1][0] * U + (.4665 / 2 - .0018) * FK
def smin(a, b, k)''')
    sub("(.02 if n == 'LowerArm' else .30)) / (.36 if n == 'LowerArm' else .36)", "(.02 if n == 'LowerArm' else .24)) / (.36 if n == 'LowerArm' else .50)")
    ed('curve.py', ("def fs(g): return 1 + .10 * g / 25", "def fs(g): return 1 + .28 * g / 25"))      # legs as solid columns (Silver): bigger stock feet under thicker calves
    sub("h = np.maximum(y - .868 * U, 0) / (.148 * U); g_ =", "h = np.maximum(y - .868 * U, 0) / (.154 * U); g_ ="); sub("/ (rx + w_)) ** 2.6 + np.abs((q[..., 2] - cf) / (rf + w_)) ** 2.6 + h ** 2.6) ** (1 / 2.6)", "/ (rx + w_)) ** 3.0 + np.abs((q[..., 2] - cf) / (rf + w_)) ** 3.0 + h ** 3.0) ** (1 / 3.0)")      # a high round cap, not a low point
    sub("v, f = mesh(n);", "v, f = mesh(n, .026 if n in ('UpperTorso', 'UpperArm') else .032);")
compile(s, 's', 'exec'); open(f'{O}/sculpt54.py', 'w', encoding='utf-8', newline='\n').write(s); print('made', O)
