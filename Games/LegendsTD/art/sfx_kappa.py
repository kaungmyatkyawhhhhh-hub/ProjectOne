# Sounds for the Kappa's river, one file: splash, bubbles, the big drum, a daruma knocking on the road, an umbrella snapping open, the water in his bowl. Tools from sfx.py.
c_=open("sfx.py").read(); exec(c_[:c_.index("S=dict(")])
def drops(n,d,lo,hi,seed): # single drops: a short rising note each
    r=np.random.default_rng(seed); o=np.zeros(int(R*(d+.12)))
    for _ in range(n): f=r.uniform(lo,hi); x=env(sw(f,f*1.7,.07,3),.002,45)*r.uniform(.3,1); i=int(R*r.uniform(0,d)); o[i:i+len(x)]+=x
    return o
def bub(n,d,seed):
    r=np.random.default_rng(seed); o=np.zeros(int(R*(d+.2)))
    for k in range(n): f=r.uniform(180,420); x=env(sw(f,f*2.1,.13,2),.008,20)*r.uniform(.4,1); i=int(R*(k/n*d+r.uniform(0,.03))); o[i:i+len(x)]+=x
    return o
S=dict(
 splash=(mix((0,env(sw(210,60,.25,8),.002,14),.8),(0,env(ns(.55,400,6500),.006,7),1),(.05,env(ns(.8,1800,9000),.08,5),.45),(.18,drops(16,.5,700,2100,2),.35)),.8),
 bubble=(bub(9,.7,4),.4),
 drum=(mix((0,env(sw(120,62,.9,9,(1,.45,.2)),.002,4.5),1),(0,env(ns(.05,300,2200),.0005,60),.4)),.9),
 knock=(mix((0,env(sw(520,430,.12,5,(1,.5,.35)),.0008,34),1),(.13,env(sw(480,410,.1,5,(1,.5,.35)),.0008,40),.6),(.22,env(sw(500,420,.08,5,(1,.5,.3)),.0008,46),.35)),.5),
 flap=(mix((0,env(ns(.09,500,5200),.012,30),1),(.07,env(ns(.12,300,2600),.004,26),.8),(.07,env(sw(300,150,.1,5),.001,30),.5)),.45),
 bowl=(mix((0,env(sw(1046,1046,1.6,1,(1,.0,.35,.0,.12)),.002,2.6),1),(0,env(sw(1052,1052,1.6,1),.002,2.8),.7),(.1,drops(12,.5,900,2400,7),.5)),.5))
exec(c_[c_.index("o=[];at=0"):].replace("sound/sfx.wav","sound/sfx_kappa.wav"))
