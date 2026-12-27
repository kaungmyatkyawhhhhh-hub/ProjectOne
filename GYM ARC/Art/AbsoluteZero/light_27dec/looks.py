# ABSOLUTE ZERO as light only: three ideas in plain numbers (27 Dec 2026). sim.py draws them over a real capture, make_luau.py turns the same table
# into the game module. Units: studs on a body 8 studs tall (scaled by height in the game). x = right, y = up, z = behind the back (+).
# anchors: "sh" both shoulders, "back" between the shoulder blades, "body" middle of the body, "head", "feet"
ICE,WHITE,DEEP,VIOLET=(120,205,255),(235,248,255),(40,110,255),(130,90,255)
MISTCOL,WISP,SWIRL,GLINT,RAY,VFLARE,HFLARE,CURTAIN,DOT,SOFT,PRISM,FALL,BURST,VEINA,VEINB,VEINC,FOG=135372379751880,12585595946,13712007292,13768810492,11200374925,14010452821,97371691119032,8133845150,10953167939,243664672,97535240070943,'fall_ice',17268259842,7451831540,7451746284,6706234595,12251461261
def P(name,tex,at,box,rate,life,size,alpha,color,**k): return dict(kind='p',name=name,tex=tex,at=at,box=box,rate=rate,life=life,size=size,alpha=alpha,color=color,**k)
def B(name,tex,pts,width,color,alpha,**k): return dict(kind='b',name=name,tex=tex,pts=pts,width=width,color=color,alpha=alpha,**k)
SOFTIO=[(0,1),(.25,.35),(.6,.45),(1,1)]
DUST=lambda box: P('dust',GLINT,'body',box,3,(2.6,4.2),[(0,0),(.12,.7),(.2,.32),(.8,.28),(.9,.65),(1,0)],[(0,1),(.1,0),(.85,.05),(1,1)],WHITE,speed=(0,.05),br=3)
FE=[(0,1),(.12,.1),(.4,0),(.72,.2),(1,1)]; SOFT=[(0,1),(.2,.1),(.5,.2),(1,1)]; CR=[(0,1),(.2,0),(.6,0),(1,1)]
TIP=(165,95,255)
def wing(s): # version 2, after the judges: every feather has a bright core with a point, violet tips, less light at the neck
    f=lambda q:[(s*a,b,c) for a,b,c in q]; n='L' if s<0 else 'R'; out=[]
    fe=[(0,1),(.2,.55),(.45,.1),(.75,.25),(1,1)]
    for i,(q,t) in enumerate([(((.8,6.4,2.2),(2,12.4,2.6),(7,17,2.6),(12.6,12.6,2)),6),(((.8,6.2,2.2),(2.4,11,2.6),(7.4,14,2.6),(11.6,8.6,2)),6.7),
        (((.8,6,2.2),(2.6,9.6,2.6),(7,11,2.6),(9.8,5.2,2)),7.4),(((.8,5.8,2.2),(2.6,8,2.6),(5.8,8.2,2.6),(7.2,2.8,2)),8.1)],1):
        if i<4: out.append(B(f'flow{i}{n}',FALL,f(q),(1.2,4.2),(ICE,ICE,DEEP,TIP),fe,speed=.36+i*.03,tile=10,br=3.2,sway=(.35,t,.45)))
        out.append(B(f'core{i}{n}',RAY,f(q),(4.5,4.5),(WHITE,WHITE,ICE,TIP),[(0,.5),(.3,0),(1,0)],speed=0,tile=0,br=3.5,sway=(.35,t,.45)))
    return out+[B('soft'+n,MISTCOL,f(((.8,6,2.4),(2.4,12,2.8),(7.4,14.5,2.8),(10.5,8,2.2))),(3,9),(DEEP,DEEP,TIP),[(0,1),(.3,.35),(.6,.2),(1,1)],speed=.2,tile=13,br=3.5,sway=(.4,8,.4))]
def crown(s):
    p=lambda *q:[(s*a,b,c) for a,b,c in q]; n='L' if s<0 else 'R'
    return [B('soft'+n,MISTCOL,p((1.5,4,2),(4.5,6,2),(6,9,2),(9,13,2)),(4,9),(ICE,DEEP,VIOLET),SOFT,speed=-.14,tile=13,br=4,sway=(1,9+s)),
     B('out'+n,FALL,p((1.8,4,2.2),(5.5,5.6,2.6),(6,8.6,2.6),(9.5,12.8,2.2)),(2,6),(WHITE,ICE,DEEP),CR,speed=-.32+s*.02,tile=10,br=4.5,sway=(1,7.5+s*.5)),
     B('in'+n,FALL,p((.8,4,2.2),(3,6,2.6),(2.8,9.5,2.6),(4.4,15,2.2)),(2,5.4),(WHITE,ICE,VIOLET),CR,speed=-.24+s*.02,tile=10,br=4.5,sway=(1,9.5+s*.5))]
LOOKS={
 'wings':[*wing(-1),*wing(1),{**DUST((20,9,3)),'rate':4,'off':(0,4.1,0)}],
 'crown':[B('softM',MISTCOL,[(0,4,2),(0,7,2),(0,10,2),(0,15,2)],(6,10),(ICE,DEEP,VIOLET),SOFT,speed=-.12,tile=15,br=4,sway=(.8,11)),*crown(-1),*crown(1),DUST((12,9,3))],
}
