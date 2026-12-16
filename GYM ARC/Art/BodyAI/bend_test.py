# blender -b -P bend_test.py -- STAGEDIR OUTPNG : right arm (elbow 100 deg) + right leg (knee 100 deg) bent, to see fins at the joints
import bpy, sys, os, json, mathutils, math
a = sys.argv[sys.argv.index('--') + 1:]; D, out = a[0], a[1]
J = json.load(open(os.path.join(D, 'joints.json')))['r15']
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def imp(n):
    bpy.ops.wm.obj_import(filepath=os.path.join(D, n + '_lo.obj'), forward_axis='NEGATIVE_Z', up_axis='Y'); o = bpy.context.selected_objects[0]
    for p in o.data.polygons: p.use_smooth = True
    return o
def bend(names, joint, ang):
    x, y, z = J[joint]; piv = mathutils.Vector((x, z, y))
    R = mathutils.Matrix.Translation(piv) @ mathutils.Matrix.Rotation(math.radians(ang), 4, 'X') @ mathutils.Matrix.Translation(-piv)
    for n in names: o = bpy.data.objects[n]; o.matrix_world = R @ o.matrix_world
for n in ['RightUpperArm', 'RightLowerArm', 'RightHand', 'RightUpperLeg', 'RightLowerLeg', 'RightFoot', 'UpperTorso', 'LowerTorso']: imp(n).name = n
bend(['RightLowerArm', 'RightHand'], 'RightElbow', 100)
bend(['RightLowerLeg', 'RightFoot'], 'RightKnee', -100)
eng = [i.identifier for i in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items]
sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in eng else eng[0]; sc.render.resolution_x, sc.render.resolution_y = 700, 700
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (.25, .25, .28, 1)
for d, e in (((-1, -1, 2), 3), ((1, -.5, 1), 1.5), ((0, 1, 1), 2)):
    l = bpy.data.lights.new('l', 'SUN'); l.energy = e; lo = bpy.data.objects.new('l', l); sc.collection.objects.link(lo)
    lo.rotation_euler = mathutils.Vector(d).to_track_quat('Z', 'Y').to_euler()
cam = bpy.data.cameras.new('c'); co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
cam.type = 'ORTHO'
for name, d, tgt, sz in (('arm', (1, .3, .2), 'RightElbow', 3.0), ('leg', (1, .3, .2), 'RightKnee', 3.0)):
    x, y, z = J[tgt]; c = mathutils.Vector((x, z, y)); cam.ortho_scale = sz
    v = mathutils.Vector(d).normalized(); co.location = c + v * 12; co.rotation_euler = (-v).to_track_quat('-Z', 'Y').to_euler()
    sc.render.filepath = out + '_' + name + '.png'; bpy.ops.render.render(write_still=True)
