# Our own joropo (harp, cuatro, maracas, bass): home, waves, boss. Written here note by note, no samples, no other song.
# Everything is laid on a circle (notes and echo that run past the end come back at the start), so the loops have no seam.
# python music.py outdir -> music.ogg (all three, one upload) and the Luau loop times. Numbers in a phrase = steps of the scale, 8 = high 1, one per eighth.
import sys,os,subprocess,numpy as np
from scipy.signal import lfilter,butter,sosfilt
R=44100; rng=np.random.default_rng(11); OUT=sys.argv[1]; os.makedirs(OUT,exist_ok=True)
MAJ,MIN=[0,2,4,5,7,9,11],[0,2,3,5,7,8,10]
def bp(x,lo,hi): return sosfilt(butter(2,[lo,hi],"band",fs=R,output="sos"),x)
def lp(x,f): return sosfilt(butter(2,f,fs=R,output="sos"),x)
memo={}
def pluck(m,dur,bright,damp=.998):       # a string: a burst of noise going round a loop
    k=(m,round(dur,2),bright,damp)
    if k not in memo:
        f=440*2**((m-69)/12); p=R/f-.5; n=int(p); fr=p-n; L=int(R*dur); x=np.zeros(L); e=np.random.default_rng(m).uniform(-1,1,n); e=lfilter([bright],[1,bright-1],e); e-=np.roll(e,max(1,n//5))*.7; x[:n]=e
        a=np.zeros(n+3); a[0]=1; a[n:n+3]=-damp*np.convolve([.5,.5],[1-fr,fr]); y=lfilter([1],a,x); y-=y.mean(); y*=np.minimum(1,np.arange(L)/40)*np.minimum(1,(L-np.arange(L))/(R*.05)); memo[k]=y/np.abs(y).max()
    return memo[k]
class Track:
    def __init__(s,q,bars,scale): s.e=30/q; s.n=int(round(bars*6*s.e*R)); s.buf={}; s.scale=scale; s.bars=bars
    def put(s,bus,t,x,g,pan=0):
        b=s.buf.setdefault(bus,np.zeros((2,s.n))); i=(int(round(t*R))+np.arange(len(x)))%s.n; a=(pan+1)*np.pi/4
        for c,v in((0,np.cos(a)),(1,np.sin(a))): np.add.at(b[c],i,x*g*v)
    def deg(s,d,lead=False): d-=1; v=57+12*(d//7)+s.scale[d%7]; return v+1 if lead and s.scale is MIN and d%7==6 else v
    def at(s,bar,ei): return (bar*6+ei)*s.e+rng.normal(0,.0025)
CH={"I":(1,3,5),"IV":(4,6,8),"V":(5,7,9,11),"vi":(6,8,10),"ii":(2,4,6)}
def harp(t,bar,phrase,ch,up=0,third=False,g=1):
    for i,w in enumerate(phrase.split()):
        if w==".": continue
        d=int(w); m=t.deg(d,ch=="V")+12+up; v=g*(1 if i in(0,3) else .84)*rng.uniform(.92,1.05); t.put("harp",t.at(bar,i),pluck(m,1.5,.5),v,.12)
        t.put("harp",t.at(bar,i),pluck(m-12,1.5,.4),v*.5,-.1)
        if third: t.put("harp",t.at(bar,i)+.004,pluck(t.deg(d-2,ch=="V")+12+up,1.3,.45),v*.5,.3)
def arp(t,bar,ch,pat,g=.5,up=0):
    c=CH[ch]; lad=sorted(t.deg(d+7*o,ch=="V") for d in c for o in(0,1,2))
    for i,k in enumerate(pat): t.put("harp",t.at(bar,i),pluck(lad[k]+up,1.1,.42),g*(1 if i%3==0 else .75)*rng.uniform(.9,1.05),-.35+.12*k)
def bass(t,bar,ch,hits=((0,0),(4,1)),g=1):
    c=CH[ch]
    for i,k in hits:
        m=t.deg(c[0] if k==0 else c[2])-24; m+=12 if m<33 else 0; x=pluck(m,.8,.2,.996); s=np.sin(2*np.pi*440*2**((m-69)/12)*np.arange(len(x))/R)*np.exp(-np.arange(len(x))/R*5); t.put("bass",t.at(bar,i),lp(x,900)*.6+s*.7,g)
def cuatro(t,bar,ch,g=1,pat="DuxuDx"):
    c=CH[ch][:3]; ns=sorted(57+(t.deg(d,ch=="V")-57)%12+o for d in c for o in(0,12))[1:5]
    for i,w in enumerate(pat):
        if w=="x": t.put("cuatro",t.at(bar,i),bp(rng.normal(size=int(.05*R)),900,5000)*np.exp(-np.arange(int(.05*R))/R*70),g*.5,.35); continue
        if w==".": continue
        for j,m in enumerate(ns if w=="D" else ns[::-1]): t.put("cuatro",t.at(bar,i)+j*.007,pluck(m,.32,.6,.985),g*(.5 if w=="D" else .3)*rng.uniform(.9,1.1),.35)
def maracas(t,bar,g=1,fill=False):
    for k in range(12):
        v=(1,.0,.35,.0,.8,.3,.45,.0,1,.0,.6,.3)[k] if not fill else (.8 if k%2==0 else .6)
        if v: d=int(.07*R); tt=np.arange(d)/R; t.put("maracas",t.at(bar,k/2),bp(rng.normal(size=d),3800,9500)*np.minimum(1,tt/.006)*np.exp(-tt*55),g*v*rng.uniform(.85,1.1),-.4 if k%4<2 else .4)
def drum(t,at,f,g,k=9):
    tt=np.arange(int(.45*R))/R; t.put("drum",at,np.sin(2*np.pi*(f*tt+f*.05*(1-np.exp(-tt*30))))*np.exp(-tt*k)+.15*lp(rng.normal(size=len(tt)),1500)*np.exp(-tt*40),g)
def low(t,bar,ch,g):                     # dark bowed strings under the boss
    n=int(6*t.e*R)+4000; tt=np.arange(n)/R; f=440*2**((t.deg(CH[ch][0])-12-69)/12); f*=2 if f<60 else 1; x=sum(((tt*f*d+p)%1)*2-1 for d,p in((1,0),(1.004,.3),(1.5,.6))); t.put("low",bar*6*t.e,lp(x,520)*np.minimum(1,tt/.06)*np.minimum(1,(n-np.arange(n))/4000)*(.75+.25*np.sin(2*np.pi*tt/(t.e*2))),g)
def whistle(t,bar,seq,g):                # his whistle: seven notes going up
    for i,d in enumerate(seq):
        n=int(t.e*2.1*R); tt=np.arange(n)/R; f=440*2**((t.deg(d,True)+24-69)/12)*(1-.03*np.exp(-tt*25)); t.put("whistle",t.at(bar,i*2),(np.sin(2*np.pi*np.cumsum(f)/R+.15*np.sin(2*np.pi*5.5*tt))+.05*bp(rng.normal(size=n),1500,5000))*np.minimum(1,tt/.03)*np.minimum(1,(n/R-tt)/.05),g)
def mix(t,gains,wet,lufs):
    import pyloudnorm as P
    ir=rng.normal(size=(2,int(R*1.5)))*np.exp(-np.arange(int(R*1.5))/R*4.2); ir=np.array([bp(c,250,6000) for c in ir]); ir/=np.sqrt((ir**2).sum(1,keepdims=True)); o=np.zeros((2,t.n))
    for k,b in t.buf.items():
        b=b/np.sqrt((b**2).mean())*10**(gains[k]/20); o+=b; w=0 if k in("bass","drum") else wet
        if w: o+=w*np.fft.irfft(np.fft.rfft(b)*np.fft.rfft(ir,t.n),t.n)
    F=np.fft.rfft(o); q=np.fft.rfftfreq(t.n,1/R); F*=1/np.sqrt(1+(55/np.maximum(q,1e-3))**6); o=np.fft.irfft(F,t.n)
    for _ in range(3): o*=10**((lufs-P.Meter(R).integrated_loudness(np.tile(o,2).T))/20); o=np.tanh(o/.8)*.8
    return o
def waves():
    t=Track(186,64,MAJ); C=["I","IV","V","V"]; H=["5 . 5 6 5 3","4 . 4 5 6 8","9 . 8 7 . 5","4 . 2 . 5 ."]; A=["8 . 8 9 10 8","11 . 10 9 8 6","7 . 8 9 . 11","9 7 5 . 6 7"]; Z=["8 . 8 9 10 8","11 . 10 9 8 6","7 . 9 . 7 .","5 4 2 . 5 ."]
    D=["6 . 8 . 10 .","11 . 9 . 6 .","7 . 9 . 11 .","10 9 8 . 7 ."]; E=["10 . 10 9 8 6","9 . 9 8 6 4","5 7 9 11 9 7","8 . . 5 6 7"]; G=["6 . 8 . 10 .","13 . 11 . 9 .","11 . 9 . 7 .","5 6 7 8 9 11"]
    P1,P2,P3=(0,2,4,5,4,2),(6,4,5,3,4,2),(1,3,5,6,5,3); b=0
    def block(ph,ch,th=False,ar=None,full=1,bs=((0,0),(4,1))):
        nonlocal b
        for i in range(4):
            if ph: harp(t,b,ph[i],ch[i],third=th)
            if ar: arp(t,b,ch[i],ar[i%len(ar)],.62 if not ph else .3)
            bass(t,b,ch[i],bs); full and cuatro(t,b,ch[i],full); maracas(t,b,.9 if full else 1.2,fill=(b%8==7)); b+=1
    V=["vi","ii","V","I"]
    block(H,C);block(A,C);block(H,C,True);block(Z,C,True)
    block(None,C,ar=(P1,P1,P3,P2));block(None,C,ar=(P2,P2,P1,P3));block(A,C,ar=(P1,P3));block(Z,C,ar=(P1,P2))
    block(None,C,ar=((0,1,2,1,2,1),),full=0,bs=((0,0),(2,0),(4,1)));block(None,C,ar=((2,1,0,1,2,3),),full=0,bs=((0,0),(3,1),(5,0)))
    block(H,C,True);block(A,C,True)
    block(D,V,bs=((0,0),(2,1),(4,0)));block(E,V,True);block(D,V,ar=(P1,),bs=((0,0),(2,1),(4,0)));block(G,V,True)
    return t,mix(t,dict(harp=-3,bass=-7,cuatro=-10,maracas=-18),.28,-17)
def boss():
    t=Track(200,56,MIN); C=["I","IV","V","V"]; H=["1 . 1 2 3 5","6 . 5 4 . 6","5 . 4 2 . 4","7 . 5 . 2 ."]; A=["8 . 8 7 8 10","9 . 8 6 . 8","9 7 9 7 11 9","7 5 4 2 5 7"]; S=["8 . 10 . 12 .","13 . 11 . 8 .","9 . 11 . 7 .","5 . 5 7 9 11"]; b=0
    def block(ph,ar=None,th=False,lo=.8,cu=1,wh=False):
        nonlocal b
        if wh: whistle(t,b,(1,2,3,4,5,6,7),.8)
        for i in range(4):
            if ph: harp(t,b,ph[i],C[i],third=th)
            if ar: arp(t,b,C[i],ar[i%len(ar)],.6 if not ph else .32)
            bass(t,b,C[i],((0,0),(2,0),(4,1))); low(t,b,C[i],lo); cu and cuatro(t,b,C[i],cu); maracas(t,b,1,fill=b%8==7)
            for i2,f,g in((0,62,1),(3,62,.45),(4,82,.8)): drum(t,t.at(b,i2),f,g)
            if b%4==3:
                for k,f in enumerate((130,130,110,110,92,92)): drum(t,t.at(b,3+k/2),f,.55,14)
            b+=1
    Q,W=(0,2,1,3,2,4),(6,5,4,5,4,3)
    block(H);block(H,th=True);block(A);block(A,th=True);block(None,(Q,),cu=0,wh=True);block(None,(Q,W),wh=True);block(S,th=True)
    block(H,(Q,));block(A,(W,),True);block(S,(Q,),True);block(S,(W,),True);block(None,(W,),cu=0,lo=1.1,wh=True);block(A,(Q,),True);block(["8 . . 8 . .","6 . . 6 . .","7 . 9 . 11 .","9 7 5 4 2 5"],(Q,),True)
    return t,mix(t,dict(harp=-3,bass=-8,cuatro=-11,maracas=-19,drum=-7,low=-11,whistle=-13),.3,-16)
def home():
    t=Track(126,32,MAJ); C="I V V I I I IV IV IV I V V IV V I I".split(); M="5 . . 3 . 5|4 . . 2 . 4|7 . 6 . 4 .|3 . . . . .|8 . . 7 . 6|5 . . 3 . 5|6 . . 8 . 6|4 . . . . .|6 . 8 . 11 .|10 . . 8 . 5|9 . . 7 . 5|4 . 5 . 7 .|6 . 8 . 6 .|5 . 4 . 2 .|1 . . 3 . 5|8 . . . . .".split("|")
    for b in range(32):
        i=b%16; two=b>=16; harp(t,b,M[i],C[i],third=two,g=.9); arp(t,b,C[i],((0,2,3,4,3,2),(1,2,4,3,2,3))[b%2],.34); bass(t,b,C[i],g=.8)
        if two: cuatro(t,b,C[i],.8,"D.uD.u")
        maracas(t,b,.8 if two else .5)
    return t,mix(t,dict(harp=-3,bass=-9,cuatro=-13,maracas=-24),.38,-19)
parts=[];at=0;L=[]
for name,f in(("home",home),("waves",waves),("boss",boss)):
    t,o=f(); pad=int(.4*R); x=np.concatenate([o[:,-pad:],o,o[:,:pad]],1); L.append(f"{name} = {{ {at/R+.4:.4f}, {at/R+.4+t.n/R:.4f} }}"); parts.append(x); at+=x.shape[1]; np.save(f"{OUT}/{name}.npy",o.astype("f4"))
x=np.concatenate(parts,1); open(f"{OUT}/m.raw","wb").write((x.T*32767).astype("<i2").tobytes())
try: import imageio_ffmpeg; ff=imageio_ffmpeg.get_ffmpeg_exe()
except ImportError: ff="ffmpeg"
subprocess.run([ff,"-y","-loglevel","error","-f","s16le","-ar",str(R),"-ac","2","-i",f"{OUT}/m.raw","-c:a","libvorbis","-q:a","6",f"{OUT}/music.ogg"],check=True); os.remove(f"{OUT}/m.raw"); print("{ "+", ".join(L)+" }",round(at/R,2),"s",os.path.getsize(f"{OUT}/music.ogg")//1024,"KB")
