"""sheet.py: the one-page design (plan to scale, elevations, pieces, colours, lights, budget) -> sheet/gems_sheet.png, kit/ and room/ get a copy.   python sheet.py <folder with view.py's pictures>"""
import json, os, sys, shutil
from PIL import Image, ImageDraw, ImageFont
D = os.path.dirname(os.path.abspath(__file__)); IN = sys.argv[1]; L = json.load(open(os.path.join(D, 'layout.json'))); F = lambda s, b=0: ImageFont.truetype('C:/Windows/Fonts/%s.ttf' % ('segoeuib' if b else 'segoeui'), s)
W, H = 3000, 2250; im = Image.new('RGB', (W, H), (250, 249, 246)); d = ImageDraw.Draw(im); K = (40, 40, 44); G = (120, 120, 124); R_ = (176, 40, 40)
def t(x, y, s, z=22, b=0, c=K, a='la'): d.text((x, y), s, font=F(z, b), fill=c, anchor=a)
t(50, 30, 'MYANMA GEMS MUSEUM AND GEMS MART, ground floor: inside for the game (24 Dec 2026)', 44, 1); t(50, 90, '3 studs = 1 m. Sizes read from the dated photos listed in the vault note. Red = made up or changed for the game, no photo.', 24, 0, G)
# plan
S = 11.; ox, oy = 60 + 42.4 * S + 20, 1290; P = lambda x, z: (ox - x * S, oy - (z + 41.2) * S + 60)
def rect(x0, z0, x1, z1, **k): a, b = P(x0, z0), P(x1, z1); d.rectangle((min(a[0], b[0]), min(a[1], b[1]), max(a[0], b[0]), max(a[1], b[1])), **k)
t(60, 140, 'PLAN', 28, 1); rect(-42.4, -14, 42.4, 62, fill=(190, 212, 202)); rect(0, -39.6, 42.4, -15, fill=(150, 138, 136))
for s in (-1, 1): rect(s * 25.6, -9.6, s * 28.4, 58, fill=(206, 188, 180))
for a, b in ((-9.6, -6.8), (17.7, 20.3), (42.6, 45.2)): rect(-25.6, a, 25.6, b, fill=(206, 188, 180))
rect(-42.4, -14, 42.4, 62, outline=K, width=7); rect(0, -39.6, 42.4, -15, outline=K, width=7); rect(5.3, -15.4, 11.8, -13.6, fill=(255, 255, 255)); rect(30.8, -15.4, 37.3, -13.6, fill=(255, 255, 255)); rect(19, -40.4, 29, -38.9, fill=(255, 255, 255)); rect(13.8, -15.5, 28.8, -14.4, fill=(150, 30, 40))
import math
O = [(-6.25, 4), (-6.25, -2.3), (-4.55, -4), (4.55, -4), (6.25, -2.3), (6.25, 4), (4.5, 4), (4.5, -1.5), (3.8, -2.3), (-3.8, -2.3), (-4.5, -1.5), (-4.5, 4)]
for i, (x, z, y) in enumerate(L['stalls']):
    c, s = math.cos(math.radians(y)), math.sin(math.radians(y)); d.polygon([P(x + a * c + b * s, z - a * s + b * c) for a, b in O], fill=(104, 76, 56), outline=K); q = P(x + 1.2 * s, z + 1.2 * c); t(*q, str(i + 1), 22, 1, K, 'mm')
for x, z in L['columns']: rect(x - 1.5, z - 1.5, x + 1.5, z + 1.5, fill=(240, 232, 208), outline=(142, 82, 56), width=4)
for x, z in L['mosaic']: p = P(x, z); d.ellipse((p[0] - 15, p[1] - 15, p[0] + 15, p[1] + 15), fill=(176, 208, 196), outline=(97, 43, 43), width=4)
p = P(*L['show']); d.ellipse((p[0] - 38, p[1] - 38, p[0] + 38, p[1] + 38), outline=R_, width=5); t(p[0], p[1], 'Heart', 20, 1, R_, 'mm')
for x, z in L['stools']: p = P(x, z); d.ellipse((p[0] - 6, p[1] - 6, p[0] + 6, p[1] + 6), fill=(178, 46, 104))
for x, y, z, r, b in L['lights']: p = P(x, z); d.ellipse((p[0] - 10, p[1] - 10, p[0] + 10, p[1] + 10), fill=(255, 214, 60), outline=K, width=2)
rect(3.2, -34.8, 6, -28, fill=(150, 72, 50), outline=R_, width=3); rect(36.4, -34.8, 39.2, -28, fill=(150, 72, 50), outline=R_, width=3); q = P(4.6, -26.6); t(*q, 'shop', 20, 0, R_, 'mm'); q = P(37.8, -26.6); t(*q, 'VIP', 20, 0, R_, 'mm')
a, b = P(42.4, 64.5), P(-42.4, 64.5); d.line((*a, *b), fill=G, width=2); t((a[0] + b[0]) / 2, a[1] - 14, '84.8 studs = 28.3 m', 20, 0, G, 'mm'); q = P(-24, -27); t(q[0], q[1], 'closed part', 20, 0, G, 'mm'); q = P(24, -44); t(*q, 'street door 10 studs (3.3 m), east', 20, 0, G, 'mm'); q = P(-24, -36); t(q[0], q[1], 'yellow dots: the 8 lights', 20, 0, G, 'mm'); q = P(-24, -32); t(q[0], q[1], '1-12: stalls that can be robbed', 20, 0, G, 'mm')
# elevations
def view(n, x, y, w, cap, box=None):
    i = Image.open(os.path.join(IN, n + '.png')).convert('RGB'); i = i.crop(box) if box else i; h = int(i.height * w / i.width); i = i.resize((w, h), Image.LANCZOS); im.paste(i, (x, y)); d.rectangle((x, y, x + w, y + h), outline=(200, 200, 200)); t(x + 4, y + h + 6, cap, 22); return h
t(1080, 140, 'ELEVATIONS (drawn from the model, all to scale)', 28, 1)
view('mural_wall', 1080, 184, 1860, 'Lobby, wall to the hall (photo Jul 2024): mural 15 x 12.4 studs (5.0 x 4.1 m), doors 6.5 x 8.4, lattice bays, mosaic columns 2.6 across, room 13.2 high (4.4 m). The painting is our own, same subject.')
view('stall_front', 1080, 850, 900, 'Stall front (photos Jul 2024, Jun 2026): 12.5 wide, counter 3.05 high (wood 2.0 + glass 1.05), frame at 6.6 to 7.1 (2.4 m)'); view('stall_side', 2020, 850, 900, 'Stall side: 8 deep, counter depth 1.7, cut corners 1.7')
view('col_front', 1080, 1490, 250, 'Column 3 x 3, h 12'); view('mos_front', 1350, 1490, 250, 'Lobby column'); view('room_threequarter', 1620, 1490, 760, 'Whole inside, ceiling off')
# colours
t(2410, 1490, 'COLOURS (from the photos, sRGB)', 26, 1)
for i, (n, c) in enumerate((('floor green', (129, 157, 145)), ('floor band', (161, 157, 154)), ('lobby granite', (76, 68, 68)), ('hall wall', (171, 179, 164)), ('wood trim', (107, 70, 47)), ('counter ribs', (36, 34, 21)), ('ceiling tile', (200, 202, 200)), ('lit panel', (194, 185, 155)), ('mosaic', (139, 176, 177)), ('lobby wall', (166, 197, 186)), ('plank ceiling', (45, 23, 18)), ('board frame', (139, 83, 73)), ('gold letters', (155, 147, 95)), ('stool', (141, 51, 93)))):
    x, y = 2410 + (i % 2) * 280, 1530 + (i // 2) * 44; d.rectangle((x, y, x + 40, y + 34), fill=c, outline=G); t(x + 50, y + 4, '%s %d,%d,%d' % ((n,) + c), 18)
# pieces
use = dict(StallBody=12, SideGlass=12, CaseGlass=12, Tubes=12, StonesA=6, StonesB=6, Column=len(L['columns']), MosaicColumn=2, Stool=len(L['stools']), Statue=2, Tree=2); y = 1440; t(60, y, 'PIECES', 28, 1); y += 42; rows = []
for k in L['info'].values():
    for n, i in k.items():
        if not n.startswith('KitRef'): rows.append((n, use.get(n, 1), i['tris'], ' x '.join('%.1f' % v for v in i['size'])))
for j, (n, u, tr, sz) in enumerate(rows): x = 60 + (j // 13) * 490; yy = y + (j % 13) * 40; t(x, yy, n, 21, 1); t(x + 170, yy, 'x%d' % u, 21); t(x + 290, yy, '%d tris' % tr, 21, 0, K, 'ra'); t(x + 305, yy, sz, 19, 0, G)
y = 2060; t(60, y, 'BUDGET: %d triangles in the whole inside (limit 60,000); %d mesh parts, 5 pictures (one 1024, three 512, one 256); 8 small lights without shadows, the lit panels and tubes glow by themselves.' % (L['total'], sum(use.values()) + 1 + len(L['info']['Room']) - 2), 24, 1)
t(60, y + 40, 'Changed for the game: hall ceiling 12 studs (real about 10.5: the camera needs room), stall signs and shop names, the Legends Heart on its stand, the two desks (only seen on the lobby monitor), the closed front corner.', 24, 0, R_)
t(60, y + 76, 'Not built: the museum hall on the top floor (photos are not allowed there, none exists) and the big jade boulder (it stands outdoors between the two buildings, not inside).', 24, 0, R_)
os.makedirs(os.path.join(D, 'sheet'), exist_ok=True); o = os.path.join(D, 'sheet', 'gems_sheet.png'); im.save(o, optimize=True)
for k, v in (('kit', ('kit_front', 'kit_back', 'kit_side', 'kit_threequarter')), ('room', ('room_front', 'room_back', 'room_side', 'room_threequarter'))):
    im.resize((1500, 1125), Image.LANCZOS).save(os.path.join(D, k, 'gems_sheet.jpg'), quality=88)
    for n in v: i = Image.open(os.path.join(IN, n + '.png')).convert('RGB'); i.thumbnail((1280, 1280)); i.save(os.path.join(D, k, n + '.png'), optimize=True)
print('ok')
