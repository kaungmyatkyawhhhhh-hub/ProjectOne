"""bg30_maps.py: where every picture sits. ART (art.png, opaque, 1024) and RAL (rail.png, see-through, 1024 x 512): x, y, w, h in px"""
ART = dict(sign=(0, 0, 800, 236), clock=(0, 244, 248, 248), grill=(256, 244, 260, 248), vent=(524, 244, 240, 160), louv=(772, 244, 160, 120), win=(772, 372, 160, 120), louT=(524, 412, 240, 80),
           shopA=(0, 500, 250, 256), shopB=(256, 500, 250, 256), shopC=(512, 500, 250, 256), door=(768, 500, 120, 256), dark=(896, 500, 120, 120), port=(896, 628, 120, 128),
           verA=(0, 764, 340, 256), verB=(344, 764, 340, 256), verC=(688, 764, 336, 256))
RAL = dict(railA=(0, 4, 700, 154), railD=(0, 164, 474, 154), post=(960, 4, 56, 400), name=(0, 330, 900, 176))


def pic(name):
    x, y, w, h = ART.get(name) or RAL[name]; H = 1024 if name in ART else 512; a, b, c, d = (x + 1.5) / 1024, (x + w - 1.5) / 1024, (y + h - 1.5) / H, (y + 1.5) / H
    return [(a, c), (b, c), (b, d), (a, d)]
