import sys
from PIL import Image
def lay(out,W,rows):
    H=0;R=[]
    for r in rows:
        I=[Image.open(p).convert('RGB') for p in r];k=W/sum(i.width/i.height for i in I);R.append([i.resize((int(k*i.width/i.height),int(k))) for i in I]);H+=int(k)
    im=Image.new('RGB',(W,H));y=0
    for r in R:
        x=0
        for i in r: im.paste(i,(x,y));x+=i.width
        y+=r[0].height
    im.save(out,quality=88)
if __name__=='__main__': lay(sys.argv[1],int(sys.argv[2]),[r.split(',') for r in sys.argv[3:]])
