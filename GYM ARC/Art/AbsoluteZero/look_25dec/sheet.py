import sys
from PIL import Image,ImageFilter,ImageChops
def glow(f): # stands in for the game's bloom
    a=Image.open(f).convert('RGB');h=a.point(lambda v:max(0,v-150)*2)
    for r,k in((6,.35),(22,.35)):a=ImageChops.screen(a,h.filter(ImageFilter.GaussianBlur(r)).point(lambda v:int(v*k)))
    return a
l=[glow(f) for f in sys.argv[2:]];o=Image.new('RGB',(1000*len(l),1000))
for i,a in enumerate(l):o.paste(a,(i*1000,0))
o.save(sys.argv[1],quality=90)
