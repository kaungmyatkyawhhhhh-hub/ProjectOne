# Our own river music for the Kappa (koto, shamisen, bamboo flute, big drum, hand bell): home, waves, boss. Five-note scales on A, same tools as music.py.
# Written here note by note, no samples, no folk tune quoted.   python music_kappa.py outdir -> music.ogg and the Luau loop times. 8 steps a bar.
import os,sys
c_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"music.py"),encoding="utf-8").read()
exec(c_[:c_.index("def waves():")].replace("bars*6*s.e","bars*8*s.e").replace("bar*6+ei","bar*8+ei"))
SUN,FAIR,DARK=[0,2,4,7,9],[0,3,5,7,10],[0,2,3,7,8]                          # home, festival, under water
Track.n5=lambda s,d:57+12*((d-1)//5)+s.scale[(d-1)%5]
hz=lambda m:440*2**((m-69)/12)
def notes(phrase):                                                          # (step, degree, length); "." holds
    w=phrase.split(); i=0
    while i<len(w):
        n=1
        while i+n<len(w) and w[i+n]==".": n+=1
        if w[i] not in("-","."): yield i,int(w[i]),n
        i+=n
def koto(t,bar,phrase,g=1,up=12,low=True,roll=False):                       # long singing strings, the octave below under strong beats
    for i,d,n in notes(phrase):
        m=t.n5(d)+up; v=g*(1 if i%4==0 else .82)*rng.uniform(.9,1.06); t.put("koto",t.at(bar,i),pluck(m,1.6,.62,.998),v,.15)
        if low and i%4==0: t.put("koto",t.at(bar,i),pluck(m-12,1.6,.45,.998),v*.5,-.1)
        if roll and n>=3:
            for k in range(1,n*2): t.put("koto",t.at(bar,i+k*.5),pluck(m,.7,.6,.996),v*(.25+.4*k/(n*2)),.15)
def run(t,bar,ei,a,b,g=.5):                                                 # a sweep over the strings
    s=range(a,b+1) if b>a else range(a,b-1,-1)
    for k,d in enumerate(s): t.put("koto",t.at(bar,ei)+k*.045,pluck(t.n5(d)+12,1.4,.6,.998),g*(.6+.4*k/len(s)),-.5+k/len(s))
def sham(t,bar,phrase,g=1,up=0):                                            # three strings and a slap on the skin
    for i,d,n in notes(phrase):
        v=g*(1 if i%2==0 else .75)*rng.uniform(.9,1.06); L=int(.05*R); tt=np.arange(L)/R
        t.put("sham",t.at(bar,i),pluck(t.n5(d)+up,.42,.92,.988),v,-.3); t.put("sham",t.at(bar,i),bp(rng.normal(size=L),500,2600)*np.exp(-tt*110),v*.22,-.3)
def flute(t,bar,phrase,g=1,up=12,air=.12,pan=.2,grace=False):               # bamboo flute: slides into the note, breath, the shake grows
    for i,d,n in notes(phrase):
        L=int((n*t.e*.96+.05)*R); tt=np.arange(L)/R; f=hz(t.n5(d)+up)*2**((-.8*np.exp(-tt*22)+.28*np.minimum(1,tt/.6)*np.sin(2*np.pi*5.2*tt))/12)
        if grace and n>1: f=f*np.where(tt<.05,2**(2.2/12),1)
        p=2*np.pi*np.cumsum(f)/R; e=np.minimum(1,tt/.035)*np.minimum(1,(L/R-tt)/.07)*(.82+.18*np.minimum(1,tt/.4))
        c=hz(t.n5(d)+up); t.put("flute",t.at(bar,i),(np.sin(p)+.28*np.sin(2*p)+.1*np.sin(3*p)+air*bp(rng.normal(size=L),c*.8,min(c*3,9000))*(1+2.5*np.exp(-tt*30)))*e,g*rng.uniform(.93,1.04),pan)
def taiko(t,bar,pat,g=1):                                                   # X = the big skin, x = softer, o = small drum, k = the wooden edge
    for i,c in enumerate(pat):
        if c in"Xx": drum(t,t.at(bar,i),56 if c=="X" else 62,g*(1 if c=="X" else .55),6)
        elif c=="o": drum(t,t.at(bar,i),150,g*.45,18)
        elif c=="k": n=int(.05*R); tt=np.arange(n)/R; t.put("wood",t.at(bar,i),(np.sin(2*np.pi*980*tt)+.5*np.sin(2*np.pi*1630*tt)+.3*bp(rng.normal(size=n),900,4000))*np.exp(-tt*95),g*rng.uniform(.8,1),.35)
def kane(t,bar,pat,g=1):                                                    # the little brass bell of a street feast
    for i,c in enumerate(pat):
        if c!=".": n=int((.5 if c=="X" else .12)*R); tt=np.arange(n)/R; t.put("kane",t.at(bar,i),sum(a*np.sin(2*np.pi*1870*k*tt) for k,a in((1,1),(1.52,.6),(2.41,.35)))*np.exp(-tt*(9 if c=="X" else 40)),g*(1 if c=="X" else .5),.45)
def deep(t,bar,d,hits=(0,4),g=1):
    m=t.n5(d)-24; m+=12 if m<33 else 0
    for i in hits: x=pluck(m,.9,.2,.996); tt=np.arange(len(x))/R; t.put("bass",t.at(bar,i),lp(x,900)*.6+.7*np.sin(2*np.pi*hz(m)*tt)*np.exp(-tt*5),g*(1 if i==0 else .8))
def drone(t,bar,d,g,bars=1):
    n=int(8*bars*t.e*R)+4000; tt=np.arange(n)/R; f=hz(t.n5(d)-12); x=sum(((tt*f*q+p)%1)*2-1 for q,p in((1,0),(1.004,.3),(1.5,.6))); t.put("low",bar*8*t.e,lp(x,480)*np.minimum(1,tt/.08)*np.minimum(1,(n-np.arange(n))/4000),g)
A=(["6 . 5 6 8 . 6 .","5 . 4 3 5 . . .","6 6 8 9 8 . 6 .","5 4 3 4 1 . . ."],[1,4,3,1]); A2=(["6 . 5 6 8 . 9 .","11 . 9 8 9 . . .","8 9 8 6 5 . 6 .","4 5 4 3 1 . . ."],[1,3,4,1])
B=(["11 . . 9 8 . 9 .","8 . . 6 5 . . .","9 . . 8 6 . 8 .","5 . 6 . 8 . . ."],[3,1,4,5]); B2=(["11 . . 13 11 . 9 .","8 . 9 . 11 . . .","9 8 6 5 6 8 9 11","8 . 6 . 6 . . ."],[3,1,4,1])
CHUG=("1 6 4 6 1 6 5 6","3 6 5 6 3 6 5 6","4 6 5 6 4 8 6 5","1 6 4 6 6 5 4 3")
def waves():
    t=Track(140,40,FAIR); b=0
    def block(s,lead="sham",tk="X.koX.kk",kn="X.xxX.xx",g=1):
        nonlocal b
        for q,(p,d) in enumerate(zip(*s)):
            if "sham" in lead: sham(t,b,p,1,12)
            else: sham(t,b,CHUG[q],.55)
            if "koto" in lead: koto(t,b,p,.9)
            if "flute" in lead: flute(t,b,p,.8,24 if "high" in lead else 12,.09,grace=True)
            deep(t,b,d,(0,3,4,6)); tk and taiko(t,b,tk if q<3 else "X.xoXxXo",g); kn and kane(t,b,kn,g); b+=1
        run(t,b-1,5,6,13,.4)
    block(A,"sham","X...k.k.",None,.8);block(A2,"sham koto");block(A,"flute");block(A2,"flute sham");block(B,"flute koto")
    block(B2,"flute koto","XxkoXxko");block(A,"koto","X...X.k.","x...x...",.7);block(B,"flute high");block(B2,"flute sham","XxkoXxko");block(A2,"flute koto sham","XokoXxXo")
    return t,mix(t,dict(koto=-4,sham=-7,flute=-7,bass=-8,drum=-8,wood=-21,kane=-25),.3,-17)
def boss():
    t=Track(164,44,DARK); b=0
    H=(["1 1 . 2 3 . 2 1","5 . 4 5 3 . . .","1 1 . 2 3 . 5 6","5 4 3 2 1 . . ."],[1,5,1,4]); H2=(["6 6 . 7 8 . 7 6","10 . 9 10 8 . . .","6 6 . 7 8 . 10 11","10 9 8 7 6 . . ."],[1,5,1,4])
    C=(["6 3 1 3 6 3 1 3","5 3 2 3 5 3 2 3","4 3 1 3 4 3 1 3","5 4 3 2 5 6 8 10"],[1,5,4,5]); W=(["11 . . . 10 . . .","8 . . . . . 7 .","6 . . . 8 . . .","7 . . . . . . ."],[1,4,1,5])
    def block(s,lead="sham",tk="X.xXo.Xo",g=1,lo=.8,kn=None):
        nonlocal b
        for q,(p,d) in enumerate(zip(*s)):
            if "sham" in lead: sham(t,b,p,1,12 if "up" in lead else 0)
            if "chug" in lead: sham(t,b,("1 1 3 1 1 3 2 1","5 5 3 5 5 3 2 3","1 1 3 1 1 3 5 3","5 4 3 2 1 2 3 5")[q],.7,0)
            if "koto" in lead: koto(t,b,p,1,12,roll="roll" in lead)
            if "flute" in lead: flute(t,b,p,.95,12,.2)
            deep(t,b,d,(0,2,4,5,6)); drone(t,b,d,lo); taiko(t,b,tk if q<3 else "XxXoXXXX",g); kn and kane(t,b,kn,.8); b+=1
    block(H);block(H,"sham koto");block(H2,"sham koto up");block(C,"koto chug","XokoXoko");block(W,"flute chug","X...x...",.8,1.1);block(W,"flute chug koto roll","X.x.X.xx",1,1.1)
    block(H,"sham koto",kn="X...X...");block(H2,"sham koto up","XoxXoXXo",kn="X.x.X.x.");block(C,"koto sham chug","XokoXoko");block(W,"flute chug koto roll","XoxXoXXo");block(H2,"sham koto up","XoxXoXXo",kn="X.xxX.xx")
    return t,mix(t,dict(koto=-5,sham=-5,flute=-6,bass=-8,drum=-5,wood=-20,kane=-26,low=-13),.26,-16)
def home():
    t=Track(88,20,SUN); M=[("6 . . 8 9 . 8 .",1),("6 . 5 . 4 . . .",4),("5 . . 6 8 . 6 .",5),("5 . . . . . . .",1),("9 . . 8 9 . 11 .",4),("8 . 6 . 8 . . .",1),("6 . 5 4 5 . 4 .",5),("3 . 2 . 1 . . .",1)]
    for b in range(20):
        p,d=M[b%8]; a=(1,3,4,6,8,6,4,3) if d==1 else (4,6,8,9,11,9,8,6) if d==4 else (2,4,5,7,9,7,5,4)
        koto(t,b," ".join(map(str,a)),.42,0,False); deep(t,b,d,(0,),.8)
        if b<8 or b>=16: koto(t,b,p,.95)
        if 4<=b<16: flute(t,b,p,.75 if b>=8 else .5,12,.2)
        if b%4==3: run(t,b,4,11,4,.35)
        if b>=8: taiko(t,b,"x...k.k.",.45)
    return t,mix(t,dict(koto=-4,flute=-9,bass=-11,drum=-20,wood=-29),.42,-19)
exec(c_[c_.index("parts=[];at=0"):])
