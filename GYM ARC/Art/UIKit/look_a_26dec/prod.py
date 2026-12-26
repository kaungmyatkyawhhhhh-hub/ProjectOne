# real products, traced from Art/BossCorners/kit_sheet_gemini.png (panel 5: shaker with flip lid, big tub, meal box). 1 = the widest radius of the shaker's collar / tub
def lathe(rows,m,par=None,n=96,uv=False,name='L'):
    me=bpy.data.meshes.new(name);vs=[];fs=[]
    for r,z in rows:
        for i in range(n+1):a=math.radians(90)+2*math.pi*i/n;vs.append((r*math.cos(a),r*math.sin(a),z))
    for j in range(len(rows)-1):
        for i in range(n):a=j*(n+1)+i;fs.append((a,a+1,a+n+2,a+n+1))
    me.from_pydata(vs,[],fs);U=me.uv_layers.new();z0,z1=rows[0][1],rows[-1][1]
    for l in me.loops:v=vs[l.vertex_index];U.data[l.index].uv=((l.vertex_index%(n+1))/n,(v[2]-z0)/max(z1-z0,1e-6))
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);me.materials.append(m)
    for p in me.polygons:p.use_smooth=True
    bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.shade_auto_smooth(angle=.7);o.select_set(False);return o
def rnd(r0,z0,r1,z1,k=8):   # quarter round from (r0,z0) to (r1,z1), bulging outwards
    return [(r0+(r1-r0)*math.sin(t*math.pi/2/k),z0+(z1-z0)*(1-math.cos(t*math.pi/2/k))) for t in range(k+1)]
def rup(r0,z0,r1,z1,k=8):return [(r1+(r0-r1)*math.cos(t*math.pi/2/k),z0+(z1-z0)*math.sin(t*math.pi/2/k)) for t in range(k+1)]
def ribs(r,z0,z1,m,n=60,d=.03):   # grip ribs of a screw lid
    for i in range(n):
        a=2*math.pi*i/n;bpy.ops.mesh.primitive_cylinder_add(radius=d,depth=z1-z0,vertices=10,location=(r*math.cos(a),r*math.sin(a),(z0+z1)/2));o=bpy.context.object;setm(o,m);bpy.ops.object.shade_smooth()
def rbox(size,loc,rot,m,bev=.08,seg=5):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc,rotation=rot);o=bpy.context.object;o.scale=size;bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    b=o.modifiers.new('b','BEVEL');b.width=bev;b.segments=seg;setm(o,m);bpy.ops.object.shade_smooth();return o
def clear(c,a,r=.08):
    m=mat(c,r,0,.6);bs(m).inputs['Alpha'].default_value=a;return m
PURL,BLKP=(.27,.10,.86),(.022,.024,.03)
def f_Shake():   # sheet: collar 167, body 155 -> 117, height 250, collar 60, dome to 90
    lid=mat(PURL,.3,0,.6);body=clear((.90,.88,1),.62,.22)
    lathe(rnd(.0,0,.70,.10)+[(.93,2.98)],body);lathe([(.0,.06)]+[(.66,.08),(.80,1.65),(.0,1.65)],mat((.80,.70,.98),.5))
    lathe([(.765,.62),(.895,2.35)],mat((1,1,1),.35,0,.4,LB+'Shake_v3.png'),uv=True)
    lathe([(.93,2.92)]+rup(1.0,2.95,.97,3.02)+[(1.0,3.36)]+rup(1.0,3.36,.94,3.44)+[(.90,3.46)]+rup(.90,3.46,.50,3.86)+[(.0,3.88)],lid);ribs(.985,3.02,3.34,lid,48,.035)
    dk=mat((.10,.03,.40),.35,0,.5)
    lathe([(.27,3.80),(.25,4.12)]+rup(.25,4.12,.20,4.17)+[(0,4.17)],dk).location=(-.30,0,0)
    rbox((1.15,.44,.17),(.08,0,4.16),(0,math.radians(-9),0),lid,.07);rbox((.20,.50,.42),(.60,0,3.98),(0,math.radians(-9),0),lid,.07)
def jug(lb,g=None):   # sheet: tub 240 wide, lid 176, shoulder, height 315
    b=mat(BLKP,.32,0,.6);g=g() if g else lit((.95,.60,.10),.24,.75,.10)
    lathe(rnd(.0,0,1.0,.22)+[(1.0,1.72)]+rup(1.0,1.72,.70,2.12)+[(.70,2.2)],b);lathe([(1.006,.30),(1.006,1.62)],mat((1,1,1),.35,0,.4,LB+lb+'_v3.png'))
    lathe([(.70,2.16),(.76,2.17),(.77,2.52)]+rup(.77,2.52,.70,2.60)+[(.56,2.60),(.54,2.57),(0,2.57)],g);ribs(.765,2.20,2.50,g,44,.03)
def bottle(lb,nc=(.06,.52,.07)):   # our bottle shape (CoconutWater), taller, black with a green cap
    g=mat((.035,.037,.045),.38,0,.5);b=mat(BLKP,.28,0,.6);n_=mat(nc,.3,0,.6)
    lathe(rnd(.0,0,.80,.13)+[(.80,1.75)]+rup(.80,1.75,.36,2.30)+[(.36,2.42)],b);lathe([(.806,.20),(.806,1.72)],mat((1,1,1),.35,0,.4,LB+lb+'_v3.png'))
    lathe([(.36,2.38),(.43,2.39),(.435,2.78)]+rup(.435,2.78,.38,2.85)+[(0,2.85)],g);ribs(.43,2.43,2.75,g,32,.024);lathe([(.44,2.31),(.455,2.35),(.44,2.39)],n_)
def tub(lb,rc=(.62,.012,.02)):   # our tub shape, lower and wider, red all over, strong black lid
    b=mat(BLKP,.32,0,.6);k=mat((.035,.037,.045),.38,0,.5);r=mat(rc,.3,0,.6)
    lathe(rnd(.0,0,1.04,.12)+[(1.04,1.62)]+rup(1.04,1.62,.96,1.70)+[(.9,1.72)],b);lathe([(1.046,.17),(1.046,1.58)],mat((1,1,1),.35,0,.4,LB+lb+'_v3.png'))
    lathe([(1.0,1.70),(1.06,1.71),(1.07,2.14)]+rup(1.07,2.14,.98,2.24)+[(.80,2.24),(.78,2.20),(0,2.20)],k);ribs(1.065,1.75,2.10,k,60,.032);lathe([(1.05,1.675),(1.085,1.69),(1.085,1.73),(1.05,1.745)],r)
def rrect(w,h,r,z,k=8):
    P=[]
    for cx,cy,a0 in((w-r,h-r,0),(-w+r,h-r,90),(-w+r,-h+r,180),(w-r,-h+r,270)):
        for i in range(k+1):a=math.radians(a0+90*i/k);P.append((cx+r*math.cos(a),cy+r*math.sin(a),z))
    return P
def skin(rings,m,cap0=False,cap1=False):
    n=len(rings[0]);vs=[v for r in rings for v in r];fs=[(j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i) for j in range(len(rings)-1) for i in range(n)]
    if cap0:fs.append(tuple(reversed(range(n))))
    if cap1:fs.append(tuple((len(rings)-1)*n+i for i in range(n)))
    me=bpy.data.meshes.new('S');me.from_pydata(vs,[],fs);o=bpy.data.objects.new('S',me);bpy.context.scene.collection.objects.link(o);me.materials.append(m)
    for p in me.polygons:p.use_smooth=True
    bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.shade_auto_smooth(angle=.6);o.select_set(False);return o
def f_GymMeal():   # sheet: 1.65 : 1, tray 1.1 deep, 6 % taper, lid .45 high set in 10 %
    import random;rn=random.Random(5)
    def all_():
        b=mat(BLKP,.35,0,.5);W,H,D=1.65,1.0,1.0
        skin([rrect(W*.92,H*.90,.26,0),rrect(W*.94,H*.92,.28,.05),rrect(W,H,.30,D),rrect(W+.10,H+.10,.36,D),rrect(W+.10,H+.10,.36,D+.07),rrect(W-.05,H-.05,.28,D+.07),rrect(W*.93,H*.90,.26,.25)],b,True,True)
        l=clear((.93,.96,1),.10,.04);e=mat((.80,.85,.92),.15,0,.6)
        skin([rrect(W+.12,H+.12,.38,D+.08),rrect(W+.12,H+.12,.38,D+.15),rrect(W+.0,H+.0,.32,D+.15)],e);skin([rrect(W+.0,H+.0,.32,D+.15),rrect(W-.10,H-.10,.28,D+.42),rrect(W-.16,H-.16,.26,D+.48)],l,False,True)
        # paper band: the front wall
        me=bpy.data.meshes.new('B');x0,x1=W*.80,W*.84;me.from_pydata([(-x0,-H*.925-.012,.10),(x0,-H*.925-.012,.10),(x1,-H*.995-.012,.94),(-x1,-H*.995-.012,.94)],[],[(0,1,2,3)]);u=me.uv_layers.new()
        for i,q in enumerate(((0,0),(1,0),(1,1),(0,1))):u.data[i].uv=q
        o=bpy.data.objects.new('B',me);bpy.context.scene.collection.objects.link(o);me.materials.append(mat((1,1,1),.6,0,0,LB+'GymMeal_v3.png'))
        # rice, left
        w=mat((.93,.90,.80),.55);bpy.ops.mesh.primitive_uv_sphere_add(radius=1,location=(-1.02,0,.72),segments=32,ring_count=16);o=bpy.context.object;o.scale=(.50,.84,.50);setm(o,w)
        bpy.ops.mesh.primitive_uv_sphere_add(radius=1,segments=8,ring_count=6,location=(0,0,-50));g=bpy.context.object;setm(g,w);bpy.ops.object.shade_smooth()
        for i in range(520):
            a,t=rn.uniform(0,6.283),math.sqrt(rn.random());x,y=math.cos(a)*t,math.sin(a)*t;q=bpy.data.objects.new('g',g.data);bpy.context.scene.collection.objects.link(q)
            q.location=(-1.02+.50*x,.84*y,.72+.50*math.sqrt(max(0,1-t*t))+rn.uniform(-.01,.02));q.scale=(.030,.030,.075);q.rotation_euler=(rn.uniform(0,3.1),rn.uniform(0,3.1),rn.uniform(0,3.1))
        g.hide_render=True;g.location=(-1.02,0,.7);g.scale=(.02,)*3
        # chicken breast in slices, middle
        cm=mat((.60,.24,.045),.38,0,.4);ch=mat((.13,.035,.01),.5);cw=mat((.95,.80,.60),.5)
        for i in range(7):   # one grilled breast, cut in slices that lean on each other
            y=-.70+i*.215;wd=(.36,.43,.46,.46,.43,.37,.28)[i];rt=(math.radians(38),0,math.radians(10))
            rbox((wd*2,.16,.56),(0,y,.98),rt,cw,.05,5);rbox((wd*2+.02,.165,.12),(0,y+.165,1.19),rt,cm,.05,5)
            for g_ in(-.27,-.02,.23):
                if abs(g_)<wd-.06:rbox((.07,.15,.03),(g_,y+.195,1.247),rt,ch,.012,2)
        # broccoli, right
        gd=mat((.035,.20,.02),.65);gl=mat((.30,.48,.12),.5)
        tx=bpy.data.textures.new('n','VORONOI');tx.noise_scale=.10
        for x,y,s in((.88,-.52,.36),(1.24,-.18,.34),(.92,.18,.35),(1.26,.50,.35),(.90,.70,.26)):
            lathe([(.10*s/.3,.45),(.13*s/.3,.85),(.20*s/.3,1.02)],gl,n=12).location=(x,y,0)
            for k in range(9):
                a=k*2.4;t=0 if k==0 else (.55 if k<4 else .85);bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=5,radius=s*.50,location=(x+math.cos(a)*s*t*.75,y+math.sin(a)*s*t*.75,1.06+s*.42*(1-t*t)));o=bpy.context.object
                m=o.modifiers.new('d','DISPLACE');m.texture=tx;m.texture_coords='GLOBAL';m.strength=-.09;m.mid_level=.3;setm(o,gd);bpy.ops.object.shade_smooth()
    grp(all_,(0,0,0),(42,0,0),1)

def slim(lb,c):   # our narrow tub (PreWorkout)
    def f():
        s0=set(bpy.data.objects);item('PreWorkout',LB+lb+'_v3.png',(0,0,-.5),0,1.2,c)
    return f
f_TitanSerum=lambda:jug('TitanSerum');f_MonsterMix=lambda:bottle('MonsterMix');f_BeastFormula=lambda:tub('BeastFormula')
_k=lambda:mat((.035,.037,.045),.38,0,.5)
exp2=lambda:jug('P_exp2',_k);fire=lambda:jug('P_pumped',_k);dna10=lambda:[grp(helix,((i%3-1)*1.5+(i//3)*.1,-(i//3)*.9,(1-i//3)*1.75),(0,(i%3-1)*10,i*47),.92) for i in range(6)]
pulse_=pulse;stamina=lambda:item('CoconutWater',LB+'P_stamina_v3.png',(0,0,-.5),0,1.2,(.85,.06,.22));crewstar=lambda:tub('P_party',(.80,.05,.42))
expclock=slim('P_exp15',(.05,.25,.95));f_WheyIsolate=slim('WheyIsolate',(.80,.76,.66))
def trash():   # a tub of wipes, one wipe standing out
    slim('P_wipes',(.03,.30,.72))();m=mat((.93,.95,.98),.8)
    me=bpy.data.meshes.new('w');vs=[];fs=[];N=26
    for j in range(N+1):
        for i in range(N+1):
            u,v=i/N*2-1,j/N;w=.16+.62*v**.8;vs.append((u*w+.10*v*v,.10*math.sin(u*5+v*3)*(.3+v),v*.95+.10*math.sin(u*7)*v))
    fs=[(j*(N+1)+i,j*(N+1)+i+1,(j+1)*(N+1)+i+1,(j+1)*(N+1)+i) for j in range(N) for i in range(N)]
    me.from_pydata(vs,[],fs);o=bpy.data.objects.new('w',me);bpy.context.scene.collection.objects.link(o);me.materials.append(m);bpy.context.view_layer.update()
    top=max((q.matrix_world@V(c)).z for q in bpy.data.objects if q.type=='MESH' and q is not o and not q.hide_render for c in q.bound_box);o.location=(0,0,top-.03);o.scale=(.62,.62,.62)
    for p in me.polygons:p.use_smooth=True
rush=lambda:hud('timer',{'RED':GOLD,'NAVY':GOLD,'NAVY_D':GOLD},rot=(0,0,-18))
def bow(m,s=1.0,z=0):   # two round loops, two short tails, a knot
    def loop(P,w=.17):
        n=len(P);vs=[];fs=[]
        for x,y_,z_ in P:vs+=[(x,y_-w,z_),(x,y_+w,z_)]
        for i in range(n-1):fs.append((2*i,2*i+1,2*i+3,2*i+2))
        me=bpy.data.meshes.new('b');me.from_pydata(vs,[],fs);o=bpy.data.objects.new('b',me);bpy.context.scene.collection.objects.link(o);me.materials.append(m)
        for p in me.polygons:p.use_smooth=True
        q=o.modifiers.new('t','SOLIDIFY');q.thickness=.045;b=o.modifiers.new('v','BEVEL');b.width=.015;b.segments=3
    for g in(-1,1):
        loop([(g*(.62*(1-math.cos(t))*.62+.02),0,z+.10+.42*math.sin(t)*(.75+.25*math.cos(t*.5))+.10*math.sin(t*.5)) for t in[i/40*2*math.pi*.985 for i in range(41)] if True])
        loop([(g*(.10+.72*u),-.16-.10*u,z+.09-.05*u+.05*math.sin(u*5)) for u in[i/16 for i in range(17)]],.13)
    rbox((.30,.40,.24),(0,0,z+.13),(0,0,0),m,.09,5)
def present(c=RD,r=GOLD,rot=-24):
    def g():
        def a():
            C,R=c(),r();rbox((1.9,1.9,1.45),(0,0,.72),(0,0,0),C,.05);rbox((2.06,2.06,.46),(0,0,1.60),(0,0,0),C,.07)
            for q in((.34,1.93),(1.93,.34)):rbox((q[0],q[1],1.44),(0,0,.725),(0,0,0),R,.02,3)
            for q in((.36,2.10),(2.10,.36)):rbox((q[0],q[1],.485),(0,0,1.605),(0,0,0),R,.06,4)
            grp(lambda:bow(R),(0,0,1.80),(0,0,0),1.25)
        grp(a,(0,0,0),(0,0,rot),1)
    return g
giftgreen=present(GR,WH);giftpurple=present(flat((.14,.02,.5)),GOLD)
def daily():present()()
def gifts():grp(present(RD,GOLD),(-.55,.5,.25),(0,0,0),1);grp(present(GR,WH,-20),(1.05,-1.0,-.05),(0,0,0),.72)
def shop():   # a black shop bag with gold cord handles and our plate on it
    def a():
        K=mat((.045,.05,.065),.42,0,.4);W,D,H=1.05,.52,2.35
        skin([rrect(W*.97,D*.97,.05,0,3),rrect(W,D,.05,H,3)],K,True);skin([rrect(W*.985,D*.96,.05,H,3),rrect(W*.96,D*.94,.05,H-.5,3)],mat((.015,.016,.02),.6),False,True)
        rbox((2*W+.03,2*D+.03,.16),(0,0,H-.10),(0,0,0),RD(),.02,3)
        for y in(-D-.02,D-.03):
            cu=bpy.data.curves.new('h','CURVE');cu.dimensions='3D';cu.bevel_depth=.055;cu.bevel_resolution=6;sp=cu.splines.new('POLY');sp.points.add(40)
            for i in range(41):t=math.pi*i/40;sp.points[i].co=(-.52*math.cos(t),y,H-.12+.85*math.sin(t)**.8,1)
            cu.materials.append(GOLD());o=bpy.data.objects.new('h',cu);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.convert(target='MESH');bpy.ops.object.shade_smooth();o.select_set(False)
        plate(GOLD(),140,(0,-D-.05,1.05),(0,0,-90),1.35,1.3,'GymArcPremium')
    grp(a,(0,0,0),(0,0,-24),1)
def premium():grp(lambda:pile(3),(0,-1.5,-.1),(0,0,0),.95);grp(present(flat((.14,.02,.5)),GOLD,-20),(-.1,1.6,0),(0,0,0),1.45)
def shakes():
    for x,y in((-1.35,.9),(1.35,.9),(0,-.4)):grp(f_Shake,(x,y,0),(0,0,0),1)
def starter():grp(present(RD,GOLD,-18),(.5,1.2,1.0),(0,0,0),1.5);grp(lambda:item('ProteinPowder','ProteinPowder_v2.png',(0,0,0),0,1.9),(-1.35,-.9,0),(0,0,0),1);grp(f_Shake,(.55,-1.5,0),(0,0,0),.48)
def dna3():
    for i in range(3):grp(helix,((i-1)*1.55,-(i%2)*.8,(i%2)*.3),(0,(i-1)*12,i*50),1)
def helix():   # one double helix
    A=[mat((.03,.50,.47),.3,0,.6),mat((.88,.10,.36),.3,0,.6)];W=mat((.85,.88,.93),.4,0,.3);n=60
    for k in(0,1):
        cu=bpy.data.curves.new('h','CURVE');cu.dimensions='3D';cu.bevel_depth=.13;cu.bevel_resolution=8;sp=cu.splines.new('POLY');sp.points.add(n)
        for i in range(n+1):a=i/n*math.pi*2.6+k*math.pi;sp.points[i].co=(.62*math.cos(a),.62*math.sin(a),i/n*3-1.5,1)
        cu.use_fill_caps=True;cu.materials.append(A[k]);o=bpy.data.objects.new('h',cu);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.convert(target='MESH');bpy.ops.object.shade_smooth();o.select_set(False)
    for i in range(9):
        t=(i+.5)/9;a=t*math.pi*2.6;bpy.ops.mesh.primitive_cylinder_add(radius=.06,depth=1.2,vertices=20,location=(0,0,t*3-1.5),rotation=(0,math.pi/2,a));setm(bpy.context.object,W);bpy.ops.object.shade_smooth()
dna=helix
# small stat icons: the same objects in one calm colour, for places under 45 px
def mono(f,dark=(),rot=None,smooth=False):
    def g():
        f();P=mat((.74,.82,.94),.45,0,.25);D=mat((.075,.09,.125),.5)
        for o in bpy.data.objects:
            if o.type!='MESH' or o.hide_render:continue
            m=o.data.materials[0] if o.data.materials else None;c=bs(m).inputs['Base Color'] if m and m.use_nodes else None
            dk=any(x in o.name for x in dark) or ('*lum' in dark and c is not None and sum(c.default_value[:3])<.35)
            setm(o,D if dk else P)
            if smooth:
                bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.shade_auto_smooth(angle=.9);o.select_set(False)
    return g
def glow_():   # a small light with eight rays round it
    m=WH()
    bpy.ops.mesh.primitive_uv_sphere_add(segments=48,ring_count=24,radius=.62,location=(0,0,0));bpy.context.object.data.materials.append(m);bpy.ops.object.shade_smooth()
    for i in range(8):
        a=i*math.pi/4;l=.62 if i%2==0 else .40;r=.98+l/2
        bpy.ops.mesh.primitive_cone_add(vertices=32,radius1=.17,radius2=.03,depth=l,location=(math.sin(a)*r,0,math.cos(a)*r),rotation=(0,a,0));bpy.context.object.data.materials.append(m);bpy.ops.object.shade_smooth()
s_exp=mono(exp);s_bolt=mono(bolt);s_pulse=mono(pulse_);s_time=mono(clock,('*lum',));s_weight=mono(weight);s_dna=mono(dna);s_crew=mono(crew2,smooth=True);s_top=mono(top);s_glow=mono(glow_);s_rep=mono(dumb1);s_luck=mono(luck)
# signs (EXP, crew, growth, stamina, luck, records) = one family of enamel pins: dark steel, polished rim, the sign raised in one colour
def pin(f,rim=None,s=.72):
    def g():
        def a():
            bpy.ops.mesh.primitive_cylinder_add(radius=1.18,depth=.22,vertices=128,location=(0,.22,0),rotation=(math.pi/2,0,0));o=bpy.context.object;b=o.modifiers.new('b','BEVEL');b.width=.05;b.segments=4;setm(o,mat((.045,.055,.08),.35,.3,.6));bpy.ops.object.shade_auto_smooth(angle=.7)
            bpy.ops.mesh.primitive_torus_add(major_radius=1.17,minor_radius=.10,major_segments=128,minor_segments=24,location=(0,.13,0),rotation=(math.pi/2,0,0));setm(bpy.context.object,(rim or STEEL)());bpy.ops.object.shade_smooth()
            old=set(bpy.data.objects);f(1);new=set(bpy.data.objects)-old;bpy.context.view_layer.update()
            P=[o.matrix_world@V(c) for o in new if o.type=='MESH' and not o.hide_render for c in o.bound_box];lo=[min(p[i] for p in P) for i in range(3)];hi=[max(p[i] for p in P) for i in range(3)]
            k=2.0*s/.72/math.hypot(hi[0]-lo[0],hi[2]-lo[2])*1.12;E_=bpy.data.objects.new('E',None);bpy.context.scene.collection.objects.link(E_)
            for o in new:
                if o.parent is None:o.parent=E_
            E_.scale=(k,k*.8,k);E_.location=(-k*(lo[0]+hi[0])/2,.10-k*.8*hi[1],-k*(lo[2]+hi[2])/2)
        grp(a,(0,0,0),(0,0,-20),1)
    return g
_pstar=lambda:lit((.05,.36,1),.25,.4,.16);_pcol=lambda c:(lambda:lit(c,.28,.25,.12))
exp=pin(lambda s:hud('bossstar',{'YELLOW':_pstar,'GOLD_D':_pcol((.40,.72,1))},(0,0,-.02),(0,0,0),s))
crew2=pin(lambda s:hud('crew',{},(0,0,0),(0,0,0),s*.92))
bolt=pin(lambda s:hud('zap',{},(0,0,0),(0,0,0),s))
luck=pin(lambda s:hud('sparkles',{},(0,0,0),(0,0,0),s),GOLD)
arrow=pin(lambda s:hud('arrowup',{'GREEN':_pcol((.03,.55,.12))},(0,0,0),(0,0,0),s*.9))
pulse=pin(lambda s:hud('heart',{},(0,0,-.03),(0,0,0),s*.95))

# ranks 13 to 20 (owner's session, 26 Dec: hard to tell apart at 60 px): the coloured plate and the crown fill the picture, no small dumbbells
def rank_hi(n):
    t=(n-1)//4;star=(n-1)%4+1;c=RC[n-1];M=GOLD() if n==14 else mat(lin(c),.24,.9);G=GOLD();DK=mat((.03,.032,.038),.25,.9)
    if t==3:
        for a in(40,-40):cyl(.10,4.3,0,GOLD(),None);h=bpy.context.object;h.rotation_euler=(0,math.radians(90+a),0);h.location=(0,.25,0)
    kit('VFX/loaded/legend_back_v2.glb','Wreath',{'WreathGold':GOLD,'WreathStem':GOLD},(0,.12,0),(0,0,0),1.62)
    if t==4:kit('BlizzardCrown/BlizzardCrown.glb','',{'Gem':lambda:mat(lin(c),.15,.2),'Band':GOLD,'Bezel':GOLD,'Snow':GOLD,'Spikes':GOLD,'Cores':lambda:mat(lin(c),.15,.2)},(0,-.45,.98),(0,0,0),.86)
    plate(G if t==3 or n==20 else DK,140,(0,.05,0),(0,0,-90),2.72,1.2,'GymArcPremium');plate(M,160,(0,-.14,0),(0,0,-90),2.36,1.5,'GymArcPremium')
    ST=lambda:mat((.95,.96,.98),.12,1)
    for i in range(star):x=(i-(star-1)/2)*.62;hud('bossstar',{'YELLOW':ST,'GOLD_D':ST},(x,-.6,-1.42+abs(x)*.22-.3),(0,0,0),.38)
for _i in range(12,20):globals()['rank_'+RANKS[_i]]=(lambda i:lambda:rank_hi(i))(_i+1)

def crown():   # a plain royal crown (the snow crown's crystals read as candles): a band, eight points with a ball, five red stones
    n=96;vs=[];fs=[];pt=8
    def top(i):t=(i*pt/n)%1;return 1.02+.92*(1-abs(2*t-1))**1.15
    for s in(0,1):   # outside, inside
        for lev in(0,1,2):
            for i in range(n):
                a=2*math.pi*i/n;z=(0,.62,top(i))[lev];r=1.0+.13*(z/1.9)-(.07 if s else 0);vs.append((r*math.cos(a),r*math.sin(a),z))
    I=lambda s,l,i:s*3*n+l*n+i%n
    for i in range(n):
        for l in(0,1):fs+=[(I(0,l,i),I(0,l,i+1),I(0,l+1,i+1),I(0,l+1,i)),(I(1,l,i+1),I(1,l,i),I(1,l+1,i),I(1,l+1,i+1))]
        fs+=[(I(0,2,i),I(0,2,i+1),I(1,2,i+1),I(1,2,i)),(I(0,0,i+1),I(0,0,i),I(1,0,i),I(1,0,i+1))]
    g=GOLD() if callable(GOLD) else GOLD;me=bpy.data.meshes.new('c');me.from_pydata(vs,[],fs);o=bpy.data.objects.new('c',me);bpy.context.scene.collection.objects.link(o);me.materials.append(g)
    for p in me.polygons:p.use_smooth=True
    bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.shade_auto_smooth(angle=.5);o.select_set(False)
    for z in(.04,.60):bpy.ops.mesh.primitive_torus_add(major_radius=1.005+.13*z/1.9,minor_radius=.065,major_segments=96,minor_segments=14,location=(0,0,z));setm(bpy.context.object,g);bpy.ops.object.shade_smooth()
    for k in range(pt):
        a=2*math.pi*(k+.5)/pt;r=1.0+.13*(1.94/1.9)-.035;bpy.ops.mesh.primitive_uv_sphere_add(radius=.125,segments=24,ring_count=14,location=(r*math.cos(a),r*math.sin(a),2.0));setm(bpy.context.object,g);bpy.ops.object.shade_smooth()
        bpy.ops.mesh.primitive_uv_sphere_add(radius=.15,segments=24,ring_count=14,location=(1.05*math.cos(a),1.05*math.sin(a),.32));q=bpy.context.object;q.scale=(1,1,1.15);setm(q,RD() if callable(RD) else RD);bpy.ops.object.shade_smooth()
