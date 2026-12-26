# blender -b --factory-startup -P icons2.py -- <out_dir> <name...>: every picture of look A, from models we already have (nothing new is modelled)
import bpy,sys,math,os
from mathutils import Vector as V
A=sys.argv[sys.argv.index('--')+1:];OUT=A[0];ART='C:/ObsidianOne/Claude+Obsidian/GYM ARC/Art/'
def bs(m):return next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
def mat(c,r=.4,met=0,coat=0,img=None):
    m=bpy.data.materials.new('m');m.use_nodes=True;b=bs(m);b.inputs['Base Color'].default_value=(*c,1);b.inputs['Roughness'].default_value=r;b.inputs['Metallic'].default_value=met;b.inputs['Coat Weight'].default_value=coat
    if img:t=m.node_tree.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(img);m.node_tree.links.new(t.outputs[0],b.inputs['Base Color'])
    return m
def load(p,keep):
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=ART+p);new=set(bpy.data.objects)-old;R=bpy.data.objects.new('R',None);bpy.context.scene.collection.objects.link(R);out={}
    for o in new:
        if o.type=='MESH' and keep(o.name):o.parent=R;out[o.name.split('.')[0]]=o
        else:o.hide_render=True
    return R,out
def setm(o,m):o.data.materials.clear();o.data.materials.append(m)
STEEL=lambda:mat((.62,.64,.68),.2,1);GOLD=lambda:mat((.86,.52,.10),.24,1);RUB=lambda c=(.018,.018,.02):mat(c,.42,0,.5)
def dumb(loc=(0,0,0),rot=(0,0,0),s=1,head=None):
    R=bpy.data.objects.new('D',None);bpy.context.scene.collection.objects.link(R)
    for g in(-1,1):   # head: inner face at x=0, outer at 1; the handle lies between
        r,o=load('Dumbbells/Dumbbell.glb',lambda n:n.startswith('DB_Head'));setm(o['DB_Head_Rubber'],head or RUB());setm(o['DB_Head_Steel'],STEEL());r.parent=R;r.location=(g*.5,0,0);r.rotation_euler=(0,0,0 if g>0 else math.pi)
    bpy.ops.mesh.primitive_cylinder_add(radius=.15,depth=1.2,vertices=48,rotation=(0,math.pi/2,0));h=bpy.context.object;h.parent=R;k=mat((.5,.52,.56),.35,1);setm(h,k);bpy.ops.object.shade_auto_smooth(angle=.6)
    R.location=loc;R.rotation_euler=[math.radians(a) for a in rot];R.scale=(s,)*3;return R
def plate(m,w=45,loc=(0,0,0),rot=(0,0,0),dia=2,thick=1,kind='GymArcPlate'):
    r,o=load(f'Plates/mesh/{kind}_{w}.glb',lambda n:True)
    for x in o.values():setm(x,m);d=max(x.dimensions);x.scale=[a*dia/d for a in x.scale]
    q=bpy.data.objects.new('P',None);bpy.context.scene.collection.objects.link(q);r.parent=q;r.scale=(thick,1,1);q.location=loc;q.rotation_euler=[math.radians(a) for a in rot];return q
def cyl(r,L,x,m,par):bpy.ops.mesh.primitive_cylinder_add(radius=r,depth=L,vertices=64,location=(x,0,0),rotation=(0,math.pi/2,0));h=bpy.context.object;setm(h,m);h.parent=par;bpy.ops.object.shade_auto_smooth(angle=.6);return h
def barbell(cols,rot,s=1,L=5.2,grip=1.0,dia=2.1,thick=1.7):
    P=bpy.data.objects.new('B',None);bpy.context.scene.collection.objects.link(P);st=STEEL();cyl(.075,L,0,st,P)
    for g in(-1,1):
        cyl(.17,.12,g*grip,st,P);cyl(.125,L/2-grip,g*(L/2+grip)/2,st,P);x=grip+.08
        for c,d in cols:
            q=plate(c,45,(g*(x+.0833*dia*thick/2),0,0),(0,0,0 if g>0 else 180),dia*d,thick);q.parent=P;x+=.0833*dia*thick+.03
        cyl(.19,.16,g*(x+.1),st,P)
    P.rotation_euler=[math.radians(a) for a in rot];P.scale=(s,)*3;return P
def item(n,lab,loc,rotz=0,s=1,lid=None,body=None):
    r,o=load('HeldItems/v2/HeldItems_v2.glb',lambda x:x.startswith(n+'__') and '__Org' not in x)
    for k,x in o.items():
        p=k.split('__')[1]
        if p=='Label':setm(x,mat((1,1,1),.35,0,.4,lab if ':' in lab else ART+'HeldItems/v2/labels/'+lab))
        elif p=='Glass' and n=='BeastFormula':m=mat((1,.55,.55),.02);bs(m).inputs['Transmission Weight'].default_value=1;setm(x,m)
        elif p=='Glass' and any('Liquid' in q for q in o):x.hide_render=True
        elif p in('Lid','LidTop','Spout','Liquid','Cap') and lid:setm(x,mat(lid,.35,0,.4))
        elif body and p=='Body':setm(x,mat(body,.3,0,.5))
        else:bs(x.data.materials[0]).inputs['Roughness'].default_value=.35
    r.location=loc;r.rotation_euler=(0,0,math.radians(rotz));r.scale=(s,)*3
BLUE,RED,YEL,GRN=(.004,.085,.52),(.45,.008,.012),(.80,.44,.005),(.01,.25,.05)
def dumbbell():dumb((0,0,0),(0,-24,-34),1)
def dumbbell_red():dumb((0,0,0),(0,-24,-34),1,RUB(RED))
def dumbbell_steel():dumb((0,0,0),(0,-24,-34),1,mat((.36,.38,.42),.3,1))
def plates_blue():plate(RUB(BLUE),45,(-.42,.55,.12),(0,0,-62),1.9,1.5);plate(RUB(BLUE),45,(.32,-.3,-.12),(0,0,-62),1.9,1.5)
def coins():
    import random;rn=random.Random(3);g=GOLD()
    for i in range(5):plate(g,140,(rn.uniform(-.05,.05)+.28,.2,-.8+i*.27),(0,90,rn.uniform(0,360)),1.5,1.9,'GymArcPremium')
    plate(g,140,(-.62,-.75,-.33),(0,14,-74),1.35,1.9,'GymArcPremium')
def coin():plate(GOLD(),140,(0,0,0),(0,0,-70),2,1.7,'GymArcPremium')
def autobar():barbell([(RUB(RED),1),(RUB(BLUE),.86)],(0,-16,-30),.72)
def shop():item('ProteinPowder','ProteinPowder_v2.png',(-.34,.1,-.5),0,1.18,(.45,.01,.012));item('Shake','Shake_v2.png',(.5,-.35,-.5),0,1.1,(.7,.7,.72),(.02,.02,.025))
def locker():
    r,o=load('Levels/ArenaKit.glb',lambda n:n.startswith('Lock_'));C=dict(Lock_Body=(.05,.055,.065),Lock_Door=(.30,.32,.36),Lock_Handle=(.75,.45,.06),Lock_Plinth=(.02,.02,.02),Lock_Vent=(.02,.02,.025))
    for k,x in o.items():setm(x,mat(C[k],.32,.85 if k in('Lock_Door','Lock_Handle','Lock_Body') else 0))
def plate_blk():plate(mat((.05,.05,.055),.45,.9),45,(0,0,0),(0,0,-66),2,1.6)
def plate_red():plate(RUB(RED),45,(0,0,0),(0,0,-66),2,1.6)
def plate_gold():plate(GOLD(),160,(0,0,0),(0,0,-66),2,1.6,'GymArcPremium')
def pump():item('ElitePreWorkout','ElitePreWorkout_v2.png',(0,0,-.5),0,1.2,(.7,.1,.01))
def belt():load('BossGear/BossBelt.glb',lambda n:True)

import json
BC=json.load(open(ART+'Bars/mesh/colors.json'));BN=['GYMBAR','POWERBAR','BLACKIRONBAR','TITANBAR','JUGGERNAUTBAR','LEGENDBAR']
def lin(h):return tuple((((int(h[i:i+2],16)/255)+.055)/1.055)**2.4 for i in(1,3,5))
def realbar(t,plates):
    P=bpy.data.objects.new('B',None);bpy.context.scene.collection.objects.link(P);SH=.9;D=3.3
    for g in(0,1):
        r,o=load(f'Bars/mesh/Bar_T{t}_{BN[t-1]}.glb',lambda n:g==0 or 'Shaft' not in n)
        for k,x in o.items():
            p=k.split('_')[1];c=BC[f'T{t}'].get(p) or BC[f'T{t}'].get('Collar');setm(x,mat(lin(c['hex']),c['roughness'],c['metalness']))
            if 'Shaft' in p:x.location.x=0;x.scale.x=(3-SH)/3;x.location.x=SH*0
            else:x.location.x+=SH
        q=bpy.data.objects.new('H',None);bpy.context.scene.collection.objects.link(q);r.parent=q;q.rotation_euler=(0,0,math.pi*g);q.parent=P
        x0=-3.17+SH
        for m,d,th in plates:
            w=.0833*D*th;pl=plate(m,45,(x0-w/2-.02,0,0),(0,0,180),D*d,th);pl.parent=q;x0-=w+.03
        for k,x in o.items():
            if 'Clip' in k:x.location.x+=(x0-(-3.33+SH))-.02
    P.rotation_euler=[math.radians(a) for a in(0,-9,40)];return P
W=lambda:mat((.62,.64,.68),.3,.75);GP=lambda:mat((.80,.46,.07),.27,1);PUR=(.09,.012,.36)
def bar1():realbar(1,[(RUB(),1,1.1)])
def bar2():realbar(2,[(RUB(),1,1.1)]*2)
def bar3():realbar(3,[(mat((.05,.05,.055),.45,.9),1,1.1)]*3)
def bar4():realbar(4,[(W(),1,1.1)]*3)
def bar5():realbar(5,[(RUB(),1,1.1),(GP(),1,1.1),(RUB(),1,1.1)])
def bar6():realbar(6,[(GP(),1,1.1)]*4)
def cbar1():realbar(1,[(RUB(BLUE),1,1.1)])
def cbar2():realbar(2,[(RUB(RED),1,1.1)]*2)
def cbar3():realbar(3,[(RUB(),1,1.1)]*3)
def cbar4():realbar(4,[(W(),1,1.1)]*3)
def cbar5():realbar(5,[(RUB(PUR),1,1.1)]*3)
def cbar6():realbar(6,[(GP(),1,1.1)]*4)
def lamp(loc,to,e,s,c=(1,1,1),sy=None):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=s;l.color=c
    if sy:l.shape='RECTANGLE';l.size_y=sy
    o=bpy.data.objects.new('l',l);bpy.context.scene.collection.objects.link(o);o.location=loc;o.rotation_euler=(V(to)-V(loc)).to_track_quat('-Z','Y').to_euler()


import re as _re
HS=open(ART+'HudIcons/hud_icons.py',encoding='utf8').read();HS=HS[:HS.index('ICONS = {')]
SPIN=[0]
def hud(fn,re_={},loc=(0,0,0),rot=(0,0,0),s=1):   # one of our own HUD shapes (Art/HudIcons), round and in real materials
    src=HS.replace('bpy.ops.wm.read_factory_settings(use_empty=True)','')
    src=_re.sub(r'(\bcyl\([^\n]*?), (6|8|10|12)(, |\))',r'\1, 64\3',src).replace('sides=8','sides=64').replace('sub=2','sub=4').replace('major=28, minor=10','major=64, minor=20').replace('major=8','major=40')
    src=_re.sub(r'(ball\([^\n]*?), [12]\)',r'\1, 4)',src).replace('scale=(1, 1, 4)','scale=(1, 1, 1)')
    old=set(bpy.data.objects);ns={'__name__':'hud'};a=sys.argv;sys.argv=['x'];exec(compile(src,'hud','exec'),ns);sys.argv=a
    names={v:k for k,v in ns.items() if isinstance(v,str) and v.startswith('#')};cache={}
    def m2(h,rough=.4):
        if h in cache:return cache[h]
        n=names.get(h,h);n=re_.get(n,n);
        if callable(n):r=n()
        elif n in('GOLD','YELLOW'):r=GOLD()
        elif n in('GOLD_D','YELLOW_D'):r=mat((.62,.33,.05),.3,1)
        elif n=='GREY':r=STEEL()
        elif n=='NAVY':r=RUB((.022,.024,.03))
        elif n=='WHITE':r=mat((.82,.84,.86),.35,0,.3)
        elif n in('RED','RED_D'):r=RUB((.45,.008,.012) if n=='RED' else (.30,.005,.008))
        else:
            v=n if n.startswith('#') else ns.get(n,h);r=mat(lin(v),.35,0,.4)
        cache[h]=r;return r
    ns['mat']=m2;ns['CUR']=bpy.context.scene.collection;ns[fn]()
    R=bpy.data.objects.new('H',None);bpy.context.scene.collection.objects.link(R)
    bpy.context.view_layer.update()
    for o in set(bpy.data.objects)-old:
        if o is not R and o.parent is None:o.parent=R
    R.location=loc;R.rotation_euler=[math.radians(x) for x in rot];R.scale=(s,)*3;return R
def grp(f,loc=(0,0,0),rot=(0,0,0),s=1):
    old=set(bpy.data.objects);f();new=[o for o in set(bpy.data.objects)-old if o.parent is None];R=bpy.data.objects.new('G',None);bpy.context.scene.collection.objects.link(R)
    for o in new:o.parent=R
    R.location=loc;R.rotation_euler=[math.radians(x) for x in rot];R.scale=(s,)*3;return R
def kit(p,pre,mats,loc=(0,0,0),rot=(0,0,0),s=1,ref=1):   # a model of ours; its size brought to 2 units, centred
    r,o=load(p,lambda n:n.startswith(pre) and not n.startswith('KitRef') and 'AlignRef' not in n)
    for k,x in o.items():
        for key,m in mats.items():
            if key in k:setm(x,m() if callable(m) else m);break
    bpy.context.view_layer.update();P=[x.matrix_world@V(c) for x in o.values() for c in x.bound_box];lo=[min(p[i] for p in P) for i in range(3)];hi=[max(p[i] for p in P) for i in range(3)];z=2/max(b-a for a,b in zip(lo,hi))
    q=bpy.data.objects.new('K',None);bpy.context.scene.collection.objects.link(q);r.parent=q;r.scale=(z,)*3;r.location=[-(a+b)/2*z for a,b in zip(lo,hi)]
    q.location=loc;q.rotation_euler=[math.radians(x) for x in rot];q.scale=(s,)*3;return q
def flat(c,r=.4,m=0,k=.3):return lambda:mat(c,r,m,k)
BLK=flat((.045,.048,.058),.4);RD=flat((.45,.008,.012));GR=flat((.02,.22,.05));WH=flat((.80,.82,.85));BL=flat((.004,.085,.52));LEA=flat((.10,.035,.012),.5);WD=flat((.22,.09,.03),.6)
def lit(c,r,m,e):
    x=mat(c,r,m);b=bs(x);b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=e;return x
STEELBLUE=lambda:lit((.03,.30,1),.28,.6,.18)
GOLD=lambda:lit((1,.60,.10),.27,1,.16);GP=GOLD
RUB=lambda c=(.075,.08,.095):mat(c,.36,0,.6)
# --- the walking buttons
def shop():
    hud('shop',{'YELLOW':'RED'},rot=(0,0,-20));q=plate(GOLD(),140,(-.16,-.62,.74),(0,0,-110),.78,1.6,'GymArcPremium')
def more():
    for i,c in enumerate((RED,YEL,BLUE,GRN)):plate(RUB(c),45,((i%2)*2.02,0,(1-i//2)*2.02),(0,0,-74),1.95,1.6)
def bag():hud('inventory',{'YELLOW':BLK,'YELLOW_D':flat((.05,.055,.065)),'NAVY':RD},rot=(0,0,-22))
# --- facts and money
def coin():plate(GOLD(),140,(0,0,0),(0,0,-70),2,1.7,'GymArcPremium')
def pile(n):
    import random;rn=random.Random(n);g=GOLD()
    P=[[(0,0,3)],[(-.5,0,5),(.62,-.5,3)],[(-.85,.1,5),(.35,.3,7),(.75,-.95,3)],[(-1.15,.1,5),(0,.6,9),(1.15,.2,6),(-.35,-.95,3),(.95,-1.1,2)],[(-1.7,.1,6),(-.55,.7,10),(.7,.7,12),(1.8,.2,7),(-1.05,-1,3),(.3,-.9,5),(1.45,-1.1,3)]][n-1]
    for x,y,k in P:
        for i in range(k):plate(g,140,(x+rn.uniform(-.04,.04),y,i*.24),(0,90,rn.uniform(0,360)),1.4,1.9,'GymArcPremium')
def coins():pile(2)
def coins1():pile(1)
def coins2():pile(3)
def coins3():pile(4)
def coins4():pile(5)
def exp():hud('bossstar',{'YELLOW':STEELBLUE,'GOLD_D':lambda:lit((.40,.72,1),.25,.6,.12)},rot=(0,0,-16))
def exp2():
    B={'YELLOW':STEELBLUE,'GOLD_D':lambda:lit((.40,.72,1),.25,.6,.12)};hud('bossstar',B,(-.45,.4,.35),(0,0,-16),.95);hud('bossstar',B,(.55,-.4,-.35),(0,0,-16),.95)
def clock():hud('timer',{},rot=(0,0,-18))
def expclock():hud('bossstar',{'YELLOW':STEELBLUE,'GOLD_D':lambda:lit((.40,.72,1),.25,.6,.12)},(-.35,.3,.3),(0,0,-16),1);hud('timer',{},(.75,-.6,-.35),(0,0,-10),.62)
def bolt():hud('zap',{},rot=(0,0,-20))
def pulse():hud('heart',{},rot=(0,0,-16))
def luck():hud('sparkles',{},rot=(0,0,-14))
def fire():hud('flame',{'ORANGE':flat((.85,.10,.005)),'YELLOW':flat((.95,.45,.02))},rot=(0,0,-16))
def dumb1():dumb((0,0,0),(0,-24,-34),1)
def dumbred():dumb((0,0,0),(0,-24,-34),1,RUB(RED))
def auto():dumb((-.15,.3,.2),(0,-24,-34),1);hud('timer',{},(1.0,-1.0,-1.5),(0,0,-10),.72)
def weight():plate(RUB(),45,(0,0,0),(0,0,-66),2,1.6)
def crown():kit('BlizzardCrown/BlizzardCrown.glb','',{'Gem':RD,'Band':GOLD,'Bezel':GOLD,'Snow':GOLD,'Spikes':GOLD,'Cores':RD},rot=(0,0,-20))
def party():kit('YardProps/LightString.glb','',{'Blue':lambda:mat((.02,.25,1),.2,0,1),'Green':lambda:mat((.02,.6,.08),.2,0,1),'Red':lambda:mat((.9,.02,.02),.2,0,1),'Yellow':lambda:mat((1,.55,.02),.2,0,1),'Wire':BLK})
def dna():hud('genetics',{},rot=(0,12,0))
def dna3():
    for x,y,z in((-1.0,.3,.2),(1.0,.3,.2),(0,-.5,-.1)):hud('genetics',{},(x,y,z),(0,12,0),.95)
def dna10():
    for i in range(5):hud('genetics',{},((i-2)*1.0,.4 if i%2 else -.3,.3 if i%2 else 0),(0,12,0),.95)
def whistle():hud('trainers',{'ORANGE':RD,'ORANGE_D':flat((.30,.005,.008))},rot=(0,0,-16))
def whistle2():hud('trainers',{'ORANGE':GOLD,'ORANGE_D':lambda:mat((.62,.33,.05),.3,1),'NAVY':BLK},rot=(0,0,-16))
def arrow():hud('arrowup',{'GREEN':flat((.02,.42,.09))},rot=(0,0,-16))
def tray():kit('CoachDexShop/detail/DexDetail.glb','SampleTray__',{},rot=(0,0,-20))
def tipjar():kit('CoachDexShop/detail/DexDetail.glb','TipJar__',{},rot=(0,0,-20))
def cap():kit('BossGear/FlintHat.glb','',{},rot=(0,0,-28))
def supps():item('ProteinPowder','ProteinPowder_v2.png',(-.34,.1,-.5),0,1.18,(.45,.01,.012));item('PreWorkout','PreWorkout_v2.png',(.5,-.35,-.5),0,1.1)
# --- More
def present(c=RD,r=GOLD,rot=-24):return lambda:kit('Present/Present.glb','',{'Box':c,'Lid':c,'Ribbon':r},rot=(0,0,rot))
def daily():present()()
def giftgreen():present(GR,WH,-20)()
def giftpurple():present(flat((.14,.02,.5)),GOLD,-28)()
def gifts():
    grp(present(),(-.55,.4,.1),(0,0,0),1);grp(present(GR,WH,18),(.85,-.3,-.25),(0,0,0),.75)
def xmas():kit('XmasTree/XmasTree.glb','',{})
def cane():kit('GiantCane/GiantCane.glb','',{'Gold':GOLD,'Red':RD,'White':WH},rot=(0,14,-20))
def wreath():kit('WallDecor/Wreath.glb','',{'PineDark':flat((.006,.06,.02),.6),'Pine':flat((.012,.13,.035),.6),'Red':RD})
def sleigh():kit('YardKit/YardKit2.glb','Sleigh2_',{'Gold':GOLD,'Red':RD,'White':WH},rot=(0,0,-30))
def top():hud('trophy',{'NAVY':BLK,'WHITE':'GOLD_D'},rot=(0,0,-14))
def crew():kit('YardKit/YardKit.glb','Banner_',{'Gold':GOLD,'Iron':BLK,'Navy':BL,'White':WH},rot=(0,0,-104))
def crew2():hud('crew',{},rot=(0,0,-8))
def crewstar():hud('crew',{},(0,0,0),(0,0,-8));hud('bossstar',{'YELLOW':STEELBLUE,'GOLD_D':lambda:lit((.40,.72,1),.25,.6,.12)},(1.0,-1.0,-.35),(0,0,-10),.62)
def stats():hud('quests',{'GREEN':flat((.05,.055,.065)),'GOLD':GOLD},rot=(0,0,-14))
def lampx():kit('ArmTable/ArmTable.glb','Lamp_',{'Glow':lambda:mat((1,.85,.5),.3),'Shade':BLK,'LampSteel':STEEL})
def sconce():kit('Levels/ArenaKit.glb','Sconce_',{'Lens':lambda:mat((1,.85,.5),.3),'Plate':BLK,'Can':BLK,'Arm':STEEL},rot=(0,0,-40))
def bell():hud('bell',{},rot=(0,0,-12))
def gear():hud('gear',{},rot=(0,0,-18))
def stock():kit('CoachDexShop/detail/DexDetail.glb','StockBox__',{},rot=(0,0,-24))
def calendar():hud('calendar',{},rot=(0,0,-14))
def medal():hud('medal',{},rot=(0,0,-14))
def locker():
    r,o=load('Levels/ArenaKit.glb',lambda n:n.startswith('Lock_'));C=dict(Lock_Body=(.05,.055,.065),Lock_Door=(.30,.32,.36),Lock_Handle=(.75,.45,.06),Lock_Plinth=(.02,.02,.02),Lock_Vent=(.02,.02,.025))
    for k,x in o.items():setm(x,mat(C[k],.32,.85 if k in('Lock_Door','Lock_Handle','Lock_Body') else 0))
def tick():
    m=mat((.02,.42,.09),.35,0,.4)
    for sz,l,r in(((.24,.2,.62),(-.42,0,.32),-42),((.24,.2,1.3),(.22,0,.52),36)):bpy.ops.mesh.primitive_cube_add(size=1,location=l,rotation=(0,math.radians(r),0));h=bpy.context.object;h.scale=sz;setm(h,m)
# --- gym things (poses, road, tasks)
def tire():kit('EventProps/out/Tire.glb','',{'':BLK},rot=(0,20,-30))
def stone():kit('EventProps/out/AtlasStone.glb','',{'Chalk':WH,'Stone':flat((.25,.25,.26),.8)},rot=(0,0,-20))
def chalk():kit('CoachDexShop/detail/DexDetail.glb','ChalkBucket__',{})
def gloves():kit('CoachDexShop/detail/DexDetail.glb','Gloves__',{'Black':BLK,'Orange':RD},rot=(0,0,-20))
def bands():kit('CoachDexShop/detail/DexDetail.glb','Bands__',{'Red':RD,'Green':GR,'Yellow':flat(YEL),'Steel':STEEL})
def belt():kit('BossGear/BossBelt.glb','',{'Leather':LEA,'Tail':LEA,'Buckle':STEEL,'Prong':STEEL,'Rivet':STEEL,'Keeper':LEA,'Stitch':flat((.75,.55,.3))},rot=(0,0,-20))
def wrap():kit('BossGear/WristWrap.glb','',{'Band':BLK,'Patch':WH,'Stripe':RD,'Tab':RD,'Thumb':BLK},rot=(0,0,-20))
def dipbelt():kit('DipBelt/DipBelt.glb','',{'Pad':BLK,'Rim':LEA,'Stitch':RD,'Tabs':LEA,'DRing':STEEL,'Chain':STEEL,'Carabiner':STEEL,'Pin':STEEL},rot=(0,0,-20))
def roll():kit('Levels/RecoveryKit.glb','Roll_',{'Foam':BLK,'Band':RD},rot=(0,0,-20))
def box():kit('Levels/RecoveryKit.glb','Plyo_',{'PlyTop':flat((.62,.38,.16),.6),'Ply':flat((.50,.29,.11),.6),'Hole':BLK},rot=(0,0,-28))
def sled():kit('Runway/Runway.glb','RW_',{})
def bench():kit('Benches/Benches.glb','Flat_',{'Pad':BLK,'Board':BLK,'Piping':RD,'Frame':flat((.05,.055,.065),.4,.6),'Steel':STEEL,'Chrome':STEEL,'Rubber':BLK,'Plastic':BLK},rot=(0,0,-34))
def armtable():kit('ArmTable/ArmTable.glb',('Accent','Badge','Bolt','Collar','Frame','Grip','Mount','Pad','Piping','Plate','Rubber','Steel','Top','Trim'),{'Pad':RD,'Frame':BLK,'Top':flat((.05,.055,.065)),'Trim':GOLD,'Accent':GOLD,'Badge':GOLD,'Steel':STEEL,'Bolt':STEEL,'Collar':STEEL,'Grip':STEEL,'Rubber':BLK,'Piping':WH,'Mount':BLK,'Plate':BLK},rot=(0,0,-30))
def rack():kit('PowerRack/PowerRack.glb','Rack_',{'Frame':BLK,'Chrome':STEEL,'Steel':STEEL,'Oak':WD,'Rubber':BLK,'Plastic':RD,'Hole':BLK,'Mat':BLK},rot=(0,0,-30))
# --- food
def one(n,s=1.2,rz=0):return lambda:item(n,n+'_v2.png',(0,0,-.5),rz,s)
for _n in('Shake','CoconutWater','Creatine','ElitePreWorkout','GainsSupp','PreWorkout','ProteinPowder','StaminaSupp','StarterBoost','Supplements'):globals()['f_'+_n]=one(_n)
for _n in('TitanSerum','BeastFormula','MonsterMix'):globals()['f_'+_n]=one(_n)
LB='WORK_FOLDER/'
# (owner 26 Dec: real labelled product, no gadgets) the three serums and the older tubs on our own tub and bottle shapes, each its own shape + colour + label
def prod(shape,n,sc,lid,body=None):
    def f():
        s0=set(bpy.data.objects);item(shape,LB+n+'_v2.png',(0,0,-.5*sc[2]),0,1.2,lid,body)
        for o in set(bpy.data.objects)-s0:
            if not o.parent:o.scale=sc
    return f
f_TitanSerum=prod('Shake','TitanSerum',(1,1,1),(.03,.03,.035),(.85,.46,.02))
f_MonsterMix=prod('ProteinPowder','MonsterMix',(1.32,1.32,1.12),(.80,.05,.42))
f_BeastFormula=prod('Creatine','BeastFormula',(1.2,1.2,1.0),(.80,.44,.02))
f_MassGainer=prod('ProteinPowder','MassGainer',(1.4,1.4,1.45),(.02,.02,.025))
f_WheyIsolate=prod('PreWorkout','WheyIsolate',(1.2,1.2,1.2),(.02,.25,.9))
f_BcaaRecovery=prod('CoconutWater','BcaaRecovery',(1.2,1.2,1.2),(.33,.68,.04))
f_GymMeal=prod('Creatine','GymMeal',(1.45,1.45,.72),(.85,.85,.83))
def trash():kit('Chores/chores_v1.glb','ChoreCup',{},rot=(90,0,0))
def aura():hud('flame',{'ORANGE':lambda:lit((.30,.05,.95),.3,.2,.35),'YELLOW':lambda:lit((.75,.55,1),.3,.1,.5)},rot=(0,0,-16))
def shakes():
    for x,y in((-.62,.2),(.62,.2),(0,-.4)):item('Shake','Shake_v2.png',(x,y,-.5),0,1.05)
def starter():grp(present(RD,GOLD,-18),(.5,.6,.2),(0,0,0),1.0);item('ProteinPowder','ProteinPowder_v2.png',(-.95,-.3,-.85),0,1.0,(.45,.01,.012));item('Shake','Shake_v2.png',(.25,-1.0,-.85),0,.9)
def premium():pile(3);grp(present(flat((.14,.02,.5)),GOLD,-20),(-.2,1.6,1.0),(0,0,0),1.5)
# --- bars
bar1=cbar1;bar2=cbar2
def bar3():realbar(3,[(mat((.03,.03,.034),.45,.6),1,1.1)]*3)
def bar4():realbar(4,[(W(),1,1.1)]*3)
def bar5():realbar(5,[(RUB(PUR),1,1.1)]*3)
def bar6():realbar(6,[(GP(),1,1.1)]*4)
# --- rank badges, one for each of the 20 ranks (Config/LiftRanks), always better: plain plate, silver wreath, crossed bars, gold with loaded bars, black and crowned (the secret ones)
RANKS=['Tiny','Rookie','Regular','GymRat','Lifter','HeavyHitter','Powerhouse','Juggernaut','IronBeast','BarBender','Goliath','WorldBreaker','Leviathan','GymGod','Godslayer','Unkillable','Bloodiron','Graveborn','HollowKing','Nameless']
RC=['#6E737B','#A8622E','#D08A3C','#3E86C8','#2E9A5A','#E0701E','#E8B422','#C92A2A','#3A3F48','#7A3FD0','#D9458F','#6FC8F0','#12A79A','#F0A818','#E0381E','#F2F5FA','#7E0F18','#CFC2A6','#5A22C0','#101116']
def rank(n):
    t=(n-1)//4;star=(n-1)%4 if t==0 else (n-1)%4+1;c=RC[n-1]
    M=GOLD() if n==14 else mat(lin(c),.24 if t>1 else .34,.9 if t!=0 or n<4 else .8)
    DK=lambda:mat((.03,.032,.038),.25,.9)
    WR=STEEL if t<3 else GOLD;RIM={0:STEEL,1:STEEL,2:STEEL,3:GOLD,4:DK}[t]
    if t>=2:
        for a in(40,-40):cyl(.07,3.3,0,STEEL() if t<3 else GOLD(),None);h=bpy.context.object;h.rotation_euler=(0,math.radians(90+a),0);h.location=(0,.25,0)
        if t>=3:
            for a in(40,-40):
                for g in(-1,1):e=math.radians(a);plate(DK() if t==4 else RUB(),45,(g*1.42*math.cos(e),.25,-g*1.42*math.sin(e)),(0,a,0),.95,2)
    if t>=1:kit('VFX/loaded/legend_back_v2.glb','Wreath',{'WreathGold':WR,'WreathStem':WR},(0,.12,0),(0,0,0),1.42)
    if t==4:kit('BlizzardCrown/BlizzardCrown.glb','',{'Gem':lambda:mat(lin(c),.15,.2),'Band':GOLD,'Bezel':GOLD,'Snow':GOLD,'Spikes':GOLD,'Cores':lambda:mat(lin(c),.15,.2)},(0,0,1.32),(0,0,0),.52)
    plate(RIM(),140,(0,.05,0),(0,0,-90),2.12,1.2,'GymArcPremium');plate(M,160,(0,-.12,0),(0,0,-90),1.72,1.5,'GymArcPremium')
    ST=lambda:mat((.95,.62,.12),.2,1) if t<3 else mat((.95,.96,.98),.12,1)
    for i in range(star):
        x=(i-(star-1)/2)*.46;hud('bossstar',{'YELLOW':ST,'GOLD_D':ST},(x,-.46,-1.14+abs(x)*.22-.27),(0,0,0),.27)
for _i,_n in enumerate(RANKS):globals()['rank_'+_n]=(lambda i:lambda:rank(i))(_i+1)
def old(n):return lambda:kit('HeldItems/per_item_uv/'+n+'.glb','',{},rot=(0,0,-16))

exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'prod.py'),encoding='utf8').read())

PX=int(os.environ.get('PX','512'));SM=int(os.environ.get('SM','40'))
_c=cyl
def cyl(r,L,x,m,par):
    if par is None:
        bpy.ops.mesh.primitive_cylinder_add(radius=r,depth=L,vertices=48);h=bpy.context.object;setm(h,m);bpy.ops.object.shade_auto_smooth(angle=.6);return h
    return _c(r,L,x,m,par)
for sh in A[1:]:
    if os.path.exists(os.path.join(OUT,sh+'.png')) and not os.environ.get('AGAIN'):continue
    try:
        bpy.ops.wm.read_factory_settings(use_empty=True);sc=bpy.context.scene;globals()[sh]();bpy.context.view_layer.update()
        dg=bpy.context.evaluated_depsgraph_get()
        P=[o.matrix_world@V(c) for o in bpy.data.objects if o.type=='MESH' and not o.hide_render for c in o.bound_box]
        d=V((0,-10,2.6)).normalized();q=(-d).to_track_quat('-Z','Y');iq=q.to_matrix().inverted();u=[iq@p for p in P];lo=[min(p[i] for p in u) for i in(0,1,2)];hi=[max(p[i] for p in u) for i in(0,1,2)];c=q.to_matrix()@V([(a+b)/2 for a,b in zip(lo,hi)]);sz=max(hi[0]-lo[0],hi[1]-lo[1])
        cd=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cd);sc.collection.objects.link(co);sc.camera=co;pb=sh[:3]=='bar';cd.type='PERSP' if pb else 'ORTHO';cd.lens=60;cd.ortho_scale=sz*1.06;co.location=c+d*(sz*2.0 if pb else 30+sz);co.rotation_euler=q.to_euler();k=sz/2.4;cd.clip_end=400
        lamp(c+V((-4,-6,6))*k,c,600*k*k,3*k,(1,.97,.92));lamp(c+V((5,-5,1))*k,c,170*k*k,3*k,(.8,.9,1));lamp(c+V((3,6,5))*k,c,1300*k*k,2*k);lamp(c+V((-5,5,2))*k,c,600*k*k,2*k)
        w=bpy.data.worlds.new('w');sc.world=w;w.use_nodes=True;b=next(n for n in w.node_tree.nodes if n.type=='BACKGROUND');b.inputs[0].default_value=(.55,.62,.75,1);b.inputs[1].default_value=.75
        r=sc.render;r.resolution_x=r.resolution_y=PX;r.engine='CYCLES';sc.cycles.samples=SM;sc.cycles.use_denoising=True;sc.view_settings.view_transform='Standard';r.film_transparent=True;r.filepath=os.path.join(OUT,sh+'.png');r.image_settings.file_format='PNG';r.image_settings.color_mode='RGBA'
        p=bpy.context.preferences.addons['cycles'].preferences;p.compute_device_type='OPTIX';p.get_devices();[setattr(x,'use',x.type!='CPU') for x in p.devices];sc.cycles.device='GPU';bpy.ops.render.render(write_still=True);print('DONE',sh,flush=True)
    except Exception as e:print('FAILED',sh,repr(e)[:200],flush=True)
