# The music of the win scenes, written to the seconds of the shots in WinSilbon / WinYaga. Same instruments as music.py and music_yaga.py, no samples.
# python music_won.py outdir -> won.ogg (both in one upload) and the Luau times.   His whistle has seven notes and never ends; here the harp gives the eighth.
import os,sys
H_=os.path.dirname(os.path.abspath(__file__)); y_=open(os.path.join(H_,"music_yaga.py"),encoding="utf-8").read(); m_=open(os.path.join(H_,"music.py"),encoding="utf-8").read()
NS_S={"__file__":__file__}; exec(m_[:m_.index("def waves():")],NS_S)
NS_Y={"__file__":os.path.join(H_,"music_yaga.py")}; exec(y_[:y_.index("UP=((0,0)")],NS_Y)
def canvas(ns,q,secs,scale,off,shift):
    T=ns["Track"]
    class W(T):
        def deg(s,d,lead=False): return T.deg(s,d,lead)+shift
        def at(s,bar,ei): return off+T.at(s,bar,ei)
    t=W(q,1,scale); t.n=int(secs*ns["R"]); return t
def silbon():                                        # D major, the key of his whistle
    n=NS_S; pl,R,rng=n["pluck"],n["R"],n["rng"]; t=canvas(n,186,14,n["MAJ"],7.9,-7); P=lambda at,m,g=.6,d=1.5,pan=0,b=.45,damp=.998: t.put("harp",at,pl(m,d,b,damp),g,pan)
    for at,m,g in((.15,50,.8),(.19,57,.5),(.95,53,.5),(1.0,45,.6)): P(at,m,g,2.2)                       # he lies in the dusk
    for i,m in enumerate((38,45,50,53,57,62,65,69)): P(1.3+i*.095,m,.25+.05*i,1)                      # up like a plank
    for at,m,g in((2.2,57,.45),(2.6,66,.8),(2.62,74,.6),(2.9,69,.4),(3.1,71,.4)): P(at,m,g,1.8)            # his eyes: the first major note
    for i,m in enumerate((43,55,59,62,67)): P(3.35+i*.075,m,.6,1.6,-.2+.1*i)                            # the bow
    for i,m in enumerate((62,64,66,67,69,71,73,74,76,78,79,81,83,85)): P(3.9+i*.066,m,.35+.02*i,.7,-.5+i*.07)   # the hat flies
    for at,m in((5.05,57),(5.25,62),(5.6,54),(5.62,62)): P(at,m,.75,.22,0,.4,.985)                      # it fits. nearly.
    for i,s in enumerate((0,2,4,5,7,9,11)): P(6.2+i*.17,62+s,.3+.05*i,1.4,-.3+.1*i); P(6.2+i*.17,50+s,.25+.04*i,1.4)
    k=int(1.5*R); tt=n["np"].arange(k)/R; np=n["np"]                                                       # the eighth note
    t.put("whistle",7.9,(np.sin(2*np.pi*1174.7*2*tt/1+.12*np.sin(2*np.pi*5.5*tt)))*np.minimum(1,tt/.02)*np.exp(-tt*1.6)*np.minimum(1,(1.5-tt)/.1),.8)
    for j,m in enumerate((38,50,57,62,66,69,74,78,86)): P(7.9+j*.008,m,.8,2)
    n["drum"](t,7.9,60,1.5,6)
    for b,(ph,c) in enumerate((("8 . 8 9 10 8","I"),("11 . 10 9 8 6","IV"),("9 7 9 11 12 14","V"))):
        n["harp"](t,b,ph,c,third=True,g=1.1); n["bass"](t,b,c,((0,0),(2,0),(4,1))); n["cuatro"](t,b,c,1.1); n["maracas"](t,b,1,fill=b==2); n["drum"](t,t.at(b,0),62,.7); n["drum"](t,t.at(b,4),82,.5)
    e=7.9+18*t.e
    for j,m in enumerate((38,50,57,62,66,69,74,78,81,86,90)): P(e+j*.01,m,1,2.6)                         # the card
    n["drum"](t,e,60,1.4,6); n["cuatro"](t,3,"I",1.2,"D.....")
    return t,n["mix"](t,dict(harp=-3,bass=-9,cuatro=-13,maracas=-22,drum=-10,whistle=-12),.34,-15)
def yaga():                                          # A minor, the last chord turns major
    n=NS_Y; pl,R,rng,np=n["pluck"],n["R"],n["rng"],n["np"]; t=canvas(n,150,14,n["MIN"],7.6,0); P=lambda at,m,g=.6,d=.55,pan=.1,damp=.994: t.put("harp",at,pl(m,d,.75,damp),g,pan)
    def ring(at,m,g): k=int(1.8*R); tt=np.arange(k)/R; f=440*2**((m-69)/12); t.put("bell",at,sum(a*np.sin(2*np.pi*f*q*tt)*np.exp(-tt*z) for q,a,z in((1,1,2.6),(2.76,.35,7),(5.4,.12,14)))*np.minimum(1,tt/.002),g,.2)
    for at,m,g in((.15,81,.8),(.7,76,.6),(1.25,77,.6),(1.6,72,.5)): ring(at,m,g)                                # snow falls on a tired house
    for at,m in((2.15,57),(2.35,60),(2.55,59),(2.95,57),(3.1,56)): P(at,m,.7,.16,0,.97)                      # who is there
    for at,m in((3.32,64),(3.32,69),(3.32,72),(3.36,76)): P(at,m,.8,.8)
    for i,m in enumerate((57,59,60,62,64,65,68,69,71,72,74,76,77,80)): P(3.9+i*.07,m,.4+.03*i,.5,-.4+.06*i)      # you jump
    n["stomp"] and n["drum"](t,4.9,58,1.2,7)
    for i in range(8): a=5.4+.8*(i/8)**.8; P(a,45+i*3,.5+.05*i,.5); P(a,57+i*3,.4+.05*i,.5)               # up on its legs
    g0=6.2
    for i in range(7): n["drum"](t,g0+i*.2,84 if i%2 else 58,.35+.12*i,9)
    for i in range(14): P(g0+i*.1,(64,71,76,71)[i%4]+(12 if i>7 else 0),.35+.045*i,.4,.3 if i%2 else -.3)
    for m,g in((52,.25),(56,.25),(59,.25),(64,.3)):
        L=int(1.38*R); tt=np.arange(L)/R; f=440*2**((m-69)/12); t.put("reed",g0,sum(np.sin(2*np.pi*f*k*tt)/k**1.15*(1 if k%2 else .6) for k in range(1,9))*(.15+.85*(tt/1.38)**1.5)*np.minimum(1,(1.38-tt)/.03),g,0)
    for b,(ph,c) in enumerate((("8 . 7 8 9 . 8 .","I"),("9 8 7 6 5 6 7 9","V"))):
        n["bala"](t,b,ph,c,th=True,g=1.1); n["song"](t,b,ph,c,.55); n["bass"](t,b,c,((0,0),(2,0),(4,1),(6,1))); n["squeeze"](t,b,c,1); n["stomp"](t,b,"X.x.X.x." if b==0 else "X.x.XxXx"); n["spoons"](t,b,"X.xxX.xx" if b==0 else "XxxxXxxx",1)
    e=10.8
    for j,m in enumerate((33,45,52,57,61,64,69,73,76,81)): P(e+j*.008,m,1,1.8,0,.997)
    for m in (57,61,64,69): L=int(.9*R); tt=np.arange(L)/R; f=440*2**((m-69)/12); t.put("reed",e,sum(np.sin(2*np.pi*f*k*tt)/k**1.15 for k in range(1,9))*np.minimum(1,tt/.02)*np.exp(-tt*2.5)*np.minimum(1,(.9-tt)/.05),.4)
    ring(e,93,.8); n["drum"](t,e,58,1.4,6)
    return t,n["mix"](t,dict(harp=-4,bass=-9,bell=-10,reed=-9,maracas=-22,drum=-9),.3,-15)
import numpy as np,subprocess
OUT=sys.argv[1]; R=NS_S["R"]; parts=[]; at=0; L=[]
for name,f in(("Silbon",silbon),("Yaga",yaga)):
    t,o=f(); o[:,-int(.5*R):]*=np.linspace(1,0,int(.5*R)); L.append(f"{name} = {{ {at/R:.3f}, {(at+t.n)/R-.05:.3f} }}"); np.save(f"{OUT}/won_{name}.npy",o.astype("f4")); x=np.concatenate([o,np.zeros((2,int(.3*R)))],1); parts.append(x); at+=x.shape[1]
x=np.concatenate(parts,1); open(f"{OUT}/w.raw","wb").write((x.T*32767).astype("<i2").tobytes()); ff=NS_S["subprocess"] and __import__("imageio_ffmpeg").get_ffmpeg_exe()
subprocess.run([ff,"-y","-loglevel","error","-f","s16le","-ar",str(R),"-ac","2","-i",f"{OUT}/w.raw","-c:a","libvorbis","-q:a","6",f"{OUT}/won.ogg"],check=True); os.remove(f"{OUT}/w.raw"); print("{ "+", ".join(L)+" }",os.path.getsize(f"{OUT}/won.ogg")//1024,"KB")
