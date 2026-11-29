import sys
from PIL import Image
d=sys.argv[1]
ims=[Image.open(d+'/'+n+'.png').convert('RGB') for n in ['front','side','top','three_quarter']]
w,h=ims[0].size; out=Image.new('RGB',(w*2,h*2))
for i,im in enumerate(ims): out.paste(im,((i%2)*w,(i//2)*h))
out.resize((w,h)).save(d+'/grid.png')
