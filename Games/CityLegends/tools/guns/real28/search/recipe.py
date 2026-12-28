# event: opts (level, loud, max, gap, ear, near), layers {name, takes (id, from, to), limit, db, speed}
def L(name,takes,limit=None,db=0,speed=1): return dict(name=name,takes=takes,limit=limit,db=db,speed=speed)
G=9 # nothing
E={}
def ev(k,why,layers,**o): E[k]=dict(why=why,layers=layers,**o)
RATCHET=[(9114764696,.61,1.05),(9114764571,0,.26),(9114763707,0,.45),(9114763714,.17,.45)]
DEBRIS=[(9116557113,.19,.6),(9116559060,.33,.75),(9116557959,.54,.8)]
# --- the shots
ev('GunLight','Kite: a 9 mm pistol, close, dry; the street answers a little',[
 L('shot: 9 mm, close',[(9113028513,),(9113029017,),(9113028846,),(9113028770,),(9113028436,)],.3,0),
 L('street: 9 mm Beretta heard from far, only its echo',[(9114692962,.33,1),(9114692719,.09,.8),(9114692761,.09,.8)],.4,-16)],loud=-3,max=4,ear=260)
ev('GunHeavy','Monsoon: a 12 gauge',[
 L('shot: 12 gauge, straight at the microphone',[(9112912379,0,.5),(9112912936,0,.5),(9112912844,0,.5)],.5,0),
 L('street: the same gun thrown back by walls, its echo',[(9112912621,.095,.9),(9112912848,.105,.9),(9112912731,2.895,3.8)],.75,-8)],loud=-0.5,max=3,ear=320)
ev('GunFast','Cicada: last rounds of real bursts, so nothing else is in them',[
 L('crack: M-11, 9 mm',[(9116341181,.896,1.2),(9116341076,.686,1.2),(9116341103,1.926,2.3)],.13,0),
 L('body: Mini Uzi, 9 mm',[(9114725672,.206,.4),(9114725775,.202,.4),(9114725780,.206,.4),(9114725778,.254,.4),(9114725964,.078,.4)],.12,-7)],loud=-6,max=4,ear=290)
ev('GunFar','Padauk: an AK-47, single shots, then a long tail',[
 L('shot: AK-47, close',[(9116337462,),(9116337319,),(9116337104,),(9116337196,),(9116343569,)],.35,0),
 L('tail: short-barrel rifle, only its echo',[(9113177553,.155,1.1),(9113177537,.155,1.1),(9113177561,.155,1.1)],.6,-11)],loud=0,max=3,ear=320)
# --- far away
ev('GunLightAway','Kite from another street',[L('shot: 9 mm Beretta, recorded far away',[(9114692962,.24,1),(9114692719,0,.8),(9114692761,0,.8)],.7,0)],loud=-4,max=2,ear=340,near=70)
ev('GunHeavyAway','Monsoon from another street',[L('shot: 12 gauge, reflected',[(9112912848,0,1),(9112912621,0,1),(9112912731,2.78,3.9)],.9,0)],loud=-1,max=2,ear=340,near=80)
ev('GunFastAway','Cicada from another street',[L('shot: 9 mm Beretta, recorded far away, low angle',[(9114690126,0,.4),(9114690124,0,.4),(9114690482,0,.4),(9114689630,0,.4)],.16,0,1.08)],loud=-6,max=3,ear=340,near=70)
ev('GunFarAway','Padauk from another street',[L('shot: AK-47 and Galil at medium distance',[(9116343230,0,.9),(9114551929,0,.9),(9114551786,0,.9),(9114551713,0,.9)],.8,0)],loud=-1,max=3,ear=340,near=90)
ev('GunFastTail','Cicada: the street after the last shot of a burst',[L('echo: M-11, after its last round',[(9116341181,.985,1.7),(9116341076,.775,1.5),(9116341103,2.015,2.7)],.55,0)],loud=-15,max=1,gap=.3,ear=290)
# --- what the own gun does to a lock, a case, a door
ev('GunHitLight','Kite: one bullet on metal',[
 L('impact: bullet on metal',[(9118168612,.18,.6),(9118168610,.18,.6),(9118168962,.18,.6)],.3,0,1.05),
 L('bits fall',DEBRIS,.35,-12,1.1)],loud=-8,max=4,ear=200)
ev('GunHitHeavy','Monsoon: a load of shot on metal',[
 L('impact: heavy metal',[(9116673944,0,.27),(9116673771,0,.27),(9116673678,0,.5)],.4,0,.95),
 L('shot rings',[(9118168943,.18,.9),(9118168949,.18,.9),(9118168612,.18,.9)],.5,-6,.88),
 L('bits fall',DEBRIS,.45,-11)],loud=-4,max=3,ear=260)
ev('GunHitFast','Cicada: small, over at once',[L('impact: ricochet, dry',[(9118169272,.09,.4),(9118169263,.08,.4),(9118169504,.12,.4),(9118169505,.16,.4)],.15,0,1.06)],loud=-10,max=3,ear=200)
ev('GunHitFar','Padauk: a hard zing on metal',[
 L('impact: sharp ricochet on metal',[(9113633916,.14,.8),(9113633912,.14,.8),(9113634070,.14,.8),(9113634065,.14,.8)],.45,0),
 L('bits fall',DEBRIS,.35,-13)],loud=-7,max=3,ear=260)
# --- what a shot that misses hits
ev('GunOnMetal','a car, a gate, a lamp',[L('bullet on metal',[(9118168943,.18,.6),(9118168949,.18,.6),(9118168610,.18,.6),(9118168962,.18,.6)],.3,0,.96)],loud=-10,max=3,gap=.06,ear=170)
ev('GunOnGlass','a window',[
 L('bullet on glass',[(9113631722,),(9113631735,),(9113631898,),(9113631900,)],.4,0),
 L('pieces',[(9114592102,1.1,1.45),(9114592509,1.04,1.45),(9114592237,.5,.9)],.4,-9)],loud=-9,max=2,gap=.09,ear=170)
ev('GunOnWall','a house, the road',[
 L('bullet in a wall',[(9113632114,),(9113632257,),(9113632278,),(9113632248,),(9113632067,)],.25,0),
 L('grit',[(9113632523,.12,.8),(9113632522,.11,.8),(9113632506,.2,.9)],.3,-10)],loud=-10,max=3,gap=.06,ear=170)
# --- reload, step by step
ev('GunReload','Kite: the magazine drops out',[L('9 mm pistol, click',[(9117396574,0,.3),(9117396716,0,.3),(9117396530,0,.3)],.25)],loud=-10,max=2)
ev('GunMagIn','Kite: the magazine goes in',[L('pistol clip, loading',[(9117396156,),(9117396164,.86,1.1),(9117396464,.58,.8)],.25)],loud=-8.7,max=2)
ev('GunSlide','Kite: the slide',[L('pistol put together, metal',[(9116331540,.7,1.06),(9116331362,.68,1.04),(9117396464,.26,.66)],.42)],loud=-9.5,max=2)
ev('GunReloadHeavy','Monsoon: one shell in (4 times)',[L('12 gauge, small metal clicks',[(9112912000,),(9112911339,),(9112910934,),(9112911365,)],.2)],loud=-10,max=3)
ev('GunPump','Monsoon: back and forward',[L('12 gauge, quick pump',[(9112913564,),(9112913483,0,.4),(9112913305,0,.4),(9112913280,0,.4),(9112913486,0,.4)],.4)],loud=-7,max=2)
ev('GunReloadFast','Cicada: the long magazine out',[L('MP 40, cocking and loading',[(9116344663,0,.25),(9116344985,0,.2),(9116344869,0,.2)],.25)],loud=-10,max=2)
ev('GunMagInFast','Cicada: a new one in',[L('MP 40, cocking and loading',[(9116344993,.13,.3),(9116344869,.41,.7),(9116345318,.95,1.12)],.25)],loud=-9,max=2)
ev('GunBoltFast','Cicada: the bolt',[L('MP 40, cocking',[(9116344412,.23,.45),(9116344648,.27,.4),(9116345181,1.34,1.47)],.3)],loud=-9,max=2)
ev('GunReloadFar','Padauk: the curved magazine out',[L('AK-47, clip handling',[(9116347612,.2,.4),(9116347793,.34,.6),(9116347641,1.76,1.9)],.3)],loud=-9.5,max=2)
ev('GunMagInFar','Padauk: a new one in',[L('AK-47, clip handling',[(9116348211,.45,.7),(9116347811,.7,.9),(9116348209,1.07,1.25)],.3)],loud=-8.7,max=2)
ev('GunBoltFar','Padauk: the bolt, back and forward',[L('AK-47, loading',[(9116346810,.38,.85),(9116347218,.22,.6),(9116348209,1.49,1.65)],.45)],loud=-8,max=2)
ev('GunEmpty','the trigger, nothing in it',[L('single metal clicks of guns',[(9117396968,0,.12),(9117396777,0,.12),(9116348217,1.09,1.2)],.12)],loud=-11,max=1,gap=.25)
# --- out and away, shells
ev('GunDraw','the pistol, the stun gun',[L('pistol out of a holster',[(9114701864,.05,.5),(9114701872,.61,1.05),(9114704545,.8,1.1),(9114704546,3.1,3.35)],.45)],loud=-10,max=2)
ev('GunDrawLong','the three big ones',[L('long gun picked up',[(9116362330,.08,.7),(9116362481,.42,.9),(9119115164,0,.5)],.6)],loud=-10,max=2)
ev('GunShell','a brass case on concrete',[L('.45 cartridge on concrete',[(9113631437,0,.4),(9113631069,0,.4),(9113630936,0,.45),(9113631587,0,.4),(9113631209,0,.4)],.4)],loud=-16,max=2,gap=.18,ear=60,near=6)
ev('GunShellHeavy','a shotgun shell on the ground',[L('shotgun shells dropped, on wood',[(9119117307,1.37,1.6),(9119117307,.955,1.2),(9119116176,.57,.9)],.3)],loud=-21,max=2,ear=60,near=6)
# --- the stun gun
ev('StunShot','a pop of gas, then the current',[
 L('pop: air stapler',[(9113075128,.06,.3),(9113075143,.075,.3),(9113075139,.075,.3)],.14,0,1.1),
 L('current: electric zaps',[(9114277338,.13,.5),(9114277402,.14,.5),(9114277623,.12,.5)],.35,-5)],loud=-7,max=2,ear=140)
ev('StunHit','the darts hold',[L('electric zaps',[(9114277235,.08,.65),(9114277239,.08,.5),(9114277528,.12,.7)],.5)],loud=-8,max=2,ear=140)
ev('StunSparks','the crackle, 2 s, never a loop',[L('Tesla coil, stuttering arcs',[(9119992547,.09,2.35),(9119992534,.06,2.35),(9119992841,3.2,5.5)],2.25)],loud=-14,max=3,ear=90)
ev('StunLoad','a new cartridge goes in',[L('nail gun, click and a breath of air',[(9117048518,.03,.35),(9117048600,.045,.35),(9117048602,.06,.35)],.28)],loud=-10,max=1)
ev('StunReady','it sits: ready',[L('metal slide, dull',[(9116341721,0,.2),(9116342634,0,.25),(9116341553,0,.2)],.22)],loud=-9,max=1)
ev('StunSafe','a click, nothing happens',[L('gun metal, one click',[(9116342509,0,.12),(9117396777,0,.1),(9117396968,0,.1)],.1)],loud=-13,max=1,gap=.3)
# --- the handcuffs
ev('CuffsDraw','they come out: a light rattle',[L('handcuffs, rattle',[(9114764854,0,.35),(9114764317,0,.25),(9114764307,0,.25)],.35)],loud=-12,max=2,ear=60)
ev('CuffsClick','round his wrists: the ratchet',[L('handcuffs, ratchet',RATCHET,.48)],loud=-8,max=2,ear=110)
ev('CuffsLock','shut',[L('handcuffs, closing click',[(9114764147,0,.25),(9114763844,0,.2),(9114764573,0,.15)],.25),L('ratchet, the last teeth',[(9114764696,.82,1.05),(9114764571,.05,.26),(9114763574,.45,.72)],.3,-5)],loud=-6,level='Key',max=1,ear=110)
ev('CuffsSlip','nobody there: steel on steel',[L('handcuffs, short rattle',[(9114764148,0,.2),(9114763994,.04,.26),(9114763696,.08,.28)],.25)],loud=-12,max=2,ear=60)
