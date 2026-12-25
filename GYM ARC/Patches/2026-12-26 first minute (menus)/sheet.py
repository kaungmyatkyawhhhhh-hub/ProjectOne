# python sheet.py <folder of look.py's pictures> <out.jpg>: rows Galaxy A06, 568x320, small PC, 1920x1080
import sys;from PIL import Image
p=sys.argv[1]+'/'; o=Image.new('RGB',(1860,1300),'#111'); y=0
for n in ['a06','small','pcsmall','pc']:
    x=0
    for w in ['lift','nine','grow','race2','card','win']:
        im=Image.open(p+f'{w}_{n}.png').convert('RGB'); im=im.resize((303,int(im.height*303/im.width)),Image.LANCZOS); o.paste(im,(x,y)); x+=310
    y+=im.height+10
o.crop((0,0,1860,y)).save(sys.argv[2],quality=92)
