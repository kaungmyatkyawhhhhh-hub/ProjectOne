# GYM ARC town fill kit (14 Dec, owner: fill the lots left by the moved worlds + grow the skate park onto the beach).
# Late-night premium look: charcoal concrete, dark oak, matte black steel, one amber accent. Low-poly, flat shaded.
# Run in Blender: builds every prop at the origin of its own slot (x = 60 * i), exports TownFillKit.glb next to this file.
# Object names are "<Prop>__<Material group>"; Studio regroups them into one Model per prop (see README.md).
# Units: 1 Blender unit = 1 Roblox stud. Blender (x, y, z) = Roblox (x, -z, y).
import bpy, bmesh, math, os, json
from mathutils import Vector

OUT = os.path.dirname(os.path.abspath(__file__)) if "__file__" in dir() else r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\TownFill"
OUT = r"C:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\TownFill"

for c in list(bpy.data.collections):
    if c.name == "TownFillKit":
        for o in list(c.objects): bpy.data.objects.remove(o, do_unlink=True)
        bpy.data.collections.remove(c)
col = bpy.data.collections.new("TownFillKit"); bpy.context.scene.collection.children.link(col)

PAL = {
    "Concrete": (0.20, 0.21, 0.22), "Steel": (0.03, 0.03, 0.035), "Oak": (0.25, 0.15, 0.08), "Amber": (1.0, 0.6, 0.25),
    "Paint": (0.04, 0.04, 0.05), "Glass": (0.05, 0.06, 0.07), "Light": (1.0, 0.95, 0.85), "Tail": (0.6, 0.05, 0.04),
    "Line": (0.75, 0.72, 0.66), "Leaf": (0.06, 0.16, 0.08), "Bark": (0.15, 0.09, 0.05), "Soil": (0.08, 0.06, 0.05),
    "Coping": (0.45, 0.46, 0.48),
}
def mat(name):
    m = bpy.data.materials.get("TF_" + name) or bpy.data.materials.new("TF_" + name)
    m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs[0].default_value = (*PAL[name], 1)
    return m

class Prop:
    def __init__(self, name, slot):
        self.name, self.ox, self.bms = name, slot * 60.0, {}
    def bm(self, g):
        if g not in self.bms: self.bms[g] = bmesh.new()
        return self.bms[g]
    def v(self, b, x, y, z):  # roblox coords relative to the prop origin
        return b.verts.new((x + self.ox, -z, y))
    def box(self, g, x0, x1, y0, y1, z0, z1):
        b = self.bm(g)
        vs = [self.v(b, x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
        f = lambda i, j, k: vs[i * 4 + j * 2 + k]
        for q in [(f(0,0,0), f(0,0,1), f(0,1,1), f(0,1,0)), (f(1,0,0), f(1,1,0), f(1,1,1), f(1,0,1)),
                  (f(0,0,0), f(1,0,0), f(1,0,1), f(0,0,1)), (f(0,1,0), f(0,1,1), f(1,1,1), f(1,1,0)),
                  (f(0,0,0), f(0,1,0), f(1,1,0), f(1,0,0)), (f(0,0,1), f(1,0,1), f(1,1,1), f(0,1,1))]:
            b.faces.new(q)
    def prism(self, g, cx, cz, r, y0, y1, n=8, r1=None, rot=0.0):
        """n-sided tube / cone along Y (closed)."""
        r1 = r if r1 is None else r1
        b = self.bm(g)
        lo = [self.v(b, cx + r * math.cos(rot + 2 * math.pi * i / n), y0, cz + r * math.sin(rot + 2 * math.pi * i / n)) for i in range(n)]
        hi = [self.v(b, cx + r1 * math.cos(rot + 2 * math.pi * i / n), y1, cz + r1 * math.sin(rot + 2 * math.pi * i / n)) for i in range(n)]
        for i in range(n):
            j = (i + 1) % n
            b.faces.new((lo[i], lo[j], hi[j], hi[i]))
        b.faces.new(list(reversed(lo))); b.faces.new(hi)
    def cylx(self, g, x0, x1, cy, cz, r, n=8):
        """n-sided cylinder along X (wheels, rails)."""
        b = self.bm(g)
        a = [self.v(b, x0, cy + r * math.cos(2 * math.pi * i / n), cz + r * math.sin(2 * math.pi * i / n)) for i in range(n)]
        c = [self.v(b, x1, cy + r * math.cos(2 * math.pi * i / n), cz + r * math.sin(2 * math.pi * i / n)) for i in range(n)]
        for i in range(n):
            j = (i + 1) % n
            b.faces.new((a[i], a[j], c[j], c[i]))
        b.faces.new(list(reversed(a))); b.faces.new(c)
    def cylz(self, g, z0, z1, cx, cy, r, n=8):
        b = self.bm(g)
        a = [self.v(b, cx + r * math.cos(2 * math.pi * i / n), cy + r * math.sin(2 * math.pi * i / n), z0) for i in range(n)]
        c = [self.v(b, cx + r * math.cos(2 * math.pi * i / n), cy + r * math.sin(2 * math.pi * i / n), z1) for i in range(n)]
        for i in range(n):
            j = (i + 1) % n
            b.faces.new((a[i], c[i], c[j], a[j]))
        b.faces.new(a); b.faces.new(list(reversed(c)))
    def poly(self, g, pts_bottom, pts_top):
        """closed solid from a bottom and top loop (same count)."""
        b = self.bm(g)
        lo = [self.v(b, *p) for p in pts_bottom]; hi = [self.v(b, *p) for p in pts_top]
        n = len(lo)
        for i in range(n):
            j = (i + 1) % n
            b.faces.new((lo[i], lo[j], hi[j], hi[i]))
        b.faces.new(list(reversed(lo))); b.faces.new(hi)
    def finish(self):
        objs = []
        for g, b in self.bms.items():
            bmesh.ops.remove_doubles(b, verts=b.verts, dist=1e-4)
            bmesh.ops.recalc_face_normals(b, faces=b.faces)
            bmesh.ops.triangulate(b, faces=b.faces)
            me = bpy.data.meshes.new(self.name + "__" + g); b.to_mesh(me); b.free()
            ob = bpy.data.objects.new(self.name + "__" + g, me); col.objects.link(ob)
            ob.data.materials.append(mat(g)); objs.append(ob)
        return objs

props, slots = [], {}
def new(name):
    p = Prop(name, len(props)); props.append(p); slots[name] = p.ox; return p

# ---------- CAR (sedan, 9 x 4.4, paint recoloured per car in Studio) ----------
p = new("Car")
p.poly("Paint", [(-4.5, 0.7, -2.2), (4.5, 0.7, -2.2), (4.5, 0.7, 2.2), (-4.5, 0.7, 2.2)],
                [(-4.3, 2.1, -2.1), (4.3, 2.1, -2.1), (4.3, 2.1, 2.1), (-4.3, 2.1, 2.1)])          # body
p.poly("Paint", [(-4.35, 2.1, -2.1), (4.35, 2.1, -2.1), (4.35, 2.1, 2.1), (-4.35, 2.1, 2.1)],
                [(-4.1, 2.25, -2.0), (4.2, 2.25, -2.0), (4.2, 2.25, 2.0), (-4.1, 2.25, 2.0)])        # shoulder
p.poly("Glass", [(-2.5, 2.25, -1.85), (1.9, 2.25, -1.85), (1.9, 2.25, 1.85), (-2.5, 2.25, 1.85)],
                [(-1.9, 3.35, -1.55), (0.9, 3.35, -1.55), (0.9, 3.35, 1.55), (-1.9, 3.35, 1.55)])     # cabin glass
p.poly("Paint", [(-1.85, 3.34, -1.5), (0.85, 3.34, -1.5), (0.85, 3.34, 1.5), (-1.85, 3.34, 1.5)],
                [(-1.75, 3.5, -1.4), (0.75, 3.5, -1.4), (0.75, 3.5, 1.4), (-1.75, 3.5, 1.4)])         # roof
for wx in (-2.8, 2.8):
    for wz in (-2.0, 2.0):
        p.cylz("Steel", wz - 0.3 if wz > 0 else wz - 0.3, wz + 0.3, wx, 0.75, 0.75, 8)
p.box("Steel", -4.6, -4.4, 0.7, 1.2, -2.1, 2.1); p.box("Steel", 4.4, 4.6, 0.7, 1.2, -2.1, 2.1)      # bumpers
p.box("Light", 4.31, 4.45, 1.5, 1.8, -1.9, -1.2); p.box("Light", 4.31, 4.45, 1.5, 1.8, 1.2, 1.9)
p.box("Tail", -4.45, -4.31, 1.5, 1.8, -1.9, -1.1); p.box("Tail", -4.45, -4.31, 1.5, 1.8, 1.1, 1.9)

# ---------- PARKING BAYS (a row of 6 bays, 6 wide x 11 deep, lines only) ----------
p = new("Bays")
for i in range(7):
    x = -18 + 6 * i
    p.box("Line", x - 0.15, x + 0.15, 0.0, 0.04, -5.5, 5.5)
p.box("Line", -18.15, 18.15, 0.0, 0.04, -5.5, -5.2)
for i in range(6):   # wheel stops
    x = -15 + 6 * i
    p.box("Concrete", x - 1.6, x + 1.6, 0.0, 0.35, -4.6, -4.2)

# ---------- STREET LAMP (black, amber head) ----------
p = new("Lamp")
p.prism("Steel", 0, 0, 0.7, 0.0, 0.4, 6)
p.prism("Steel", 0, 0, 0.22, 0.4, 12.0, 6, 0.16)
p.box("Steel", -0.15, 2.6, 11.6, 11.9, -0.15, 0.15)
p.box("Steel", 1.6, 3.2, 11.2, 11.7, -0.45, 0.45)
p.box("Amber", 1.7, 3.1, 11.1, 11.2, -0.35, 0.35)

# ---------- PLANTER + TREE ----------
p = new("Planter")
p.prism("Concrete", 0, 0, 2.6, 0.0, 1.6, 8, 2.6, rot=math.pi / 8)
p.prism("Soil", 0, 0, 2.3, 1.55, 1.7, 8, 2.3, rot=math.pi / 8)
p.prism("Oak", 0, 0, 2.8, 1.6, 1.85, 8, 2.8, rot=math.pi / 8)      # oak seat cap
p.prism("Bark", 0, 0, 0.35, 1.6, 7.0, 6, 0.25)
p.prism("Leaf", 0, 0, 2.6, 5.8, 8.6, 7, 1.6, rot=0.3)
p.prism("Leaf", 0.3, 0.2, 1.7, 8.5, 10.6, 6, 0.4, rot=0.9)

# ---------- BENCH (oak slats, black legs, 6 long) ----------
p = new("Bench")
for zz in (-0.55, 0.0, 0.55):
    p.box("Oak", -3.0, 3.0, 1.45, 1.65, zz - 0.22, zz + 0.22)
for xx in (-2.4, 2.4):
    p.box("Steel", xx - 0.15, xx + 0.15, 0.0, 1.45, -0.75, -0.55)
    p.box("Steel", xx - 0.15, xx + 0.15, 0.0, 1.45, 0.55, 0.75)
    p.box("Steel", xx - 0.15, xx + 0.15, 1.3, 1.45, -0.75, 0.75)

# ---------- SKATE BOWL (above-ground: a curved berm ring, 3 high, open on one side to walk in) ----------
p = new("Bowl")
n = 12; open_seg = 0
prof = [(5.0, 0.0), (6.4, 0.35), (7.4, 1.1), (8.0, 2.0), (8.3, 3.0), (9.6, 3.0), (9.8, 0.0)]  # (radius, height) inner toe -> outer foot
b = p.bm("Concrete")
for i in range(n):
    if i == open_seg: continue
    a0, a1 = 2 * math.pi * i / n, 2 * math.pi * (i + 1) / n
    L0 = [p.v(b, r * math.cos(a0), y, r * math.sin(a0)) for r, y in prof]
    L1 = [p.v(b, r * math.cos(a1), y, r * math.sin(a1)) for r, y in prof]
    m = len(prof)
    for k in range(m):
        j = (k + 1) % m
        b.faces.new((L0[k], L1[k], L1[j], L0[j]))
    if i == open_seg + 1: b.faces.new(list(reversed(L0)))
    if i == n - 1 or (i + 1) % n == open_seg: b.faces.new(L1)
for i in range(n):
    if i == open_seg: continue
    a0, a1 = 2 * math.pi * i / n, 2 * math.pi * (i + 1) / n
    pts = [(8.3 * math.cos(a0), 8.3 * math.sin(a0)), (8.3 * math.cos(a1), 8.3 * math.sin(a1))]
    (x0, z0), (x1, z1) = pts
    dx, dz = x1 - x0, z1 - z0; L = math.hypot(dx, dz); nx, nz = -dz / L * 0.2, dx / L * 0.2
    q = [(x0 - nx, z0 - nz), (x1 - nx, z1 - nz), (x1 + nx, z1 + nz), (x0 + nx, z0 + nz)]
    p.poly("Coping", [(x, 2.9, z) for x, z in q], [(x, 3.15, z) for x, z in q])

# ---------- QUARTER PIPE (10 wide, 4 high, deck on top) ----------
p = new("QuarterPipe")
W = 5.0; Rr = 4.0; segs = 5
b = p.bm("Concrete")
loop = []
for t in range(segs + 1):
    a = math.pi / 2 * t / segs          # 0 at the toe, 90 deg at the lip
    loop.append((-Rr + Rr * math.sin(a), Rr - Rr * math.cos(a)))
loop += [(2.5, Rr), (2.5, 0.0)]
front = [p.v(b, x, y, -W) for x, y in loop]; back = [p.v(b, x, y, W) for x, y in loop]
m = len(loop)
for i in range(m):
    j = (i + 1) % m
    b.faces.new((front[i], front[j], back[j], back[i]))
b.faces.new(list(reversed(front))); b.faces.new(back)
p.cylz("Coping", -W, W, 0.0, Rr, 0.2, 6)
p.box("Steel", 2.3, 2.5, Rr, Rr + 1.4, -W, W)     # back rail
p.box("Steel", 2.3, 2.5, 0.0, Rr + 1.4, -W, -W + 0.2); p.box("Steel", 2.3, 2.5, 0.0, Rr + 1.4, W - 0.2, W)

# ---------- FUNBOX (ramps both ends + a flat top with a rail) ----------
p = new("Funbox")
H = 1.6; L = 5.0; T = 3.0; Wd = 3.5
pts = [(-T - L, 0), (-T, H), (T, H), (T + L, 0)]
b = p.bm("Concrete")
f = [p.v(b, x, y, -Wd) for x, y in pts]; k = [p.v(b, x, y, Wd) for x, y in pts]
for i in range(4):
    j = (i + 1) % 4
    b.faces.new((f[i], f[j], k[j], k[i]))
b.faces.new(list(reversed(f))); b.faces.new(k)
p.box("Coping", -T - 0.1, -T + 0.1, H - 0.05, H + 0.1, -Wd, Wd); p.box("Coping", T - 0.1, T + 0.1, H - 0.05, H + 0.1, -Wd, Wd)
p.cylx("Steel", -T, T, H + 0.9, 0, 0.15, 6)
for xx in (-T + 0.4, T - 0.4):
    p.box("Steel", xx - 0.08, xx + 0.08, H, H + 0.9, -0.08, 0.08)

# ---------- GRIND RAIL (12 long) ----------
p = new("Rail")
p.cylx("Steel", -6, 6, 1.3, 0, 0.16, 6)
for xx in (-5, 0, 5):
    p.box("Steel", xx - 0.1, xx + 0.1, 0.0, 1.3, -0.1, 0.1)
    p.box("Steel", xx - 0.5, xx + 0.5, 0.0, 0.08, -0.4, 0.4)

# ---------- LEDGE (concrete block, steel edge) ----------
p = new("Ledge")
p.box("Concrete", -5, 5, 0, 1.4, -0.9, 0.9)
p.box("Coping", -5, 5, 1.35, 1.5, 0.75, 0.95)

# ---------- SKATE PAD EDGE (low black steel fence section, 12 long) ----------
p = new("Fence")
p.box("Steel", -6, 6, 2.6, 2.8, -0.06, 0.06); p.box("Steel", -6, 6, 0.4, 0.55, -0.06, 0.06)
for xx in (-6, -3, 0, 3, 6):
    p.box("Steel", xx - 0.09, xx + 0.09, 0.0, 2.8, -0.09, 0.09)
for i in range(24):
    xx = -5.75 + i * 0.5
    p.box("Steel", xx - 0.03, xx + 0.03, 0.55, 2.6, -0.03, 0.03)

objs = []
for pr in props: objs += pr.finish()
bpy.ops.object.select_all(action="DESELECT")
for o in objs: o.select_set(True)
path = os.path.join(OUT, "TownFillKit.glb")
bpy.ops.export_scene.gltf(filepath=path, use_selection=True, export_format="GLB", export_yup=True, export_apply=True)
json.dump(slots, open(os.path.join(OUT, "slots.json"), "w"), indent=1)
print(path, {pr.name: pr.ox for pr in props}, sum(len(o.data.polygons) for o in objs), "tris")
