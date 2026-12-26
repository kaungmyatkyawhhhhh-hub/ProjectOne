# python compare.py <ours> <enhanced> <screens 1> <screens 2> <out.jpg>: one sheet, left 1, right 2: the 12 pictures big, then the screens they are on
import sys,os
from PIL import Image,ImageDraw,ImageFont
from sheets import SETS
o1,o2,s1,s2,out=sys.argv[1:];N=[n for _,x in SETS.values() for n in x];F=lambda s:ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',s)
W=2200;H=1210;half=W//2;SC=[f for f in('walk_phone','items_pc','shop_phone','more_phone','daily_pc') if os.path.exists(f'{s1}/{f}.png')]
def side(pics,scr):
    ims=[Image.open(f'{scr}/{f}.png').convert('RGB') for f in SC];ims=[i.resize((half-60,round(i.height*(half-60)/i.width)),Image.LANCZOS) for i in ims]
    o=Image.new('RGB',(half,H+sum(i.height+18 for i in ims)),(38,41,49));y=110
    for i,n in enumerate(N):
        a=Image.open(f'{pics}/{n}.png').convert('RGBA').resize((250,250),Image.LANCZOS);x=30+i%4*262;yy=y+i//4*300;o.paste(a,(x,yy),a)
        s=a.resize((44,44),Image.LANCZOS);o.paste(s,(x+206,yy+240),s)
    y=H-80
    for i in ims:o.paste(i,(30,y));y+=i.height+18
    return o
A,B=side(o1,s1),side(o2,s2);o=Image.new('RGB',(W,A.height),(38,41,49));o.paste(A,(0,0));o.paste(B,(half,0));d=ImageDraw.Draw(o);d.rectangle((half-3,0,half+3,A.height),fill=(15,17,21))
for t,x in(('1',half//2),('2',half+half//2)):d.text((x,55),t,font=F(80),fill='white',anchor='mm')
o.save(out,quality=90);print(o.size)
