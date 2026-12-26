# sticker words: thick white slanted letters, dark blue edge, yellow outer edge. from txt import sticker
from PIL import Image,ImageDraw,ImageFont,ImageFilter
FT="C:/ObsidianOne/Claude+Obsidian/Roblox Playbook/Tools/fonts/Montserrat-Italic.ttf"
def sticker(t,h,fill=("#ffffff","#dfe9ff"),ink="#0b1230",edge="#ffd21f",Z=2):
    f=ImageFont.truetype(FT,h*Z);f.set_variation_by_axes([900]);a,b,c,d=f.getbbox(t);p=int(h*Z*.26);w,H=c-a+2*p,d-b+2*p;o=(p-a,p-b);I=Image.new("RGBA",(w,H))
    def lay(s,col):
        m=Image.new("L",(w,H));ImageDraw.Draw(m).text(o,t,font=f,fill=255,stroke_width=int(h*Z*s),stroke_fill=255);return m
    def solid(m):   # no edge colour peeks through the small holes of 6 and 0
        o=m.copy();ImageDraw.floodfill(o,(0,0),255,thresh=200);return Image.composite(Image.new("L",m.size,255),m,o.point(lambda v:255 if v<128 else 0).filter(ImageFilter.MaxFilter(9)))
    I.paste(Image.new("RGBA",(w,H),edge),(0,0),solid(lay(.20,0)));I.paste(Image.new("RGBA",(w,H),ink),(0,0),solid(lay(.13,0)))
    g=Image.linear_gradient("L").resize((w,H));G=Image.composite(Image.new("RGBA",(w,H),fill[1]),Image.new("RGBA",(w,H),fill[0]),g);I.paste(G,(0,0),lay(0,0));return I.resize((w//Z,H//Z),Image.LANCZOS)
def put(im,t,x,y,h,rot=4,**k):
    s=sticker(t,h,**k).rotate(rot,Image.BICUBIC,expand=True);im.alpha_composite(s,(int(x),int(y)));return im
