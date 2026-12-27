# python contact.py <old folder> <new folder> <out.jpg> : all 109, old left, new right, on the menu's dark steel
import sys,os,math
from PIL import Image,ImageDraw,ImageFont
o,n,out=sys.argv[1:4];part=sys.argv[4:] # part: i k = the i-th of k parts, large, with small ones in button size
G=[('BUTTONS',['shop','dumbred','bag','more']),('RANKS',['rank_'+x for x in 'Tiny Rookie Regular GymRat Lifter HeavyHitter Powerhouse Juggernaut BarBender Goliath WorldBreaker IronBeast Unkillable GymGod Godslayer Leviathan HollowKing Graveborn Bloodiron Nameless'.split()])]
F=sorted(f[:-4] for f in os.listdir(o) if f.endswith('.png'));names=G[0][1]+G[1][1];names+=[f for f in F if f.startswith('f_')]+[f for f in F if not f.startswith(('f_','s_')) and f not in names]+[f for f in F if f.startswith('s_')]
names=[x for x in names if x in F];assert len(names)==len(F)==len(set(names)),(len(names),len(F))
z,c=112,10
if part:i,k=map(int,part);m=math.ceil(len(names)/k);names=names[i*m:i*m+m];z,c=200,5
f=ImageFont.truetype('arialbd.ttf',13);w,h=2*z+(56 if part else 12),z+24;H=44;S=Image.new('RGB',(c*w,math.ceil(len(names)/c)*h+H),(30,33,41));d=ImageDraw.Draw(S)
d.text((10,10),'GYM ARC menu pictures: left = in the game now, right = new',font=ImageFont.truetype('arialbd.ttf',20),fill=(240,205,110))
for q,x in enumerate(names):
    X,Y=q%c*w,q//c*h+H;d.rectangle((X+z,Y,X+w-7,Y+h-5),fill=(43,48,59))
    for j,p in enumerate((o,n)):a=Image.open(f'{p}/{x}.png').convert('RGBA');b=a.resize((z-6,z-6),Image.LANCZOS);S.paste(b,(X+j*z+3,Y+3),b)
    if part:b=a.resize((40,40),Image.LANCZOS);S.paste(b,(X+2*z+2,Y+70),b)
    d.text((X+6,Y+z),x,font=f,fill=(170,178,192))
S.save(out,quality=88);print(S.size)
