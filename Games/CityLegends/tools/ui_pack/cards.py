"""cards.py: the three membership cards of the gems museum's VIP desk (24 Dec 2026; LuxeClient.openVip shows them).
Our own drawing: a real card (85.6 x 54 mm, 1.7 mm thick, polished chamfer) with engraving as relief, lit in Cycles.
  Gold      brushed gold, a fine engraved guilloche with a padauk flower
  Platinum  brushed steel, a polished lotus medallion, a hairline frame, a blue sapphire
  Black     matte black titanium, inlaid gold: a kanote flame sun, the frame and corners, gold chamfer, a ruby, diamonds

    python tools/ui_pack/cards.py maps <work folder>          the relief / colour pictures of each card
    blender -b --factory-startup -P tools/ui_pack/cards.py -- render <work folder> [gold,platinum,black] [scale %] [samples]
    python tools/ui_pack/cards.py sheet <work folder>         -> imports/ui_pack/cards/cards.png (512 x 1024, 3 cells)

Name and number are live text in the game, so the card's lower left stays empty."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
W, H, T = 85.6, 54.0, 1.7      # mm (a little thicker than real, or the edge is gone at 190 px)
CORNER, CHAMFER = 3.4, 0.62
PX = 40                        # map pixels per mm
SUN = (58.8, 27.0)             # the medallion's middle, from the top left
CHIP = (8.6, 21.2, 12.4, 9.8)  # the contact plate: x, y, w, h
CELL = (512, 341)              # one card's place in the sheet
CARD_PX = 474                  # how wide the card is in it
TILT = 15.0                    # degrees the camera looks from below: the lower edge shows, the face stays a rectangle
CARDS = ("gold", "platinum", "black")
GAIN = {"gold": 0.62, "platinum": 0.6, "black": 0.85}
RICH = {"gold": 1.22, "platinum": 1.1, "black": 1.12}
DIM = 0.25                     # the render is this dark in the file, so its highlights are not cut
ROOM = {"gold": 0.17, "platinum": 0.16, "black": 0.24}
_top, _left, _bottom, _right = ((0, 160, -44), (0, 0, 0), (260, 60)), ((-160, 42, 0), (0, 0, 0), (120, 60)), ((0, -160, 42), (0, 0, 0), (260, 40)), ((160, 42, 0), (0, 0, 0), (120, 60))


def _studio(k, warm=(1, 0.97, 0.92)):
    face = lambda x, wide, shine, turn, colour=warm: ((x, 42, 150), (x, 0, 0), (wide, 420), shine * k, turn, colour)
    glint = lambda x, y, shine: ((x, y, 150), (x * 0.6, 0, 0), (7, 7), shine, 0, (1, 1, 1))
    return [face(-72, 70, 0.3, -26), face(-15, 15, 5.6, -26), face(8, 5, 2.4, -26), face(62, 34, 0.75, -26, (0.92, 0.96, 1)),
            glint(-6, 95, 60), glint(52, 70, 60), glint(30, 10, 40), glint(75, 20, 40),
            _top + (3.2, 0, (1, 1, 1)), _left + (2.4, 0, warm), _bottom + (1.0, 0, warm), _right + (0.5, 0, (0.8, 0.9, 1))]


LIGHTS = {"gold": _studio(1.0), "platinum": _studio(1.0, (0.96, 0.98, 1)), "black": _studio(1.25)}


# ------------------------------------------------------------------------------------------------ the maps (plain Python)
def maps(work):
    import numpy as np
    from PIL import Image, ImageDraw, ImageFilter
    from scipy import ndimage
    sys.path.insert(0, os.path.join(HERE, "..", "yangon", "landmarks3d"))
    import ornament_kit as ok
    os.makedirs(work, exist_ok=True)
    w, h = int(W * PX), int(H * PX)
    cx, cy = SUN
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32) / PX
    rad, ang = np.hypot(xx - cx, yy - cy), np.arctan2(yy - cy, xx - cx)

    class Ink:
        """white on black, drawn in mm (twice as fine, then made smaller)"""
        def __init__(self):
            self.im = Image.new("L", (w * 2, h * 2))
            self.d = ImageDraw.Draw(self.im)

        def poly(self, pts, v=255):
            self.d.polygon([(x * PX * 2, y * PX * 2) for x, y in pts], fill=v)

        def line(self, pts, t, v=255):
            self.d.line([(x * PX * 2, y * PX * 2) for x, y in pts], fill=v, width=max(1, round(t * PX * 2)), joint="curve")

        def ring(self, x, y, r, t, v=255):
            self.d.ellipse([(x - r) * PX * 2, (y - r) * PX * 2, (x + r) * PX * 2, (y + r) * PX * 2], outline=v, width=max(1, round(t * PX * 2)))

        def dot(self, x, y, r, v=255):
            self.d.ellipse([(x - r) * PX * 2, (y - r) * PX * 2, (x + r) * PX * 2, (y + r) * PX * 2], fill=v)

        def box(self, x, y, bw, bh, r, t=None, v=255):
            b = [x * PX * 2, y * PX * 2, (x + bw) * PX * 2, (y + bh) * PX * 2]
            if t is None:
                self.d.rounded_rectangle(b, r * PX * 2, fill=v)
            else:
                self.d.rounded_rectangle(b, r * PX * 2, outline=v, width=max(1, round(t * PX * 2)))

        def get(self):
            return np.asarray(self.im.resize((w, h), Image.BOX), np.float32) / 255

    def turn(poly, a, r0=0.0, s=1.0, x=cx, y=cy):
        """an outline standing on (0, 0) and pointing up (+z), set out from the middle at radius r0, turned by a"""
        c, q = math.cos(a), math.sin(a)
        return [(x + (px * s) * c + (pz * s + r0) * q, y + (px * s) * q - (pz * s + r0) * c) for px, pz in poly]

    def petal(hw, ht, n=14, tip=0.18):
        """a lotus petal: round shoulders, a small point"""
        side = [(hw * math.sin(math.pi * min(1, u * 1.02) ** 0.82) ** 0.8, ht * u) for u in [i / n for i in range(n)]]
        return side + [(0.0, ht * (1 + tip * 0.4))] + [(-x, z) for x, z in reversed(side)]

    # our own name: the letters of the logo (their faces only, without the outline)
    logo = Image.open(os.path.join(HERE, "..", "..", "..", "..", "City Legends", "Pack tricks GUI 24 Dec", "Logo", "Myanmar City logo - words only.png")).convert("RGBA")
    a = np.asarray(logo).astype(int)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    white = (al > 200) & (np.minimum(np.minimum(r, g), b) > 130)
    lab, n = ndimage.label(white)
    size = ndimage.find_objects(lab)
    for i, s in enumerate(size):  # (the white line round the whole logo is one very wide piece)
        if s[1].stop - s[1].start > 700:
            white[lab == i + 1] = False
    yellow = (al > 200) & (r > 200) & (g > 125) & (b < 170) & (r - b > 60)
    letters = ndimage.binary_opening(white | yellow, iterations=2)
    ys, xs = np.where(letters)
    letters = Image.fromarray((letters[ys.min():ys.max() + 1, xs.min():xs.max() + 1] * 255).astype(np.uint8))

    def name(x, y, wide):
        im = Image.new("L", (w, h))
        q = letters.resize((round(wide * PX), round(wide * PX * letters.height / letters.width)), Image.LANCZOS)
        im.paste(q, (round(x * PX), round(y * PX)))
        return np.asarray(im, np.float32) / 255

    # the chip: a plate with eight contacts round a middle one (the usual shape, nobody's mark)
    x0, y0, cw, ch = CHIP
    chip, cut, pocket = Ink(), Ink(), Ink()
    pocket.box(x0 - 0.35, y0 - 0.35, cw + 0.7, ch + 0.7, 1.75)
    chip.box(x0, y0, cw, ch, 1.5)
    t = 0.34
    mx0, mx1, my0, my1 = x0 + cw * 0.34, x0 + cw * 0.66, y0 + ch * 0.27, y0 + ch * 0.73
    cut.box(mx0, my0, mx1 - mx0, my1 - my0, 1.0, t)
    for y in (my0 + 0.55, (my0 + my1) / 2, my1 - 0.55):
        cut.line([(x0, y), (mx0 + 0.1, y)], t)
        cut.line([(mx1 - 0.1, y), (x0 + cw, y)], t)
    cut.line([(mx0 + (mx1 - mx0) / 2, y0), (mx0 + (mx1 - mx0) / 2, my0 + 0.1)], t)
    cut.line([(mx0 + (mx1 - mx0) / 2, my1 - 0.1), (mx0 + (mx1 - mx0) / 2, y0 + ch)], t)
    chip, cut, pocket = chip.get(), cut.get(), pocket.get()

    rng = np.random.default_rng(7)

    def brushed(seed_len=260, strength=1.0):
        """long hair lines along the card, of several lengths"""
        out = np.zeros((h, w), np.float32)
        for length, k in ((seed_len, 0.5), (900, 0.35), (60, 0.25)):
            q = rng.standard_normal((h, w)).astype(np.float32)
            q = ndimage.uniform_filter1d(q, length, axis=1, mode="wrap")
            out += k * q / q.std()
        return np.clip(0.5 + 0.16 * strength * out, 0, 1)

    def corner_piece(ink, x, y, sx, sy, s=1.0):
        """a quarter of a lotus in the corner, beads along the sides"""
        def put(poly):
            ink.poly([(x + sx * px * s, y + sy * pz * s) for px, pz in poly])
        for turn_, wide_, long_ in ((-13, 1.15, 4.6), (-77, 1.15, 4.6), (-45, 1.4, 6.0)):  # (smooth petals: flames here looked like leaves)
            for grow, low, tall, v in ((0.36, 1.7, long_ + 0.5, 0), (0, 1.9, long_, 255), (-0.72, 2.7, long_ * 0.62, 0)):
                put_ = [(q, z + low) for q, z in petal(wide_ + grow, tall)]
                ink.poly([(x + sx * px * s, y + sy * pz * s) for px, pz in ok.rotate(put_, math.radians(turn_))], v)
        put([(0, 0)] + [(1.5 * math.sin(math.pi / 2 * i / 12), 1.5 * math.cos(math.pi / 2 * i / 12)) for i in range(13)])
        for d in (7.9, 9.3, 10.5):
            q = 0.5 - (d - 7.9) * 0.1
            put(ok.circle(q, 24, d, 0.75))
            put(ok.circle(q, 24, 0.75, d))

    TAU = 2 * math.pi
    done = {}
    for card in CARDS:
        up, down, ground = Ink(), Ink(), Ink()  # raised polished metal; engraved lines; the darkened ground of a medallion
        if card == "gold":
            # the guilloche: two families of waves that cross
            for k in range(15):
                f = k / 14
                for sign in (1, -1):
                    pts = []
                    for i in range(1441):
                        q = TAU * i / 1440
                        pts.append((cx + (11.2 + 12.2 * f + (0.9 + 1.9 * f) * math.sin(12 * q + sign * f * 2.6)) * math.cos(q), cy + (11.2 + 12.2 * f + (0.9 + 1.9 * f) * math.sin(12 * q + sign * f * 2.6)) * math.sin(q)))
                    down.line(pts, 0.2 + 0.1 * f)
            down.dot(cx, cy, 10.6, 0)
            ground.dot(cx, cy, 10.7)
            down.ring(cx, cy, 10.9, 0.42)
            for k in range(5):  # the padauk flower: five round petals with a notch
                q = TAU * k / 5
                pts = []
                for i in range(41):
                    v = i / 40
                    s = math.sin(math.pi * v)
                    pts.append((4.0 * math.cos(math.pi * v) * (0.35 + 0.65 * s ** 0.5), 9.4 * s ** 0.62 * (1 - 0.09 * math.exp(-((v - 0.5) / 0.05) ** 2))))
                up.poly(turn(pts, q))
            for k in range(5):
                q = TAU * k / 5
                up.line(turn([(0, 2.2), (0, 7.2)], q), 0.3, 0)
                for s in (-1, 1):
                    up.line(turn([(s * 0.5, 2.4), (s * 1.6, 6.4)], q), 0.22, 0)
                up.line(turn([(0, 0), (0, 9.5)], q + TAU / 10), 0.34, 0)
            up.dot(cx, cy, 2.1, 0)
            up.dot(cx, cy, 1.7)

        elif card == "platinum":
            ground.dot(cx, cy, 20.2)
            up.ring(cx, cy, 20.9, 0.5)
            up.ring(cx, cy, 22.6, 0.22)
            for k in range(72):
                q = TAU * k / 72
                up.dot(cx + 21.35 * math.cos(q), cy + 21.35 * math.sin(q), 0.42)
            for n_, r0, hw, ht, off in ((24, 9.0, 1.95, 10.4, 0.5), (12, 5.0, 3.0, 11.0, 0.0), (12, 3.2, 1.9, 7.0, 0.5)):
                for k in range(n_):
                    q = TAU * (k + off) / n_
                    up.poly(turn(petal(hw + 0.42, ht + 0.5), q, r0 - 0.2), 0)
                    up.poly(turn(petal(hw, ht), q, r0))
                    up.poly(turn(petal(hw * 0.62, ht * 0.74), q, r0 + ht * 0.1), 0)
                    up.poly(turn(petal(hw * 0.4, ht * 0.62), q, r0 + ht * 0.13))
            up.dot(cx, cy, 5.0, 0)
            down.box(2.5, 2.5, W - 5, H - 5, 1.7, 0.36)
            down.box(3.4, 3.4, W - 6.8, H - 6.8, 1.1, 0.16)
        else:
            for k in range(32):  # the flame sun: long and short kanote flames
                q = TAU * k / 32
                long = k % 2 == 0
                up.poly(turn(ok.flame_outline(4.0 if long else 2.5, 13.4 if long else 9.4, lobes=3 if long else 2), q, 7.7))
            for k in range(16):
                q = TAU * k / 16
                up.poly(turn(ok.flame_outline(1.7, 9.0, lobes=2), q, 8.8), 0)
                up.poly(turn(petal(0.42, 6.6), q, 9.6))
            up.dot(cx, cy, 8.5, 0)
            up.ring(cx, cy, 8.3, 0.62)
            for k in range(48):
                q = TAU * (k + 0.5) / 48
                up.dot(cx + 22.3 * math.cos(q), cy + 22.3 * math.sin(q), 0.36 if k % 3 else 0.56)
            up.box(2.2, 2.2, W - 4.4, H - 4.4, 2.0, 0.62)
            up.box(3.7, 3.7, W - 7.4, H - 7.4, 1.0, 0.2)
            for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
                ox, oy = (4.6 if sx > 0 else W - 4.6), (4.6 if sy > 0 else H - 4.6)
                if sx > 0:  # (the name and the number stand at the left: a small corner there)
                    corner_piece(up, ox, oy, sx, sy, 0.6)
                else:
                    corner_piece(up, ox, oy, sx, sy, 0.86)
        up, down, ground = up.get(), down.get(), ground.get()
        word = name(7.6 if card != "black" else 9.4, 6.4 if card != "black" else 8.0, 25.0 if card != "black" else 23.0)
        if card == "black":
            up = np.maximum(up, word)
        else:
            down = np.maximum(down, word)
        keep = 1 - pocket
        up, down = up * keep, down * keep
        hair = brushed()
        soft = lambda m, s: ndimage.gaussian_filter(m, s * PX)
        fine = rng.standard_normal((h, w)).astype(np.float32)
        fine = soft(fine, 0.05)
        fine /= fine.std()

        # height, mm: raised polished parts, engraved lines, the chip in its pocket
        ground = ground * (1 - up)
        height = -0.07 * soft(ground, 0.05) + 0.13 * soft(up, 0.05) - 0.2 * soft(down, 0.045) - 0.14 * soft(pocket, 0.04) + 0.13 * soft(chip, 0.04) - 0.09 * soft(cut, 0.03)
        flat = (1 - np.clip(up + pocket, 0, 1))
        if card == "black":
            height += 0.0035 * fine * flat
        else:
            height += 0.0085 * (hair - 0.5) * flat
        # shadow in the corners of the relief
        ao = np.clip((soft(height, 0.35) - height) / 0.12, 0, 1)

        def paint(face, raised, groove, rough, low=(0, 0, 0)):
            col = np.ones((h, w, 3), np.float32) * np.array(face, np.float32)
            ro = np.ones((h, w), np.float32) * rough[0]
            for m, c, q in ((ground, low, 0.42), (up, raised, rough[1]), (down, groove, rough[2])):
                col = col * (1 - m[..., None]) + np.array(c, np.float32) * m[..., None]
                ro = ro * (1 - m) + q * m
            return col, ro
        if card == "gold":
            col, ro = paint((1.0, 0.62, 0.19), (1.0, 0.74, 0.28), (0.46, 0.21, 0.035), (0.21, 0.2, 0.4), (0.34, 0.15, 0.025))
            plate = (0.93, 0.86, 0.72)
        elif card == "platinum":
            col, ro = paint((0.68, 0.73, 0.80), (0.93, 0.95, 0.98), (0.12, 0.14, 0.18), (0.21, 0.12, 0.4), (0.085, 0.10, 0.14))
            plate = (1.0, 0.72, 0.34)
        else:
            col, ro = paint((0.0105, 0.0105, 0.0125), (1.0, 0.68, 0.27), (0.01, 0.01, 0.01), (0.36, 0.17, 0.5))
            plate = (1.0, 0.72, 0.34)
        m = pocket[..., None]
        col = col * (1 - m) + 0.02 * m
        m = chip[..., None]
        col = col * (1 - m) + np.array(plate, np.float32) * m
        col *= (1 - 0.72 * (cut * chip))[..., None]
        ro = ro * (1 - pocket) + 0.4 * pocket
        ro = ro * (1 - chip) + 0.2 * chip
        if card != "black":
            ro += 0.16 * (hair - 0.5) * flat
            col *= (1 + 0.22 * (hair - 0.5) * flat)[..., None]
        col *= (1 - 0.55 * ao)[..., None]
        enc = lambda v: (np.clip(v, 0, 1) * 65535).astype(np.uint16)
        import cv2
        cv2.imwrite(os.path.join(work, card + "_height.png"), enc(height / 0.6 + 0.6))
        cv2.imwrite(os.path.join(work, card + "_rough.png"), enc(ro))
        cv2.imwrite(os.path.join(work, card + "_metal.png"), enc(col ** (1 / 2.2))[..., ::-1])
        Image.fromarray((np.clip(np.stack([up, down, chip], -1), 0, 1) * 255).astype(np.uint8)).resize((w // 2, h // 2)).save(os.path.join(work, card + "_masks.png"))
        print(card, "maps", w, h)



# ------------------------------------------------------------------------------------------------ the picture (Blender 3.6)
def render(work, only, pct, samples):
    import bpy
    from mathutils import Matrix, Vector
    U = 0.1  # one unit = 1 cm

    def outline(inset, n=14):
        """the rounded rectangle, moved in by `inset` (mm), middle at 0, 0"""
        r = max(0.05, CORNER - inset)
        out = []
        for qx, qy, a0 in ((1, 1, 0), (-1, 1, 90), (-1, -1, 180), (1, -1, 270)):
            ox, oy = qx * (W / 2 - inset - r), qy * (H / 2 - inset - r)
            for i in range(n + 1):
                a = math.radians(a0 + 90 * i / n)
                out.append((ox + r * math.cos(a), oy + r * math.sin(a)))
        return out

    def mesh(name, verts, faces, mats, idx, smooth=False):
        me = bpy.data.meshes.new(name)
        me.from_pydata([[c * U for c in v] for v in verts], [], faces)
        for m in mats:
            me.materials.append(m)
        for f, i in zip(me.polygons, idx):
            f.material_index = i
            f.use_smooth = smooth
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        return ob

    def material(name, **k):
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
        for key, v in k.items():
            b.inputs[key.replace("_", " ")].default_value = v
        return m, b

    for card in only:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        sc = bpy.context.scene
        # the metal of the face, from the maps
        face, b = material("Face", Metallic=1.0, Anisotropic=0.0 if card == "black" else 0.72)
        nt = face.node_tree

        def tex(kind, space):
            n = nt.nodes.new("ShaderNodeTexImage")
            n.image = bpy.data.images.load(os.path.abspath(os.path.join(work, "%s_%s.png" % (card, kind))))
            n.image.colorspace_settings.name = space
            n.interpolation = "Cubic"
            return n
        nt.links.new(tex("metal", "sRGB").outputs[0], b.inputs["Base Color"])
        nt.links.new(tex("rough", "Non-Color").outputs[0], b.inputs["Roughness"])
        bump = nt.nodes.new("ShaderNodeBump")
        bump.inputs["Distance"].default_value = 0.6 * U
        bump.inputs["Strength"].default_value = 1.0
        nt.links.new(tex("height", "Non-Color").outputs[0], bump.inputs["Height"])
        nt.links.new(bump.outputs[0], b.inputs["Normal"])
        tan = nt.nodes.new("ShaderNodeTangent")
        tan.direction_type = "UV_MAP"
        nt.links.new(tan.outputs[0], b.inputs["Tangent"])
        b.inputs["Anisotropic Rotation"].default_value = 0.25  # (brushed along the card: the light smears across it)
        edge_col = {"gold": (1.0, 0.72, 0.30, 1), "platinum": (0.90, 0.93, 0.97, 1), "black": (1.0, 0.68, 0.27, 1)}[card]
        side_col = {"gold": (0.86, 0.50, 0.15, 1), "platinum": (0.55, 0.60, 0.67, 1), "black": (0.05, 0.05, 0.055, 1)}[card]
        cham, _ = material("Chamfer", Metallic=1.0, Roughness=0.12, Base_Color=edge_col)
        side, _ = material("Side", Metallic=1.0, Roughness=0.3, Base_Color=side_col)
        rings = [(CHAMFER, 0.0), (0.0, -CHAMFER), (0.0, -T + 0.25), (0.25, -T)]
        verts, faces, idx = [], [], []
        for inset, z in rings:
            verts += [(x, y, z) for x, y in outline(inset)]
        n = len(verts) // len(rings)
        faces.append(list(range(n)))
        idx.append(0)
        for k in range(len(rings) - 1):
            for i in range(n):
                j = (i + 1) % n
                faces.append([k * n + i, (k + 1) * n + i, (k + 1) * n + j, k * n + j])
                idx.append(1 if k == 0 else 2)
        ob = mesh("Card", verts, faces, [face, cham, side], idx)
        uv = ob.data.uv_layers.new(name="UVMap")
        for lp in ob.data.loops:
            v = ob.data.vertices[lp.vertex_index].co / U
            uv.data[lp.index].uv = (v.x / W + 0.5, v.y / H + 0.5)

        sx, sy = SUN[0] - W / 2, H / 2 - SUN[1]

        def gem(r, x, y, colour, inner, facets=16, depth=2.0, crown=1.25):
            """a round cut stone in a setting: glass on a mirror cone of its own colour"""
            glass, g = material("Glass", Base_Color=colour, Roughness=0.0, IOR=1.77, Transmission=1.0)
            foil, _ = material("Foil", Base_Color=inner, Metallic=1.0, Roughness=0.06)
            z0 = 0.12
            ring = lambda rad, z, off=0.0: [(x + rad * math.cos(2 * math.pi * (i + off) / facets), y + rad * math.sin(2 * math.pi * (i + off) / facets), z) for i in range(facets)]
            v = [(x, y, z0)] + ring(r * 0.52, z0 + depth * 0.42, 0.5) + ring(r, z0 + depth)
            f = [[0, 1 + i, 1 + (i + 1) % facets] for i in range(facets)]
            for i in range(facets):
                j = (i + 1) % facets
                f += [[1 + i, 1 + facets + j, 1 + j], [1 + i, 1 + facets + i, 1 + facets + j]]
            mesh("Foil", v, [q[::-1] for q in f], [foil], [0] * len(f))
            zt = z0 + depth + 0.03
            v = ring(r * 0.985, zt) + ring(r * 0.80, zt + crown * 0.62, 0.5) + ring(r * 0.56, zt + crown)
            v += ring(r * 0.985, zt - 0.02)
            f = []
            for i in range(facets):
                j = (i + 1) % facets
                f += [[i, j, facets + i], [facets + i, j, facets + j], [facets + i, facets + j, 2 * facets + j], [2 * facets + i, facets + i, 2 * facets + j]]
            f.append([2 * facets + i for i in range(facets)])
            f.append([3 * facets + i for i in range(facets)][::-1])
            for i in range(facets):
                j = (i + 1) % facets
                f.append([3 * facets + i, 3 * facets + j, j, i])
            mesh("Gem", v, f, [glass], [0] * len(f))
            return z0 + depth

        def torus(r, t, x, y, z, mat, n1=96, n2=20, flat=1.0):
            v, f = [], []
            for i in range(n1):
                a = 2 * math.pi * i / n1
                for j in range(n2):
                    c = 2 * math.pi * j / n2
                    q = r + t * math.cos(c)
                    v.append((x + q * math.cos(a), y + q * math.sin(a), z + t * flat * math.sin(c)))
            for i in range(n1):
                for j in range(n2):
                    f.append([i * n2 + j, ((i + 1) % n1) * n2 + j, ((i + 1) % n1) * n2 + (j + 1) % n2, i * n2 + (j + 1) % n2])
            return mesh("Ring", v, f, [mat], [0] * len(f), True)

        if card == "platinum":
            silver, _ = material("Setting", Metallic=1.0, Roughness=0.1, Base_Color=(0.92, 0.94, 0.97, 1))
            gem(3.9, sx, sy, (0.22, 0.46, 1.0, 1), (0.16, 0.36, 0.95, 1))
            torus(4.25, 0.5, sx, sy, 1.1, silver, flat=2.2)
        elif card == "black":
            gold, _ = material("Setting", Metallic=1.0, Roughness=0.12, Base_Color=(1.0, 0.68, 0.27, 1))
            gem(4.9, sx, sy, (1.0, 0.10, 0.14, 1), (0.9, 0.05, 0.08, 1))
            torus(5.25, 0.45, sx, sy, 1.1, gold, flat=2.2)
            for i in range(16):  # the diamonds round it
                a = 2 * math.pi * (i + 0.5) / 16
                gem(0.98, sx + 6.85 * math.cos(a), sy + 6.85 * math.sin(a), (1, 1, 1, 1), (0.95, 0.96, 1.0, 1), 8, 0.45, 0.4)

        # the camera: straight lines stay straight (orthographic), looking a little from below, so the lower edge shows
        cam = bpy.data.cameras.new("Cam")
        cam.type = "ORTHO"
        cam.ortho_scale = W * CELL[0] / CARD_PX * U
        co = bpy.data.objects.new("Cam", cam)
        sc.collection.objects.link(co)
        a = math.radians(TILT)
        co.location = Vector((0, -math.sin(a), math.cos(a))) * 40
        co.rotation_euler = (a, 0, 0)
        cam.clip_end = 200
        sc.camera = co

        # the studio. The face mirrors what hangs over it, a little towards the top: a dim room, a wide soft light on the left
        # with a bright band in it, a thin band on the right. Each side of the chamfer mirrors its own light: top and left
        # bright, bottom less, right hardly. Everything at a quarter (DIM), so nothing bright is cut off in the file
        world = bpy.data.worlds.new("Room")
        sc.world = world
        world.use_nodes = True
        bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
        bg.inputs[0].default_value = (0.84, 0.91, 1.0, 1)
        bg.inputs[1].default_value = ROOM[card] * DIM

        def light(at, aim, size, shine, turn=0.0, colour=(1, 1, 1)):
            """a flat light at `at` (mm) facing `aim`; shine = how bright it looks (1 = white); turn = degrees in its plane"""
            d = bpy.data.lights.new("Light", "AREA")
            d.shape = "RECTANGLE"
            d.size, d.size_y, d.color = size[0] * U, size[1] * U, colour
            d.energy = shine * DIM * math.pi * d.size * d.size_y
            o = bpy.data.objects.new("Light", d)
            o.location = Vector(at) * U
            q = (Vector(aim) * U - o.location).to_track_quat("-Z", "Y").to_matrix().to_4x4()
            o.rotation_euler = (q @ Matrix.Rotation(math.radians(turn), 4, "Z")).to_euler()
            sc.collection.objects.link(o)
        for at, aim, size, shine, turn, colour in LIGHTS[card]:
            light(at, aim, size, shine, turn, colour)

        sc.render.engine = "CYCLES"
        try:
            pr = bpy.context.preferences.addons["cycles"].preferences
            pr.compute_device_type = "OPTIX"
            pr.get_devices()
            for d in pr.devices:
                d.use = d.type == "OPTIX"
            sc.cycles.device = "GPU"
        except Exception as e:
            print("CPU:", e)
        sc.cycles.samples = samples
        sc.cycles.use_denoising = False
        sc.cycles.max_bounces = 16
        sc.cycles.transmission_bounces = 12
        sc.cycles.caustics_reflective = sc.cycles.caustics_refractive = True
        sc.cycles.sample_clamp_indirect = 6
        sc.cycles.pixel_filter_type = "BLACKMAN_HARRIS"
        sc.render.film_transparent = True
        sc.render.resolution_x, sc.render.resolution_y = CELL[0] * 4, CELL[1] * 4
        sc.render.resolution_percentage = pct
        sc.view_settings.view_transform = "Raw"  # (plain light values; sheet() turns them into a picture)
        sc.view_settings.look = "None"
        sc.render.image_settings.file_format = "PNG"
        sc.render.image_settings.color_mode = "RGBA"
        sc.render.image_settings.color_depth = "16"
        sc.render.filepath = os.path.abspath(os.path.join(work, card + "_render.png"))
        bpy.ops.render.render(write_still=True)
        print("rendered", card)



# ------------------------------------------------------------------------------------------------ the sheet
def sheet(work, out):
    """the three pictures under each other, with a soft shadow, small enough for a weak phone"""
    import cv2
    import numpy as np
    from PIL import Image
    from scipy import ndimage
    big = np.zeros((1024, CELL[0], 4), np.float32)
    for i, card in enumerate(CARDS):
        a = cv2.imread(os.path.join(work, card + "_render.png"), cv2.IMREAD_UNCHANGED).astype(np.float32) / 65535
        a = a[..., [2, 1, 0, 3]]
        v = a[..., :3] / DIM * GAIN[card]
        v = np.clip(v * (2.51 * v + 0.03) / (v * (2.43 * v + 0.59) + 0.14), 0, 1)  # a film's curve: soft highlights
        grey = v.mean(-1, keepdims=True)
        a[..., :3] = np.clip(grey + (v - grey) * RICH[card], 0, 1) ** (1 / 2.2)
        a[..., :3] *= a[..., 3:]
        a = cv2.resize(a, CELL, interpolation=cv2.INTER_AREA)
        soft = a[..., :3] - ndimage.gaussian_filter(a[..., :3], (0.9, 0.9, 0))  # a little crisper after the shrinking
        a[..., :3] = np.clip(a[..., :3] + 0.45 * soft * a[..., 3:], 0, a[..., 3:])
        al = a[..., 3]
        near = ndimage.shift(ndimage.gaussian_filter(al, 3.0), (3.5, 0), order=1)
        far = ndimage.shift(ndimage.gaussian_filter(al, 7.5), (7, 0), order=1)
        shade = np.clip(0.34 * near + 0.36 * far, 0, 1)
        edge = np.minimum.outer(np.minimum(np.arange(CELL[1]), np.arange(CELL[1])[::-1]), np.full(CELL[0], 99))
        side = np.minimum(np.arange(CELL[0]), np.arange(CELL[0])[::-1])[None]
        shade *= np.clip(np.minimum(edge, side) / 5.0, 0, 1)  # (nothing reaches the next cell)
        a[..., 3] = al + shade * (1 - al)
        big[i * CELL[1]:(i + 1) * CELL[1]] = a
    al = big[..., 3:]
    big[..., :3] = np.where(al > 0.002, big[..., :3] / np.maximum(al, 0.002), 0)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    Image.fromarray((np.clip(big, 0, 1) * 255 + 0.5).astype(np.uint8)).save(out, optimize=True)
    w, h = CARD_PX, H / W * CARD_PX * math.cos(math.radians(TILT))
    print(out, os.path.getsize(out), "bytes; face in a cell: %.1f, %.1f, %.1f x %.1f" % ((CELL[0] - w) / 2, CELL[1] / 2 - h / 2, w, h))


if __name__ == "__main__":
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else sys.argv[1:]
    if args[0] == "maps":
        maps(args[1])
    elif args[0] == "render":
        render(args[1], (args[2] if len(args) > 2 else "gold,platinum,black").split(","), int(args[3]) if len(args) > 3 else 100, int(args[4]) if len(args) > 4 else 400)
    elif args[0] == "sheet":
        sheet(args[1], args[2] if len(args) > 2 else os.path.join(HERE, "..", "..", "imports", "ui_pack", "cards", "cards.png"))
