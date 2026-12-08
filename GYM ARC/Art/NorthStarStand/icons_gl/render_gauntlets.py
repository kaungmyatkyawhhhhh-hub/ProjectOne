# GL-style icon: the North Star Gauntlets pair, from the real v2 meshes. Transparent render; bg + glow done in post.
import bpy, math, sys
from mathutils import Vector
M=r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarGauntlets\v2\mesh'
OUT=r'D:\ObsidianOne\Claude+Obsidian\GYM ARC\Art\NorthStarStand\icons_gl\gauntlets_raw.png'
args = sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
TILT = float(args[0]) if args else 180
for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
scn = bpy.context.scene
for s, x, rz, roll, y in (('L', -0.6, 90, 0, 0.2), ('R', 0.6, -90, 0, 0)):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=M+rf'\NSGauntlet{s}_v2.glb')
    new = [o for o in bpy.data.objects if o not in before]
    e = bpy.data.objects.new('G'+s, None); scn.collection.objects.link(e)
    for o in new:
        if o.name.startswith('NSG_Ref'): o.hide_render = True
        if o.parent is None: o.parent = e
    e.rotation_euler = (0, math.radians(TILT), 0)  # fingers up
    e.rotation_euler.rotate_axis('Z', math.radians(rz))
    e.location = (x, y, 0)
    e.rotation_euler.z += math.radians(-22 if s == 'L' else 22)  # turned toward each other
    e.rotation_euler.y += math.radians(roll)  # a V, like raised fists
cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); scn.collection.objects.link(cam); scn.camera = cam
cam.data.lens = 100
cam.location = (0, -9.5, 2.0); cam.rotation_euler = (math.radians(78), 0, 0)
def light(name, kind, loc, energy, col, size=1):
    l = bpy.data.objects.new(name, bpy.data.lights.new(name, kind)); scn.collection.objects.link(l)
    l.location = loc; l.data.energy = energy; l.data.color = col
    if kind == 'AREA': l.data.size = size
    l.rotation_euler = (Vector((0,0,0)) - Vector(loc)).to_track_quat('-Z','Y').to_euler()
light('Key','AREA',(-2,-4,3),900,(1,0.97,0.92),3)
light('Fill','AREA',(3,-3,0),250,(1,0.9,0.85),3)
light('RimL','AREA',(-3,2.5,1.5),900,(1,0.25,0.28),2)
light('RimR','AREA',(3,2.5,1.5),900,(1,0.25,0.28),2)
light('Top','AREA',(0,1,4),300,(1,0.85,0.5),2)
scn.render.engine = 'BLENDER_EEVEE'
scn.eevee.taa_render_samples = 64
scn.render.film_transparent = True
scn.render.resolution_x = scn.render.resolution_y = 1024
scn.view_settings.view_transform = 'Standard'
scn.render.filepath = OUT
bpy.ops.render.render(write_still=True)
print('wrote', OUT)
