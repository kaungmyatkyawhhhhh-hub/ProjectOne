"""blender -b --factory-startup --python dump_car.py -- <doors.fbx> <source.glb> <out.npz>
All parts of a car as plain triangles (metres, the file's axes: x = left, -y = front, z = up)."""
import bpy,sys,numpy as np
a=sys.argv[sys.argv.index('--')+1:]
def grab(o):
    me=o.data; me.calc_loop_triangles(); me.calc_normals_split()
    n=len(me.vertices); co=np.empty(n*3); me.vertices.foreach_get('co',co); M=np.array(o.matrix_world); co=co.reshape(-1,3)@M[:3,:3].T+M[:3,3]
    t=np.empty(len(me.loop_triangles)*3,int); me.loop_triangles.foreach_get('loops',t); vi=np.empty(len(me.loops),int); me.loops.foreach_get('vertex_index',vi)
    no=np.empty(len(me.loops)*3); me.loops.foreach_get('normal',no); no=no.reshape(-1,3)@np.linalg.inv(M[:3,:3]); no/=np.maximum(np.linalg.norm(no,axis=1,keepdims=True),1e-9)
    uv=np.zeros((len(me.loops),2))
    if me.uv_layers: b=np.empty(len(me.loops)*2); me.uv_layers[0].data.foreach_get('uv',b); uv=b.reshape(-1,2)
    return co[vi[t]].reshape(-1,3,3).astype(np.float32), no[t].reshape(-1,3,3).astype(np.float32), uv[t].reshape(-1,3,2).astype(np.float32)
out={}
for path,pre in ((a[0],'game/'),(a[1],'src/')):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if path.endswith('.fbx'): bpy.ops.import_scene.fbx(filepath=path)
    else: bpy.ops.import_scene.gltf(filepath=path)
    for o in bpy.data.objects:
        if o.type!='MESH': continue
        p,n,u=grab(o); k=pre+o.name+('' if pre=='game/' else ':'+(o.data.materials[0].name if o.data.materials else ''))
        out[k+'/p'],out[k+'/n'],out[k+'/uv']=p,n,u
np.savez_compressed(a[2],**out); print('ok',len(out)//3)
