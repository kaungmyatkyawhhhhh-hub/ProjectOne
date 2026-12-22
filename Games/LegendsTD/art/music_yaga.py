# Our own winter forest music for Baba Yaga (balalaika, button accordion, bass, wooden spoons): home, waves, boss. Same tools and key (A minor) as music.py.
# Written here note by note, no samples, no folk tune quoted.   python music_yaga.py outdir -> music.ogg and the Luau loop times. 8 steps a bar.
import os,sys
c_=open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"music.py"),encoding="utf-8").read()
exec(c_[:c_.index("def waves():")].replace("bars*6*s.e","bars*8*s.e").replace("bar*6+ei","bar*8+ei").replace("6*t.e","8*t.e"))
CH.update(III=(3,5,7),VI=(6,8,10),VII=(7,9,11))
def bala(t,bar,phrase,ch,g=1,up=12,th=False,trem=True):      # long notes are rolled, as on a balalaika
    w=phrase.split()
    for i,x in enumerate(w):
        if x==".": continue
        n=1
        while i+n<len(w) and w[i+n]==".": n+=1
        d=int(x); hits=[(0,1)] if n==1 or not trem else [(k*.5,1 if k==0 else .5+.12*(k%2==0)) for k in range(min(n*2,8))]
        for a,v in hits:
            v*=g*(1 if i%4==0 else .85)*rng.uniform(.9,1.06); t.put("harp",t.at(bar,i+a),pluck(t.deg(d,ch=="V")+up,.55,.78,.994),v,.15)
            if th: t.put("harp",t.at(bar,i+a)+.004,pluck(t.deg(d-2,ch=="V")+up,.5,.7,.994),v*.55,.35)
def reed(t,bar,ei,m,n,g,pan):                                # accordion: two reeds a little apart
    L=int((n*t.e+.05)*R); tt=np.arange(L)/R; f=440*2**((m-69)/12); x=0
    for q,p in((.9965,0),(1.0035,.4)): x=x+sum(np.sin(2*np.pi*(f*q*k*tt+p*k))/k**1.15*(1 if k%2 else .6) for k in range(1,int(min(9,9000/f))+1))
    t.put("reed",t.at(bar,ei),x*np.minimum(1,tt/.02)*np.minimum(1,(L/R-tt)/.05),g,pan)
def squeeze(t,bar,ch,g=1,pat=(2,6)):                         # um-PAH chords
    for m in sorted(57+(t.deg(d,ch=="V")-57)%12 for d in CH[ch][:3]):
        for p in pat: reed(t,bar,p,m,.8 if len(pat)>1 else 7.6,g*.4,-.35)
def song(t,bar,phrase,ch,g=1,up=0):
    w=phrase.split()
    for i,x in enumerate(w):
        if x!=".":
            n=1
            while i+n<len(w) and w[i+n]==".": n+=1
            reed(t,bar,i,t.deg(int(x),ch=="V")+up,n*.92,g,-.1)
def spoons(t,bar,pat="x.xxx.x.",g=1):
    for i,c in enumerate(pat):
        if c!=".":
            for a,f,v in((0,2100,1),(.012,2900,.6)): n=int(.04*R); tt=np.arange(n)/R; t.put("maracas",t.at(bar,i)+a,(np.sin(2*np.pi*f*tt)+.4*bp(rng.normal(size=n),1500,6000))*np.exp(-tt*130),g*v*(1 if c=="X" else .6),.4 if i%2 else -.3)
def bell(t,bar,phrase,ch,g=1):
    for i,x in enumerate(phrase.split()):
        if x!=".": n=int(1.6*R); tt=np.arange(n)/R; f=440*2**((t.deg(int(x),ch=="V")+24-69)/12); t.put("bell",t.at(bar,i),sum(a*np.sin(2*np.pi*f*k*tt)*np.exp(-tt*q) for k,a,q in((1,1,3),(2.76,.35,7),(5.4,.12,14)))*np.minimum(1,tt/.002),g*rng.uniform(.9,1.05),.3)
def stomp(t,bar,pat,g=1):
    for i,c in enumerate(pat):
        if c!=".": drum(t,t.at(bar,i),58 if c=="X" else 84,g*(1 if c=="X" else .6),8)
UP=((0,0),(4,1)); RUN=((0,0),(2,0),(4,1),(6,1))
A=(["8 . 7 8 9 . 8 .","6 . 8 6 4 . . .","5 6 7 8 9 7 5 .","8 . 5 . 3 . . ."],["I","IV","V","I"])
A2=(["8 . 7 8 9 . 8 .","6 . 8 6 11 . 8 .","9 8 7 6 5 6 7 9","8 . 5 . 8 . . ."],["I","IV","V","I"])
B=(["10 . 8 . 6 8 10 .","9 . 7 . 5 7 9 .","8 9 8 6 4 6 8 .","7 . 9 . 11 . . ."],["VI","III","IV","V"])
B2=(["10 . 12 . 13 12 10 .","9 . 12 . 9 7 5 .","8 6 8 11 10 9 8 6","5 7 9 11 9 8 7 5"],["VI","III","IV","V"])
def waves():
    t=Track(150,40,MIN); b=0
    def block(s,lead="bala",th=False,back=1,sp=1,bs=UP):
        nonlocal b
        for p,c in zip(*s):
            if lead!="song": bala(t,b,p,c,th=th)
            if lead!="bala": song(t,b,p,c,.8 if lead=="song" else .35,0)
            bass(t,b,c,bs); back and squeeze(t,b,c,back); sp and spoons(t,b,"X.xxX.x." if b%4<3 else "XxxxXxxx",sp); b+=1
    block(A,back=0,sp=.6);block(A2);block(B,"both");block(B2,"both",True,bs=RUN);block(A,"song",sp=1);block(A2,"both",True)
    block(B,"song",back=.7,sp=.6);block(B2,"both",True,bs=RUN);block(A,"both",True,bs=RUN);block(A2,"both",True,bs=RUN)
    return t,mix(t,dict(harp=-3,bass=-7,reed=-9,maracas=-20),.26,-17)
def boss():
    t=Track(172,44,MIN); b=0
    H=(["1 1 . 1 3 . 5 .","6 6 . 5 4 . 6 .","5 5 . 4 2 . 5 .","1 . 3 . 5 7 . ."],["I","VI","V","I"]); H2=(["8 8 . 8 10 . 12 .","13 13 . 12 11 . 8 .","12 11 9 8 7 9 5 7","8 . 5 . 1 . . ."],["I","IV","V","I"])
    C=(["8 5 3 5 8 5 3 5","8 6 4 6 8 6 4 6","9 7 5 7 9 7 5 7","8 5 3 5 10 8 5 3"],["I","IV","V","I"]); K=(["8 . . . 8 . . .","6 . . . 6 . . .","7 . . . 9 . . .","5 7 9 11 9 7 5 7"],["I","VI","V","V"])
    def block(s,lead="bala",th=False,up=12,st="X..xX.x.",lo=.8,back=1):
        nonlocal b
        for p,c in zip(*s):
            if lead!="song": bala(t,b,p,c,th=th,up=up,trem=lead!="run")
            if lead in("song","both"): song(t,b,p,c,.6,0)
            bass(t,b,c,RUN); low(t,b,c,lo); back and squeeze(t,b,c,back); stomp(t,b,st if b%4<3 else "X.xxXxxx"); spoons(t,b,"x.xxx.xx",.9); b+=1
    block(H,"both",up=0);block(H2,"both");block(H,"both",True);block(H2,"both",True);block(C,"run");block(C,"run",True);block(K,"song",st="X...X...",lo=1.1,back=0);block(B,"both",True);block(B2,"both",True);block(H,"both",True);block(H2,"both",True)
    return t,mix(t,dict(harp=-4,bass=-8,reed=-8,maracas=-21,drum=-6,low=-12),.28,-16)
def home():
    t=Track(100,20,MIN); M=[("5 . . 8 . . 7 .","I"),("6 . . 4 . . . .","IV"),("7 . . 9 . . 7 .","V"),("8 . . . . . . .","I"),("10 . . 8 . . 6 .","VI"),("9 . . 7 . . 5 .","III"),("8 . 6 . 4 . 6 .","IV"),("7 . . . 5 . . .","V"),("8 . . 10 . . 8 .","I"),("6 . . . . . . .","VI"),("7 . 8 . 9 . 7 .","V"),("8 . . . . . . .","I")]
    for b in range(20):
        p,c=M[b%12 if b<12 else b-12]; bell(t,b,p,c,.9); bala(t,b,f"{CH[c][0]} {CH[c][1]} {CH[c][2]} {CH[c][1]} "*2,c,.5,up=0); bass(t,b,c,((0,0),(4,1)),.8)
        if b>=8: squeeze(t,b,c,.6,(0,)); spoons(t,b,"x...x.x.",.5)
        if b>=12: song(t,b,p,c,.35,0)
    return t,mix(t,dict(harp=-6,bass=-9,bell=-4,reed=-14,maracas=-27),.4,-19)
exec(c_[c_.index("parts=[];at=0"):])
