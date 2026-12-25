# blender -b --factory-startup -P scene_v19.py -- out.png line|back|close:<Skin>|hand:<Skin> [stage] | layout   (three people on body v19 in the dark outfit)
import bpy,sys,os,math,json,numpy as np
from mathutils import Vector,Matrix
H=os.path.dirname(os.path.abspath(__file__));A=sys.argv[sys.argv.index('--')+1:];LAD=H+'/../../BodyAI/r54_sculpt3/v19/ladder/'
src=open(H+'/../scene.py',encoding='utf-8').read();pre,post=src.split("K=('Inferno'",1);exec(pre.replace("H=os.path.dirname(os.path.abspath(__file__))","pass").replace("{H}/kit/","{H}/kit/"))
q=np.load(H+'/stock_real_uv.npz')
def ladder(st):
    n=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=LAD+'Body_s%02d.glb'%st);J=json.load(open(LAD+'tab_s%02d.json'%st));o={o.name.split('_',1)[1].split('.')[0]:o for o in set(bpy.data.objects)-n if o.type=='MESH'}
    e,j=J['ext'],J['joints'];sh=lambda p,a:np.array([-j[p][a][0]*e[p][0],j[p][a][2]*e[p][2],j[p][a][1]*e[p][1]]);t=st/25;C={}
    ank=.0547*J['foot']*5.3;wa=(.602+(.6188-.602)*t)*5.3;hx={1:.0964,8:.1016,12:.1046,16:.1076,25:.1148}.get(st,.1)*5.3
    C['UpperTorso']=np.array([0,0,wa])-sh('UpperTorso','Waist')
    for s,g in(('Left',1),('Right',-1)):
        S_=C['UpperTorso']+sh('UpperTorso','Shoulder')*[-g,1,1] if g>0 else C['UpperTorso']+sh('UpperTorso','Shoulder')
        C[s+'UpperArm']=S_-sh(s+'UpperArm','Shoulder');E=C[s+'UpperArm']+sh(s+'UpperArm','Elbow');C[s+'LowerArm']=E-sh(s+'LowerArm','Elbow');C[s+'W']=C[s+'LowerArm']+sh(s+'LowerArm','Wrist')
        a=np.array([g*hx,0,ank]);C[s+'LowerLeg']=a-sh(s+'LowerLeg','Ankle');K=C[s+'LowerLeg']+sh(s+'LowerLeg','Knee');C[s+'UpperLeg']=K-sh(s+'UpperLeg','Knee');hp=C[s+'UpperLeg']+sh(s+'UpperLeg','Hip');C[s+'A']=a
    C['LowerTorso']=np.array([0,0,hp[2]-.086]);return o,C,J
if A[1]=='layout':
    o,C,J=ladder(25);D={}
    for n in('UpperArm','LowerArm'):
        m=o['Left'+n].data;m.calc_loop_triangles();P=np.array([v.co for v in m.vertices]);P=np.array([o['Left'+n].matrix_world@Vector(p) for p in P]);T=np.array([t.vertices[:] for t in m.loop_triangles]);L=np.array([t.loops[:] for t in m.loop_triangles])
        D[n+'_P']=P[T]+C['Left'+n];D[n+'_UV']=np.array([d.uv[:] for d in m.uv_layers[0].data])[L];D[n+'_N']=np.array([c.vector for c in m.corner_normals])[L];print(n,D[n+'_P'].min((0,1)).round(2),D[n+'_P'].max((0,1)).round(2),'wrist',C['LeftW'].round(2))
    np.savez(H+'/arms25.npz',**D);sys.exit()
def shade(m):   # the body's own soft shade sits in its points, as in the game
    nt=m.node_tree;b=next(n for n in nt.nodes if n.type=='BSDF_PRINCIPLED');s=b.inputs['Base Color'];v=N(nt,'ShaderNodeVertexColor');v.layer_name='Color';x=N(nt,'ShaderNodeMix',data_type='RGBA');x.blend_type='MULTIPLY';x.inputs[0].default_value=1;I=[i for i in x.inputs if i.type=='RGBA']
    if s.links:nt.links.new(s.links[0].from_socket,I[0])
    else:I[0].default_value=s.default_value
    nt.links.new(v.outputs[0],I[1]);nt.links.new(next(i for i in x.outputs if i.type=='RGBA'),s);return m
def person(k,X,hc,seed,st):
    o,C,J=ladder(st);T=o['UpperTorso'];top=max(v.co.z for v in T.data.vertices)+C['UpperTorso'][2] if 0 else C['UpperTorso'][2]+J['ext']['UpperTorso'][1]/2;w=J['ext']['UpperTorso'][0]/2;kz=J['ext']['UpperTorso'][1]/2.94
    tk=shade(tank(X,w/1.75,kz,top-5.54*kz));nt=tk.node_tree
    for n in nt.nodes:
        if n.type=='BSDF_PRINCIPLED' and not n.inputs['Base Color'].links and n.inputs['Base Color'].default_value[0]<.6:n.inputs['Base Color'].default_value=(.085,.086,.092,1)
        if n.type=='MIX':
            for i in n.inputs:
                if i.type=='RGBA' and not i.links and abs(i.default_value[0]-.55)<.02:i.default_value=(.085,.086,.092,1)
    pants=shade(plain('pants',(.016,.016,.018),.8,40))
    for n,ob in o.items():
        ob.matrix_world=Matrix.Translation(Vector(C[n])+Vector((X,0,0)))@ob.matrix_world;s=n.replace('Left','').replace('Right','');ob.data.materials.clear()
        ob.data.materials.append(tk if n=='UpperTorso' else worn(k,s) if 'Arm' in n else pants)
    for s,g in(('Left',1),('Right',-1)):
        for n,kk in(('Hand',J['hand']),('Foot',J['foot'])):
            w=('P_' if g>0 else 'N_')+n;P,U=q[w+'_P'].copy()*[g,1,1],q[w+'_UV'];P,U=(P,U) if g>0 else (P[:,::-1],U[:,::-1]);c=(P.reshape(-1,3).max(0)+P.reshape(-1,3).min(0))/2;E=np.ptp(P.reshape(-1,3),axis=0);P=P-c
            sz=np.array(dict(Hand=(.7508,.7687,.9878),Foot=(.7983,1.1959,.4665))[n])*1.36*kk;P=P/E*sz
            if n=='Hand':a=math.radians(J['wrist_turn']);R=np.array([[math.cos(a),-math.sin(a),0],[math.sin(a),math.cos(a),0],[0,0,1]]);P=P@R.T+C['LeftW']+[.055*1.36*kk,0,-.129*1.36*kk]
            else:P=P+[C['LeftA'][0],-.096*1.36*kk,sz[2]/2]
            if g<0:P,U=P[:,::-1]*[-1,1,1],U[:,::-1]
            v,inv=np.unique(np.round(P.reshape(-1,3),4),axis=0,return_inverse=True);me=bpy.data.meshes.new(s+n);me.from_pydata(v.tolist(),[],inv.reshape(-1,3).tolist());me.uv_layers.new().data.foreach_set('uv',U.ravel());ob=bpy.data.objects.new(s+n,me);sc.collection.objects.link(ob);ob.location.x=X;ob.data.materials.append(worn(k,'Stock'+('Right' if g>0 else 'Left')+('Arm' if n=='Hand' else n)));[setattr(p,'use_smooth',True) for p in me.polygons];bpy.context.view_layer.objects.active=ob;ob.select_set(True);bpy.ops.object.shade_auto_smooth(angle=math.radians(50));ob.select_set(False)
    before=set(bpy.data.objects);hair(X,hc,seed);head(X)
    for ob in set(bpy.data.objects)-before:ob.location=(X+(ob.location.x-X)*.92,(ob.location.y)*.92-.10,5.3+(ob.location.z-5.48)*.92);ob.scale=[v*.92 for v in ob.scale]
post="K=('Inferno'"+post
exec(post)
