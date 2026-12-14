# Run inside Blender (exec): loads sdf/v8_body.obj + v8_color.npy (vertex colour "Paint") + v8_briefs.obj
# into scene GYMARC_Body, hides older versions. BASE must be set by the caller.
import bpy, numpy as np, os
D = os.path.join(BASE, 'sdf')
sc = bpy.data.scenes['GYMARC_Body']
if bpy.context.window.scene != sc: bpy.context.window.scene = sc
for o in sc.objects:
    if o.name.startswith(('V7_', 'SDF_', 'V6', 'Hull', 'TPose')) and not o.name.endswith('_game'):
        o.hide_set(True); o.hide_render = True
    if o.name.startswith('V7_') : o.hide_set(True); o.hide_render = True
for nm in ('V8_body', 'V8_briefs'):
    if nm in bpy.data.objects: bpy.data.objects.remove(bpy.data.objects[nm])


def load(path, name):
    V, Fc = [], []
    for ln in open(path):
        if ln[0] == 'v': V.append(tuple(map(float, ln.split()[1:])))
        elif ln[0] == 'f': Fc.append(tuple(int(t) - 1 for t in ln.split()[1:]))
    me = bpy.data.meshes.new(name); me.from_pydata(V, [], Fc); me.update()
    me.shade_smooth() if hasattr(me, 'shade_smooth') else None
    ob = bpy.data.objects.new(name, me); sc.collection.objects.link(ob)
    return ob


body = load(os.path.join(D, 'v8_body.obj'), 'V8_body')
col = np.load(os.path.join(D, 'v8_color.npy'))
at = body.data.color_attributes.new('Paint', 'FLOAT_COLOR', 'POINT')
at.data.foreach_set('color', np.hstack([col, np.ones((len(col), 1), np.float32)]).ravel())
body.data.materials.append(bpy.data.materials['GA_SkinPaint'])
br = load(os.path.join(D, 'v8_briefs.obj'), 'V8_briefs')
br.data.materials.append(bpy.data.materials['GA_Shorts'])
for nm in ('SDF_head_game', 'SDF_handL_game', 'SDF_handR_game', 'SDF_footL_game', 'SDF_footR_game'):
    pass
print('V8 loaded', len(body.data.polygons), len(br.data.polygons))
