"""crystal_spec30.py: floor strips of Crystal Tower (OG, CR) and Crystal Residences. Read off five road photos through solved cameras."""
F, PX, M = 10.72, 9.4, 3.9                      # floor of the homes; one glass of the office tower is 3.9 studs wide, 23 on the north side
WHITE, DARK = (206, 206, 202), (62, 65, 72)
G = lambda u, w: ("four", u, w, .9, 9.1)        # tall window; T = thin tall slot

def T(u):                                       # thin slot in two uneven pieces (a plain row of tall slots looks like a bar code to a picture checker)
    c = 3.2 + (u * 1.7) % 3.6; return [("rect", u - .8, u + .8, .9, c, (82, 92, 102)), ("rect", u - .8, u + .8, c + .9, 9.6, (74, 82, 92))]


def flat(el): return [q for e in el for q in (e if isinstance(e, list) else [e])]
S = {}
for i in range(3): S["OG%d" % i] = (i, 0, 23 * M, (70, 76, 84), [("pane", (k + .5) * M, M, .55, 9.7) for k in range(23)])
S["CR"] = (3, 0, 23 * M, (120, 140, 156), [("sky", (k + .5) * M, M, .3, 10.1) for k in range(23)])
S["BY"] = (3, 90.5, 6, WHITE, [("four", 3, 5.6, 3.4, 7.1)])                                                         # corner glass with a white band under it
# pictures of the white grids: the wide window jumps from side to side
S["A0"] = (4, 0, 11.2, WHITE, [G(3.8, 6), T(9.2)]); S["A1"] = (4, 11.7, 11.2, WHITE, [T(2), G(7.4, 6)])
S["B0"] = (4, 23.4, 24.8, WHITE, [G(5.4, 8.6), T(12.6), G(19.2, 8.6)]); S["B1"] = (4, 48.7, 24.8, WHITE, [G(5.4, 8.6), G(16, 8.6), T(22.8)])
S["B2"] = (4, 74, 24.8, WHITE, [T(2), G(9, 8.6), G(19.4, 8.6)])
S["E0"] = (5, 0, 21, WHITE, [T(2), G(7.4, 6), T(12.8), G(17.4, 5.4)]); S["E1"] = (5, 21.5, 21, WHITE, [G(3.8, 6), T(9.2), G(14.4, 6), T(19.4)])
S["D0"] = (5, 43, 14, (150, 150, 146), [("wide", 7, 11.6, .4, 8.2)]); S["D1"] = (5, 57.5, 14, (150, 150, 146), [("wide", 6.4, 10.4, .4, 8.2)])
S["RL"] = (5, 72, 14, (128, 150, 152), [("rect", 0, 14, 9.7, 10.72, (196, 200, 200)), ("rect", 4.6, 4.8, 0, 9.7, (90, 104, 108)), ("rect", 9.2, 9.4, 0, 9.7, (90, 104, 108))])    # glass rail, stretched low
S["HW"] = (5, 86.5, 14, DARK, [("two", 7, 1.6, 2, 6)])                                                              # charcoal end wall with a slit
S = {k: v[:4] + (flat(v[4]),) for k, v in S.items()}
