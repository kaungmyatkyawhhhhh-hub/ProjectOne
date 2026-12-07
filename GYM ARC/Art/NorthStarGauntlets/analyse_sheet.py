# Key the magenta turnaround, split views, measure the OUTER SIDE view (cuff vs hand) and the FRONT / TOP views.
import numpy as np, json
from PIL import Image
from scipy import ndimage
im = np.asarray(Image.open('sheet/turnaround_gemini.png').convert('RGB')).astype(int)
r,g,b = im[...,0],im[...,1],im[...,2]
mag = (r>200)&(b>200)&(g<90)
fg = ~mag
fg = ndimage.binary_opening(fg, iterations=2)
lab,n = ndimage.label(fg)
objs = ndimage.find_objects(lab)
views=[]
for i,s in enumerate(objs):
    area=(lab[s]==i+1).sum()
    if area<20000: continue
    views.append(dict(id=i+1,x0=s[1].start,x1=s[1].stop,y0=s[0].start,y1=s[0].stop,area=int(area)))
views.sort(key=lambda v:(v['y0']>400, v['x0']))
for v in views: print(v, 'w',v['x1']-v['x0'],'h',v['y1']-v['y0'])
out={'views':views}
# outer side: first view. gold = cuff bands. find column profile of height
v=views[0]; m=(lab==v['id'])
cols=np.arange(v['x0'],v['x1']); hts=[(m[:,c].sum()) for c in cols]
gold=(r>190)&(g>140)&(b<110)
redm=(r>170)&(g<80)&(b<90)
# red stripe columns = cuff
redcols=[c for c in cols if (redm[:,c]&m[:,c]).sum()>20]
print('cuff red cols', min(redcols), max(redcols))
out['outer']=dict(x0=v['x0'],x1=v['x1'],y0=v['y0'],y1=v['y1'],cuff_red=[int(min(redcols)),int(max(redcols))],
  heights=[int(h) for h in hts[::8]])
json.dump(out,open('sheet/landmarks.json','w'),indent=1)
Image.fromarray((m*255).astype(np.uint8)).save('sheet/mask_outer.png')
