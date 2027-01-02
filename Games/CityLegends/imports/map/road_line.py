# the arrow strip of the line on the road (client/RoadLine): white, the script colours it; the arrow points up
from PIL import Image, ImageDraw, ImageFilter
W,H=256,256; k=4
a=Image.new('L',(W*k,H*k),0); d=ImageDraw.Draw(a)
d.rectangle([22*k,0,(W-22)*k,H*k],fill=92)            # the band
for x in (22,W-34): d.rectangle([x*k,0,(x+12)*k,H*k],fill=215) # its two edges
def chev(y,t): return [(54*k,(y+62)*k),(128*k,y*k),(202*k,(y+62)*k),(202*k,(y+62+t)*k),(128*k,(y+t)*k),(54*k,(y+62+t)*k)]
d.polygon(chev(70,52),fill=255)
a=a.resize((W,H),Image.LANCZOS)
im=Image.new('RGBA',(W,H),(255,255,255,0)); im.putalpha(a); im.save('imports/map/road_line.png')
