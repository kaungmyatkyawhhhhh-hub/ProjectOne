"""blind7.py: old against new for a judge who can't hear: measured facts only, A / B in random order, the key in its own file.
Run it where build.py, recipe.py, db.json and layers7.py's built7.json are (search/). Writes build/guns28/blind_sound/"""
import json,os,sys,random,subprocess
import numpy as np
from build import render,seg,top,sosfilt,HP,R
from meas import get,load,FF
C='D:/ObsidianOne/Claude+Obsidian/Games/CityLegends/';sys.path.insert(0,C+'tools/sound');sys.dont_write_bytecode=True
import make_bank as mb
db=json.load(open('db.json',encoding='utf-8'));names=json.load(open(C+'tools/sound/names.json',encoding='utf-8'))
NEW=json.load(open('built7.json'));OLD=json.load(open(C+'tools/guns/real28/old_bank_events.json',encoding='utf-8'))
MADE=dict(GunFast='GunLight',GunHitFast='HandTick',GunFar='GunHeavy',GunHitFar='HandClunk',StunShot='HandPop',StunHit='HandCrack') # what ConfigSounds played
WHAT=[('Kite','9 mm pistol','GunLight','GunHitLight',.3),('Monsoon','12 gauge pump shotgun','GunHeavy','GunHitHeavy',.75),('Cicada','9 mm machine pistol, 10 shots a second','GunFast','GunHitFast',.1),('Padauk','AK-type rifle, 5 shots a second','GunFar','GunHitFar',.2),('Stun gun','police stun gun: gas pop, two darts, current','StunShot','StunHit',6)]
def old(k):
    if k in MADE: return None
    mb.E={k:OLD[k]};out,bad=mb.build()
    if bad: print(k,bad)
    return [[dict(id=str(t['id']),vol=t['volume'],speed=t['speed'],frm=t['from'],to=t['to']) for t in ts] for _,ts in out[0][2]]
def made(k):
    p=subprocess.run([FF,'-hide_banner','-loglevel','error','-nostdin','-i',C+'imports/gun_kit/'+MADE[k]+'.ogg','-f','f32le','-ac','1','-ar',str(R),'-'],capture_output=True)
    return np.frombuffer(p.stdout,'<f4').astype(float)
def facts(ev,wav,gap):
    rs=[wav] if ev is None else [render(ev,j) for j in range(6)]
    F=[]
    for o in rs:
        p=np.concatenate([np.zeros(480),o,np.zeros(R)]);h=sosfilt(HP,p);g=-20-top(h,100);o=o*10**(g/20);p=p*10**(g/20) # equally loud over 250 Hz in the loudest 0.1 s
        lev=lambda a,b:float(10*np.log10((p[480+int(a*R):480+int(b*R)]**2).mean()+1e-10))
        e=np.convolve(p**2,np.ones(96)/96,'same');l=e.argmax()-480;m=e.max();on=np.where(e>m/100)[0][0]-480;end=np.where(e>m/10**4)[0][-1]-480
        P=np.abs(np.fft.rfft(o))**2;f=np.fft.rfftfreq(len(o),1/R);T=P.sum();b=lambda x,y:100*P[(f>=x)&(f<y)].sum()/T
        F.append([1000*on/R,1000*l/R,1000*end/R,lev(0,.01),lev(.01,.03),lev(.03,.06),lev(.06,.1),lev(.1,.2),lev(.2,.4),lev(.4,.8),b(0,80),b(80,250),b(250,2500),b(2500,30000),20*np.log10(abs(p).max()),lev(gap,gap+.03) if gap<1 else None])
    a=[None if x[0] is None else round(float(np.mean(x)),1) for x in zip(*F)]
    d=dict(start_delay_ms=a[0],loudest_at_ms=a[1],length_ms=a[2],level_db={'0-10ms':a[3],'10-30ms':a[4],'30-60ms':a[5],'60-100ms':a[6],'100-200ms':a[7],'200-400ms':a[8],'400-800ms':a[9]},
      share_of_energy_percent={'under 80 Hz':a[10],'80-250 Hz':a[11],'250-2500 Hz':a[12],'over 2500 Hz':a[13]},peak_db=a[14],different_takes=1 if ev is None else int(np.prod([len(l) for l in ev])),recordings_played_together=1 if ev is None else len(ev))
    if a[15] is not None: d['level_db_when_the_next_shot_comes']=a[15]
    if ev is None: d['library_descriptions']=['no library text for this one']
    else: d['library_descriptions']=sorted({(db.get(t['id'],{}).get('desc') or names.get(t['id'],'?')).strip()[:110] for l in ev for t in l})
    return d
ids={t['id'] for k in OLD if k in ('GunLight','GunHeavy','GunHitLight','GunHitHeavy') for l in old(k) for t in l};get(sorted(ids))
rng=random.SystemRandom();pairs,key=[],{}
order=[(g,w,k,s,gap) for g,w,a,b,gap in WHAT for k,s in((a,'shot'),(b,'hit'))]
for n,(g,w,k,s,gap) in enumerate(order,1):
    c=[('OLD',facts(old(k),made(k) if k in MADE else None,gap)),('NEW',facts(NEW[k],None,gap))];rng.shuffle(c)
    q='the shot itself, heard by the shooter' if s=='shot' else ('two darts hold, the current runs' if g=='Stun gun' else 'the bullet hits metal: a lock, a car, a steel door')
    pairs.append(dict(pair=n,gun=g,real_thing=w,event=s,what_happens=q,A=c[0][1],B=c[1][1]));key[str(n)]=dict(A=c[0][0],B=c[1][0],event=k)
D=C+'build/guns28/blind_sound/';os.makedirs(D,exist_ok=True)
json.dump(dict(question='Per pair: which of A and B is closer to the real thing, by these numbers? A, B or equal, and one sentence why.',how='Measured, not heard. Both sides set equally loud (loudest 0.1 s over 250 Hz = -20 dB). Levels are averages of up to 6 plays. start_delay = until it is within 20 dB of its loudest moment. length = until it is 40 dB under it.',pairs=pairs),open(D+'pairs.json','w'),indent=1)
json.dump(key,open(D+'key.json','w'),indent=1)
for p in pairs: print(p['pair'],p['gun'],p['event'],*[(x,p[x]['start_delay_ms'],p[x]['loudest_at_ms'],p[x]['length_ms'],list(p[x]['share_of_energy_percent'].values()),p[x].get('level_db_when_the_next_shot_comes')) for x in 'AB'])
print(json.dumps(key))
