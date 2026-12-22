# blender -b --factory-startup -P unwrap.py : clean texture layout for the live meshes (stands in for the bodies' own "Bare" layout) -> work/<part>.npz
import bpy,os,numpy as np,bmesh
H=os.path.dirname(os.path.abspath(__file__));os.makedirs(H+'/work',exist_ok=True)
PS={l.split(':')[0]:[np.array([float(x) for x in s.split(',')]) for s in l.split(':')[1:3]] for l in open(H+'/live/pos25.txt').read().strip().split('|')}
bpy.ops.wm.read_factory_settings(use_empty=True)
for n,(p,s) in PS.items():
    f=f'{H}/live/GS25_{n}.npz';mir=1
    if not os.path.exists(f): f=f"{H}/live/GS25_{n.replace('Left','#').replace('Right','Left').replace('#','Right')}.npz";mir=-1
    p=p-[0,.24*(n=='Head'),0];d=np.load(f);P=d['P']*s*[mir,1,1]+p;F=d['F'][:,::mir];me=bpy.data.meshes.new(n);me.from_pydata(np.stack([-P[:,0],P[:,2],P[:,1]],-1).tolist(),[],F.tolist())
    bm=bmesh.new();bm.from_mesh(me);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=2e-3);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bmesh.ops.triangulate(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    o=bpy.data.objects.new(n,me);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=.012);bpy.ops.object.mode_set(mode='OBJECT');o.select_set(False)
    V=np.array([v.co for v in me.vertices]);T=np.array([q.vertices[:] for q in me.polygons]);uv=np.zeros(len(me.loops)*2);me.uv_layers[0].data.foreach_get('uv',uv);NN=np.array([v.normal for v in me.vertices])
    np.savez(f'{H}/work/{n}.npz',V=V,T=T,uv=uv.reshape(-1,3,2),N=NN);print(n,len(V),len(T))
