# python ready.py <big folder> <ready folder>: cuts each render to the object, adds one soft shadow (the only depth look A has), 256 px square
import sys,os,glob
from PIL import Image,ImageFilter
S=256
for p in glob.glob(sys.argv[1]+'/*.png'):
    a=Image.open(p).convert('RGBA');a=a.crop(a.getchannel('A').point(lambda v:255*(v>8)).getbbox());k=(S-20)/max(a.size);a=a.resize((round(a.width*k),round(a.height*k)),Image.LANCZOS)
    o=Image.new('RGBA',(S,S));x,y=(S-a.width)//2,(S-a.height)//2-2
    m=Image.new('L',(S,S));m.paste(a.getchannel('A'),(x,y+8));m=m.filter(ImageFilter.GaussianBlur(5)).point(lambda v:round(v*.42));s=Image.new('RGBA',(S,S),(8,10,14,255));s.putalpha(m);o=Image.alpha_composite(o,s)
    t=Image.new('RGBA',(S,S));t.paste(a,(x,y));o=Image.alpha_composite(o,t);o.save(os.path.join(sys.argv[2],os.path.basename(p)))
