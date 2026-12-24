# City Legends logo: own letters, drawn as strokes, cut, leaned, given depth
import subprocess,os,sys
from shapely.geometry import LineString,Polygon,box
from shapely.ops import unary_union as U
from shapely.affinity import translate as T,scale as SC,affine_transform as AF
R=os.getcwd().replace('\\','/');H=11
def st(*p,w=H):return LineString(p).buffer(w,cap_style=2,join_style=2,mitre_limit=8)
G={'C':(60,lambda:st((60,11),(21,11),(11,21),(11,79),(21,89),(60,89))),
'I':(22,lambda:box(0,0,22,100)),
'T':(62,lambda:U([box(0,0,62,22),box(20,0,42,100)])),
'Y':(66,lambda:U([Polygon([(0,0),(24,0),(33,24),(42,0),(66,0),(44,56),(44,100),(22,100),(22,56)])])),
'L':(54,lambda:U([box(0,0,22,100),box(0,78,54,100)])),
'E':(57,lambda:U([box(0,0,22,100),box(0,0,57,22),box(0,39.5,50,60.5),box(0,78,57,100)])),
'G':(63,lambda:st((62,11),(21,11),(11,21),(11,79),(21,89),(42,89),(52,79),(52,51),(31,51))),
'N':(66,lambda:U([box(0,0,22,100),box(44,0,66,100),Polygon([(0,0),(24,0),(66,100),(42,100)])])),
'D':(65,lambda:st((11,11),(43,11),(54,22),(54,78),(43,89),(11,89),(11,11),(20,11))),
'S':(62,lambda:st((61,11),(21,11),(11,21),(11,40),(21,50),(41,50),(51,60),(51,79),(41,89),(1,89)))}
def word(t,x,y,h,wx=1.2,gap=8,lean=.2):
    o=[];cx=0
    for c in t:
        w,f=G[c];o.append(T(f(),cx,0));cx+=w+gap
    k=h/100;g=U(o)
    # lean right, scale, place
    return AF(g,[k*wx,-lean*k,0,k,x+lean*h,y]),(cx-gap)*k*wx
def d(g):
    if g.is_empty:return ''
    gs=g.geoms if hasattr(g,'geoms') else [g];s=''
    for p in gs:
        if p.geom_type!='Polygon':continue
        for r in [p.exterior,*p.interiors]:s+='M'+'L'.join(f'{a:.2f} {b:.2f}' for a,b in r.coords[:-1])+'Z'
    return s
P=lambda g,f,x='':f'<path fill-rule=evenodd fill="{f}" {x} d="{d(g)}"/>'
def ext(g,dx,dy,n=26):return U([T(g,dx*i/n,dy*i/n) for i in range(n+1)])
GR={'gold':[(0,'#fff6cf'),(.22,'#ffe07a'),(.5,'#ffc02a'),(.505,'#e98a08'),(.8,'#ffb01f'),(1,'#ffdf7d')],'wht':[(0,'#fff'),(.5,'#eef1f8'),(.505,'#b9c0d2'),(1,'#f5f7fc')]}
def grad(i,st,y0,y1):return f'<linearGradient id={i} gradientUnits=userSpaceOnUse x1=0 x2=0 y1={y0} y2={y1}>'+''.join(f'<stop offset={a} stop-color="{c}"/>' for a,c in st)+'</linearGradient>'
def face(g,f,e=1.6):
    hi=g.difference(T(g,e*.7,e));lo=g.difference(T(g,-e*.7,-e))
    return P(g,f'url(#{f})')+P(lo,'#7a3c00' if f=='gold' else '#6f7893','opacity=.55')+P(hi,'#fff','opacity=.9')
def svg(w,h,defs,body):return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}">'.replace('=http','="http')+'<defs>'+defs+'</defs>'+body+'</svg>'
def stack(kind):
    big,bw=word('LEGENDS',30,84,112);sm,sw=word('CITY',50,8,68,1.3,9)
    defs=grad('gold',GR['gold'],84,196)+grad('wht',GR['wht'],8,76)+grad('side',[(0,'#a85a00'),(1,'#4a2200')],84,212)+grad('sidew',[(0,'#69718a'),(1,'#2b3040')],22,90)
    defs+=grad('sky',[(0,'#4a5678'),(1,'#1a2033')],-14,100);dx,dy=5,13;W=bw+30+22.4+26
    under='';over='';add=[]
    if kind=='A': # city skyline standing on the word, right of CITY
        x=50+sw+34;tops=[(0,34,34),(36,6,30),(68,46,28),(98,-14,36),(136,22,30),(168,44,36),(206,58,30)]
        b=U([box(x+a,t,x+a+w,100) for a,t,w in tops if x+a+w<30+bw+10]);add=[b]
        win=[]
        for a,t,w in tops:
            if x+a+w<30+bw+10:
                for yy in range(int(t)+8,80,13):
                    for xx in range(6,w-8,9):
                        if (xx*7+yy*3+int(a))%5>1:win.append(box(x+a+xx,yy,x+a+xx+5.4,yy+7))
        under=P(b,'url(#sky)')+P(b.difference(T(b,2,2)),'#8d9bc4')+P(U(win),'#ffc93f')
    if kind=='B': # the road: runs out from under the word
        y=214;rd=Polygon([(18,y),(30+bw+4,y),(30+bw-14,y+24),(-6,y+24)]);add=[rd]
        ds=U([Polygon([(30+i*46,y+10),(56+i*46,y+10),(53+i*46,y+14.5),(27+i*46,y+14.5)]) for i in range(int(bw//46))])
        over=P(rd,'#262b3a')+P(rd.difference(T(rd,0,1.6)),'#6d7794')+P(ds,'#ffc93f')
    if kind=='C': # speed: the letters are sliced by the wind on the left
        cuts=U([Polygon([(-40,a),(l,a+1.6),(l,a+2.6),(-40,a+6)]) for a,l in((108,150),(128,105),(150,185),(172,125))])
        big=big.difference(cuts);tails=U([Polygon([(30+22.4-(y0-84)*.2-s-6,y0+3),(30+22.4-(y0-84)*.2-6,y0),(30+22.4-(y0-84)*.2-8,y0+10)]) for y0,s in((92,34),(114,58),(136,40),(158,66),(178,30))])
        add=[tails];under=P(tails,'url(#gold)')
    eb=ext(big,dx,dy);es=ext(sm,dx*.6,dy*.6)
    allg=U([eb,es,*add]);o1=allg.buffer(6.5,join_style=2,mitre_limit=2.2);
    o1=U([Polygon(p.exterior) for p in (o1.geoms if hasattr(o1,'geoms') else [o1])])
    o2=o1.buffer(2.4,join_style=2,mitre_limit=2.2)
    body=P(T(o2,0,5),'#000','opacity=.45')+P(o2,'#ffffff' if kind=='x' else '#ffc93f','opacity=.0')+P(o1,'#07080c')+under+P(es,'url(#sidew)')+P(eb,'url(#side)')+over+face(sm,'wht',1.3)+face(big,'gold',2)
    x0,y0,x1,y1=o2.bounds
    s=svg(1,1,defs,body);return s.replace('viewBox="0 0 1 1"',f'viewBox="{x0-1:.1f} {y0-1:.1f} {x1-x0+2:.1f} {y1-y0+8:.1f}"'),(x1-x0+2)/(y1-y0+8)
if __name__=='__main__':
    L={};
    for k in 'ABC':
        L[k],a=stack(k);open(f'logo_{k}.svg','w',encoding='utf-8').write(L[k].replace('fill-rule=evenodd','fill-rule="evenodd"'));print(k,round(a,2))
    h='<!doctype html><meta charset=utf-8><style>body{margin:0;width:1500px;height:1000px;background:url(night.jpg) center/cover;display:grid;grid-template-columns:1fr 1fr;gap:20px;padding:30px;box-sizing:border-box;align-items:center}svg{display:block}</style>'
    for k in 'ABC':h+=f'<div style="display:flex;align-items:end;gap:20px"><div style="width:520px">{L[k]}</div><div style="width:130px">{L[k]}</div></div>'
    open('lg.html','w',encoding='utf-8').write(h)
    subprocess.run(['C:/Program Files/Google/Chrome/Application/chrome.exe','--headless=new','--disable-gpu','--hide-scrollbars','--allow-file-access-from-files',f'--user-data-dir={R}/prof_lg','--window-size=1500,1000','--virtual-time-budget=1500',f'--screenshot={R}/lg.png',f'file:///{R}/lg.html'],capture_output=True,timeout=40)
