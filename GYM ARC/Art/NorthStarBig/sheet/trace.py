import numpy as np, cv2, json
from PIL import Image
im = np.asarray(Image.open("sheet_gemini.jpg").convert("RGB")).astype(int)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
fg = ~((r > 170) & (b > 170) & (g < 120))
fg = cv2.morphologyEx(fg.astype(np.uint8)*255, cv2.MORPH_OPEN, np.ones((3,3),np.uint8))
BOX = {"BLADE_side":(60,195,420,395),"BLADE_top":(460,255,790,305),"RING_top":(870,135,1170,420),
       "VORTEX_front":(65,505,310,720),"VORTEX_side":(350,595,605,645),"SPARK_side":(640,590,905,655),"FLASH_front":(945,510,1180,740)}
out={}
for k,(x0,y0,x1,y1) in BOX.items():
    m=fg[y0:y1,x0:x1].copy()
    n,lab,st,_=cv2.connectedComponentsWithStats(m)
    big=1+np.argsort(-st[1:,cv2.CC_STAT_AREA])
    keep=[i for i in big if st[i,cv2.CC_STAT_AREA]>0.02*st[big[0],cv2.CC_STAT_AREA]][:6]
    mm=np.isin(lab,keep).astype(np.uint8)*255
    mm=cv2.morphologyEx(mm,cv2.MORPH_CLOSE,np.ones((5,5),np.uint8))
    ys,xs=np.nonzero(mm); mm=mm[ys.min():ys.max()+1,xs.min():xs.max()+1]
    Image.fromarray(mm).save(f"mask_{k}.png")
    cs,hier=cv2.findContours(mm,cv2.RETR_CCOMP,cv2.CHAIN_APPROX_NONE)
    polys=[];holes=[]
    for i,c in enumerate(cs):
        if cv2.contourArea(c)<30: continue
        p=cv2.approxPolyDP(c,0.006*cv2.arcLength(c,True),True)[:,0,:].tolist()
        (holes if hier[0][i][3]>=0 else polys).append(p)
    out[k]={"w":int(mm.shape[1]),"h":int(mm.shape[0]),"polys":polys,"holes":holes}
    print(k,mm.shape,[len(p) for p in polys],"holes",[len(h) for h in holes])
json.dump(out,open("trace.json","w"))
