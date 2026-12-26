RED,BLUE,YEL,GRN='#C8102E','#1F55D6','#F2B50F','#1FA34A'
def stand():
    person(24,(1.7,0,0),-8,'smirk');person(0,(-3.9,-.3,0),14,'shock',hands=dict(L=(.95,-.75,5.0),R=(.95,-.75,5.0)),pole=dict(L=(1,-.2,-1),R=(1,-.2,-1)));light();cam((0,-22,5.2),(0,0,4.4),48,(1600,1000))
# the bar sits on the hands: hand point in body units x the person's size
def press():
    p,k=person(24,(0,0,0),0,'grit',hands=dict(L=(2.45,-.5,6.9),R=(2.45,-.5,6.9)),pole=dict(L=(1,.1,-.6),R=(1,.1,-.6)),feet=dict(L=(1.0,0),R=(1.0,0)),hpit=-6);bar((0,-.55*k,7.25*k),L=17,cols=[RED,RED,BLUE,YEL],dia=4.4,thick=1.7,grip=4.9,r=.15);light();cam((0,-24,3.2),(0,0,6.1),42,(1600,1000))
def curl():
    p,k=person(24,(0,0,0),0,'grit',hands=dict(L=(1.55,-2.0,4.1),R=(1.55,-2.0,4.1)),pole=dict(L=(1,.6,-.7),R=(1,.6,-.7)));bar((0,-2.3*k,4.2*k),L=15,cols=[RED,RED,BLUE],dia=4.4,thick=1.7,grip=3.7,r=.15);light();cam((0,-21,5.6),(0,0,5.6),50,(1200,1200))
def dead():
    p,k=person(24,(0,0,0),0,'grit',hands=dict(L=(1.75,-1.35,2.0),R=(1.75,-1.35,2.0)),pole=dict(L=(1,.3,0),R=(1,.3,0)),feet=dict(L=(.8,0),R=(.8,0)),lean=22,drop=.45,hpit=-16);bar((0,-1.4*k,1.72*k),L=16,cols=[RED,RED,BLUE,YEL],dia=4.4,thick=1.7,grip=3.9,r=.15);light();cam((0,-24,4.6),(0,0,4.),42,(1600,1000))
SH=dict(stand=stand,press=press,curl=curl,dead=dead)
RIV=dict(top=(.55,.02,.025),hc=(.01,.01,.01))
def icon1():   # waist-up, big loaded bar turned to us: near plate huge, bottom left
    p,k=person(24,(0,0,0),0,'grit',hands=dict(L=(1.75,-1.7,3.55),R=(1.75,-2.35,3.25)),pole=dict(L=(1,.6,-.7),R=(1,.6,-.7)),hpit=4,hyaw=-8,hs=1.18)
    a=V((1.75*k,-1.95*k,3.5*k));b=V((-1.75*k,-2.6*k,3.2*k));d=(a-b).normalized();P=bar((0,0,0),L=13.5,cols=[RED,RED,RED],dia=5.0,thick=2.2,grip=3.75,r=.17);P.rotation_mode='QUATERNION';P.rotation_quaternion=d.to_track_quat('X','Z');P.location=(a+b)/2;light(5);cam((-3.2,-17,7.2),(-.25,-.9,6.0),50,(1200,1200))
def tpress():
    p,k=person(25,(2.6,0,0),0,'grit',hands=dict(L=(2.45,-.5,6.75),R=(2.45,-.5,6.75)),pole=dict(L=(1,.1,-.6),R=(1,.1,-.6)),feet=dict(L=(1.0,0),R=(1.0,0)),hpit=-4,hs=1.15);bar((2.6,-.55*k,7.1*k),L=16.6,cols=[RED,RED,BLUE,YEL],dia=4.6,thick=1.8,grip=4.7,r=.17)
    person(0,(-6.6,-1.5,0),20,'shock',hands=dict(L=(.95,-.75,5.0),R=(.95,-.75,5.0)),pole=dict(L=(1,-.2,-1),R=(1,-.2,-1)));light();cam((-.4,-23,4.6),(-.4,0,6.35),42,(1920,1080))
SH.update(icon1=icon1,tpress=tpress)
def tablep(loc,sz=(3.6,2.4,.35),h=4.2,col=(.30,.13,.045)):
    m=mat('wood',col,.4);d=mat('legs',(.05,.05,.06),.4)
    def bx(l,s,mm):bpy.ops.mesh.primitive_cube_add(size=1,location=l);q=bpy.context.object;q.scale=s;bpy.ops.object.transform_apply(scale=True);b=q.modifiers.new('b','BEVEL');b.width=.07;b.segments=3;q.data.materials.append(mm);return q
    bx((loc[0],loc[1],h),sz,m)
    for x in(-1,1):
        for y in(-1,1):bx((loc[0]+x*(sz[0]/2-.3),loc[1]+y*(sz[1]/2-.3),h/2),(.3,.3,h),d)
def boss():   # small hero left, turned right; enormous boss right, turned left; locked hands over the table, the boss going down
    tablep((-1.1,0,0),(5.2,2.6,.4),3.55)
    p,k=person(3,(-4.7,.2,0),62,'shout',hands=dict(L=(.35,-3.1,4.9),R=(1.35,-1.3,3.9)),pole=dict(L=(1,.5,-1),R=(1,.6,-.7)),lean=10,hyaw=-26,k=1.16)
    b,kb=person(25,(4.3,.4,0),-58,'shock',hands=dict(R=(-.2,-3.6,3.9),L=(2.1,-1.9,4.3)),pole=dict(R=(1,.4,-1),L=(1,.6,-.7)),lean=8,hyaw=24,hroll=8,top=(.55,.02,.025),k=1.62,bald=True)
    light(5);cam((-.2,-21,6.2),(-.2,0,5.3),42,(1920,1080))
def drop():   # the giant slams a huge bar down, three kids fly
    p,k=person(24,(1.2,0,0),0,'shout',hands=dict(L=(1.75,-1.9,1.75),R=(1.75,-1.9,1.75)),pole=dict(L=(1,.3,0),R=(1,.3,0)),feet=dict(L=(1.0,0),R=(1.0,0)),lean=30,drop=.9,hpit=-24,hs=1.2)
    bar((1.2,-2.0*k,1.62*k),L=15.5,cols=[RED,RED,BLUE,YEL],dia=4.5,thick=1.8,grip=3.9,r=.17)
    fly=dict(L=(2.2,-.3,6.4),R=(2.3,-.4,5.6));po=dict(L=(1,.2,-1),R=(1,.2,-1))
    for x,y,z,yw,ro,hc,tp,s in((-6.6,2,5.2,24,(.1,-.45,0),(.55,.33,.06),(.75,.18,.35),3),(7.6,2,5.6,-22,(-.1,.5,0),(.02,.015,.012),(.03,.20,.65),6),(-3.0,4,6.9,14,(.1,.25,0),(.25,.07,.02),(.05,.42,.12),8)):
        r_,_=person(0,(x,y,z),yw,'shock',hands=fly,pole=po,feet=dict(L=(1.2,-.8,.5),R=(1.0,.6,.2)),hc=hc,top=tp,seed=s,k=.62);r_.rotation_euler=(ro[0],ro[1],math.radians(yw))
    light(5);cam((0,-23,4.4),(.4,0,5.7),37,(1920,1080))
SH.update(boss=boss,drop=drop)
