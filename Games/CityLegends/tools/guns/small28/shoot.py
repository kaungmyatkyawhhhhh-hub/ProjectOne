"""Pictures: clay (to judge the shape), the four check views, the phone photo on a table, the weapon-bar picture."""
import bpy, math, bake
from mathutils import Vector as V, Matrix
from shape import b


def size(L):
    P = [V(c) for o in L for c in o.bound_box]; lo = V([min(p[k] for p in P) for k in range(3)]); hi = V([max(p[k] for p in P) for k in range(3)]); return (lo + hi) / 2, hi - lo


def cam(at, to, lens=50, up=None, ortho=0, roll=0):
    s = bpy.context.scene; c = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', c); s.collection.objects.link(o); o.location = at; o.matrix_world = Matrix.Translation(V(at)) @ (V(to) - V(at)).to_track_quat('-Z', 'Y').to_matrix().to_4x4() @ Matrix.Rotation(math.radians(roll), 4, 'Z'); c.lens = lens; c.clip_end = 5000
    if ortho: c.type = 'ORTHO'; c.ortho_scale = ortho
    s.camera = o; return o


def area(at, to, size, watt, col=(1, 1, 1)):
    l = bpy.data.lights.new('l', 'AREA'); l.size = size; l.energy = watt; l.color = col; o = bpy.data.objects.new('l', l); bpy.context.scene.collection.objects.link(o); o.matrix_world = Matrix.Translation(V(at)) @ (V(to) - V(at)).to_track_quat('-Z', 'Y').to_matrix().to_4x4(); return o


def world(col, k):
    w = bpy.data.worlds.new('w'); w.use_nodes = True; n = next(x for x in w.node_tree.nodes if x.type == 'BACKGROUND'); n.inputs[0].default_value = (*col, 1); n.inputs[1].default_value = k; bpy.context.scene.world = w


def render(path, w, h, samples=64, clear=False, look='None'):
    s = bpy.context.scene; bake.gpu(); s.cycles.samples = samples; s.cycles.use_denoising = True; s.render.resolution_x, s.render.resolution_y = w, h; s.render.film_transparent = clear; s.view_settings.view_transform = 'Filmic' if look != 'None' else 'Standard'
    try: s.view_settings.look = look
    except TypeError: pass
    s.render.image_settings.file_format = 'JPEG' if path.endswith('jpg') else 'PNG'; s.render.image_settings.color_mode = 'RGBA' if clear else 'RGB'; s.render.image_settings.quality = 93; s.render.filepath = path; bpy.ops.render.render(write_still=True)


def studio(L):
    c, d = size(L); r = max(d); world((.55, .58, .64), .55); area(c + V((-r * 1.2, r * .5, r * 1.5)), c, r * .9, r * r * 24); area(c + V((r * 1.3, r * .8, r * .7)), c, r * .5, r * r * 12, (1, .93, .85)); area(c + V((0, -r * 1.4, r * .5)), c, r * .5, r * r * 8, (.85, .92, 1)); return c, r


SIDES = dict(side=(-1, 0, 0), right=(1, 0, 0), front=(0, 0, -1), back=(0, 0, 1), top=(0, 1, .001), threequarter=(-.62, .34, -.72), threequarter2=(.62, .30, .55))


def views(L, folder, name, samples=48, only=None):
    c, r = studio(L)
    for k, d in SIDES.items():
        if only and k not in only: continue
        e = b(*d).normalized(); flat = 'three' not in k; cam(c + e * r * 2.6, c, 62 if not flat else 50, ortho=max(max(size(L)[1][1], size(L)[1][0]) * 1.12, size(L)[1][2] * 1.12 * 1200 / 860) if flat else 0); q = bpy.context.scene.camera; q.matrix_world = q.matrix_world @ Matrix.Rotation(math.radians(90 if k == 'top' else 0), 4, 'Z'); render(f'{folder}/{name}_{k}.png', 1200, 860, samples)


def clay(L, folder):
    views(L, folder, 'shape', 12, ('side', 'right', 'threequarter', 'threequarter2'))


def wipe():
    for o in list(bpy.data.objects):
        if o.type in ('LIGHT', 'CAMERA') or o.name.startswith('table'): bpy.data.objects.remove(o)


V_SIDE = [-1]


def desk(x, kind='wood', weave=62., folds=0):
    """A table top (or cloth) the tool lies on, at x = the side it touches."""
    import look, shape
    bpy.ops.mesh.primitive_plane_add(size=160, location=(x, 0, 0), rotation=(0, -math.pi / 2, 0)); o = bpy.context.object; o.name = 'table'; bpy.ops.object.transform_apply(location=False); m = bpy.data.materials.new('table'); g = look.G(m)
    if kind == 'wood':
        w = g.noise(.55, 5, (1, .10, 1.2), .6, seed=3); ring = g.math('PINGPONG', g.mul(w, 7.), .5); f = g.noise(6, 4, (1, .05, 1), seed=8); p = g.ramp(g.noise(9, 2, (1, .04, 1), seed=2), .62, .72); c = g.mix(g.mul(ring, 1.3), (.52, .285, .145), (.43, .222, .105)); c = g.mix(g.mul(g.ramp(f, .3, .7), .3), c, (.36, .18, .085)); c = g.mix(g.mul(p, .28), c, (.09, .045, .022)); g.done(c, g.add(.24, g.mul(f, .16)), 0., g.add(g.mul(p, -.003), g.mul(f, .0016)), bev=0)
    else:      # woven cloth
        x_ = g.xyz(); q = lambda v: g.math('ABSOLUTE', g.math('SINE', g.mul(v, weave))); h = g.math('MAXIMUM', q(x_[1]), g.mul(q(x_[2]), .92)); c = g.mix(h, [v * .35 for v in kind], kind); c = g.mix(g.ramp(g.noise(.5, 4), .35, .7, 0., .35), c, [v * .5 for v in kind]); g.done(c, .9, 0., g.add(g.mul(h, .02), g.mul(g.noise(.16, 2), 1.4)), bev=0)
    if folds:      # worn cloth never lies flat: real wrinkles, high enough to throw a shadow
        from mathutils import noise as N; bpy.context.view_layer.objects.active = o; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.subdivide(number_cuts=99); bpy.ops.mesh.subdivide(number_cuts=3); bpy.ops.object.mode_set(mode='OBJECT')
        for v in o.data.vertices:
            q = V((v.co.y * .045 + 3, v.co.z * .10, 1.)); w = max(0, 1 - abs(N.noise(q + V((0, N.noise(q * 1.5) * .4, 0)))) * 1.6) ** 2.5; v.co.x += V_SIDE[0] * .75 * (w - 1) * folds + V_SIDE[0] * .12 * N.noise(q * 4.)
        for p in o.data.polygons: p.use_smooth = True
    o.data.materials.append(m); return o


def table(L, folder, T, file='photo.png', samples=128):
    """The phone photo from above, flash on, as the reference photo is taken."""
    wipe(); c, d = size(L); V_ = T.VIEW; V_SIDE[0] = V_.get('side', -1); x = V_.get('lies', c.x + d.x / 2 - .05); x = x if V_.get('side', -1) < 0 else c.x - (x - c.x); desk(x, V_.get('desk', 'wood'), V_.get('weave', 62.), V_.get('folds', 0)); world((.75, .82, 1.), V_.get('room', .25)); up = V_.get('dist', 31.)
    f = V_.get('side', -1); at = c + V((f * up, 0, 0)); o = cam(at, c + V((0, 0, 0)), V_.get('lens', 40)); o.matrix_world = Matrix.Translation(at) @ Matrix(((0, 0, f, 0), (f, 0, 0, 0), (0, 1, 0, 0), (0, 0, 0, 1))) @ Matrix.Rotation(math.radians(V_.get('roll', 1.5)), 4, 'Z')
    o.data.dof.use_dof = True; o.data.dof.focus_distance = up - 1; o.data.dof.aperture_fstop = 9
    area(at + V((0, 1.0, 4.5)), c, .9, V_.get('flash', 260), (1, .97, .92)); area(c + V((f * 60, 45, 55)), c, 45, V_.get('window', 9000), (1, .93, .84)); V_.get('sun') and area(c + V((f * 90, 55, 70)), c, 1.6, V_['sun'] * 1e5, (1, .95, .86)); area(c + V((f * 45, -60, 10)), c, 25, 1600, (.8, .9, 1)); render(f'{folder}/{file}', *V_.get('px', (1240, 884)), samples, look=V_.get('look', 'Medium High Contrast')); wipe()


def icon(L, folder, name, T):
    """The weapon bar picture: from the side, muzzle to the right as today's, no background."""
    wipe(); c, d = size(L); r = max(d); world((.6, .65, .75), .7); area(c + V((r * 1.2, r * .8, r * 1.6)), c, r * .9, r * r * 34); area(c + V((r * 1.6, -r * 1.2, r * .1)), c, r * .5, r * r * 16, (1, .9, .78)); area(c + V((-r, 0, r * .8)), c, r * .5, r * r * 20, (.8, .9, 1)); e = V((1, .24, .20)).normalized(); cam(c + e * r * 3, c, 70, ortho=r * 1.06); render(f'{folder}/{name}_icon.png', 512, 512, 96, clear=True); wipe()
