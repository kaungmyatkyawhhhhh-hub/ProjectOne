"""Rear lamps (LED kind, 2015 on): outer half on the quarter, inner half on the lid. The light bars are traced off photo c02 and laid on the lamp's own sheet, behind a red lens."""
from boot import *; from over import View
V = View('c02'); PIC = lambda p: [(560+x/3.4, 385+y/3.4) for x, y in p]            # traced on a 3.4 times enlarged cut-out
OUT_ = dict(top=[(694,74),(645,240),(850,212),(1060,186),(1250,176),(1195,130),(1130,95),(1020,76)], tube=[(628,310),(850,292),(970,240),(1045,232),(1148,215),(1158,222),(1092,415),(1058,433),(800,453),(700,425),(610,406),(622,376),(700,385),(800,392),(960,375),(1010,340),(1040,290),(1050,248),(985,258),(865,325),(700,340),(626,344)], edge=[(1190,205),(1250,188),(1128,425),(1060,462),(800,482),(596,486),(600,466),(800,467),(1056,449),(1108,425)])
IN_ = dict(top=[(196,256),(622,178),(596,248),(200,281)], bar1=[(187,343),(576,318),(572,345),(187,367)], bar2=[(192,385),(570,372),(566,402),(204,411)], thin=[(208,419),(564,411),(563,420),(213,426)], rev=[(228,432),(424,428),(424,464),(263,464)], edge=[(142,256),(176,250),(174,400),(212,462),(254,486),(558,484),(558,495),(222,499),(172,465),(134,380)])
def to_side(p):
    o = []
    for x, y in p:
        X = .7
        for _ in range(80): q = V.on(x, y, 0, X); X += .4*(float(F(q[1], q[2]*.9855))-.008-X)
        o.append((q[1], q[2]*.9855))
    return ccw(np.array(o))
def to_lid(p):
    o = []
    for x, y in p:
        yy = 2.3
        for _ in range(60):
            q = V.on(x, y, 1, yy); a = abs(q[0]); v = v_of_z(a, q[2]*.9855); yy += .6*(float(TY.ev(a, v))-.008-yy)
        o.append((q[0], v_of_z(abs(q[0]), q[2]*.9855)))
    return ccw(np.array(o))
def outer():
    l = LAMP[LAMP[:, 0] > 0]; l = l[l[:, 1] > .7].copy(); l[:, 1] -= np.interp(l[:, 1], [.770, .779, .800, .83, .87], [0, 0, .008, .008, 0])
    yy = np.linspace(2.2, 2.34, 300); inner = [(float(np.interp(-x, -F(yy, 0*yy+z), yy)), z) for x, z in ((.5725, .7785), (.5775, .800), (.5955, .87), (.6045, .926), (.6095, .960))]      # its inner edge runs beside the lid's half, 5 mm away
    q = l[~((l[:, 0] > 2.225)&(l[:, 1] > .776))]; g = Polygon(ccw(np.vstack([q, inner]))).buffer(0); return ring_(big(g if g.area > .02 else Polygon(ccw(np.vstack([l, inner]))).buffer(0)))
def lamp(B, S, deepS, o, bars, names, gu, gv):
    KK = dict(gu=gu, gv=gv, mirror=True); P = Polygon(o); ins = lambda g, d: big(g.buffer(-d))
    panel(B, 'SeeThrough_LensRed', deepS(-.0015), ring_(ins(P, .0022)), r=.004, depth=.0065, seg=.02, steps=3, **KK)                          # the lens, its edge rolled
    panel(B, 'Body_Trim', deepS(.0045), ring_(P), [ring_(ins(P, .0065))], r=.0006, depth=.02, hdepth=.016, seg=.025, steps=1, **KK)         # black gasket
    panel(B, 'Body_LampDark', deepS(.0185), ring_(ins(P, .001)), r=.0005, depth=.001, seg=.04, steps=1, **KK)
    for k, g in bars.items():
        q = Polygon(rounded(g, .004, 3)).buffer(0).intersection(ins(P, .0085)); d, h = {'top': (.0085, .006), 'edge': (.0085, .005), 'rev': (.0105, .005)}.get(k, (.0110, .006))
        for a, _ in pieces(q, 1e-5): panel(B, names[k], deepS(d), a, r=.0022, depth=h, seg=.02, steps=2, **KK)
def build(B):
    side = lambda d: innx(d); gy, gz = np.linspace(1.98, 2.30, 22), np.linspace(.76, .98, 16)
    lamp(B, FS, side, outer(), {k: to_side(PIC(p)) for k, p in OUT_.items()}, dict(top='LampFx_TurnRL', tube='LampFx_TailL', edge='Body_LampRed'), gy, gz)
    lamp(B, SB, deep, lid_lamp(), {k: to_lid(PIC(p)) for k, p in IN_.items()}, dict(top='Body_LampRed', bar1='LampFx_StopL', bar2='LampFx_StopL', thin='LampFx_StopL', rev='LampFx_RevL', edge='Body_LampRed'), GU, GV)
    # third brake lamp: at the top of the rear window, inside
    from top import FT, down, rt
    panel(B, 'LampFx_StopL', down(.012), rect(-.0001, .035+1.235, .16, .053+1.235, .004), r=.002, depth=.006, seg=.03, mirror=True)
