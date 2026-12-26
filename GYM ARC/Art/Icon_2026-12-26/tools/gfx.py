# blender -b --factory-startup -P gfx.py -- <shot> <out.png> [scale] [samples]   : body v19 posed by IK, real plates and bar, for key art
import bpy,sys,os,math,json,random,numpy as np
from mathutils import Vector as V,Matrix as M
A=sys.argv[sys.argv.index('--')+1:];HERE=os.path.dirname(os.path.abspath(__file__));ART='C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/';LAD=ART+'BodyAI/r54_sculpt3/v19/ladder/'
bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;SKIN=(.80,.40,.17);STK=np.load(ART+'BodySkins/v19/stock_real_uv.npz')
lin=lambda h:tuple((lambda c:((c+.055)/1.055)**2.4 if c>.04 else c/12.92)(int(h[i:i+2],16)/255) for i in(1,3,5))
def bs(m):return next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
def mat(n,c,r=.5,met=0,em=0):
    m=bpy.data.materials.new(n);m.use_nodes=True;b=bs(m);b.inputs['Base Color'].default_value=(*c,1);b.inputs['Roughness'].default_value=r;b.inputs['Metallic'].default_value=met
    if em:b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=em
    return m
def shade(m,p=1.):   # the body's baked soft shade times the colour
    nt=m.node_tree;b=bs(m);v=nt.nodes.new('ShaderNodeVertexColor');v.layer_name='Color';g=nt.nodes.new('ShaderNodeGamma');g.inputs[1].default_value=p;nt.links.new(v.outputs[0],g.inputs[0]);x=nt.nodes.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1;I=[i for i in x.inputs if i.type=='RGBA'];s=b.inputs['Base Color']
    if s.links:nt.links.new(s.links[0].from_socket,I[0])
    else:I[0].default_value=s.default_value
    nt.links.new(g.outputs[0],I[1]);nt.links.new(next(i for i in x.outputs if i.type=='RGBA'),s);return m
def smo(ob):bpy.context.view_layer.objects.active=ob;ob.select_set(True);bpy.ops.object.shade_auto_smooth(angle=math.radians(50));ob.select_set(False)
def frame(a,h):a=a.normalized();h=(h-a*h.dot(a)).normalized();return M((a,h,a.cross(h))).transposed()
def ik(S,W,l1,l2,pole):
    d=W-S;L=min(d.length,(l1+l2)*.999);u=d.normalized();x=(l1*l1-l2*l2+L*L)/(2*L);h=math.sqrt(max(l1*l1-x*x,1e-6));p=(pole-u*pole.dot(u)).normalized();return S+u*x+p*h,S+u*L
def stock():   # the plain stock body: parts in place, joints from their boxes; neck at 5.3
    q=np.load(ART+'BodySkins/kit/stock.npz');o={}
    for n in('UpperArm','LowerArm','Hand','LowerLeg','Foot'):o['Left'+n]=q[n+'_P'];o['Right'+n]=q[n+'_P'][:,::-1]*[-1,1,1]
    v=[];F={};c=0
    for L in open(__import__('os').path.expanduser('~/Downloads/robloxian2.obj')):
        if L.startswith('v '):v.append([float(x) for x in L.split()[1:4]])
        elif L[0] in 'go':c=int(L.split()[1].replace('Robloxian2export',''))
        elif L.startswith('f '):t=[int(x.split('/')[0])-1 for x in L.split()[1:]];[F.setdefault(c,[]).append((t[0],t[i],t[i+1])) for i in range(1,len(t)-1)]
    v=np.array(v)-[0,32.346,-250.05]
    for i,n in{1:'RightUpperLeg',4:'LeftUpperLeg',13:'LowerTorso',14:'UpperTorso'}.items():o[n]=np.stack([v[:,0],v[:,2],v[:,1]],-1)[np.array(F[i])]
    if o['LeftUpperLeg'][...,0].mean()<0:o['LeftUpperLeg'],o['RightUpperLeg']=o['RightUpperLeg'],o['LeftUpperLeg']
    f=5.3/3.96;out={};B={}
    for n,P in o.items():
        P=P*f;vv,inv=np.unique(np.round(P.reshape(-1,3),4),axis=0,return_inverse=True);me=bpy.data.meshes.new(n);me.from_pydata(vv.tolist(),[],inv.reshape(-1,3).tolist());me.validate();ca=me.color_attributes.new('Color','FLOAT_COLOR','POINT');ca.data.foreach_set('color',[1.]*4*len(me.vertices));ob=bpy.data.objects.new(n,me);sc.collection.objects.link(ob);out[n]=ob;B[n]=(vv.min(0),vv.max(0))
    Q={}
    for s,g in(('Left',1),('Right',-1)):
        b=lambda n:(B[s+n][0]+B[s+n][1])/2;u,l,h=B[s+'UpperArm'],B[s+'LowerArm'],B[s+'Hand'];ax=b('UpperArm')[0];sh=V((ax-g*.12,0,u[1][2]-.42));el=V((b('LowerArm')[0],0,(u[0][2]+l[1][2])/2));wr=V((b('Hand')[0],0,(l[0][2]+h[1][2])/2));ul,ll,ft=B[s+'UpperLeg'],B[s+'LowerLeg'],B[s+'Foot'];lx=b('LowerLeg')[0]
        Q[s]=(sh,el,wr,V((b('UpperLeg')[0],0,ul[1][2]-.15)),V((lx,0,(ul[0][2]+ll[1][2])/2)),V((lx,0,(ll[0][2]+ft[1][2])/2)))
    return out,Q,B
def person(st,loc=(0,0,0),yaw=0,face='grit',hc=(.085,.036,.014),hands=None,pole=None,feet=None,knee=None,lean=0,side=0,hyaw=0,hpit=0,hroll=0,drop=0,top=(.085,.086,.092),wide=None,seed=4,k=None,hs=1.,bald=False):
    """hands[s]=wrist target, body units before scaling, x mirrored for Right; s in L,R"""
    R=bpy.data.objects.new('root',None);sc.collection.objects.link(R);k=k or 1+.3*st/25/.785;X={}
    if st:
        old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=LAD+'Body_s%02d.glb'%max(st,1));J=json.load(open(LAD+'tab_s%02d.json'%max(st,1)));o={x.name.split('_',1)[1].split('.')[0]:x for x in set(bpy.data.objects)-old if x.type=='MESH'}
        e,j=J['ext'],J['joints'];sh=lambda p,a:V((-j[p][a][0]*e[p][0],j[p][a][2]*e[p][2],j[p][a][1]*e[p][1]));t=st/25;C={}
        ank=.0547*J['foot']*5.3;wa=(.602+.0168*t)*5.3;hx=np.interp(st,(1,8,12,16,25),(.0964,.1016,.1046,.1076,.1148))*5.3;Q={}
        C['UpperTorso']=V((0,0,wa))-sh('UpperTorso','Waist');q=sh('UpperTorso','Shoulder')
        for s,g in(('Left',1),('Right',-1)):
            S=C['UpperTorso']+V((abs(q.x)*g,q.y,q.z));C[s+'UpperArm']=S-sh(s+'UpperArm','Shoulder');E=C[s+'UpperArm']+sh(s+'UpperArm','Elbow');C[s+'LowerArm']=E-sh(s+'LowerArm','Elbow');W=C[s+'LowerArm']+sh(s+'LowerArm','Wrist')
            a=V((g*hx,0,ank));C[s+'LowerLeg']=a-sh(s+'LowerLeg','Ankle');K=C[s+'LowerLeg']+sh(s+'LowerLeg','Knee');C[s+'UpperLeg']=K-sh(s+'UpperLeg','Knee');P=C[s+'UpperLeg']+sh(s+'UpperLeg','Hip');Q[s]=(S,E,W,P,K,a)
        C['LowerTorso']=V((0,0,Q['Left'][3].z-.086));X={}
    else:o,Q,B=stock();wa=float(B['UpperTorso'][0][2]);hx=Q['Left'][5].x;ank=Q['Left'][5].z;tz=float(B['UpperTorso'][1][2]);w=float(B['UpperTorso'][1][0]);kz=(tz-wa)/2.94
    D=M.Translation((0,0,-drop));wp=V((0,0,wa));T=D@M.Translation(wp)@M.Rotation(math.radians(side),4,'Y')@M.Rotation(math.radians(lean),4,'X')@M.Translation(-wp);X['UpperTorso']=T;X['LowerTorso']=D@M.Translation(wp)@M.Rotation(math.radians(lean*.35),4,'X')@M.Translation(-wp)
    for s,g in(('Left',1),('Right',-1)):
        S,E,W,P,Kn,An=Q[s];mir=V((g,1,1));c=s[0]
        def limb(a0,b0,c0,tr,tgt,pol,h0):
            S1=tr@a0;l1,l2=(b0-a0).length,(c0-b0).length;b1,c1=ik(S1,tgt,l1,l2,pol);h=(b1-S1).cross(-pol);F1=frame(b1-S1,h)@frame(b0-a0,h0).transposed();F2=frame(c1-b1,h)@frame(c0-b0,h0).transposed()
            return M.Translation(S1)@F1.to_4x4()@M.Translation(-a0),M.Translation(b1)@F2.to_4x4()@M.Translation(-b0)
        if hands and hands.get(c):
            po=V((pole or {}).get(c,(.4,1,-.3)));po=V((po.x*g,po.y,po.z));ta=V(hands[c]);ta=V((ta.x*g,ta.y,ta.z));X[s+'UpperArm'],X[s+'LowerArm']=limb(S,E,W,T,ta,po,V((-1,0,0)))
        else:X[s+'UpperArm']=X[s+'LowerArm']=T
        X[s+'Hand']=X[s+'LowerArm']
        fx=(feet or {}).get(c)or(hx,0);ft=V((fx[0]*g,fx[1],ank+(fx[2] if len(fx)>2 else 0)));kp=V((knee or {}).get(c,(.25,-1,0)));kp=V((kp.x*g,kp.y,kp.z));X[s+'UpperLeg'],X[s+'LowerLeg']=limb(P,Kn,An,D,ft,kp,V((1,0,0)));X[s+'Foot']=M.Translation(ft)@M.Rotation(math.radians(g*(fx[3] if len(fx)>3 else 8)),4,'Z')@M.Translation(-An)
    skin=shade(mat('skin',SKIN,.42),1.5);pants=shade(mat('pants',(.020,.020,.024),.6),1.4);shoe=mat('shoe',(.012,.012,.014),.4)
    if st:w=e['UpperTorso'][0]/2;kz=e['UpperTorso'][1]/2.94;tz=C['UpperTorso'].z+e['UpperTorso'][1]/2
    tk=mat('tank',top,.62);nt=tk.node_tree;b=bs(tk);tc=nt.nodes.new('ShaderNodeTexCoord');sp=nt.nodes.new('ShaderNodeSeparateXYZ');nt.links.new(tc.outputs['Object'],sp.inputs[0])
    def mm(op,a,b_=0):
        n=nt.nodes.new('ShaderNodeMath');n.operation=op;[nt.links.new(z,n.inputs[i]) if hasattr(z,'node') else setattr(n.inputs[i],'default_value',z) for i,z in enumerate((a,b_))];return n.outputs[0]
    ax=mm('DIVIDE',mm('ABSOLUTE',sp.outputs[0]),w/1.75);zz=mm('DIVIDE',mm('SUBTRACT',sp.outputs[2],tz-5.54*kz),kz);ne=mm('ADD',4.80,mm('MULTIPLY',mm('POWER',mm('DIVIDE',ax,.56),3.),.62));cl=mm('MULTIPLY',mm('LESS_THAN',zz,ne),mm('LESS_THAN',ax,mm('ADD',.98,mm('MULTIPLY',mm('MAXIMUM',mm('SUBTRACT',5.0,zz),0),2.2))));mx=nt.nodes.new('ShaderNodeMix');mx.data_type='RGBA';I=[i for i in mx.inputs if i.type=='RGBA'];I[0].default_value=(*SKIN,1);I[1].default_value=(*top,1);nt.links.new(cl,mx.inputs[0]);nt.links.new(next(i for i in mx.outputs if i.type=='RGBA'),b.inputs['Base Color']);shade(tk,1.5)
    for n,ob in o.items():
        st and ob.data.transform(M.Translation(C[n])@ob.matrix_world);ob.matrix_world=M();ob.data.materials.clear()
        if n=='UpperTorso':
            me=ob.data;ca=me.color_attributes.new('CLOTH','FLOAT_COLOR','POINT');vv=np.empty(len(me.vertices)*3,np.float32);me.vertices.foreach_get('co',vv);vv=vv.reshape(-1,3);ax=np.abs(vv[:,0])/(w/1.75);zz=(vv[:,2]-(tz-5.54*kz))/kz;ne=4.86+(ax/.62)**2.6*.55;ar=1.02+2.2*np.maximum(4.95-zz,0);f=np.clip((ne-zz)/.03+.5,0,1)*np.clip((ar-ax)/.03+.5,0,1);ca.data.foreach_set('color',np.repeat(f,4).astype(np.float32));ob.data.materials.append(tk)
        else:ob.data.materials.append(skin if 'Arm' in n or 'Hand' in n else shoe if 'Foot' in n else pants)
        ob.parent=R;ob.matrix_parent_inverse=M();ob.matrix_basis=X[n];[setattr(p,'use_smooth',True) for p in ob.data.polygons];st or smo(ob)
    for s,g in(('Left',1),('Right',-1)) if st else ():
        for n,kk in(('Hand',J['hand']),('Foot',J['foot'])):
            P=STK[('P_' if g>0 else 'N_')+n+'_P'].copy()*[g,1,1];P=P if g>0 else P[:,::-1];c=(P.reshape(-1,3).max(0)+P.reshape(-1,3).min(0))/2;E_=np.ptp(P.reshape(-1,3),axis=0);sz=np.array(dict(Hand=(.7508,.7687,.9878),Foot=(.7983,1.1959,.4665))[n])*1.36*kk;P=(P-c)/E_*sz
            if n=='Hand':a=math.radians(J['wrist_turn']);r_=np.array([[math.cos(a),-math.sin(a),0],[math.sin(a),math.cos(a),0],[0,0,1]]);P=P@r_.T+np.array(Q['Left'][2])+[.055*1.36*kk,0,-.129*1.36*kk]
            else:P=P+[Q['Left'][5].x,-.096*1.36*kk,sz[2]/2]
            if g<0:P=P[:,::-1]*[-1,1,1]
            vv,inv=np.unique(np.round(P.reshape(-1,3),4),axis=0,return_inverse=True);me=bpy.data.meshes.new(s+n);me.from_pydata(vv.tolist(),[],inv.reshape(-1,3).tolist());ob=bpy.data.objects.new(s+n,me);sc.collection.objects.link(ob);ob.data.materials.append(mat('hand',SKIN,.42) if n=='Hand' else shoe);[setattr(p,'use_smooth',True) for p in me.polygons];bpy.context.view_layer.objects.active=ob;ob.select_set(True);bpy.ops.object.shade_auto_smooth(angle=math.radians(50));ob.select_set(False);ob.parent=R;ob.matrix_basis=X[s+n]
    HM=T@M.Translation((0,-.10,5.3))@M.Rotation(math.radians(hyaw),4,'Z')@M.Rotation(math.radians(hpit),4,'X')@M.Rotation(math.radians(hroll),4,'Y')@M.Scale(1.38*hs/k,4)
    def H(ob,m,loc,rot=(0,0,0),sc_=(1,1,1)):ob.data.materials.append(m);ob.parent=R;ob.matrix_basis=HM@M.LocRotScale(V(loc),__import__('mathutils').Euler(rot),V(sc_));bpy.context.view_layer.objects.active=ob;ob.select_set(True);bpy.ops.object.shade_smooth();ob.select_set(False)
    bpy.ops.mesh.primitive_cube_add(size=1);h=bpy.context.object;h.scale=(1.12,1.12,1.12);bpy.ops.object.transform_apply(scale=True);mo=h.modifiers.new('b','BEVEL');mo.width=.24;mo.segments=8;hm=mat('head',SKIN,.42);nt=hm.node_tree;tc=nt.nodes.new('ShaderNodeTexCoord');sp=nt.nodes.new('ShaderNodeSeparateXYZ');nt.links.new(tc.outputs['Object'],sp.inputs[0]);cb=nt.nodes.new('ShaderNodeCombineXYZ');im=nt.nodes.new('ShaderNodeTexImage');im.image=bpy.data.images.load(HERE+'/face_%s.png'%face);im.extension='CLIP'
    def ma(op,a,b_):n=nt.nodes.new('ShaderNodeMath');n.operation=op;[nt.links.new(z,n.inputs[i]) if hasattr(z,'node') else setattr(n.inputs[i],'default_value',z) for i,z in enumerate((a,b_))];return n.outputs[0]
    nt.links.new(ma('ADD',ma('DIVIDE',sp.outputs[0],1.12),.5),cb.inputs[0]);nt.links.new(ma('ADD',ma('DIVIDE',sp.outputs[2],1.12),.5),cb.inputs[1]);nt.links.new(cb.outputs[0],im.inputs[0]);mx=nt.nodes.new('ShaderNodeMix');mx.data_type='RGBA';I=[i for i in mx.inputs if i.type=='RGBA'];I[0].default_value=(*SKIN,1);nt.links.new(im.outputs[0],I[1]);nt.links.new(ma('MULTIPLY',im.outputs[1],ma('LESS_THAN',sp.outputs[1],-.2)),mx.inputs[0]);nt.links.new(next(i for i in mx.outputs if i.type=='RGBA'),bs(hm).inputs['Base Color']);H(h,hm,(0,0,.56))
    if bald:R.scale=(k,)*3;R.location=loc;R.rotation_euler=(0,0,math.radians(yaw));return R,k
    hr=mat('hair',hc,.42);rn=random.Random(seed)
    for dim,l in(((1.22,1.16,.40),(0,.05,1.07)),((1.21,.46,.92),(0,.38,.78))):
        bpy.ops.mesh.primitive_cube_add(size=1);h=bpy.context.object;h.scale=dim;bpy.ops.object.transform_apply(scale=True);mo=h.modifiers.new('b','BEVEL');mo.width=.17;mo.segments=5;H(h,hr,l)
    def lock(p,d,L,w_):bpy.ops.mesh.primitive_cone_add(vertices=14,radius1=w_,radius2=w_*.12,depth=L);h=bpy.context.object;mo=h.modifiers.new('s','SUBSURF');mo.levels=mo.render_levels=2;u=V(d).normalized();H(h,hr,V(p)+u*L*.35,u.to_track_quat('Z','Y').to_euler())
    for i in range(8):x=-.5+i*.143;lock((x,-.50,1.12),(.35+.2*rn.random(),-.35,-1),.50+.12*rn.random(),.15)
    for i in range(24):a=i/24*2*math.pi;r_=.2+.3*rn.random();lock((math.cos(a)*r_*1.1,math.sin(a)*r_,1.18),(math.cos(a)*.9+.4,math.sin(a)*.7-.2,.35),.46,.18)
    for g in(-1,1):
        for i in range(3):lock((g*.58,-.28+.22*i,1.0),(g*.12,-.1,-1),.5,.13)
    R.scale=(k,)*3;R.location=loc;R.rotation_euler=(0,0,math.radians(yaw));return R,k
PL={}
def plate(col,x,dia=2.05,thick=1.,par=None,w=100,kind='GymArcPlate'):
    n=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=ART+f'Plates/mesh/{kind}_{w}.glb');ob=next(x_ for x_ in set(bpy.data.objects)-n if x_.type=='MESH');ob.rotation_mode='XYZ';ob.data.transform(ob.matrix_world);ob.matrix_world=M();ob.scale=(dia*thick,dia,dia);ob.location=(x,0,0);ob.data.materials.clear();m=mat('pl',lin(col) if isinstance(col,str) else col,.28);bs(m).inputs['Coat Weight'].default_value=.6;ob.data.materials.append(m);ob.parent=par;return ob
def bar(loc,rot=(0,0,0),L=7.,cols=(),dia=2.1,thick=1.6,grip=2.6,r=.10,scale=1.):
    P=bpy.data.objects.new('bar',None);sc.collection.objects.link(P);st=mat('steel',(.62,.64,.68),.22,1);
    def cyl(r_,L_,x):bpy.ops.mesh.primitive_cylinder_add(radius=r_,depth=L_,vertices=48,location=(x,0,0),rotation=(0,math.pi/2,0));h=bpy.context.object;h.data.materials.append(st);h.parent=P;bpy.ops.object.shade_auto_smooth(angle=.6)
    cyl(r,L,0)
    for g in(-1,1):
        cyl(r*2.3,.16,g*grip);cyl(r*1.6,L/2-grip,g*(L/2+grip)/2);x=grip+.12
        for c in cols:t=.0833*dia*thick;plate(c,g*(x+t/2),dia,thick,P);x+=t+.015
        cyl(r*2.4,.2,g*(x+.12))
    P.location=loc;P.rotation_euler=rot;P.scale=(scale,)*3;return P
def lamp(loc,to,e,s,c):l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=c;o=bpy.data.objects.new('l',l);sc.collection.objects.link(o);o.location=loc;o.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler()
def cam(loc,to,lens,wh,roll=0):
    cd=bpy.data.cameras.new('c');c=bpy.data.objects.new('c',cd);sc.collection.objects.link(c);sc.camera=c;cd.lens=lens;c.location=loc;c.rotation_euler=((V(to)-V(loc)).to_track_quat('-Z','Y').to_matrix().to_4x4()@M.Rotation(math.radians(roll),4,'Z')).to_euler();sc.render.resolution_x,sc.render.resolution_y=wh
def light(cz=4,key=950,rim=1500,rc=(1,.86,.55),bg=(.30,.62,1.)):
    lamp((-6,-10,11),(0,0,cz),key,5,(1,.96,.9));lamp((8,-8,5),(0,0,cz),key*.32,6,(.80,.9,1));lamp((-7,7,8),(0,0,cz),rim,3,rc);lamp((7,7,8),(0,0,cz),rim,3,rc)
    w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;b=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');b.inputs[0].default_value=(*bg,1);b.inputs[1].default_value=.55
exec(open(HERE+'/shots.py',encoding='utf-8').read());SH[A[0]]()
f=float(A[2]) if len(A)>2 else .5;r=sc.render;r.resolution_percentage=int(100*f);r.engine='CYCLES';sc.cycles.samples=int(A[3]) if len(A)>3 else 32;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard';r.film_transparent=True;r.filepath=os.path.abspath(A[1]);r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA'
p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices();[setattr(x,'use',x.type!='CPU') for x in p.devices];sc.cycles.device='GPU';bpy.ops.render.render(write_still=True);print('DONE',A[0])
