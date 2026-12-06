import sys,glob,os
from PIL import Image,ImageDraw
# usage: sheet.py out.png tileW cols file1 file2 ...
out=sys.argv[1]; W=int(sys.argv[2]); cols=int(sys.argv[3]); files=sys.argv[4:]
H=W*9//16; lab=14; pad=6
rows=(len(files)+cols-1)//cols
S=Image.new('RGB',(cols*(W+pad)+pad,rows*(H+lab+pad)+pad),(24,26,30)); d=ImageDraw.Draw(S)
for i,f in enumerate(files):
  r,c=divmod(i,cols); x=pad+c*(W+pad); y=pad+r*(H+lab+pad)
  im=Image.open(f).convert('RGB').resize((W,H),Image.LANCZOS); S.paste(im,(x,y+lab))
  d.text((x,y),os.path.basename(f)[:-4][:28],fill=(230,230,230))
S.save(out)
