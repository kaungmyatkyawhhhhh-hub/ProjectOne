# silhouette gate: gate/side.png (ortho side render at the sheet's scale) vs the sheet's red bulb (x200-380, y140-425)
from PIL import Image
import numpy as np
im=np.array(Image.open('sheet_bulbs_gemini.jpg').convert('RGB')).astype(int)[140:425,200:380]
sheet=~((abs(im[:,:,0]-205)<45)&(im[:,:,1]<80)&(abs(im[:,:,2]-185)<50))
ren=np.array(Image.open('gate/side.png').convert('RGBA'))[:,:,3]>40
print('IoU',round((sheet&ren).sum()/(sheet|ren).sum(),3))
ov=np.zeros(sheet.shape+(3,),np.uint8); ov[sheet]=[255,0,255]; ov[ren]=[0,200,255]; ov[sheet&ren]=[255,255,255]
Image.fromarray(ov).resize((360,570)).save('gate/side_overlay.png')
