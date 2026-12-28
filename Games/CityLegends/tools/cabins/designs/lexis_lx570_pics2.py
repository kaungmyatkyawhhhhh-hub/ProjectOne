"""Second half of the picture: clock, centre panel, keys of wheel, console, doors, roof; and pack()."""
from lexis_lx570_pics import *
def clock(p):
    """52 x 52 mm: dark round face in a brushed square; no name."""
    p.box(0, 0, 52, 52, (142, 138, 132), .34, 1); p.soft(2, 1, 50, 14, (190, 186, 180), 5, .7); p.dot(26, 26, 23.4, (206, 204, 200), .22, 1); p.dot(26, 26, 21.6, (14, 13, 12), .28, 0); p.ring(26, 26, 12.8, .4, (56, 57, 60))
    for h in range(12): t = np.radians(h*30); d = A(np.sin(t), -np.cos(t)); big = h % 3 == 0; p.line([A(26, 26)+d*20.4, A(26, 26)+d*(14.2 if big else 17.6)], 2.0 if big else .9, (226, 224, 220), .3)
    for a, l, w in ((38, 11.5, 1.9), (66, 17.5, 1.3)): t = np.radians(a); d = A(np.sin(t), -np.cos(t)); p.line([A(26, 26)-d*3, A(26, 26)+d*l], w, (240, 240, 238), .3)
    p.dot(26, 26, 1.7, (200, 198, 194), .3, 1)
SW, SH = 268., 138.                                                                           # the centre panel (mm)
def panel(p):
    """Dark gloss: a slot, hazard key, three rows of names over thin silver keys, digits and arrows at both sides, a plain lid."""
    p.box(0, 0, SW, SH, (13, 10, 10), .10); p.soft(20, 4, 248, 40, (30, 22, 21), 14, .7); F, D_ = (206, 208, 210), (150, 152, 156); M = SW/2; U = lambda y, x: y+7*(1-((x-M)/M)**2)*1.
    p.poly([(58, 10), (210, 10), (204, 21), (190, 24), (78, 24), (64, 21)], (7, 6, 5), .5); p.line([(70, 15.4), (198, 15.4)], 1.2, (0, 0, 0), .8); icon(p, 'up', 51, 12, 4, D_)
    def under(xs, y): 
        for a, b in zip(xs, xs[1:]): q = np.linspace(a+.8, b-.8, 7); P = [(x, U(y, x)) for x in q]; p.line([(x, v+.7) for x, v in P], 2.2, (5, 5, 5), .5); p.line(P, 1.3, (212, 212, 210), .22, 1)
    def words(xs, y, ts):
        for a, b, t in zip(xs, xs[1:], ts):
            x = (a+b)/2; v = U(y, x)-5.0
            if t and t[0] == '!': icon(p, t[1:], x, v, 5.6, F, .55)
            elif t: p.text(x, v, t, 3.3, F, 'narrow')
    xs = [56, 84, 112]; under(xs, 34); words(xs, 34, ('RADIO', 'MEDIA')); xs = [156, 184, 212]; under(xs, 34); words(xs, 34, ('< PRST', 'TRACK >'))
    p.box(116, 29, 152, 45, (22, 16, 16), .12, rad=2); p.poly([(116, 40), (152, 40), (150, 45), (118, 45)], (196, 196, 194), .22, 1); icon(p, 'hazard', 134, 34.6, 9.6, (236, 60, 44), 1.1)
    xs = [50, 76, 102, 134, 168, 218]; under(xs, 56); words(xs, 56, ('AUTO', 'OFF', '!front', '!rear', '!recirc')); xs = [48, 80, 112, 156, 188, 220]; under(xs, 78); words(xs, 78, ('!fan', '!fan', 'CLIMATE', '!face', 'S-MODE')); [p.box(x, y, x+4.4, y+1.7, (176, 220, 60)) for x, y in ((60, 46.4), (206, 46.6))]
    for s in (-1, 1): x = M+s*112; seg7(p, x-7, 44, '22', 9.0, (206, 232, 242), .13); p.dot(x, 65, 6.2, (25, 24, 23), .3); p.ring(x, 65, 6.2, .5, (71, 70, 69)); icon(p, 'up', x, 64.6, 5.4, (234, 62, 46)); p.dot(x, 85, 6.2, (25, 24, 23), .3); p.ring(x, 85, 6.2, .5, (71, 70, 69)); icon(p, 'down', x, 85.6, 5.4, (66, 130, 240)); p.text(x, 75, 'TEMP', 2.6, D_, 'narrow')
    p.box(104, 92, 164, 116, (17, 13, 13), .08); p.frame(104, 92, 164, 116, .4, (44, 38, 38)); [p.dot(x, 112+3*(1-((x-M)/M)**2), 1.2, c) for x, c in ((40, (240, 60, 46)), (226, (238, 170, 60)))]
def gate(p):
    p.box(0, 0, p.w, p.h, (11, 9, 9), .10); F = WHITE_; [p.text(x, y, t, 4.8, F, 'din') for t, x, y in (('P', 9, 7), ('R', 15, 16.5), ('N', 11, 26.5), ('D', 11, 37.5), ('S', 5, 37.5))]; p.text(5, 31.4, '+', 3.6, F, 'din'); p.text(5, 43.6, '-', 4.2, F, 'din'); p.line([(12.4, 7), (18.6, 7), (18.6, 13)], .4, F); p.line([(15, 20.4), (15, 23), (14, 24)], .4, F)
def keys5(p):
    p.box(0, 0, p.w, p.h, (11, 10, 9), .5)
    for i, t in enumerate(('!car', '!fan', '!rear', '!temp', '2nd')): btn(p, .6+i*21.4, .8, 20, 17.4, None if t[0] == '!' else t, 4.6, t[1:] if t[0] == '!' else None, (46, 47, 50))
def seatkeys(p):
    p.box(0, 0, p.w, p.h, (53, 52, 51), .40, .5)
    for y, t in ((2, 'heat'), (28, 'air'), (54, 'ring')):
        btn(p, 2, y, 22, 20, None, 3, None, (40, 41, 44)); p.poly([(8, y+4), (10.4, y+4), (12, y+11), (17, y+12.4), (16.4, y+15), (9.4, y+14)], WHITE_) if t != 'ring' else p.ring(12, y+10, 4.4, 1., WHITE_); [p.box(20.4, y+4+k*4, 22, y+6+k*4, (210, 120, 40) if k == 2 else (90, 90, 92)) for k in range(3)] if t != 'ring' else None
    p.text(13, 25, 'AUTO', 2.6, (190, 192, 196), 'narrow')
def knobs(p):
    """112 x 56 mm: the graphite plate under the two knobs: a few words round them."""
    p.box(0, 0, p.w, p.h, (57, 56, 55), .36, .6); p.soft(4, 2, 108, 14, (92, 92, 95), 6, .6); F = WHITE_
    for x, ts in ((27, (('MTS', -52), ('OFF', 0), ('CRAWL', 52))), (82, (('ECO', -60), ('NORMAL', 0), ('SPORT', 60)))): p.dot(x, 32, 19.4, (13, 12, 11), .3); [p.text(x+np.sin(rad(a))*(23+3*abs(np.sin(rad(a)))), 32-np.cos(rad(a))*24.2, t, 2.9, F, 'narrow') for t, a in ts]
def rolls(p):
    p.box(0, 0, p.w, p.h, (12, 11, 10), .12, rad=4); F = WHITE_; p.text(8.6, 14, 'H4', 4, F, 'din'); p.text(8.6, 22, 'PUSH', 2.6, F, 'narrow'); p.text(8.6, 30, 'L4', 4, F, 'din'); p.box(36, 3, 50, 41, (53, 52, 51), .36, .6); icon(p, 'up', 43, 11, 4, F); icon(p, 'car', 43, 22, 8, F, .5); icon(p, 'down', 43, 32, 4, F)
def mouse(p):
    p.box(0, 0, p.w, p.h, (15, 14, 13), .12, rad=2); F = WHITE_; p.text(9, 7, 'MAP', 3.2, F, 'narrow'); p.text(41, 7, 'MENU', 3.2, F, 'narrow'); p.line([(18, 1.5), (18, 12.5)], .4, (61, 60, 59)); p.line([(31, 1.5), (31, 12.5)], .4, (61, 60, 59)); icon(p, 'down', 24.5, 7, 4, F)
def win4(p):
    """118 x 44 mm: four window switches with silver tips, lock keys, mirror disc."""
    p.box(0, 0, p.w, p.h, (13, 12, 11), .12, rad=4)
    for x in (18, 46):
        for y in (11, 33): p.box(x-12, y-9, x+12, y+9, (5, 5, 6), .4, rad=1.6); p.box(x-11, y-8, x+11, y+8, KEYC, .4, rad=1.2); p.box(x+3, y-7.4, x+10.6, y+7.4, (168, 168, 166), .28, 1, rad=1); icon(p, 'window', x-4.6, y, 6, WHITE_, .6)
    [btn(p, 62, y, 14, 12, None, 3, t) for y, t in ((8, 'lock'), (24, 'window'))]; p.dot(98, 22, 15, (150, 150, 150), .3, 1); p.dot(98, 22, 13.8, KEYC, .4); [icon(p, i, 98+a, 22+b, 4, WHITE_) for i, a, b in (('up', 0, -9), ('down', 0, 9), ('left', -9, 0), ('right', 9, 0))]
def win1(p): p.box(0, 0, p.w, p.h, (13, 12, 11), .12, rad=4); p.box(8, 4, 36, 26, (5, 5, 6), .4, rad=1.6); p.box(9, 5, 35, 25, KEYC, .4, rad=1.2); p.box(25, 5.6, 34.4, 24.4, (168, 168, 166), .28, 1, rad=1); icon(p, 'window', 16.4, 15, 7, WHITE_, .7)
def mem(p): p.box(0, 0, p.w, p.h, (13, 12, 11), .2, rad=2); [btn(p, 1.4, 1.6+i*11.4, 11.2, 10, t, 4.6) for i, t in enumerate(('S', '1', '2', '3'))]
def over(p): p.box(0, 0, p.w, p.h, (150, 145, 138), .55, rad=8); [p.box(x, 10, x+40, 44, (222, 216, 202), .3, rad=5) for x in (10, 110)]; p.box(58, 10, 102, 44, (120, 116, 110), .5, rad=3); [btn(p, x, 14, 12, 10, None, 3, i, (61, 60, 59)) for x, i in ((61, 'up'), (74, 'car'), (87, 'down'))]
def skin_(col, k=.05):
    def d(p): w, h = p.I[0].size; g = np.asarray(Image.fromarray(fft_noise(h//4, w//4, 26, 26, 6).astype(np.float32)).resize((w, h), Image.BICUBIC)); paint(p, A(*col)*(1+k*np.clip(g, -1.8, 1.8))[..., None])
    return d
def startb(p): p.dot(19, 19, 19, (206, 206, 204), .22, 1); p.dot(19, 19, 15.6, (15, 14, 13), .25, 0); p.text(19, 14.6, 'START', 4.2, WHITE_, 'narrow'); p.text(19, 20, 'STOP', 4.2, WHITE_, 'narrow'); p.box(16, 25.4, 22, 27, (90, 220, 110))
def lowsw(p): p.box(0, 0, p.w, p.h, (15, 14, 13), .5, rad=1.5); [btn(p, 1.4+i*17, 1.6, 15.6, 13, t, 3.6, ic) for i, (t, ic) in enumerate(((None, 'beam'), ('360', None), (None, 'wiper'), (None, 'rear')))]
def reara(p):
    p.box(0, 0, p.w, p.h, (16, 15, 14), .3, rad=2); btn(p, 3, 4, 20, 14, None, 3, 'fan'); btn(p, 26, 4, 20, 14, 'AUTO', 4.4); btn(p, 97, 4, 20, 14, 'OFF', 4.4); btn(p, 120, 4, 20, 14, None, 3, 'face'); p.box(50, 4, 93, 18, (6, 7, 9), .1); seg7(p, 58, 7, '22', 8, (206, 232, 242), .13); seg7(p, 76, 7, '22', 8, (206, 232, 242), .13)
def pictures(s):
    s.put('dials', 384, 132, dials, 1.90); s.put('panel', SW, SH, panel, 1.90); s.put('clock', 52, 52, clock, 3.0); 
    s.put('wood', 200, 80, woodpic, 2.0, r=.12); s.put('perf', 60, 60, perfpic, 3.0, r=.45); s.put('gate', 22, 48, gate, 2.2); s.put('keys5', 107, 19, keys5, 2.0); s.put('seatkeys', 26, 76, seatkeys, 1.8); s.put('knobs', 112, 56, knobs, 2.1); s.put('rolls', 74, 44, rolls, 1.9); s.put('mouse', 49, 14, mouse, 2.1)
    s.put('win4', 118, 44, win4, 1.7); s.put('win1', 44, 30, win1, 1.7); s.put('mem', 14, 48, mem, 1.9); s.put('over', 160, 54, over, 1.2); s.put('start', 38, 38, startb, 2.6); s.put('lowsw', 70, 16, lowsw, 1.9); s.put('reara', 143, 22, reara, 1.5)
    s.put('skr', 90, 90, skin_((157, 53, 36)), 1.1, r=.45); s.put('skb', 90, 90, skin_((41, 40, 39), .08), 1.1, r=.58); s.put('seamr', 100, 9.4, stitch((148, 50, 34), (226, 196, 156)), 2.6); s.put('seamrr', 100, 9.4, stitch((148, 50, 34), (226, 196, 156), True), 2.6); s.put('seamb', 100, 9.4, stitch(BLK, (156, 156, 158)), 2.6); s.put('mesh', 60, 60, cloth(base=(25, 24, 23), style='plain', seed=8), 1.); return s.pack()
if __name__ == '__main__': s = pictures(Sheet()); print('used', round(s.used, 3)); print(s.save(sys.argv[1]))
