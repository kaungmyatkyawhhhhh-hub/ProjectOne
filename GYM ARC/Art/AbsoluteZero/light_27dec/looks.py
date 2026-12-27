# ABSOLUTE ZERO as light only: three ideas in plain numbers (27 Dec 2026). sim.py draws them over a real capture, make_luau.py turns the same table
# into the game module. Units: studs on a body 8 studs tall (scaled by height in the game). x = right, y = up, z = behind the back (+).
# anchors: "sh" both shoulders, "back" between the shoulder blades, "body" middle of the body, "head", "feet"
ICE,WHITE,DEEP,VIOLET=(120,205,255),(235,248,255),(40,110,255),(120,120,255)
MISTCOL,WISP,SWIRL,GLINT,RAY,VFLARE,HFLARE,CURTAIN,DOT,SOFT,PRISM,FALL,BURST,VEINA,VEINB,VEINC,FOG=135372379751880,12585595946,13712007292,13768810492,11200374925,14010452821,97371691119032,8133845150,10953167939,243664672,97535240070943,'fall_ice',17268259842,7451831540,7451746284,6706234595,12251461261
def P(name,tex,at,box,rate,life,size,alpha,color,**k): return dict(kind='p',name=name,tex=tex,at=at,box=box,rate=rate,life=life,size=size,alpha=alpha,color=color,**k)
def B(name,tex,pts,width,color,alpha,**k): return dict(kind='b',name=name,tex=tex,pts=pts,width=width,color=color,alpha=alpha,**k)
SOFTIO=[(0,1),(.25,.35),(.6,.45),(1,1)]
FROZEN=lambda rate,box,size=.55: P('dust',GLINT,'body',box,rate,(2.6,4.2),[(0,0),(.12,size),(.2,size*.45),(.8,size*.4),(.9,size*.9),(1,0)],[(0,1),(.1,0),(.85,.05),(1,1)],WHITE,speed=(0,.05),br=2.5)
LOOKS={
# A: every other aura rises. This one sinks: heavy cold light spills over the shoulders and falls like a cape of cold air.
'A_coldfall':[
 P('spill',WISP,'sh',(2.2,.6,1.0),5,(1.8,2.6),[(0,1.2),(.35,2.8),(1,3.9)],[(0,1),(.18,.2),(.6,.45),(1,1)],ICE,grid=4,speed=(.8,1.9),dir=(1,0.5,.3),spread=20,accel=(0,-3.8,0),drag=.8,le=.9,br=1.7,rot=180),
 *[B('fall%d'%i,FALL,[(sd*a,7.2,1.4),(sd*b,8.6,2.0),(sd*c,5.4,2.2),(sd*d,.9,2.0)],w,col,[(0,1),(.2,.2),(.6,.4),(1,1)],speed=sp,tile=t,br=1.7)
   for i,(sd,a,b,c,d,w,col,sp,t) in enumerate([(-1,.9,3.6,4.4,4.9,(1.2,3.0),WHITE,.55,6),(1,.9,3.6,4.4,4.9,(1.2,3.0),WHITE,.5,6),(-1,.5,2.2,2.7,2.7,(1.6,3.4),ICE,.42,7),(1,.5,2.2,2.7,2.7,(1.6,3.4),ICE,.46,7)])],
 FROZEN(3,(9,7,3)),
],
# B: a crown of northern light standing behind the body, ice blue to white, waving slowly.
'B_northlight':[
 *[B('ribbon%d'%i,FALL,[(x0,3.0,2.2),(x1,5.4,2.6),(x2,7.4,2.6),(x3,top,2.2)],w,c,[(0,1),(.25,.35),(.6,.15),(1,1)],speed=s,tile=7,br=1.7,sway=(.6,7+i))
   for i,(x0,x1,x2,x3,top,w,c,s) in enumerate([(-1.6,-3.6,-3.6,-4.2,10.4,(1.0,2.2),ICE,-.3),(1.6,3.6,3.6,4.2,10.4,(1.0,2.2),ICE,-.34),(-.8,-2.2,-1.7,-2.0,11.8,(1.2,2.4),WHITE,-.26),(.8,2.2,1.7,2.0,11.8,(1.2,2.4),WHITE,-.22),(0,0,0,0,11.0,(1.4,3.0),DEEP,-.18)])],
 FROZEN(3,(9,7,3)),
],
# C: movement stops. Frost shoots out across the air like on a window, then stands dead still, then is gone.
'C_froststop':[
 P('veins',VEINA,'back',(6.5,3.6,.5),1.3,(2.0,2.8),[(0,.6),(.09,4.2),(.16,4.8),(1,4.9)],[(0,.5),(.1,.45),(.7,.6),(1,1)],ICE,off=(0,.9,2),br=1.0,rot=180),
 P('veins2',VEINB,'back',(6,3.4,.5),.9,(2.0,2.8),[(0,.6),(.09,3.0),(.16,3.5),(1,3.6)],[(0,.5),(.1,.4),(.7,.55),(1,1)],DEEP,off=(0,1.0,1.8),br=1.3,rot=180),
 P('fog',MISTCOL,'back',(5,1,.4),1.4,(3,4),[(0,5.5),(.5,6.5),(1,7.2)],[(0,1),(.4,.55),(.6,.55),(1,1)],DEEP,off=(0,-.4,2.4),br=1.1),
 FROZEN(5,(10,8,4),.6),
],
# D: B's crown pours into A's fall: rises behind the head, bends over the shoulders and sinks.
'D_fountain':[
 *[B('arc%d'%i,FALL,[(sd*a,4.6,2.4),(sd*b,top,2.8),(sd*c,top,2.6),(sd*d,e,2.0)],w,col,[(0,1),(.18,.4),(.5,.1),(.8,.45),(1,1)],speed=sp,tile=7,br=1.7,sway=(.4,8+i))
   for i,(sd,a,b,c,d,top,e,w,col,sp) in enumerate([(-1,.6,1.0,4.4,5.0,13.4,1.6,(1.2,2.8),ICE,.4),(1,.6,1.0,4.4,5.0,13.4,1.6,(1.2,2.8),ICE,.44),(-1,.3,.6,2.7,3.6,11.8,3.6,(1.0,2.2),WHITE,.5),(1,.3,.6,2.7,3.6,11.8,3.6,(1.0,2.2),WHITE,.46)])],
 P('spill',WISP,'sh',(2.2,.6,1.0),3,(1.8,2.6),[(0,1.2),(.35,2.6),(1,3.5)],[(0,1),(.18,.3),(.6,.5),(1,1)],ICE,grid=4,speed=(.5,1.3),dir=(1,0.2,.3),spread=20,accel=(0,-3.8,0),drag=.8,le=.9,br=1.5,rot=180),
 FROZEN(3,(10,8,3)),
],
}
