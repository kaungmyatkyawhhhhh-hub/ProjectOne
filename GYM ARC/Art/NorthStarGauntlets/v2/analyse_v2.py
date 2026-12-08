# v2 (8 Dec, owner "gauntlet is very bad"): measure sheet/turnaround_v2_chatgpt.png (ChatGPT, from the icon).
import numpy as np, json
from PIL import Image
from scipy import ndimage
im = np.asarray(Image.open('../sheet/turnaround_v2_chatgpt.png').convert('RGB')).astype(int)
r,g,b = im[...,0],im[...,1],im[...,2]
mag = (r>190)&(b>190)&(g<110)
fg = ndimage.binary_opening(~mag, iterations=2)
lab,n = ndimage.label(fg)
views=[]
for i,s in enumerate(ndimage.find_objects(lab)):
    area=int((lab[s]==i+1).sum())
    if area<15000: continue
    views.append(dict(id=i+1,x0=s[1].start,x1=s[1].stop,y0=s[0].start,y1=s[0].stop,area=area))
views.sort(key=lambda v:(v['y0']>450, v['x0']))
for v in views: print(v,'w',v['x1']-v['x0'],'h',v['y1']-v['y0'])
v=views[0]; m=ndimage.binary_fill_holes(lab==v['id'])
redm=(r>170)&(g<90)&(b<100)&m
gold=(r>200)&(g>150)&(b<120)&m
cols=range(v['x0'],v['x1'])
prof=[]
for c in cols:
    ys=np.where(m[:,c])[0]
    prof.append((c,int(ys.min()) if len(ys) else -1,int(ys.max()) if len(ys) else -1,int(redm[:,c].sum()),int(gold[:,c].sum())))
red_cols=[p[0] for p in prof if p[3]>15]
print('red cols',min(red_cols),max(red_cols))
for p in prof[::10]: print(p)
json.dump(dict(views=views,outer_profile=prof),open('landmarks_v2.json','w'))
Image.fromarray((m*255).astype(np.uint8)).save('mask_outer_v2.png')
