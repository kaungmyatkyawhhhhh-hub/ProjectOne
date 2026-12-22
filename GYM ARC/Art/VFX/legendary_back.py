"""GYM ARC Legendary back pieces from their sheets: forged | gemstone.  blender -b --factory-startup -P legendary_back.py -- forged
Sizes: <look>/build_spec.json (trace.py + fit.py, measured on the Gemini tracing pictures). Unit there = ring outer radius U.
The sheet's front = the side you see from the front of the body (-Y); the hammers cross on the far side (+Y), clear of the back.
Changes from the sheet, on purpose: gems are cut on both faces and there is no rear bracket (you mostly see your own aura from behind)."""
import bpy,bmesh,math,os,random,sys,json
from mathutils import Vector as V,Matrix as X,noise
HERE=os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0,HERE); import aura_shade as AS
W=sys.argv[sys.argv.index("--")+1]; D=os.path.join(HERE,W); S=json.load(open(os.path.join(D,"build_spec.json"))); U=2.55; R=math.radians
bpy.ops.wm.read_factory_settings(use_empty=True); rnd=random.Random(7)
G={}; FLAT=set(); SHARP={}
def add(n,b,col=None): G.setdefault(n,[]).append((b,col))
def pol(r,a,y=0): return V((r*math.sin(a),y,r*math.cos(a)))
def grid(rows,loop=True,caps=True):
    b=bmesh.new(); q=[[b.verts.new(p) for p in r] for r in rows]; k=len(rows[0])
    for i in range(len(q)-1):
        for j in range(k if loop else k-1): b.faces.new((q[i][j],q[i][(j+1)%k],q[i+1][(j+1)%k],q[i+1][j]))
    if caps: b.faces.new(q[0]); b.faces.new(q[-1][::-1])
    bmesh.ops.recalc_face_normals(b,faces=b.faces); return b
def hull(p):
    b=bmesh.new(); [b.verts.new(q) for q in p]; bmesh.ops.convex_hull(b,input=b.verts); bmesh.ops.delete(b,geom=[v for v in b.verts if not v.link_faces],context="VERTS"); return b
def both(front):   # a half profile (r, y) on the near face, mirrored to the far face
    return [(r*U,-y*U) for r,y in front]+[(r*U,y*U) for r,y in front[::-1]]
def ring(prof,a0,a1,seg,disp=None):
    rows=[]
    for i in range(seg+1):
        row=[]
        for r,y in prof:
            s,e=(a0(r),a1(r)) if callable(a0) else (a0,a1); a=s+(e-s)*i/seg; p=pol(r,a,y); row.append(p+disp(p,r,a,y) if disp else p)
        rows.append(row)
    return grid(rows)
def lathe(st,n,m,sx=1,sy=1):  # stations (z down from the top, half width), round section
    return grid([[m@V((h*sx*math.cos(2*math.pi*j/n),h*sy*math.sin(2*math.pi*j/n),-z)) for j in range(n)] for z,h in st])
def tube(path,r,n=8,closed=False):
    P=[V(p) for p in path]; rows=[]; N=len(P)
    for i,p in enumerate(P):
        t=((P[(i+1)%N]-P[i-1]) if closed else (P[min(i+1,N-1)]-P[max(i-1,0)])).normalized(); u=V((0,1,0)); s=t.cross(u); s=s.normalized() if s.length>.05 else V((1,0,0)); u=s.cross(t); q=r[i] if isinstance(r,(list,tuple)) else r
        rows.append([p+(s*math.cos(2*math.pi*j/n)+u*math.sin(2*math.pi*j/n))*q for j in range(n)])
    if closed: rows.append(rows[0]); b=grid(rows,caps=False); bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-5); bmesh.ops.recalc_face_normals(b,faces=b.faces); return b
    return grid(rows)
mixc=lambda a,b,t:tuple(x+(y-x)*max(0,min(1,t)) for x,y in zip(a,b))
if W=="forged":
    A=S["assembly"]; ho=S["ring"]["hole"]; END=A["end_angle"]; WARM=R(134); TIP=R(156)
    P=both([(ho,.095),(ho+.012,.135),(ho+.045,.145),(.655,.137),(.668,.100),(.676,.045),(.78,.045),(.886,.045),(.900,.080),(.914,.140),(.945,.152),(.982,.146),(1.0,.110)])
    def chip(a,sg,k):   # hammer flats along the rim's edge: each a few degrees long, its own depth
        w=a*7+.6*noise.noise(V((a*3,sg*3,k>.8))); return random.Random(math.floor(w)*7+sg*3+(k>.8)).random()**2*(1 if k>.97 or k<.6 else .25)
    def nick(p,r,a,y):   # worn chips along the rim and lip
        k=r/U; sg=1 if y>0 else -1; n=noise.noise(p*3.4+V((0,sg*5,0)))
        return pol(1,a)*(-.05*max(0,n-.10) if k>.94 else 0)+V((0,-sg*(.055*chip(a,sg,k)),0)) if (k>.90 or k<.65) else V((0,0,0))
    def web(f,seed):
        q=random.Random(seed); r0,r1=.672*U,.892*U; rm=.78*U; x1=WARM*rm; pts=[]
        for _ in range(6000):
            c=(q.uniform(-x1,x1),q.uniform(r0,r1))
            if all((c[0]-d[0])**2+(c[1]-d[1])**2>.27**2 for d in pts): pts.append(c)
        b=bmesh.new(); depth={}
        for c in pts:
            P_=[(-x1,r0),(x1,r0),(x1,r1),(-x1,r1)]; P_=[(max(c[0]-.8,-x1),r0),(min(c[0]+.8,x1),r0),(min(c[0]+.8,x1),r1),(max(c[0]-.8,-x1),r1)]
            for d in pts:
                if d is c or (d[0]-c[0])**2+(d[1]-c[1])**2>2.5: continue
                mx,my=(c[0]+d[0])/2,(c[1]+d[1])/2; nx,ny=d[0]-c[0],d[1]-c[1]; g=lambda p:(p[0]-mx)*nx+(p[1]-my)*ny; o=[]
                for i,p in enumerate(P_):
                    e=P_[i-1]; gp,ge=g(p),g(e)
                    if (gp<=0)!=(ge<=0): t=ge/(ge-gp); o.append((e[0]+(p[0]-e[0])*t,e[1]+(p[1]-e[1])*t))
                    if gp<=0: o.append(p)
                P_=o
            hh=lambda x,y:.062+.026*random.Random(round(x*200)*7919+round(y*200)).random()   # corners shared by neighbours: tilted flats, no raised lines
            at=lambda x,y,h:pol(y,x/rm,f*h*U); vs=[b.verts.new(at(x,y,hh(x,y))) for x,y in P_]; ce=b.verts.new(at(sum(p[0] for p in P_)/len(P_),sum(p[1] for p in P_)/len(P_),sum(hh(*p) for p in P_)/len(P_)-.006))
            for i in range(len(vs)): b.faces.new((vs[i-1],vs[i],ce))
        bmesh.ops.remove_doubles(b,verts=b.verts,dist=.004)
        bd=[e for e in b.edges if e.is_boundary]; ex=bmesh.ops.extrude_edge_only(b,edges=bd)["geom"]
        for v in ex:
            if isinstance(v,bmesh.types.BMVert): v.co.y=f*.03*U
        bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0); bmesh.ops.recalc_face_normals(b,faces=b.faces); SEED[f]=(pts,rm); return b
    SEED={}
    def plate(c):   # one tone per hammer flat
        P_,rm=SEED[1 if c.y>0 else -1]; x,y=math.atan2(c.x,c.z)*rm,math.hypot(c.x,c.z); k=min(range(len(P_)),key=lambda i:(P_[i][0]-x)**2+(P_[i][1]-y)**2); return .66+.24*random.Random(k*13+5).random()
    for f in(-1,1): add("Web",web(f,11+f),lambda p,n,c:(lambda v:(v*.97,v,v*1.03))(plate(c)+.12*max(-1,min(1,(n.x+n.z)*2))))
    def iron(p,n,c):
        a=abs(math.atan2(c.x,c.z)); r=math.hypot(c.x,c.z)/U; e=min(abs(r-k) for k in(.914,1.0,.585,.655)); v=.72+.07*noise.noise(p*2.3)+.12*(random.Random(math.floor(math.atan2(p.x,p.z)*7+.6*noise.noise(V((math.atan2(p.x,p.z)*3,(-3 if p.y>0 else 3),r>.8))))*7+(3 if p.y>0 else -3)+(r>.8)).random()-.5)*(r>.96 or r<.6)+.24*max(0,1-e/.012)*(.55+.45*noise.noise(p*4))+.06*max(-1,min(1,n.x*.8+n.z)); return (v*.97,v,v*1.03)
    add("Iron",ring(P,-WARM,WARM,104,nick),iron)
    # the ends, straight from the forge: cracked iron over a molten body, a glowing tip
    PS=both([(ho,.10),(ho+.03,.142),(.655,.137),(.690,.085),(.868,.083),(.905,.08),(.916,.142),(.975,.146),(1.0,.110)])
    PM=both([(ho+.02,.07),(.66,.095),(.69,.062),(.88,.060),(.915,.10),(.975,.095)])
    HOT=(1,.42,.12); IRON=(.33,.36,.40)   # shares of the warm part's own orange (#FF7A2E): cold iron -> dull red
    def warm(p,n,c):
        a=abs(math.atan2(c.x,c.z)); t=(a-WARM)/(TIP-WARM); v=.80+.2*noise.noise(p*2.3); q=mixc((.36,.56,.80),(.40,.36,.42),t*2.4) if t<.4 else mixc((.40,.36,.42),(.95,.42,.22),(t-.4)*1.7); return tuple(x*v for x in q)
    def tipc(p,n,c): t=(abs(math.atan2(p.x,p.z))-TIP)/(END-TIP); return mixc((.80,.26,.10),(1,.80,.42),t)
    for s in(-1,1):
        mk=lambda s=s:ring(PS,WARM*s,TIP*s,7); sd=[pol(U*rr,s*R(aa)) for rr,aa in((.70,137),(.93,138),(.64,147),(.82,146),(.98,149),(.72,155),(.90,156))]
        n=len(sd); r2=random.Random(5)
        for i in range(n):
            b=mk()
            for j in sorted((j for j in range(n) if j!=i),key=lambda j:(sd[j]-sd[i]).length):
                g=.012+.034*random.Random(min(i,j)*31+max(i,j)).random(); no=(sd[j]-sd[i]).normalized()
                e=bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(sd[i]+sd[j])/2-no*g/2,plane_no=no,clear_outer=True)["geom_cut"]; e=[x for x in e if isinstance(x,bmesh.types.BMEdge)]
                if e: bmesh.ops.holes_fill(b,edges=e,sides=0)
                if not b.faces: break
            if b.faces: add("IronWarm",b,warm)
        add("Molten",ring(PM,(WARM-R(1))*s,(TIP+R(1))*s,8))
        add("Tip",ring(PS,TIP*s,END*s,5),tipc)
    a_=[-120,-80,-40,0,40,80,120]
    for a in a_:
        for sg in(-1,1):
            c=pol(.78*U,R(a),sg*.082*U); q=[]; rr=.052*U
            q=[[c+V((rr*math.cos(t)*k,sg*rr*h,rr*math.sin(t)*k)) for t in[2*math.pi*j/12 for j in range(12)]] for k,h in((1,-.3),(1,.12),(.86,.48),(.52,.72),(.12,.80))]; add("Steel",grid(q))
    hs,ws,L,top,th,cz=(A[k] for k in("head_scale","handle_scale","length","top","angle","cross_z")); hf=S["hammer_front"]
    for s in(-1,1):
        Y=(.150+.125)*U if s>0 else (.150+.125+.215)*U
        T=X.Translation((0,Y,-cz*U))@X.Rotation(s*th,4,"Y")@X.Translation((0,0,top*U)); zz=lambda y:(y*hs if y<=.531 else .531*hs+(y-.531)*(L-.531*hs)/(2.466-.531))*U
        w=lambda h:h*ws*U
        wood=lambda p,n,c:(lambda q,v:(v,v*.98,v*.94))(T.inverted()@p,.74+.42*noise.noise(V(((T.inverted()@p).x*9,(T.inverted()@p).y*9,(T.inverted()@p).z*.8+s*9))))
        z0,z1=zz(.40),zz(1.60); add("Grip",lathe([(z0+(z1-z0)*i/14,w(.113+.006*math.cos(i*.9))) for i in range(15)],18,T,1,.94),wood)
        add("Grip",lathe([(zz(0),w(.095)),(zz(.02),w(.129)),(zz(.078),w(.145)),(zz(.14),w(.145))],12,T,1,.85),wood)
        z0,z1=zz(1.38),zz(2.27); n=14; turns=9; pt=(z1-z0)/(turns+1); b=bmesh.new(); C_=[]
        for i in range(turns*n+1):
            a=2*math.pi*i/n; C_.append([b.verts.new(T@V((w(rr)*math.cos(a),w(rr)*math.sin(a),-(z0+pt*(i/n+dz))))) for dz,rr in((0,.134),(.10,.140),(.80,.134),(.97,.114))])
        for i in range(len(C_)-1):
            for k in range(3): b.faces.new((C_[i][k],C_[i+1][k],C_[i+1][k+1],C_[i][k+1]))
            if i+n+1<len(C_): b.faces.new((C_[i][3],C_[i+1][3],C_[i+n+1][0],C_[i+n][0]))
        for lp in([C_[i][0] for i in range(n+1)]+[C_[0][k] for k in(3,2,1)],[C_[-1-i][3] for i in range(n+1)]+[C_[-1][k] for k in(0,1,2)]):   # the strap's two ends, hidden under band and pommel
            m_=b.verts.new(sum((v.co for v in lp),V())/len(lp))
            for i in range(len(lp)): b.faces.new((lp[i-1],lp[i],m_))
        bmesh.ops.recalc_face_normals(b,faces=b.faces); add("Leather",lathe([(zz(1.42),w(.119)),(zz(2.30),w(.119))],14,T),lambda p,n,c:(.6,.6,.6))
        add("Leather",b,lambda p,n,c:(lambda v:(v,v,v))(.80+.26*noise.noise(p*3.2)))
        for z_ in(1.39,): add("Leather",lathe([(zz(z_)-.05,w(.125)),(zz(z_)-.04,w(.148)),(zz(z_)+.04,w(.148)),(zz(z_)+.05,w(.125))],14,T),lambda p,n,c:(.72,.72,.72))
        add("Collar",lathe([(zz(2.215),w(.120)),(zz(2.225),w(.152)),(zz(2.30),w(.158)),(zz(2.41),w(.160)),(zz(2.445),w(.145)),(zz(2.466),w(.10))],14,T))
        # head: a sledge, two octagonal faces, a waist and a thicker eye block (outline = hammer_front, hammer_side)
        c=zz(.311); H=hs*U; rows=[]
        for x,h,d,ch in((-.524,.170,.160,.070),(-.492,.222,.206,.088),(-.330,.222,.206,.088),(-.235,.222,.206,.026),(-.08,.222,.206,.026),(.08,.222,.206,.026),(.235,.222,.206,.026),(.330,.222,.206,.088),(.492,.222,.206,.088),(.524,.170,.160,.070)):
            q=[(-d+ch,-h),(d-ch,-h),(d,-h+ch),(d,h-ch),(d-ch,h),(-d+ch,h),(-d,h-ch),(-d,-h+ch)]; rows.append([T@V((x*H,yy*H,-c+zq*H)) for yy,zq in q])
        b=grid(rows); bmesh.ops.bevel(b,geom=[e for e in b.edges if e.is_manifold and e.calc_face_angle(0)>R(24)],offset=.018,segments=1,affect="EDGES",clamp_overlap=True); bmesh.ops.triangulate(b,faces=b.faces); bmesh.ops.subdivide_edges(b,edges=[e for e in b.edges if e.calc_length()>.42],cuts=1); bmesh.ops.triangulate(b,faces=b.faces)
        for v in b.verts: k=noise.noise(v.co*2.6); v.co+=v.normal*(-.05*max(0,k-.22))
        add("Head",b,lambda p,n,c:(lambda v:(v,v,v*1.0))(.80-.20*(sorted(abs(q) for q in T.to_3x3().inverted()@n)[1]>.35)+.26*noise.noise(p*1.7)+.12*noise.noise(p*5)+.06*max(-1,min(1,n.z))))
    BASE=dict(Iron="#747A83",Web="#6E7682",IronWarm="#FFC8A0",Molten="#FF6A1E",Tip="#FF9A3C",Steel="#8B929B",Head="#92979C",Collar="#868D95",Grip="#8E5C34",Leather="#5E3724")
    LIT=["Molten","Tip"]; RAW={"IronWarm"}; FLAT={"Web"}; SHARP=dict(Head=18,Collar=30,Leather=32,Web=14); GR=[{"Iron","Web","IronWarm","Steel"},{"Head","Grip","Leather","Collar"}]
else:
    Q=S["whole"]; ho=Q["hole"]; gx=.207*U
    P=both([(ho,.075),(ho+.012,.098),(.640,.098),(.650,.080),(.664,.080),(.674,.092),(.735,.092),(.800,.092),(.812,.066),(.838,.066),(.850,.100),(.935,.112),(.952,.108),(.988,.080),(1.0,.060)])
    ea=lambda r:math.pi-math.asin(gx/r)
    satin=lambda p,n,c:(lambda a,k:(lambda v:(v,v,v*1.01))(.70+.24*(.5+.5*math.cos(2*a-1.1))**2+.06*(k>.85)-.05*(k<.66)+.10*(min(abs(k-j) for j in(.664,.85,.988,ho+.012))<.006)))(math.atan2(p.x,p.z),math.hypot(p.x,p.z)/U)
    add("Silver",ring(P,lambda r:-ea(r),ea,88),satin)
    for s in(-1,1):   # the tray of round stones
        for f in(-1,1):
            add("Tray",ring([(.655*U,f*.088*U),(.655*U,f*.097*U),(.775*U,f*.097*U),(.775*U,f*.088*U)],s*R(92),s*R(155),12))
            for a in(97.5,108,118.3,129,139.6,149.6):
                c=pol(.714*U,s*R(a),f*.094*U); rr=.046*U; e=lambda k,h,n,o=0:[c+V((rr*k*math.cos(2*math.pi*(j+o)/n),f*h*U,rr*k*math.sin(2*math.pi*(j+o)/n))) for j in range(n)]
                add("Spark",hull(e(1,0,8)+e(1,.012,8)+e(.70,.026,8,.5)+e(0,.034,1)),lambda p,n,c,q=c,f=f:(lambda v:(v*.96,v*.98,v))(.66+.34*(int((math.atan2(c.x-q.x,c.z-q.z)/math.pi*8)//1)%2)))
    gf=S["gem_front"]; import numpy as np; _t=np.array([a for a,_ in gf]); _h=np.array([b for _,b in gf]); _q=np.append(_t[:-1],1.); _x=np.linspace(0,1,41); _w=np.interp(_x,_q,_h); _w=np.where(_x>.74,.334*np.sqrt(np.clip(1-((_x-.60)/.405)**2,0,1)),_w); _w=np.convolve(np.pad(_w,2,mode="edge"),[.1,.2,.4,.2,.1],"valid"); _w[0]=.004; _w[-1]=.02
    out=lambda t:float(np.interp(t,_x,_w))   # measured half width, rounded at the belly
    PT=[0,.055,.15,.27,.41,.57,.73,.87,.965]   # spacing down one side: point first
    for g in S["gems"]:
        an=g["angle"]; w_=an+g["twist"]; L=g["length"]*U; ax=pol(1,w_); sd=V((ax.z,0,-ax.x)); o=pol(g["r"]*U,an)
        def at(t,side,k,y,g=g,ax=ax,sd=sd,o=o,L=L):   # k = share of the outline, shrunk towards the gem's belly
            c=o+ax*(-.07*L); p=o+ax*(.5-t)*L+sd*side*out(t)*g["width"]*L; q=c+(p-c)*k; return q+V((0,y*L,0))
        half=[(t,1) for t in PT]+[(1.0,1)]+[(t,-1) for t in PT[:0:-1]]; N=len(half); mid=[((half[i][0]+half[(i+1)%N][0])/2,(half[i][1] if 0<half[i][0]<1 else half[(i+1)%N][1])) for i in range(N)]
        GY=.112*U/L; pts=[at(t,s,1,y) for t,s in half for y in(-GY-.012,GY+.012)]
        for f in(-1,1): pts+=[at(t,s,.80,f*(GY+.072)) for t,s in mid]+[at(t,s,.56,f*(GY+.108)) for t,s in half[::2]]+[at(t,s,.27,f*(GY+.122)) for t,s in half[1::2]]+[at(.57,1,0,f*(GY+.127))]
        b=hull(pts); bmesh.ops.dissolve_limit(b,angle_limit=R(1.5),verts=b.verts,edges=b.edges)
        cc=o+ax*(-.07*L); r3=random.Random(int(an*100)+50); tone={}
        def cut(p,n,c,cc=cc,ax=ax,sd=sd,L=L,tone=tone,r3=r3):
            e=c-cc; k=(round(e.dot(ax)/L*22),round(abs(e.dot(sd))/L*22),n.y>0); t=tone.setdefault(k,r3.random()); f=abs(n.y)
            base=mixc((.34,.22,.42),(1,1,1),t**1.7)
            u=(p-cc).dot(ax)/L; return tuple(min(1,x*(.98-.40*u)) for x in base)   # light gathers at the round end, like the sheet
        add("Gem",b,cut)
        FT=[0,.03,.08,.14,.21,.29,.38,.47,.56,.65,.73,.80,.86,.91,.95,.98]; hf_=[(t,1) for t in FT]+[(1.0,1)]+[(t,-1) for t in FT[:0:-1]]; dense=[at(t,s,1.03,0) for t,s in hf_]
        for f in(-1,1): add("Bezel",tube([p+V((0,f*(GY+.004)*L,0)) for p in dense],.034*L,6,True))
        e=GY+.004; add("Bezel",grid([[at(t,s,k,y) for t,s in hf_] for k,y in((1.07,-e),(1.07,e),(.93,e),(.93,-e),(1.07,-e))],caps=False))
        for t,s in((.115,1),(.115,-1),(.72,1),(.72,-1)):
            for f in(-1,1): add("Bezel",tube([at(t,s,1.10,f*(GY-.02)),at(t,s,1.13,f*(GY+.03)),at(t,s,1.04,f*(GY+.085)),at(t,s,.90,f*(GY+.098)),at(t,s,.79,f*(GY+.090))],[.030*L,.040*L,.042*L,.036*L,.014*L],7))
    BASE=dict(Silver="#B2B6BE",Tray="#4A4D54",Spark="#F4F7FF",Gem="#CDA6F4",Bezel="#C9CCD2"); LIT=[]; RAW={"Gem","Spark"}; GR=[{"Silver","Tray"},{"Gem","Bezel"}]; FLAT={"Gem","Spark"}
json.dump(BASE,open(os.path.join(D,"colours.json"),"w"),indent=1)
hx=lambda h:[(lambda v:v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4)(int(h[i:i+2],16)/255) for i in(1,3,5)]
def finish(n,bs):
    me=bpy.data.meshes.new(n); al=bmesh.new(); lay=al.loops.layers.float_color.new("Col")
    for b,c in bs:
        bmesh.ops.remove_doubles(b,verts=b.verts,dist=1e-4); bmesh.ops.triangulate(b,faces=b.faces); bmesh.ops.dissolve_degenerate(b,dist=.0005,edges=b.edges); bmesh.ops.triangulate(b,faces=b.faces); bmesh.ops.recalc_face_normals(b,faces=b.faces)
        if b.calc_volume(signed=True)<0: bmesh.ops.reverse_faces(b,faces=b.faces)   # recalc guesses wrong on thin dished shells
        b.normal_update()
        L=b.loops.layers.float_color.new("Col")
        for f in b.faces:
            m=f.calc_center_median()
            for l in f.loops: q=c(l.vert.co,f.normal,m if n in FLAT else l.vert.co) if c else (1,1,1); l[L]=[(lambda v:v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4)(max(0,min(1,x))) for x in q]+[1]
        t=bpy.data.meshes.new("t"); b.to_mesh(t); al.from_mesh(t); b.free()
    op=sum(not e.is_manifold for e in al.edges); al.to_mesh(me); al.free(); o=bpy.data.objects.new(n,me); bpy.context.collection.objects.link(o)
    if n not in FLAT:
        bpy.ops.object.select_all(action="DESELECT"); o.select_set(True); bpy.context.view_layer.objects.active=o; bpy.ops.object.shade_smooth_by_angle(angle=R(SHARP.get(n,38)))
    print("PART",n,len(me.polygons),"open",op); return o
OBJ={n:finish(n,b) for n,b in G.items()}
keepTip={n:[tuple(c.color) for c in OBJ[n].data.color_attributes["Col"].data] for n in OBJ if n=="Tip"}
AS.shade(OBJ,LIT,GR,L=.6,raw=RAW,tone={"Iron":1,"Web":1,"Head":1,"Grip":1,"Leather":1,"Silver":0,"Bezel":0})
enc=lambda x:1.055*x**(1/2.4)-.055 if x>.0031308 else 12.92*x
for n,c in keepTip.items():
    for d,q in zip(OBJ[n].data.color_attributes["Col"].data,c): d.color=[enc(x) for x in q[:3]]+[1]
for o in OBJ.values(): o.data.transform(X.Rotation(math.pi,4,"Z"))   # Roblox turns the import half round
AS.export(OBJ,os.path.join(D,W+"_back.glb"),LIT)
for o in OBJ.values(): o.data.transform(X.Rotation(math.pi,4,"Z"))
json.dump({n:[[round(v,4) for v in ((V(o.bound_box[0])+V(o.bound_box[6]))/2)],[round(v,4) for v in o.dimensions]] for n,o in OBJ.items()},open(os.path.join(D,"parts.json"),"w"),indent=1)
print("TOTAL",sum(len(o.data.polygons) for o in OBJ.values()))
for n,o in OBJ.items():
    m=bpy.data.materials.new(n); m.use_nodes=True; t=m.node_tree; b=next(k for k in t.nodes if k.type=="BSDF_PRINCIPLED"); a=t.nodes.new("ShaderNodeVertexColor"); a.layer_name="Col"; g=t.nodes.new("ShaderNodeGamma"); g.inputs[1].default_value=2.2; x=t.nodes.new("ShaderNodeMix"); x.data_type="RGBA"; x.blend_type="MULTIPLY"; x.inputs[0].default_value=1; x.inputs[6].default_value=(*hx(BASE[n]),1)
    t.links.new(a.outputs[0],g.inputs[0]); t.links.new(g.outputs[0],x.inputs[7]); t.links.new(x.outputs[2],b.inputs["Base Color"])
    b.inputs["Metallic"].default_value=.55 if n in("Iron","Head","Steel","Collar","Silver","Bezel","Tray") else 0; b.inputs["Roughness"].default_value=.12 if n=="Gem" else .38 if W=="gemstone" else .5
    if n in LIT: t.links.new(x.outputs[2],b.inputs["Emission Color"]); b.inputs["Emission Strength"].default_value=1.1
    o.data.materials.clear(); o.data.materials.append(m)
src=open(os.path.join(HERE,"elemental/make_back.py"),encoding="utf8").read(); i=src.index("# ---- preview:")
def mat(n,c,m,r,*k):
    x=bpy.data.materials.new(n); x.use_nodes=True; b=next(k for k in x.node_tree.nodes if k.type=="BSDF_PRINCIPLED"); b.inputs["Base Color"].default_value=(*c,1); b.inputs["Roughness"].default_value=r; return x
Vector,Matrix=V,X; exec(src[i:src.index('if "--export" in')])
shot("front",0); shot("three",35); shot("back",180); shot("side",90); shot("plate",0,True,False); shot("plateback",180,True,False); AS.proof(OBJ,D,lambda n:shot(n,0,True,False))
