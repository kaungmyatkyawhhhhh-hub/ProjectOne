# Run inside Blender (exec), OUT must be set: ortho front + back renders of the visible body on magenta,
# framed like the paintover (height 10.6 + head), for side-by-side comparison.
import bpy, math, os
sc = bpy.data.scenes['GYMARC_Body']
cam = bpy.data.objects.get('CmpCam')
if cam is None:
    cam = bpy.data.objects.new('CmpCam', bpy.data.cameras.new('CmpCam')); sc.collection.objects.link(cam)
cam.data.type = 'ORTHO'; cam.data.ortho_scale = 14.5
sc.camera = cam
r = sc.render; r.resolution_x, r.resolution_y = 1024, 1024; r.film_transparent = True
KEEP = globals().get('KEEP') or ('V8_body', 'V8_briefs', 'SDF_head', 'SDF_hand_L', 'SDF_hand_R', 'SDF_foot_L', 'SDF_foot_R', 'CmpCam', 'CmpKey', 'CmpFill')
for o in sc.objects:
    o.hide_render = o.name not in KEEP
try: r.engine = 'BLENDER_EEVEE_NEXT'
except TypeError:
    try: r.engine = 'BLENDER_EEVEE'
    except TypeError: pass
w = sc.world or bpy.data.worlds.new('W'); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == 'BACKGROUND'); bg.inputs[0].default_value = (.45, .42, .40, 1); bg.inputs[1].default_value = .8
sc.view_settings.view_transform = 'Standard'
for nm, rot, loc, en in (('CmpKey', (math.radians(55), 0, math.radians(-25)), (-6, -14, 16), 4.0),
                         ('CmpFill', (math.radians(70), 0, math.radians(150)), (6, 14, 12), 1.6)):
    L = bpy.data.objects.get(nm)
    if L is None:
        L = bpy.data.objects.new(nm, bpy.data.lights.new(nm, 'SUN')); sc.collection.objects.link(L)
    L.data.energy = en; L.rotation_euler = rot; L.location = loc
outs = []
VIEWS = globals().get('VIEWS', (('front', 0, 0), ('back', 180, 0)))
for view, ang, elev in VIEWS:
    a = math.radians(ang)
    e = math.radians(elev)
    cam.location = (30 * math.sin(a) * math.cos(e), -30 * math.cos(a) * math.cos(e), 5.4 + 30 * math.sin(e)); cam.rotation_euler = (math.radians(90) - e, 0, a)
    k = bpy.data.objects['CmpKey']; k.rotation_euler = (math.radians(55), 0, math.radians(-25 + ang))
    f = bpy.data.objects['CmpFill']; f.rotation_euler = (math.radians(70), 0, math.radians(150 + ang))
    r.filepath = os.path.join(OUT, f'_cmp_{view}.png'); bpy.ops.render.render(write_still=True); outs.append(r.filepath)
print(outs)
