import cv2,numpy as np,sys
SP=sys.argv[1]
for n,rect,bgs in (('front',(722,212,452,430),[((688,262),(735,470)),((770,262),(842,300))]),('back',(728,258,430,318),[])):
    im=cv2.imread(f'{SP}/{n}.jpg');m=np.full(im.shape[:2],cv2.GC_BGD,np.uint8);x,y,w,h=rect;m[y:y+h,x:x+w]=cv2.GC_PR_BGD
    # the white line round the body closes the shape: flood the outside, what stays is the body
    hsv=cv2.cvtColor(im,cv2.COLOR_BGR2HSV);sub=m*0+0
    cx=942;m[y+20:y+h-20,cx-70:cx+70]=cv2.GC_PR_FGD
    skin=((hsv[...,0]>8)&(hsv[...,0]<22)&(hsv[...,1]>70)&(hsv[...,2]>120));m[(skin)&(m==cv2.GC_PR_BGD)]=cv2.GC_PR_FGD
    for (a,b),(c,d) in bgs: m[b:d,a:c]=cv2.GC_BGD
    cv2.grabCut(im,m,None,np.zeros((1,65)),np.zeros((1,65)),6,cv2.GC_INIT_WITH_MASK)
    r=((m==1)|(m==3)).astype(np.uint8)*255;r=cv2.morphologyEx(r,cv2.MORPH_CLOSE,np.ones((9,9)));k,l,s,_=cv2.connectedComponentsWithStats(r);r=(l==1+np.argmax(s[1:,4])).astype(np.uint8)*255
    cv2.imwrite(f'{SP}/{n}_mask.png',r);v=im.copy();v[r==0]=v[r==0]//4;cv2.imwrite(f'{SP}/{n}_cut.jpg',v[:,500:1384])
