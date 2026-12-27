"""look.py: pictures of the plate in real daylight (Blender 3.6, Cycles). Two uses:
  blender -b --factory-startup --python tools/plates/kit/look.py -- gate <folder>            front, side, back, three-quarter of PlateKit5.glb
  blender -b --factory-startup --python tools/plates/kit/look.py -- job <folder> <job.json>  one picture as in a real photo (camera, light)"""
import bpy, json, math, os, sys
from mathutils import Vector as Vec, Matrix
A = sys.argv[sys.argv.index('--') + 1:]; mode, D = A[0], A[1]
HDR = os.path.join(bpy.utils.resource_path('LOCAL'), 'datafiles', 'studiolights', 'world')


def scene(hdr='city.exr', strength=1., turn=0., sun=None):
    sc = bpy.context.scene
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    sc.render.engine = 'CYCLES'; sc.cycles.samples = 64; sc.cycles.use_denoising = False; sc.cycles.device = 'CPU'; sc.view_settings.view_transform = 'Filmic' if False else 'Standard'
    w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; nt = w.node_tree; bg = next(n for n in nt.nodes if n.type == 'BACKGROUND'); bg.inputs[1].default_value = strength
    e = nt.nodes.new('ShaderNodeTexEnvironment'); e.image = bpy.data.images.load(os.path.join(HDR, hdr)); m = nt.nodes.new('ShaderNodeMapping'); c = nt.nodes.new('ShaderNodeTexCoord'); m.inputs['Rotation'].default_value = (0, 0, math.radians(turn))
    nt.links.new(c.outputs['Generated'], m.inputs[0]); nt.links.new(m.outputs[0], e.inputs[0]); nt.links.new(e.outputs[0], bg.inputs[0])
    if sun:
        l = bpy.data.lights.new('s', 'SUN'); l.energy = sun[0]; l.angle = math.radians(.6); l.color = (1, .96, .9); o = bpy.data.objects.new('s', l); sc.collection.objects.link(o); o.rotation_euler = (-Vec(sun[1])).to_track_quat('-Z', 'Y').to_euler()
    return sc


def camera(sc, eye, at, fov, size, roll=0.):
    c = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', c); sc.collection.objects.link(o); sc.camera = o; c.clip_start = .005; o.location = eye
    o.rotation_euler = ((Vec(at) - Vec(eye)).to_track_quat('-Z', 'Y').to_matrix() @ Matrix.Rotation(math.radians(roll), 3, 'Z')).to_euler(); c.angle = math.radians(fov); sc.render.resolution_x, sc.render.resolution_y = size; sc.render.resolution_percentage = 100


def shoot(sc, path): sc.render.filepath = path; bpy.ops.render.render(write_still=True)


def car(color, back=.0135, rough=.25, bump=True):
    """a piece of painted bodywork behind the plate"""
    bpy.ops.mesh.primitive_plane_add(size=1.6, location=(0, back, -.1), rotation=(math.pi / 2, 0, 0)); o = bpy.context.object; m = bpy.data.materials.new('car'); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*color, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Clearcoat'].default_value = 1.; o.data.materials.append(m)


if mode == 'gate':
    sc = scene('city.exr', 1.0, 40, (2.2, (.5, -.8, 1.)))
    sc.cycles.samples = 24                             # (evidence pictures; the PC is shared: start Blender with -t 2, below normal)
    bpy.ops.import_scene.gltf(filepath=D + '/PlateKit5.glb')
    for n, eye, at, fov, size in (('front', (0, -.95, -.1), (0, 0, -.1), 26, (900, 855)), ('side', (.7, -.12, 0), (.1, .02, 0), 20, (630, 350)), ('threequarter', (.30, -.27, .07), (.03, 0, -.006), 40, (1050, 600)), ('back', (-.4, .6, .2), (0, 0, -.1), 36, (630, 490))):
        camera(sc, eye, at, fov, size); shoot(sc, f'{D}/PlateKit5_{n}.png')
else:
    j = json.load(open(A[2])); sc = scene(j['hdr'], j.get('strength', 1), j.get('turn', 0), j.get('sun'))
    if j.get('car'): car(j['car'], rough=j.get('car_rough', .25))
    bpy.ops.import_scene.gltf(filepath=j['glb'])
    for m in bpy.data.materials:                       # (the third line is a flat picture in the game too)
        if m.name.startswith('Name'): m.blend_method = 'BLEND'
    sc.view_settings.exposure = j.get('exposure', 0); sc.cycles.samples = j.get('samples', 96)
    if 'pose' in j:                                    # (R, t of cv2.solvePnP in metres on the plate, focal length in pixels, middle of the photo)
        camera(sc, (0, -1, 0), (0, 0, 0), 30, j['size']); o = sc.camera; R, t = Matrix(j['pose'][0]), Vec(j['pose'][1]); C = Matrix(((1, 0, 0), (0, 0, -1), (0, 1, 0))) @ R.transposed(); eye = C @ -t
        o.matrix_world = Matrix.Translation(eye) @ (C @ Matrix(((1, 0, 0), (0, -1, 0), (0, 0, -1)))).to_4x4(); w, h = j['size']; o.data.sensor_fit = 'HORIZONTAL'; o.data.sensor_width = 36; o.data.lens = 36 * j['f'] / w
        o.data.shift_x = -(j['mid'][0] - w / 2) / w; o.data.shift_y = (j['mid'][1] - h / 2) / w
    else: camera(sc, j['eye'], j['at'], j['fov'], j['size'], j.get('roll', 0))
    shoot(sc, j['out'])
