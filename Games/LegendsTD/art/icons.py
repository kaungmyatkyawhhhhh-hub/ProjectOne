# Icons: the Blender pictures get one dark outline and are cut to size.   python icons.py indir outdir
import sys,os; from PIL import Image,ImageFilter
i,o=sys.argv[1:3]; os.makedirs(o,exist_ok=True)
for f in sorted(os.listdir(i)):
    if f.startswith(("face_","icon_")) or f=="full_Chest.png":
        im=Image.open(os.path.join(i,f)).convert("RGBA"); a=im.split()[3]; big=a.point(lambda v:255 if v>90 else 0).filter(ImageFilter.MaxFilter(17)).filter(ImageFilter.GaussianBlur(1.6))
        bg=Image.new("RGBA",im.size,(20,16,34,0)); bg.putalpha(big); bg.alpha_composite(im); bg.resize((384,384),Image.LANCZOS).save(os.path.join(o,f.replace("face_","").replace("icon_","").replace("full_","")))
# one picture for all icons: 4 across, 256 each, in this order
n=["Llanero","Abuela","Capybara","Gallo","Chupacabra","Silbon","Chest","Coin","Gold","Heart","Note","Mute","Yaga"]; s=Image.new("RGBA",(1024,1024),(20,16,34,0))
for k,a in enumerate(n): s.paste(Image.open(os.path.join(o,a+".png")).resize((252,252),Image.LANCZOS),(k%4*256+2,k//4*256+2))
s.save(os.path.join(o,"atlas.png"))
