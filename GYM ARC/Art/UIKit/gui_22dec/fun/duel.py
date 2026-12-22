# two games side by side for blind judges. python duel.py OURS OUT  -> OUT_a.jpg (ours left), OUT_b.jpg (ours right)
import sys
from PIL import Image,ImageDraw,ImageFont
R='C:/ObsidianOne/Claude+Obsidian/GYM ARC/Research/gym_games_play_2026-12-09/power_lifters/pl_hud0.jpg'
w,h=960,586;f=ImageFont.truetype('arialbd.ttf',30)
def fit(p): i=Image.open(p).convert('RGB');s=max(w/i.width,h/i.height);i=i.resize((round(i.width*s),round(i.height*s)),1);return i.crop((0,0,w,h))
o,t=fit(sys.argv[1]),fit(R)
for n,a,b in(('a',o,t),('b',t,o)):
    Z=Image.new('RGB',(w*2+30,h+50),'#111');d=ImageDraw.Draw(Z);d.text((10,8),'GAME 1',font=f,fill='#fff');d.text((w+40,8),'GAME 2',font=f,fill='#fff');Z.paste(a,(0,50));Z.paste(b,(w+30,50));Z.save(f'{sys.argv[2]}_{n}.jpg',quality=92)
