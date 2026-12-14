# Run inside Blender (exec) after blender_stage_lineup.py (needs x, col, BASE): renders the lineup front/back/3-4.
import bpy, math
sc = bpy.data.scenes['GYMARC_Body']
for o in sc.objects: o.hide_render = True
cam = bpy.data.objects['CmpCam']; cam.data.ortho_scale = x + 1; cam.hide_render = False
r = sc.render; r.resolution_x, r.resolution_y = 1800, int(1800 * 11 / (x + 1)) + 60; r.film_transparent = True
try: r.engine = 'BLENDER_EEVEE_NEXT'
except TypeError: r.engine = 'BLENDER_EEVEE'
for o in col.objects: o.hide_render = False; o.hide_set(False)
for nm in ('CmpKey', 'CmpFill'): bpy.data.objects[nm].hide_render = False
outs = []
for view, ang, el in (('front', 0, 0), ('back', 180, 0), ('three4', -35, 15)):
    a = math.radians(ang); e = math.radians(el); cx = (x - 3) / 2
    cam.location = (cx + 40 * math.sin(a) * math.cos(e), -40 * math.cos(a) * math.cos(e), 4.8 + 40 * math.sin(e))
    cam.rotation_euler = (math.radians(90) - e, 0, a)
    bpy.data.objects['CmpKey'].rotation_euler = (math.radians(55), 0, math.radians(-25 + ang))
    bpy.data.objects['CmpFill'].rotation_euler = (math.radians(70), 0, math.radians(150 + ang))
    r.filepath = BASE + rf'\stages_v9_{view}.png'; bpy.ops.render.render(write_still=True); outs.append(r.filepath)
print(outs)
