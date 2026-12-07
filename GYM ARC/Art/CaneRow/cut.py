import numpy as np, sys
from PIL import Image
from scipy import ndimage as nd
src=sys.argv[1]
im=np.asarray(Image.open(src).convert('RGB')).astype(float)
M=np.array([255,0,255.])
d=np.sqrt(((im-M)**2).sum(2))
bgc=d<70
lab,n=nd.label(bgc)
border=set(np.unique(np.r_[lab[0],lab[-1],lab[:,0],lab[:,-1]]))-{0}
bg=np.isin(lab,list(border))
a=np.ones(d.shape)
band=nd.binary_dilation(bg,iterations=3)&~bg
bg=bg|(nd.binary_dilation(bg,iterations=1)&(d<120))
a[bg]=0
a[band]=np.clip((d[band]-45)/70,0,1)
# soft global pass for pockets
pk=np.zeros_like(bg)
a[pk]=np.minimum(a[pk],np.clip((d[pk]-40)/110,0,1))
rgb=im.copy()
m=(a>0)&(a<1)
rgb[m]=np.clip((im[m]-(1-a[m,None])*M)/a[m,None],0,255)
out=np.dstack([rgb,a*255]).astype(np.uint8)
fg=a>0.05
lab2,n2=nd.label(nd.binary_dilation(fg,iterations=2))
objs=nd.find_objects(lab2)
names=sys.argv[2].split(',') if len(sys.argv)>2 else ['slab_blue','slab_purple','slab_pink','slab_gold','slab_square','snow_left','snow_mid','snow_right','plate','gift']
pieces=[]
for i,s in enumerate(objs):
    sz=(lab2[s]==i+1).sum()
    if sz<2000: continue
    pieces.append((s[0].start,s[1].start,s))
# sort rows by y bucket then x
pieces.sort(key=lambda p:(round(p[0]/150),p[1]))
for nm,(y,x,s) in zip(names,pieces):
    ys,xs=s; crop=out[max(ys.start-4,0):ys.stop+4, max(xs.start-4,0):xs.stop+4].copy()
    Image.fromarray(crop).save(f'cut_{nm}.png'); print(nm,crop.shape[1],crop.shape[0])
# preview on dark
prev=Image.new('RGBA',(1536,1024),(18,22,40,255)); prev.alpha_composite(Image.fromarray(out)); prev.convert('RGB').save('preview_dark_'+names[0]+'.png')
