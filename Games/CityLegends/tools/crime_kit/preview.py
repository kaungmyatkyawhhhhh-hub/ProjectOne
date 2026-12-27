"""Preview pictures in Blender (EEVEE), back faces hidden like in Roblox."""
import bpy, math, os
from mathutils import Vector as V
B = lambda p: V((p[0], -p[2], p[1]))      # Roblox -> Blender axes


def lin(c): return tuple(((x / 255 + .055) / 1.055) ** 2.4 if x > 10 else x / 255 / 12.92 for x in c)


def load(parts, mod):
    sc = bpy.context.scene
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    glow = getattr(mod, 'GLOW', ()); C = getattr(mod, 'COLOR', {}); look = getattr(mod, 'LOOK', {})
    for m in parts:
        me = bpy.data.meshes.new(m.name); v = [B(p) for t in m.T for p in t[0]]; me.from_pydata(v, [], [(i, i + 1, i + 2) for i in range(0, len(v), 3)])
        a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'CORNER'); k = C.get(m.name, (255, 255, 255)); i = 0; N = []
        for t in m.T:
            for n, c in zip(t[1], t[2]): a.data[i].color = (*lin([x * y / 255 for x, y in zip(c, k)]), 1); N.append(B(n)); i += 1
        me.use_auto_smooth = True; me.normals_split_custom_set(N)
        for p in me.polygons: p.use_smooth = True
        o = bpy.data.objects.new(m.name, me); sc.collection.objects.link(o)
        mt = bpy.data.materials.new(m.name); mt.use_nodes = True; mt.use_backface_culling = True; nt = mt.node_tree
        b = next(n for n in nt.nodes if n.type == 'BSDF_PRINCIPLED'); q = nt.nodes.new('ShaderNodeVertexColor'); q.layer_name = 'Col'
        nt.links.new(q.outputs[0], b.inputs['Base Color']); r, me_ = look.get(m.name, (.6, 0)); b.inputs['Roughness'].default_value = r; b.inputs['Metallic'].default_value = me_
        if m.name in glow: nt.links.new(q.outputs[0], b.inputs['Emission']); b.inputs['Emission Strength'].default_value = glow[m.name] if isinstance(glow, dict) else 1.5
        me.materials.append(mt)
    return sc


def area(loc, to, size, e, col=(1, 1, 1)):
    l = bpy.data.lights.new('a', 'AREA'); l.energy = e; l.size = size; l.color = col; o = bpy.data.objects.new('a', l); bpy.context.scene.collection.objects.link(o)
    o.location = B(loc); o.rotation_euler = (B(to) - B(loc)).to_track_quat('-Z', 'Y').to_euler()


def point(loc, e, col=(1, 1, 1), size=.5):
    l = bpy.data.lights.new('p', 'POINT'); l.energy = e; l.color = col; l.shadow_soft_size = size; l.use_shadow = False
    o = bpy.data.objects.new('p', l); bpy.context.scene.collection.objects.link(o); o.location = B(loc)


def shots(G, parts, mod, D, opt):
    sc = load(parts, mod); sc.render.engine = 'BLENDER_EEVEE'; sc.eevee.taa_render_samples = 16; sc.view_settings.view_transform = 'Standard'
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); c, s = mod.WORLD; bg.inputs[0].default_value = (*c, 1); bg.inputs[1].default_value = s
    mod.lights(area, point); cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co; cam.clip_start = getattr(mod, "NEAR", .02); cam.clip_end = getattr(mod, "FAR", 500)
    sel = [o[5:].split(',') for o in opt if o.startswith('only=')]
    for name, eye, at, fov, ortho, hide, size in mod.VIEWS:
        if sel and name not in sel[0]: continue
        sc.render.resolution_x, sc.render.resolution_y = size; co.location = B(eye); d = B(at) - B(eye)
        co.rotation_euler = d.to_track_quat('-Z', 'Y').to_euler(); cam.type = 'ORTHO' if ortho else 'PERSP'; cam.ortho_scale = ortho or 1; cam.angle = math.radians(fov or 60)
        for o in sc.objects:
            if o.type == 'MESH': o.hide_render = o.name in hide
        sc.render.filepath = os.path.join(D, '%s_%s.png' % (G, name)); bpy.ops.render.render(write_still=True); print('SHOT', name)
