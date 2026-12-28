import sys,json,numpy as np; S=sys.argv[1]; sys.path.insert(0,'tools/newcar/m3f80')
from curve3 import *
def tri(o):
    A=np.zeros((3,3));b=np.zeros(3); L=[]
    for n,x,y in o:
        e,d=view(n).ray(x,y); M=(np.eye(3)-np.outer(d,d)); w=1/np.linalg.norm(e-[.6,2,.9])**2; A+=M*w; b+=M@e*w
    p=np.linalg.solve(A,b); print('   tri',p.round(3),[ (n,(view(n).px(p)[:2]-[x,y]).round(1).tolist()) for n,x,y in o]); return p
P={}
P['U']=tri([('w1',930,413),('w1*',1726,400),('c02',757,401),('a02',379,334)])
P['V']=tri([('w1',944.5,444),('w1*',1724,431),('c02',748.6,429),('c02*',160,420.6),('a02',378.7,353.8)])
P['I']=tri([('w1',1106.4,467),('w1*',1582,458.7),('c02',601,454.5),('c02*',244,448),('a02',291,376.5)])
P['S']=tri([('w1',968.6,547),('w1*',1708,535),('c02',727,532),('c02*',170,515),('a02',365,429)])
P['T']=tri([('w1',788.5,460),('c02',934,438),('a02',517.7,358),('side15',1079,428)])
P['E']=tri([('w1',912,370),('w1*',1728,360),('c02',787,359),('a02',404,303)])
P['G']=tri([('w1',878,332),('c02',890,312),('a02',526,268)])
P['bootlow']=tri([('w1',1000,608),('w1*',1684,605),('c02',700,595),('c02*',182,578)])
json.dump({k:v.tolist() for k,v in P.items()},open(S+'/P.json','w'))
v=view('side15')
print('roof mid'); 
for x,y in ((538,281),(560,278),(606,275.5),(649,270),(676,271),(718,274.5),(773,279)): print('  ',v.on(x,y,0,0.).round(3))
print('boot mid');
for x,y in ((1011,372),(1025,366),(1059,368),(1097,376.6),(1118,384),(1126,396),(1125,408)): print('  ',v.on(x,y,0,0.).round(3), v.on(x,y,0,.5).round(3))
print('bumper tail', [v.on(x,y,0,.4).round(3).tolist() for x,y in ((1125,460),(1137,490),(1149,515),(1147,545),(1132,585))])
