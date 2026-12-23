# Icons for the menus, same light and outline as the coin and the heart.   blender -b -P ui_icons.py -- outdir   then   python ui_icons.py sheet outdir
import os,sys
N=["Sword","Bolt","Target","Lock","Check","Clock","Exit","Shield"]
if len(sys.argv)>1 and sys.argv[1]=="sheet":
    from PIL import Image,ImageFilter
    o=sys.argv[2]; s=Image.new("RGBA",(1024,512),(20,16,34,0))
    for k,n in enumerate(N):
        im=Image.open(os.path.join(o,"icon_"+n+".png")).convert("RGBA"); a=im.split()[3]; big=a.point(lambda v:255 if v>90 else 0).filter(ImageFilter.MaxFilter(17)).filter(ImageFilter.GaussianBlur(1.6))
        bg=Image.new("RGBA",im.size,(20,16,34,0)); bg.putalpha(big); bg.alpha_composite(im); s.paste(bg.resize((252,252),Image.LANCZOS),(k%4*256+2,k//4*256+2))
    s.save(os.path.join(os.path.dirname(os.path.abspath(__file__)),"icons","atlas2.png")); sys.exit()
os.environ["ONLY"]="icon_"; H=os.path.dirname(os.path.abspath(__file__)); __file__=os.path.join(H,"cast.py")
c_=open(__file__,encoding="utf-8").read(); exec(c_[:c_.index('if "SILBON" in os.environ: pic(')])
for k,c in dict(steel=(214,224,240),steel2=(150,164,196),sky=(74,176,255),leaf=(74,214,96),door=(150,92,52)).items():
    M[k]=mat(k,c)
def slab(p,m,th=.36,b=.07):
    bm=bmesh.new(); f=bm.faces.new([bm.verts.new((x,-th/2,z)) for x,z in p]); q=bmesh.ops.extrude_face_region(bm,geom=[f]); bmesh.ops.translate(bm,vec=(0,th,0),verts=[v for v in q["geom"] if isinstance(v,bmesh.types.BMVert)])
    bmesh.ops.bevel(bm,geom=[e for e in bm.edges if abs(e.verts[0].co.y-e.verts[1].co.y)<.01],offset=b,segments=3,profile=.5,affect="EDGES"); return obj("s",bm,[m])
def turn(o,d):
    o.data.transform(Matrix.Rotation(math.radians(d),4,"Y")); return o
join("Icon_Sword",[turn(q,40) for q in(slab([(-.2,-.25),(.2,-.25),(.2,.95),(0,1.3),(-.2,.95)],"steel",.2,.06),rb((0,-.1,.35),(.07,.08,1.1),"steel2",.02),rb((0,0,-.34),(1.0,.36,.2),"gold",.08),rb((0,0,-.72),(.2,.24,.6),"brown",.07),ball("p",(0,0,-1.08),(.19,.19,.19),"gold"))])
join("Icon_Bolt",[slab([(.25,1.2),(-.62,-.12),(-.08,-.12),(-.3,-1.2),(.66,.26),(.1,.26),(.52,1.2)],"gold",.4,.07)])
join("Icon_Target",[tube("a",[(0,.12,0,1.02),(0,-.1,0,1.02)],["sky"],36),tube("b",[(0,0,0,.74),(0,-.16,0,.74)],["white"],36),tube("c",[(0,0,0,.47),(0,-.22,0,.47)],["sky"],32),tube("d",[(0,0,0,.2),(0,-.3,0,.2)],["white"],24)])
join("Icon_Lock",[ring((0,0,.34),.46,.14,"steel",28,"y",1.15),rb((0,0,-.35),(1.5,.66,1.15),"gold",.16),ball("k",(0,-.34,-.24),(.16,.06,.16),"black"),rb((0,-.34,-.5),(.13,.1,.4),"black",.04)])
join("Icon_Check",[turn(q,45) for q in(rb((.32,0,.1),(.42,.4,1.75),"leaf",.1),rb((-.1,0,-.58),(.9,.4,.42),"leaf",.1))])
join("Icon_Clock",[tube("a",[(0,.14,0,1.0),(0,-.12,0,1.0)],["gold"],36),tube("b",[(0,0,0,.8),(0,-.16,0,.8)],["white"],36),rb((0,-.2,.24),(.13,.08,.56),"black",.03),rb((.2,-.2,0),(.46,.08,.13),"black",.03),ball("m",(0,-.2,0),(.1,.07,.1),"hot")])
join("Icon_Exit",[rb((-.42,0,0),(1.1,.24,1.95),"door",.08),rb((-.42,-.1,0),(.8,.18,1.62),"black",.05),slab([(-.1,-.2),(.5,-.2),(.5,-.52),(1.15,0),(.5,.52),(.5,.2),(-.1,.2)],"white",.6,.06)])
join("Icon_Shield",[slab([(-.86,.82),(0,1.06),(.86,.82),(.8,-.1),(.45,-.75),(0,-1.1),(-.45,-.75),(-.8,-.1)],"steel",.3,.1),slab([(-.62,.62),(0,.8),(.62,.62),(.58,-.06),(.32,-.56),(0,-.82),(-.32,-.56),(-.58,-.06)],"blue",.5,.08)])
for n,s in(("Sword",2.55),("Bolt",2.75),("Target",2.45),("Lock",2.35),("Check",2.2),("Clock",2.4),("Exit",2.65),("Shield",2.55)): pic("icon_"+n,("Icon_"+n,),(0.09 if n=="Exit" else 0,0,.05 if n!="Lock" else 0),s,(-5,-20,4))
