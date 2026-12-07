"""Check sheet for v2 badges: 512 / 120 / 60 on dark + light. usage: python sheetv.py keys..."""
import sys
from PIL import Image
keys=sys.argv[1:]
s=Image.new('RGB',(760*len(keys),520),(16,22,40))
for i,k in enumerate(keys):
    b=Image.open(f'out/{k}.png'); x0=i*760
    s.paste(b,(x0,4),b)
    for sz,x in ((120,530),(60,660)):
        t=b.resize((sz,sz),Image.LANCZOS); s.paste(t,(x0+x,20),t)
    lt=Image.new('RGB',(220,300),(236,238,242))
    for sz,y in ((120,20),(60,170)):
        t=b.resize((sz,sz),Image.LANCZOS); lt.paste(t,(50,y),t)
    s.paste(lt,(x0+520,200))
s.save('C:/Users/kaung/AppData/Local/Temp/claude/s/133440547114/scratchpad/b1.png')
