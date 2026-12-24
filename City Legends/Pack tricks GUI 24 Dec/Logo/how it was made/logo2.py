# Myanmar City logo: own letters (same cut style), three lockups
import subprocess,random
import logo as L
from logo import *
L.G.update({'M':(78,lambda:U([box(0,0,22,100),box(56,0,78,100),Polygon([(0,0),(24,0),(39,40),(54,0),(78,0),(48,74),(30,74)])])),
'A':(66,lambda:U([st((11,100),(11,22),(22,11),(44,11),(55,22),(55,100)),box(11,52,55,73)])),
'R':(65,lambda:U([st((11,100),(11,11),(43,11),(54,22),(54,49),(43,60),(11,60)),Polygon([(24,60),(47,60),(66,100),(41,100)])]))})
def sky(tops,base,cut=99999):
    b=U([box(a,t,a+w,base) for a,t,w in tops]);win=[]
    for a,t,w in tops:
        n=int((w-8)//9);m=(w-(n*9-3.6))/2
        for yy in range(int(t)+8,int(base)-6,13):
            for i in range(n):
                if (i*7+yy*3+int(a))%5>1:win.append(box(a+m+i*9,yy,a+m+i*9+5.4,yy+7))
    return b,P(b,'url(#sky)')+P(b.difference(T(b,2,2)),'#8d9bc4')+P(U(win),'#ffc93f')
def lock(k):
    if k=='1': # one block: MYANMAR over a huge CITY, same width
        big,bw=word('CITY',30,66,132,1.38,8);h=54;sm,sw=word('MYANMAR',0,0,h,1,8);f=(bw)/sw;sm,sw=word('MYANMAR',30+.2*140,8,h,f,8)
        gy=(66,198,8,62);b=None
    if k in 'ab': # the pick: MYANMAR over CITY, same width, skyline behind (b)
        big,bw=word('CITY',30,84,112,1.72,9);sm,sw=word('MYANMAR',0,0,66,1,8);f=bw/sw;sm,sw=word('MYANMAR',30+.2*122,8,66,f,8)
        gy=(84,196,8,74);x=30+.2*122+bw*.26;b=None if k=='a' else [(x+a,t,w) for a,t,w in((0,-12,30),(32,-36,30),(64,-20,26),(92,-62,36),(130,-42,30),(162,-22,30),(194,-10,28))]
    if k=='2': # MYANMAR big gold, CITY + skyline on top
        big,bw=word('MYANMAR',30,84,112,1.12,8);sm,sw=word('CITY',50,8,68,1.3,9);gy=(84,196,8,76)
        x=50+sw+34;b=[(x+a,t,w) for a,t,w in((0,34,34),(36,6,30),(68,46,28),(98,-14,36),(136,22,30),(168,44,36),(206,58,30))]
    if k=='3': # MYANMAR big gold with the skyline on top, CITY hangs under it on the right
        big,bw=word('MYANMAR',30,60,108,1.12,8);sm,sw=word('CITY',0,0,58,1.5,10);sm,sw=word('CITY',30+bw-sw-34,184,58,1.5,10);gy=(60,168,184,242)
        x=30+bw*.27;b=[(x+a,t,w) for a,t,w in((0,40,30),(32,14,30),(64,30,26),(92,-22,36),(130,6,30),(162,28,32),(196,42,30))]
    defs=grad('gold',GR['gold'],gy[0],gy[1])+grad('wht',GR['wht'],gy[2],gy[3])+grad('side',[(0,'#a85a00'),(1,'#4a2200')],gy[0],gy[1]+16)+grad('sidew',[(0,'#69718a'),(1,'#2b3040')],gy[2],gy[3]+14)+grad('sky',[(0,'#4a5678'),(1,'#1a2033')],-60 if k=='b' else -20,30 if k=='b' else 90)
    bs,under=(None,'') if not b else sky(b,30 if k=='b' else gy[0]+16)
    eb=ext(big,5,13);es=ext(sm,3,8)
    o1=U([eb,es]+([bs] if bs is not None else [])).buffer(6.5,join_style=2,mitre_limit=2.2)
    o1=U([Polygon(p.exterior) for p in (o1.geoms if hasattr(o1,'geoms') else [o1])]);o2=o1.buffer(2.4,join_style=2,mitre_limit=2.2)
    body=P(T(o2,0,5),'#000','opacity=.45')+P(o1,'#07080c')+under+P(es,'url(#sidew)')+P(eb,'url(#side)')+face(sm,'wht',1.3)+face(big,'gold',2)
    x0,y0,x1,y1=o2.bounds;w,h=x1-x0+2,y1-y0+8
    return svg(1,1,defs,body).replace('viewBox="0 0 1 1"',f'viewBox="{x0-1:.1f} {y0-1:.1f} {w:.1f} {h:.1f}"'),w/h
if __name__=='__main__':
    h='<!doctype html><meta charset=utf-8><style>body{margin:0;width:1500px;height:1000px;background:url(night.jpg) center/cover;display:grid;grid-template-columns:1fr 1fr;gap:20px;padding:30px;box-sizing:border-box;align-items:center}svg{display:block}</style>'
    for k in 'ab3':
        s,a=lock(k);print(k,round(a,2));h+=f'<div style="display:flex;align-items:end;gap:20px"><div style="width:530px">{s}</div><div style="width:130px">{s}</div></div>'
    open('lg.html','w',encoding='utf-8').write(h)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--user-data-dir={R}/prof_lg','--window-size=1500,1000','--virtual-time-budget=1500',f'--screenshot={R}/lg.png',f'file:///{R}/lg.html'],capture_output=True,timeout=40)
