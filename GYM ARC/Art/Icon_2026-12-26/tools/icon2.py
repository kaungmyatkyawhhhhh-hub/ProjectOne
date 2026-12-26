# icon 2: hero with the big plate; the weight printed on the plate, logo and numbers by code
from txt import *;from logo import logo;from PIL import ImageEnhance
R=dict(edge="#ffffff",ink="#8a0f0c");G=dict(edge="#ffffff",ink="#0b5a16",fill=("#d8ff6a","#35d321"))
def plate(big="1000",z=8):
    f=ImageFont.truetype(FT.replace("-Italic",""),200) if False else ImageFont.truetype(FT,200);f.set_variation_by_axes([900])
    I=Image.new("RGBA",(900,900));d=ImageDraw.Draw(I)
    def ln(t,h,y):
        g=f.font_variant(size=h);g.set_variation_by_axes([900]);d.text((480,y),t,font=g,fill="#ffffff",anchor="mm",stroke_width=14,stroke_fill="#7d0406")
    ln(big,300 if len(big)<4 else 250,360);ln("LB",220,600)
    return I
def make(big="1000",crop=None,lg=430,pops=(),num=True,out=None):
    i=ImageEnhance.Color(Image.open("ideas/icon2_raw.png").convert("RGB")).enhance(1.08).convert("RGBA")
    t=plate(big).resize((585,690),Image.LANCZOS).rotate(9,Image.BICUBIC,expand=True);i.alpha_composite(t,(262-t.width//2,842-t.height//2)) if 262-t.width//2>=0 else i.alpha_composite(t.crop((t.width//2-262,0,t.width,t.height)),(0,842-t.height//2))
    if crop:i=i.crop(crop)
    i=i.resize((1024,1024),Image.LANCZOS)
    if lg:i.alpha_composite(logo(lg),(4,2))
    for t,x,y,h in pops:put(i,t,x,y,h,4,**G)
    if num:put(i,"6'6\"",470,610,125,4,**R);put(i,"5'0\"",700,880,110,4)
    im=i.convert("RGB");im.save(f"ideas/{out}.png")
make(out="r11_num");make(num=False,out="r11_plain");make(num=False,pops=(("+500",800,300,70),("+500",830,190,58),),out="r11_pops")
make("500",num=False,out="r11_500");make(num=False,crop=(0,0,1130,1130),lg=400,out="r11_close")
