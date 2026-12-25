"""pair.py ROUND thumbs|icons SHUFFLES SEED new=path old=path: old AND new on one page, places swapped on a second page. Run it from a folder with rivals/icons/*.png and rivals/thumbs/*_0.png (this week's real games)."""
import sys,os,glob,random; sys.path.insert(0,'D:/ObsidianOne/Claude+Obsidian/Roblox Playbook/Tools'); import home_shelf as H
from PIL import Image,ImageDraw
rd,kind,n,seed=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); O=[a.split('=',1) for a in sys.argv[5:]]; out='test/'+rd; os.makedirs(out,exist_ok=True); rnd=random.Random(seed)
V=sorted(glob.glob('rivals/icons/*.png')) if kind=='icons' else sorted(glob.glob('rivals/thumbs/*_0.png')); V=[v for v in V if 'host' not in v.lower()]
def icons(P,out,cols=3,w=300):
    g=26; bar=16; R=-(-len(P)//cols); S=Image.new('RGB',(cols*(w+g)+g,R*(w+bar+3*g)+g),(18,18,21)); d=ImageDraw.Draw(S); r=random.Random(1); f=H.ImageFont.truetype('arialbd.ttf',24)
    for k,p in enumerate(P): x=g+k%cols*(w+g); y=g+k//cols*(w+bar+3*g); m=Image.new('L',(w,w)); ImageDraw.Draw(m).rounded_rectangle((0,0,w-1,w-1),28,fill=255); S.paste(H.wide(p,150,150).resize((w,w),3),(x,y),m); d.rounded_rectangle((x,y+w+12,x+int(w*r.uniform(.5,.75)),y+w+12+bar),8,fill=(150,152,160)); d.text((x+w,y+w+20),str(k+1),font=f,fill=(150,152,160),anchor='rm')
    S.save(out)
K=[];jobs=[]
for s in range(n):
    riv=rnd.sample(V,10); a,b=[(2,7),(4,9),(5,3)][s%3]
    for sw in (0,1):
        P=riv[:]; pl=sorted([(a,O[sw]),(b,O[1-sw])],key=lambda q:q[0])
        for i,o in pl: P.insert(i,o[1])
        jobs.append((P,{o[0]:i+1 for i,o in pl},s+1))
rnd.shuffle(jobs)
for i,(P,t,s) in enumerate(jobs,1): f='%s/%s%d.png'%(out,rd,i); icons(P,f) if kind=='icons' else H.shelf(P,2,340,f); K.append('%s%d %s shuffle %d | %s'%(rd,i,t,s,' '.join(os.path.basename(x) for x in P)))
open('test/KEY_%s.txt'%rd,'w').write('\n'.join(K)); print('\n'.join(k.split(' |')[0] for k in K))
