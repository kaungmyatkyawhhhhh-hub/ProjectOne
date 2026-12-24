"""ads.py: the eight billboard prints (3:1) and eight bus shelter prints (2:3), and their atlases in imports/billboards/.
Photos: Gemini, 24 Dec 2026 (no text in them, no real brands); words set here (Burmese shaped by city/burmese_text.ps1 -Bold
-Size 260 into words/). Made-up brands, checked online the same day. age() = a print that has hung for a year."""
import os, sys, numpy as np
os.chdir(os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops, ImageEnhance
from scipy.ndimage import gaussian_filter
F='C:/Windows/Fonts/'; W,H=2304,768
def photo(n): return Image.open('photos/'+n+'.jpg').convert('RGB')
def strip(n,y):                                     # the middle 3:1 of a 1344 x 756 photo
    im=photo(n); return im.crop((0,y,1344,y+448)).resize((W,H),Image.LANCZOS)
def word(id,h):
    im=Image.open('words/%s_raw.png'%id).getchannel('A'); im=im.crop(im.getbbox()); return im.resize((max(1,int(im.width*h/im.height)),h),Image.LANCZOS)
def latin(t,font,size,track=0):
    f=ImageFont.truetype(F+font,size); w=int(sum(f.getlength(c)+track for c in t)) if track else int(f.getlength(t)); im=Image.new('L',(w+size,size*2)); d=ImageDraw.Draw(im); x=size//2
    if track:
        for c in t: d.text((x,size//3),c,255,font=f); x+=f.getlength(c)+track
    else: d.text((x,size//3),t,255,font=f)
    return im.crop(im.getbbox())
def grow(m,r):
    p=Image.new('L',(m.width+2*r+4,m.height+2*r+4)); p.paste(m,(r+2,r+2)); a=np.asarray(p,float)
    from scipy.ndimage import distance_transform_edt as E
    d=E(a<128); return Image.fromarray(np.uint8(np.clip((r+.7-d)*255,0,255)))
def put(im,m,x,y,fill,stroke=None,sw=0,shadow=None,anchor='l'):
    """m's left/centre at x, top at y"""
    if anchor=='c': x-=m.width//2
    if anchor=='r': x-=m.width
    if shadow:
        g=grow(m,max(2,sw)); b=Image.new('L',(g.width+80,g.height+80)); b.paste(g,(40,40)); b=b.filter(ImageFilter.GaussianBlur(shadow[1])); b=b.point(lambda v:int(v*shadow[2])); im.paste(shadow[0],(x-sw-42+shadow[3],y-sw-42+shadow[3]),b)
    if stroke: g=grow(m,sw); im.paste(stroke,(x-sw-2,y-sw-2),g)
    im.paste(fill,(x,y),m); return x+m.width
def pebble(im,box,fill,r,sh=True):
    d=ImageDraw.Draw(im); d.rounded_rectangle(box,r,fill=fill)
def tea():
    im=strip('tea',215); d=ImageDraw.Draw(im); a=word('tea_a',300); put(im,a,120,70,(255,244,214),(74,30,10),12,((20,8,2),16,.7,10))
    put(im,word('tea_b',150),130,415,(255,196,64),(74,30,10),8,((20,8,2),12,.6,6))
    d.rectangle([0,628,W,H],fill=(150,26,20)); d.rectangle([0,618,W,628],fill=(240,186,70))
    put(im,word('tea_c',92),130,652,(255,248,232)); put(im,latin('MORNING TEA HOUSE','ariblk.ttf',62),W-90,676,(255,220,140),anchor='r'); return im
def lah():
    im=strip('lahpet',150); put(im,word('lah_a',150),1330,56,(255,255,255),(22,62,30),9,((6,20,8),12,.6,6))
    put(im,word('lah_b',262),1230,232,(255,214,40),(22,62,30),13,((6,20,8),16,.7,8))
    d=ImageDraw.Draw(im); d.polygon([(1180,560),(W,560),(W,690),(1210,690)],fill=(188,30,28)); put(im,word('lah_c',96),1330,576,(255,255,255))
    put(im,latin("GRANDMA MYA'S TEA LEAF SALAD",'trebucbd.ttf',52),W-60,706,(240,244,226),anchor='r'); return im
def pho():
    im=strip('phone',170); x0=1190; e=put(im,latin('NAGAR','ariblk.ttf',160),x0,84,(255,255,255)); put(im,latin('ONE','bahnschrift.ttf',168,6),e+40,84,(122,226,232))
    put(im,word('pho_b',150),x0,300,(255,206,92)); put(im,word('pho_c',104),x0,500,(232,244,246))
    d=ImageDraw.Draw(im); d.rectangle([x0,474,2200,478],fill=(122,226,232)); x=x0
    for i,t in enumerate(('108 MP','5G','5000 mAh')):
        m=latin(t,'bahnschrift.ttf',64); put(im,m,x,662,(200,232,236)); x+=m.width+44
        if i<2: d.rectangle([x,656,x+4,716],fill=(122,226,232)); x+=48
    return im
def pai():
    im=strip('paint',200); put(im,word('pai_a',250),110,58,(255,255,255),(150,44,22),12,((110,30,12),14,.5,8)); put(im,word('pai_b',165),120,350,(108,24,14))
    d=ImageDraw.Draw(im); cols=[(232,96,62),(246,190,70),(94,160,104),(52,128,176),(236,226,206),(128,92,140)]
    for i,c in enumerate(cols): d.rectangle([110+i*176,592,110+i*176+164,704],fill=(250,248,242)); d.rectangle([118+i*176,600,118+i*176+148,672],fill=c)
    cx,cy=1060,206; d.ellipse([cx-150,cy-150,cx+150,cy+150],fill=(24,74,132)); d.ellipse([cx-134,cy-134,cx+134,cy+134],outline=(255,255,255),width=6); m=word('pai_d',96); put(im,m.resize((200,int(m.height*200/m.width))),cx,cy-84,(255,214,70),anchor='c'); m=word('pai_e',70); put(im,m.resize((170,int(m.height*170/m.width))),cx,cy+20,(255,255,255),anchor='c')
    put(im,latin('SEIN PAN PAINTS','ariblk.ttf',62),1190,628,(255,255,255),(150,44,22),7); return im
def moh():
    im=strip('mohinga',120); put(im,word('moh_a',170),120,40,(120,16,14)); put(im,word('moh_b',310),110,236,(196,22,20),(255,250,236),14,((90,50,0),14,.5,8))
    d=ImageDraw.Draw(im); d.rectangle([0,610,1210,H],fill=(120,16,14)); d.polygon([(1210,610),(1290,H),(1210,H)],fill=(120,16,14)); put(im,word('moh_c',96),110,642,(255,222,110)); put(im,latin('DAW AYE MOHINGA','trebucbd.ttf',56),1180,664,(255,246,226),anchor='r'); return im
def con():
    im=strip('condo',150); d=ImageDraw.Draw(im); d.polygon([(0,0),(1010,0),(860,H),(0,H)],fill=(250,249,243)); d.polygon([(1010,0),(1034,0),(884,H),(860,H)],fill=(214,168,50))
    put(im,word('con_a',210),80,64,(22,78,54)); put(im,latin('NGU WAR RESIDENCE','georgiab.ttf',64),84,324,(160,118,26)); d.rectangle([84,414,780,419],fill=(214,168,50))
    put(im,word('con_b',128),84,462,(40,48,44)); put(im,word('con_c',118),84,622,(196,30,28)); return im
def sod():
    im=strip('soda',190); L=Image.new('RGBA',(1300,560),(0,0,0,0)); base=Image.new('RGB',L.size,(255,255,255)); mk=Image.new('RGB',L.size,0)
    a=word('sod_a',300); b=word('sod_b',150)
    for t,x,y,c,sw in ((a,60,40,(14,120,60),18),(b,200,386,(236,84,24),14)):
        g=grow(t,sw); sh=Image.new('L',L.size); sh.paste(g,(x-sw-2+8,y-sw-2+10)); L.paste((0,70,60,120),(0,0),sh.filter(ImageFilter.GaussianBlur(9)).point(lambda v:int(v*.5)))
        L.paste((255,255,255,255),(x-sw-2,y-sw-2),g); L.paste(c+(255,),(x,y),t)
    L=L.rotate(4,expand=True,resample=Image.BICUBIC); im.paste(L,(1060,-14),L)
    m=word('sod_c',300); m=m.resize((430,int(m.height*430/m.width)),Image.LANCZOS); put(im,m,W-80,H-m.height-46,(14,120,60),(255,255,255),7,anchor='r'); put(im,latin('LIME SODA','ariblk.ttf',72),1230,650,(14,120,60),(255,255,255),6); return im
def nig():
    im=strip('night',200); put(im,word('nig_a',300),90,96,(255,206,60),(120,24,10),12,((255,120,20),30,.55,0)); put(im,word('nig_b',128),110,440,(255,255,255),None,0,((0,0,0),10,.8,4))
    put(im,word('nig_c',88),110,630,(255,170,90),None,0,((0,0,0),10,.8,3)); put(im,latin('NIGHT MARKET','impact.ttf',96,8),W-60,40,(255,255,255),(150,26,16),8,anchor='r'); return im
def age(im,seed,wet=1.0):
    """a print that has hung for a year: faded, dust below, rain marks from the top edge, weld seams, folds, darker edge"""
    r=np.random.default_rng(seed); a=np.asarray(im,float)/255; h,w=a.shape[:2]; g=a.mean(2,keepdims=True); a=g+(a-g)*.86; a=a*.87+.075; a*=np.array([.985,1.0,.995])
    y,x=np.mgrid[0:h,0:w]; n=lambda sy,sx:(lambda q:q/q.std())(gaussian_filter(r.standard_normal((h//4,w//4)),(sy/4,sx/4),mode='reflect'))
    up=lambda q:np.asarray(Image.fromarray(q.astype('f4')).resize((w,h),Image.BICUBIC))
    fold=np.zeros((h,w))
    for i in range(9):                               # soft slanting folds pulled from the lacing, strongest near the edges
        x0=r.uniform(0,w); s=r.uniform(-.7,.7); top=r.random()<.55; L=r.uniform(.25,.6)*h; t=(y if top else h-y); d=(x-x0-s*t)/r.uniform(10,22); fold+=np.exp(-d*d)*d*np.exp(-t/L)*r.uniform(.03,.06)
    lum=1+fold+.022*up(n(50,90))
    for i in range(1,7): d=np.abs(x-w*i/7-3*np.sin(y/90+i)); lum*=1-.10*np.exp(-(d/2.2)**2)+.05*np.exp(-((d-5)/3)**2)
    a*=lum[...,None]; rain=np.clip(up(n(260,5))-.9,0,2)*np.exp(-y/(h*.42))*.10*wet; a=a*(1-rain[...,None])+np.array([.32,.30,.26])*rain[...,None]
    dust=np.clip((y/h-.72)/.28,0,1)**1.6*.20*(1+.35*up(n(20,60))); dust=np.clip(dust,0,.4)[...,None]; a=a*(1-dust)+np.array([.60,.54,.44])*dust
    e=np.minimum(np.minimum(x,w-1-x),np.minimum(y,h-1-y)); a*=(1-.28*np.exp(-e/14.))[...,None]; a*=(1+.012*r.standard_normal((h,w)))[...,None]
    return Image.fromarray(np.uint8(np.clip(a,0,1)*255))
PW,PH=1024,1536
def port(n,box,top,h,y,col,blur=60,dark=1.0):
    """product crop h px high set at y; above and below it the photo's own colours run on, soft"""
    c=photo(n).crop(box); w=int(c.width*h/c.height); c=c.resize((w,h),Image.LANCZOS); c=c.crop(((w-PW)//2,0,(w-PW)//2+PW,h)) if w>=PW else c.resize((PW,h),Image.LANCZOS)
    im=Image.new('RGB',(PW,PH),col); up=c.crop((0,0,PW,40)).resize((PW,max(1,y+60))).filter(ImageFilter.GaussianBlur(blur)); im.paste(up,(0,0)); lo=c.crop((0,h-40,PW,h)).resize((PW,PH-y-h+60)).filter(ImageFilter.GaussianBlur(blur)); im.paste(lo,(0,y+h-60))
    m=np.ones((h,PW)); f=np.linspace(0,1,120); m[:120]*=f[:,None]; m[-90:]*=np.linspace(1,0,90)[:,None]; im.paste(c,(0,y),Image.fromarray(np.uint8(m*255)))
    t=np.clip(1-np.arange(PH)/(top*1.25),0,1)**.8*.82; a=np.asarray(im,float); a=a*(1-t[:,None,None])+np.array(col,float)*t[:,None,None]; return Image.fromarray(np.uint8(a))
def fit(m,w): return m if m.width<=w else m.resize((w,int(m.height*w/m.width)),Image.LANCZOS)
def band(im,y0,y1,c,line=None):
    d=ImageDraw.Draw(im); d.rectangle([0,y0,PW,y1],fill=c)
    if line: d.rectangle([0,y0-10,PW,y0],fill=line)
def ptea():
    im=port('tea',(640,200,1040,600),620,900,470,(84,40,16)); put(im,fit(word('tea_a',250),860),PW//2,80,(255,244,214),(60,24,8),11,((20,8,2),16,.6,8),'c'); put(im,fit(word('tea_b',150),840),PW//2,372,(255,196,64),(60,24,8),8,None,'c'); band(im,1336,PH,(150,26,20),(240,186,70)); put(im,fit(word('tea_c',110),860),PW//2,1378,(255,248,232),anchor='c'); return im
def plah():
    im=port('lahpet',(70,120,850,680),560,760,560,(18,58,30)); put(im,word('lah_a',150),PW//2,70,(255,255,255),(16,48,24),9,None,'c'); put(im,fit(word('lah_b',260),900),PW//2,280,(255,214,40),(16,48,24),13,((4,16,6),16,.6,8),'c'); band(im,1340,PH,(188,30,28)); put(im,word('lah_c',116),PW//2,1376,(255,255,255),anchor='c'); return im
def ppho():
    im=port('phone',(180,50,660,690),420,1080,380,(8,34,48)); put(im,latin('NAGAR','ariblk.ttf',190),PW//2,70,(255,255,255),anchor='c'); put(im,latin('ONE','bahnschrift.ttf',150,60),PW//2,252,(122,226,232),anchor='c'); band(im,1330,PH,(6,26,38)); put(im,word('pho_b',120),PW//2,1362,(255,206,92),anchor='c'); return im
def ppai():
    im=port('paint',(690,150,1250,730),520,1000,520,(226,108,74)); put(im,fit(word('pai_a',270),760),PW//2,66,(255,255,255),(150,44,22),12,((110,30,12),14,.5,8),'c'); put(im,fit(word('pai_b',150),860),PW//2,388,(108,24,14),anchor='c'); band(im,1372,PH,(24,74,132)); put(im,fit(word('pai_c',104),860),PW//2,1398,(255,255,255),anchor='c'); return im
def pmoh():
    im=port('mohinga',(640,110,1300,650),600,850,500,(222,178,74)); put(im,word('moh_a',150),PW//2,60,(120,16,14),anchor='c'); put(im,fit(word('moh_b',290),880),PW//2,252,(196,22,20),(255,250,236),13,((90,50,0),14,.5,8),'c'); band(im,1340,PH,(120,16,14),(240,196,90)); put(im,fit(word('moh_c',110),880),PW//2,1378,(255,222,110),anchor='c'); return im
def pcon():
    im=port('condo',(560,30,1240,756),470,1130,406,(250,249,243)); d=ImageDraw.Draw(im); d.rectangle([0,0,PW,424],fill=(250,249,243)); d.rectangle([0,424,PW,438],fill=(214,168,50)); put(im,fit(word('con_a',200),860),PW//2,60,(22,78,54),anchor='c'); put(im,latin('NGU WAR RESIDENCE','georgiab.ttf',74),PW//2,316,(160,118,26),anchor='c')
    band(im,1300,PH,(22,78,54),(214,168,50)); put(im,fit(word('con_b',92),500),70,1340,(255,255,255)); put(im,word('con_c',84),PW-70,1430,(255,214,90),anchor='r'); return im
def psod():
    im=port('soda',(230,30,730,756),380,1190,346,(190,226,232)); put(im,fit(word('sod_a',300),800),PW//2,54,(14,120,60),(255,255,255),18,((0,70,60),12,.4,9),'c'); band(im,1330,PH,(14,120,60)); put(im,fit(word('sod_b',130),860),PW//2,1366,(255,255,255),anchor='c'); return im
def pnig():
    im=port('night',(700,90,1344,756),600,1130,406,(10,18,40)); put(im,fit(word('nig_a',290),900),PW//2,84,(255,206,60),(120,24,10),12,((255,120,20),30,.55,0),'c'); put(im,word('nig_b',120),PW//2,420,(255,255,255),None,0,((0,0,0),10,.8,4),'c'); band(im,1372,PH,(150,26,16)); put(im,latin('NIGHT MARKET','impact.ttf',104,10),PW//2,1408,(255,255,255),anchor='c'); return im
ADS=[('tea',tea,ptea),('lahpet',lah,plah),('phone',pho,ppho),('paint',pai,ppai),('mohinga',moh,pmoh),('condo',con,pcon),('soda',sod,psod),('night',nig,pnig)]
if __name__=='__main__':
    os.makedirs('out',exist_ok=True); S=Image.new('RGB',(1560,1080),(40,40,40)); Q=Image.new('RGB',(4*330+10,2*490+10),(40,40,40))
    for i,(n,f,g) in enumerate(ADS):
        c=f(); c.save(f'out/{n}_clean.png'); p=age(c,i+3); p.save(f'out/{n}_L.png'); S.paste(p.resize((768,256),Image.LANCZOS),(8+(i%2)*780,8+(i//2)*268))
        q=age(g(),i+33,.35); q.save(f'out/{n}_P.png'); Q.paste(q.resize((320,480),Image.LANCZOS),(10+(i%4)*330,10+(i//4)*490))
    S.save('out/prev_L.jpg',quality=92); Q.save('out/prev_P.jpg',quality=92)
    I=os.path.join('..','..','..','..','imports','billboards')
    for k in range(2):                               # landscape atlases: 4 prints of 1024 x 256 each
        t=Image.new('RGB',(1024,1024)); [t.paste(Image.open(f'out/{ADS[k*4+i][0]}_L.png').resize((1024,256),Image.LANCZOS),(0,i*256)) for i in range(4)]; t.save(os.path.join(I,f'ads_wide_{k+1}.png'))
    t=Image.new('RGB',(1024,1024)); [t.paste(Image.open(f'out/{a[0]}_P.png').resize((256,512),Image.LANCZOS),(i%4*256,i//4*512)) for i,a in enumerate(ADS)]; t.save(os.path.join(I,'ads_tall.png'))
