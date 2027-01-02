import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
F="C:/ObsidianOne/Claude+Obsidian/Roblox Playbook/Tools/fonts/Montserrat-Italic.ttf";W,H=1920,1080
a=Image.open('sF.png').convert('RGB');b=Image.open('wF.png').convert('RGB');out=Image.new('RGB',(W,H));out.paste(a,(W-a.width,0))
g=np.asarray(b).astype(float);l=(g@[.3,.59,.11])[...,None];b=Image.fromarray(((l+(g-l)*.72)*[.94,.98,1.06]).clip(0,255).astype('uint8'))
TT,BB=690,560;m=Image.new('L',(W*2,H*2));ImageDraw.Draw(m).polygon([(0,0),(TT*2,0),(BB*2,H*2),(0,H*2)],fill=255);L=Image.new('RGB',(W,H));L.paste(b,(-50,0));out.paste(L,(0,0),m.resize((W,H),1))
k=Image.new('L',(W*2,H*2));ImageDraw.Draw(k).line([(TT*2,-10),(BB*2,H*2+10)],fill=255,width=14);out.paste((240,238,232),(0,0),k.resize((W,H),1))
q=np.asarray(out).astype(float);hi=np.clip(q-200,0,55)*2.2;gl=np.asarray(Image.fromarray(hi.clip(0,255).astype('uint8')).filter(ImageFilter.GaussianBlur(26))).astype(float);q=255-(255-q)*(255-gl*.55)/255;q+=np.random.default_rng(3).normal(0,2.4,(H,W,1));out=Image.fromarray(q.clip(0,255).astype('uint8'));out.save('base_notext.png')
def text(t,size,cx,y,col):
    f=ImageFont.truetype(F,size);f.set_variation_by_axes([900]);bb=f.getbbox(t);x=cx-(bb[2]-bb[0])//2-bb[0];y-=bb[1];s=Image.new('L',(W,H));ImageDraw.Draw(s).text((x+4,y+9),t,font=f,fill=255,stroke_width=8,stroke_fill=255);out.paste((0,0,0),(0,0),s.filter(ImageFilter.GaussianBlur(11)).point(lambda v:int(v*.75)));ImageDraw.Draw(out).text((x,y),t,font=f,fill=col,stroke_width=5,stroke_fill=(12,12,13))
text('0 REPS',116,325,48,(244,244,240));text('999 REPS',176,1290,40,(250,196,62));out.save('ours.png')
