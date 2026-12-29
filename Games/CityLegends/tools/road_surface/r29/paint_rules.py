
# (29 Dec 2026) the rules measured on real Yangon roads; paint_old.py adds this text to the end of roads05_paint.py (it is no program of its own)
DASH_OFF = 11.0
SPLIT = []
SOLID = 55.0                                     # solid before a stop line and before a roundabout
AVENUES = ('Kabar Aye', 'Pyay', 'Inya')          # a yellow line along the outer kerb: park avenues only (and flyovers)


def centre_line(P, ln, what, road, clip, deck=False):
    if ln is not None:
        P.line('LW', ln, CENTRE_W, what, road, clip, deck=deck)


def lane_paint(P, seg, ph, sg, rings):
    """one line between two lanes, seg along the data's direction (sg > 0 = cars drive that way): solid at its far end where a stop line
    or a ring waits, 5 / 5 where it leaves a ring, 9 / 11 else"""
    if not hasattr(P, 'stops'):
        P.stops = STRtree([Polygon(i['p']) for i in P.items if i['w'] == 'stop'])
    L = seg.length
    end, start = (L, 0.0) if sg > 0 else (0.0, L)
    at = lambda s: seg.interpolate(s)
    stop = len(P.stops.query(at(end), predicate='dwithin', distance=9.0)) > 0
    ring = lambda q: rings.distance(q) < 9.0
    cut = lambda a, b: substring(seg, max(0.0, min(a, b)), min(L, max(a, b)))
    out, a, b = [], start, end                   # a..b stays dashed
    k = 1 if sg > 0 else -1
    if stop or ring(at(end)):
        if L < SOLID + 20:
            return [seg] if L > 12 else []
        out.append(cut(end - k * SOLID, end))
        b = end - k * (SOLID + DASH_OFF)
    if ring(at(start)):
        m = start + k * min(SOLID, abs(b - a))
        out += [d for d in dashes(cut(start, m), 5.0, 5.0) if d.length > 4]
        a = m
    if abs(b - a) > 6:
        lo = min(a, b)
        ds = [d for d in dashes(cut(a, b), DASH_ON, DASH_OFF, (ph + lo) % (DASH_ON + DASH_OFF)) if d.length >= 5.0]
        if out or len(ds) > 1:
            out += ds
    return out
